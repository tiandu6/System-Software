// Single-CPU ucore Lab 6. The driver supplies job hints before admission.
#include <defs.h>
#include <proc.h>
#include <sched.h>
#include <clock.h>
#include <assert.h>
#include <string.h>
#include "policies.h"

enum policy {
    FIFO, SJF, LJF, HRRN, PRIORITY, SRTF, LRTF, PPRIO, AGING,
    EDF, LLF, WRR, LOTTERY, STRIDE, MLQ, MLFQ, LCFS, LAS, RANDOM, NEDF
};

struct account {
    unsigned remaining, deadline, level, served;
    uint64_t queued, pass;
};
static struct account accounts[MAX_PID];
static enum policy active;
static uint32_t seed;

static struct account *info(struct proc_struct *p)
{
    assert(p->pid >= 0 && p->pid < MAX_PID);
    return &accounts[p->pid];
}

void policy_hint(struct proc_struct *p, unsigned burst, unsigned deadline)
{
    assert(p->rq == NULL);
    *info(p) = (struct account){.remaining = burst, .deadline = deadline};
}

static unsigned weight(struct proc_struct *p)
{
    return p->lab6_priority ? p->lab6_priority : 1;
}

static void init_queue(struct run_queue *q, enum policy mode)
{
    active = mode;
    seed = 20261225U;
    memset(accounts, 0, sizeof(accounts));
    list_init(&q->run_list);
    q->lab6_run_pool = NULL;
    q->proc_num = 0;
    if (q->max_time_slice <= 0)
        q->max_time_slice = MAX_TIME_SLICE;
}

static int quantum(struct run_queue *q, struct proc_struct *p)
{
    switch (active) {
    case WRR: return weight(p) > 1024 ? 1024 : weight(p);
    case MLQ: return weight(p) >= 3 ? 2 : 4;
    case MLFQ: return 1 << info(p)->level;
    case RANDOM:
    case LOTTERY:
    case STRIDE: return 1;
    default: return q->max_time_slice;
    }
}

static void enqueue(struct run_queue *q, struct proc_struct *p)
{
    assert(!p->rq && list_empty(&p->run_link) && q->proc_num < MAX_PROCESS);
    info(p)->queued = ticks;
    int limit = quantum(q, p);
    if (p->time_slice <= 0 || p->time_slice > limit)
        p->time_slice = limit;
    list_add_before(&q->run_list, &p->run_link);
    p->rq = q;
    q->proc_num++;
}

static void dequeue(struct run_queue *q, struct proc_struct *p)
{
    assert(p->rq == q && !list_empty(&p->run_link) && q->proc_num);
    list_del_init(&p->run_link);
    p->rq = NULL;
    q->proc_num--;
}

static uint64_t waited(struct proc_struct *p)
{
    return p->rq ? ticks - info(p)->queued : 0;
}

// Strict comparisons leave ties in FIFO order. HRRN compares 1 + wait/burst.
static int better(struct proc_struct *a, struct proc_struct *b)
{
    struct account *x = info(a), *y = info(b);
    switch (active) {
    case SJF:
    case SRTF: return x->remaining < y->remaining;
    case LJF:
    case LRTF: return x->remaining > y->remaining;
    case HRRN: return waited(a) * y->remaining > waited(b) * x->remaining;
    case PRIORITY:
    case PPRIO: return weight(a) > weight(b);
    case AGING: return weight(a) + waited(a) / 3 > weight(b) + waited(b) / 3;
    case LAS: return x->served < y->served;
    case NEDF:
    case EDF: return x->deadline < y->deadline;
    case LLF: return (int64_t)x->deadline - x->remaining <
                     (int64_t)y->deadline - y->remaining;
    case STRIDE: return x->pass < y->pass;
    case MLQ: return (weight(a) >= 3) > (weight(b) >= 3);
    case MLFQ: return x->level < y->level;
    default: return 0;
    }
}

#define EACH_READY(node, q) \
    for (list_entry_t *node = list_next(&(q)->run_list); \
         node != &(q)->run_list; node = list_next(node))

