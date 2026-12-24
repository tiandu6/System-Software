#include <list.h>
#include <sync.h>
#include <proc.h>
#include <sched.h>
#include <stdio.h>
#include <assert.h>
#include <default_sched.h>

// the list of timer
static list_entry_t timer_list;

static struct sched_class *sched_class;

static struct run_queue *rq;

static inline void
sched_class_enqueue(struct proc_struct *proc)
{
    if (proc != idleproc)
    {
        sched_class->enqueue(rq, proc);
    }
}

static inline void
sched_class_dequeue(struct proc_struct *proc)
{
    sched_class->dequeue(rq, proc);
}

static inline struct proc_struct *
sched_class_pick_next(void)
{
    return sched_class->pick_next(rq);
}

void sched_class_proc_tick(struct proc_struct *proc)
{
    if (proc != idleproc)
    {
        sched_class->proc_tick(rq, proc);
    }
    else
    {
        proc->need_resched = 1;
    }
}

static struct run_queue __rq;

void sched_init(void)
{
    list_init(&timer_list);

    sched_class = &default_sched_class;

    rq = &__rq;
    rq->max_time_slice = MAX_TIME_SLICE;
    sched_class->init(rq);

    cprintf("sched class: %s\n", sched_class->name);
}

void wakeup_proc(struct proc_struct *proc)
{
    assert(proc->state != PROC_ZOMBIE);
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        if (proc->state != PROC_RUNNABLE)
        {
            proc->state = PROC_RUNNABLE;
            proc->wait_state = 0;
            if (proc != current)
            {
                sched_class_enqueue(proc);
            }
        }
        else
        {
            warn("wakeup runnable process.\n");
        }
    }
    local_intr_restore(intr_flag);
}

//lab4 请补充你在lab4中的代码

//LAB4 function3 2511107
void schedule(void)
{
    bool intr_flag;
    // 修改队列期间关闭本地中断，并记住之前的开关状态。
    local_intr_save(intr_flag);
    // 现在开始处理这次调度请求，清除标记。
    current->need_resched = 0;

    if (current->state == PROC_RUNNABLE)
    {
        // 当前进程还可以运行，放回等待队列。入队接口会跳过 idle。
        sched_class_enqueue(current);
    }

    // 由当前调度类决定选谁。取出选中的进程，让队列只保留等待运行的进程。
    struct proc_struct *next = sched_class_pick_next();
    if (next != NULL)
    {
        sched_class_dequeue(next);
    }
    else
    {
        // 队列里没有候选进程时，用空闲进程等待后续工作。
        next = idleproc;
    }

    // 记录被选中的次数。仍选中当前进程时可以在原地继续。
    next->runs++;
    if (next != current)
    {
        proc_run(next);
    }
    // 这个调度调用继续执行时，恢复进入它之前的中断状态。
    local_intr_restore(intr_flag);
}
