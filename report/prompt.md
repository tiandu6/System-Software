# 功能模块一
## [PROMPT]

帮我在 `kern/process/proc.c` 初始化调度字段，在 `kern/trap/trap.c` 接通时钟节拍。直接改项目文件，按标记补回前序代码，保留注释，把模块一两处 YOUR CODE 换成 2511107。队友的模块、Makefile 和评分脚本不要动。

## [RELY]

前序实现查 Lab5 备份。PCB 看 `proc.h`，节点看 `list.h` 和 `skew_heap.h`，调度接口看 `sched.h`。

## [GUARANTEE]

```c
static struct proc_struct *alloc_proc(void);
void interrupt_handler(struct trapframe *tf);
```

## [SPECIFICATION]

- 保留原有初始化。新进程要有确定的节点和调度参数，等唤醒后再入队。
- 时钟中断要继续预约下一次事件并更新计数。有当前进程时，由调度类处理节拍，保留其他中断分支。
- 补回调度逻辑时用 Lab6 的运行队列接口。

写完后编译，试跑 `make qemu` 和 `make grade`，遇到问题告诉我。

# 功能模块二

## [PROMPT]

任务：完成 Lab 6 中时间片轮转（Round Robin，RR）调度模块的实现，使操作系统能够按照先进先出的顺序管理可运行进程，并通过时间片机制实现进程轮转调度。

目标文件：
`\System-Software\code\kern\schedule\default_sched.c`

操作要求：
直接修改项目中的实际文件，在标有 `//lab6 function2 YOUR CODE` 的位置完成 RR 调度模块，实现运行队列初始化、进程入队与出队、下一进程选择、时钟节拍处理，并通过 `default_sched_class` 接入统一调度框架。

保持现有数据结构、函数接口及调度框架不变，不修改其他文件。

输出要求：
依据下述 `[RELY]`、`[GUARANTEE]` 和 `[SPECIFICATION]` 完成实现，确保代码能够正常编译并通过 `make grade` 测试。

## [RELY]

- `struct sched_class`：定义于 `sched.h`，提供调度类名称及五个统一调度接口。
- `struct run_queue`：其中 `run_list` 为运行队列链表头，`proc_num` 为队列中的进程数量，`max_time_slice` 为最大时间片。
- `struct proc_struct`：其中 `run_link` 为进程的运行队列节点，`rq` 为所属运行队列，`time_slice` 为剩余时间片，`need_resched` 为重新调度标志。
- `MAX_TIME_SLICE`：框架定义的默认最大时间片。
- `list_init()`、`list_add_before()`、`list_del_init()`、`list_next()`、`list_empty()`：已有双向循环链表操作接口。
- `le2proc()`：根据链表节点获取对应的进程控制块。
- `assert()`：检查运行队列及进程状态的合法性。
- 通用调度框架已经负责空闲进程的特殊处理、被选中进程的出队及实际进程切换。

## [GUARANTEE]

在 `kern/schedule/default_sched.c` 中实现以下接口：

- `static void RR_init(struct run_queue *rq);`
- `static void RR_enqueue(struct run_queue *rq, struct proc_struct *proc);`
- `static void RR_dequeue(struct run_queue *rq, struct proc_struct *proc);`
- `static struct proc_struct *RR_pick_next(struct run_queue *rq);`
- `static void RR_proc_tick(struct run_queue *rq, struct proc_struct *proc);`

定义全局调度类对象 `struct sched_class default_sched_class`，将上述五个函数注册到对应的调度接口中。

## [SPECIFICATION]

### 1. RR_init

**Pre-Condition**

`rq` 指向有效的待初始化运行队列。

**Post-Condition**

运行队列初始化为空，进程数量为 0，最大时间片具有有效值，未配置时使用 `MAX_TIME_SLICE`。

### 2. RR_enqueue

**Pre-Condition**

运行队列已经初始化，待入队进程有效且尚未加入其他运行队列。

**Post-Condition**

进程加入队尾，所属队列指向 `rq`，队列进程数量增加 1。若剩余时间片无效或已经耗尽，则恢复为最大时间片，否则保留原有剩余时间片。

### 3. RR_dequeue

**Pre-Condition**

待出队进程属于指定运行队列。

**Post-Condition**

进程从运行队列中移除，链表节点恢复为独立状态，所属队列指针清空，队列进程数量减少 1，其余进程相对顺序保持不变。

### 4. RR_pick_next

**Pre-Condition**

运行队列已经正确初始化。

**Post-Condition**

队列非空时返回队首进程的控制块指针，队列为空时返回 `NULL`。选择过程不改变运行队列及进程状态。

### 5. RR_proc_tick

**Pre-Condition**

`proc` 指向需要处理当前时钟节拍的有效进程。

**Post-Condition**

每个时钟节拍消耗一个单位的剩余时间片，避免时间片被扣减为负数。当时间片耗尽时，将 `need_resched` 设置为 1，交由调度框架完成后续调度。

### 6. Requirements

- 调度类名称设置为 `"RR_scheduler"`，各函数指针与对应接口正确绑定。
- 使用已有链表操作及断言机制，防止重复入队、非法出队和进程计数错误。
- 始终保持 `run_link`、`rq` 和 `proc_num` 的一致性。
- 保证先进先出的调度顺序，各项调度操作的时间复杂度为 O(1)。
- 不在调度类内部直接执行进程切换，不干扰通用调度框架对空闲进程的处理。
- 保持现有工程的代码风格及接口兼容性。

# 功能模块三

## [PROMPT]

帮我补全 Lab6 模块三的 Stride Scheduling 调度算法，实现 `kern/schedule/default_sched_stride.c` 里的六个调度函数并注册 `stride_sched_class`，再把 `kern/schedule/sched.c` 里 `sched_init` 选用的调度类切换到它。直接改项目文件，保留 lab6 标记，把 `YOUR CODE` 换成 2513411。模块一、模块二、Makefile 和评测脚本不要动。

## [RELY]

模块一已经在进程初始化时准备好了调度字段，时钟中断也会把节拍传给调度类。调度类和运行队列定义在 `sched.h` 和 `default_sched.h`，进程控制块在 `proc.h`，斜堆接口在 `skew_heap.h`，写之前先看一下这些文件。

## [GUARANTEE]

```c
static int proc_stride_comp_f(void *a, void *b);
static void stride_init(struct run_queue *rq);
static void stride_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void stride_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *stride_pick_next(struct run_queue *rq);
static void stride_proc_tick(struct run_queue *rq, struct proc_struct *proc);
```

## [SPECIFICATION]

我理解的流程是：用斜堆维护可运行进程，每次选出当前 stride 最小的进程并按优先级增加它的步长，时钟节拍到了再扣减时间片、用完就标记重新调度。需要注意：

- 优先队列用 `skew_heap.h` 提供的斜堆来维护，队列为空时选择函数返回空指针。你检查一下斜堆合并时对比较函数返回值的判断方式，别返回错值。
- 进程的 stride 是无符号数，会回绕，比较大小时要按有符号差值来判，步长上限也按这个要求来定。
- 进程优先级可能为零，算步长前要处理掉，避免除零。
- 入队时如果时间片无效或已经用完，就重置为队列的最大时间片，同时保持队列指针、堆根和进程计数一致。
- 调度类的名字要和评测测试里检查的一致，你对照测试文件确认一下。

写完后编译，跑 `make qemu` 看看 `priority` 的输出比例，再跑 `make grade`，把结果告诉我。如果有我没提到但会出问题的地方，也一起说。