static unsigned tickets_for(struct proc_struct *p)
{
    return active == RANDOM ? 1 : weight(p);
}

static struct proc_struct *lottery(struct run_queue *q)
{
    uint64_t tickets = 0;
    EACH_READY(n, q)
        tickets += tickets_for(le2proc(n, run_link));
    seed ^= seed << 13;
    seed ^= seed >> 17;
    seed ^= seed << 5;
    uint64_t draw = ((uint64_t)seed << 32);
    seed = seed * 1664525U + 1013904223U;
    draw = (draw | seed) % tickets;
    EACH_READY(n, q) {
        struct proc_struct *p = le2proc(n, run_link);
        if (draw < tickets_for(p))
            return p;
        draw -= tickets_for(p);
    }
    panic("empty lottery");
}

static struct proc_struct *pick(struct run_queue *q)
{
    if (list_empty(&q->run_list))
        return NULL;
    if (active == LCFS)
        return le2proc(list_prev(&q->run_list), run_link);
    if (active == LOTTERY || active == RANDOM)
        return lottery(q);
    struct proc_struct *best = le2proc(list_next(&q->run_list), run_link);
    if (active == FIFO || active == WRR)
        return best;
    EACH_READY(n, q) {
        struct proc_struct *p = le2proc(n, run_link);
        if (active == MLFQ && waited(p) >= 12) {
            info(p)->level = 0;
            p->time_slice = 1;
        }
        if (better(p, best))
            best = p;
    }
    if (active == STRIDE)
        info(best)->pass += (1ULL << 32) / weight(best);
    return best;
}

static void tick(struct run_queue *q, struct proc_struct *p)
{
    struct account *s = info(p);
    s->served++;
    if (s->remaining)
        s->remaining--;
    switch (active) {
    case FIFO: case SJF: case LJF: case HRRN: case PRIORITY: case LCFS: case NEDF:
        return;
    case LAS:
        EACH_READY(n, q) {
            if (info(le2proc(n, run_link))->served <= s->served)
                p->need_resched = 1;
        }
        return;
    case SRTF: case LRTF: case PPRIO: case EDF: case LLF:
        EACH_READY(n, q) {
            if (better(le2proc(n, run_link), p)) {
                p->need_resched = 1;
                break;
            }
        }
        return;
    default:
        if (p->time_slice > 0)
            p->time_slice--;
        if (!p->time_slice) {
            if (active == MLFQ && s->level < 2)
                s->level++;
            p->need_resched = 1;
        } else if (active == MLQ || active == MLFQ) {
            EACH_READY(n, q) {
                if (better(le2proc(n, run_link), p))
                    p->need_resched = 1;
            }
        }
    }
}

#define CLASS(mode) \
    static void init_##mode(struct run_queue *q) { init_queue(q, mode); } \
    static struct sched_class class_##mode = { \
        .name = #mode, .init = init_##mode, .enqueue = enqueue, \
        .dequeue = dequeue, .pick_next = pick, .proc_tick = tick, \
    }
CLASS(FIFO);
CLASS(SJF);
CLASS(LJF);
CLASS(HRRN);
CLASS(PRIORITY);
CLASS(SRTF);
CLASS(LRTF);
CLASS(PPRIO);
CLASS(AGING);
CLASS(EDF);
CLASS(LLF);
CLASS(WRR);
CLASS(LOTTERY);
CLASS(STRIDE);
CLASS(MLQ);
CLASS(MLFQ);
CLASS(LCFS);
CLASS(LAS);
CLASS(RANDOM);
CLASS(NEDF);

struct sched_class *policies[] = {
    &class_FIFO, &class_SJF, &class_LJF, &class_HRRN, &class_PRIORITY,
    &class_SRTF, &class_LRTF, &class_PPRIO, &class_AGING, &class_EDF,
    &class_LLF, &class_WRR, &class_LOTTERY, &class_STRIDE,
    &class_MLQ, &class_MLFQ, &class_LCFS, &class_LAS, &class_RANDOM, &class_NEDF, NULL
};
