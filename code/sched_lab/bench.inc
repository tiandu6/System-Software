// Included at the end of sched.c in the disposable build only.
#include "policies.h"
#include "cases.h"

static struct proc_struct *workers[NJOB], *controller;
static const struct workload *test;
static volatile unsigned elapsed, done[NJOB];
static unsigned unfinished;
static char trace[TRACE_SIZE + 1];

// Called on the real timer interrupt, before the selected class's proc_tick.
static void bench_clock(struct proc_struct *p)
{
    if (!controller || p == controller)
        return;
    unsigned i = 0;
    while (i < NJOB && workers[i] != p)
        i++;
    assert(i < NJOB && elapsed < TRACE_SIZE && done[i] < test->job[i].burst);
    trace[elapsed++] = 'A' + i;
    done[i]++;
    for (i = 0; i < NJOB; i++)
        if (test->job[i].arrival == elapsed)
            wakeup_proc(workers[i]);
}

static int worker(void *arg)
{
    unsigned i = (uintptr_t)arg;
    // ucore only auto-preempts on return to user mode. Poll the same flag here.
    for (;;) {
        intr_disable();
        if (done[i] == test->job[i].burst)
            break;
        if (current->need_resched)
            schedule();
        intr_enable();
        while (!current->need_resched && done[i] < test->job[i].burst)
            asm volatile("nop");
    }
    if (--unfinished == 0)
        wakeup_proc(controller);
    return 0;
}

static void run_case(struct sched_class *cls, unsigned slice, const char *name,
                     const struct workload *work)
{
    bool flags;
    local_intr_save(flags);
    assert(!rq->proc_num && !sched_class_pick_next());
    test = work;
    controller = current;
    elapsed = 0;
    unfinished = NJOB;
    // Stage threads under RR, then admit them at the requested tick.
    for (unsigned i = 0; i < NJOB; i++) {
        done[i] = 0;
        int pid = kernel_thread(worker, (void *)(uintptr_t)i, 0);
        assert(pid > 0);
        workers[i] = find_proc(pid);
        sched_class_dequeue(workers[i]);
        workers[i]->state = PROC_SLEEPING;
        workers[i]->time_slice = 0;
        workers[i]->lab6_priority = work->job[i].weight;
    }
    sched_class = cls;
    rq->max_time_slice = slice;
    cls->init(rq);
    assert(!cls->pick_next(rq));
    for (unsigned i = 0; i < NJOB; i++) {
        const struct job *j = &work->job[i];
        policy_hint(workers[i], j->burst, j->deadline);
        if (!j->arrival)
            wakeup_proc(workers[i]);
    }
    assert(rq->proc_num);
    current->state = PROC_SLEEPING;
    current->wait_state = 0;
    schedule();
    assert(!unfinished && !rq->proc_num && !sched_class_pick_next());
    controller = NULL;
    sched_class = &default_sched_class;
    rq->max_time_slice = MAX_TIME_SLICE;
    sched_class->init(rq);
    for (unsigned i = 0; i < NJOB; i++) {
        assert(done[i] == work->job[i].burst);
        assert(do_wait(workers[i]->pid, NULL) == 0);
    }
    trace[elapsed] = 0;
    local_intr_restore(flags);
    cprintf("TRACE %s %s %s\n", name, work->name, trace);
}

int bench_main(void)
{
    for (unsigned i = 0; i < sizeof(cases) / sizeof(cases[0]); i++) {
        run_case(&default_sched_class, 1, "RR1", &cases[i]);
        run_case(&default_sched_class, MAX_TIME_SLICE, "RR5", &cases[i]);
        run_case(&default_sched_class, 10, "RR10", &cases[i]);
        for (unsigned j = 0; policies[j]; j++)
            run_case(policies[j], MAX_TIME_SLICE, policies[j]->name, &cases[i]);
    }
    cprintf("BENCH PASS\n");
    return 0;
}
