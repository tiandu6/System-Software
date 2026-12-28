# 实验报告

## 实验基本信息

| 项目 | 内容 |
|------|------|
| **实验名称** | Lab6 进程调度 |
| **小组成员** | 2511107-林永盛、2511592-陈逍宇、2513411-邱宇湛 |
| **完成日期** | 2026-12-28 |

### 小组分工

| 成员 | 负责的练习/模块 |
|------|----------------|
| 2511107-林永盛 | 功能模块一及对应报告 |
| 2511592-陈逍宇 | 功能模块二、Challenge 1 及对应报告 |
| 2513411-邱宇湛 | 功能模块三及对应报告 |

## 一、实验目的

- 理解操作系统的调度管理机制
- 熟悉 ucore 的系统调度器框架，实现缺省的 Round-Robin 调度算法
- 基于调度器框架实现一个 Stride Scheduling 调度算法来替换缺省的调度算法

## 二、实验环境

| 成员 | AI 编程工具 | 底层模型 | 备注 |
|------|-------------|----------|------|
| 2511107-林永盛 | Codex | GPT-6.2 Sol | WSL、QEMU |
| 2511592-陈逍宇 | Codex | 6.3-Astra | 中 |
| 2513411-邱宇湛 | Antigravity | Gemini Neon | WSL、QEMU |

## 三、实验整体逻辑分析

### 2.1 本章节的逻辑主线

Lab6 在前序内存管理、中断处理和用户进程的基础上，把调度策略从通用调度流程中拆出来。内核通过 `sched_class` 抽象初始化、入队、出队、选择下一进程和时钟节拍五项操作，再用 `run_queue` 统一保存就绪进程。这样调度框架不用关心具体算法，按需替换调度类就能改变 CPU 时间的分配方式。

### 2.2 功能的逐步实现

实现按依赖顺序分三步推进。第一步补回 Lab2 到 Lab5 的基础代码，更新 `alloc_proc` 初始化调度字段，并在时钟中断里接入 `sched_class_proc_tick`。第二步在链表运行队列上实现时间片轮转 `default_sched_class`，验证基础抢占与轮转。第三步用斜堆实现按优先级分配 CPU 时间的 `stride_sched_class`，并在 `sched_init` 切换到该调度类。

## 四、实验内容与实现

### 功能模块一：调度器框架准备、代码更新与理解

#### 模块功能描述

```c
static struct proc_struct *alloc_proc(void);
void interrupt_handler(struct trapframe *tf);
```

我先补回 Lab2 到 Lab5 的内存管理、Trap、进程管理和系统调用。随后更新进程创建和时钟中断，让新进程能够交给调度类管理，也让调度类收到每次时钟节拍。

#### 实现思路

1. `alloc_proc()` 保留上一实验的初始化，再初始化运行队列归属、链表和斜堆节点，以及时间片、stride 和默认优先级。入队由唤醒或调度流程负责。时钟中断仍预约下一次事件并增加计数，有当前进程才转发节拍。
2. `struct sched_class` 用函数指针提供五项操作。启动时调用 `init`，唤醒和重新调度时用 `enqueue`，选人时先用 `pick_next` 再用 `dequeue`，时钟到来时用 `proc_tick`。把这些操作挂在调度类上，通用代码就能用同一套接口调用不同算法。
3. 本组 Lab5 的 `schedule()` 遍历全局进程链表找可运行进程，源码里没有独立的 `struct run_queue`。Lab6 把候选进程放进运行队列，记录队列人数和时间片上限。RR 通过链表取队首，Stride 通过斜堆取最小 stride，两种容器各由对应算法使用。
4. `kern_init()` 在 `proc_init()`、`clock_init()` 之前调用 `sched_init()`。它设置时间片上限，再调用所选调度类的 `init`。模块二联调时选用 `default_sched_class`，合并版选用 `stride_sched_class`。Lab6 的 `wakeup_proc()` 会把新唤醒且未在运行的普通进程入队，`schedule()` 则通过队列接口重排当前进程并选出下一个。切换 Stride 时，注册 `stride_sched_class`，在 `sched_init()` 选用它，唤醒和调度流程可以继续共用。
5. `need_resched` 表示当前进程需要重新参加调度。用户态发生 Trap 时，在返回用户态前检查这个标记。空闲进程在 `cpu_idle()` 中检查。调度发生时会清除标记，选不到可运行进程就运行 `idleproc`。

```mermaid
flowchart TD
    A["S 态时钟中断"] --> B["预约下次时钟事件，更新计数"]
    B --> C{"存在当前进程？"}
    C -->|否| X["结束本次中断处理"]
    C -->|是| D{"当前是 idleproc？"}
    D -->|是| E["设置 need_resched，由 cpu_idle 检查"]
    D -->|否| F["调度类 proc_tick 消耗时间片，耗尽时置位"]
    F --> G{"返回用户态前需要调度？"}
    G -->|否| X
    G -->|是| H["schedule 保存中断状态并清除标记"]
    E --> H
    H --> I{"当前是可运行的普通进程？"}
    I -->|是| J["enqueue 当前进程"]
    I -->|否| K["pick_next 选进程"]
    J --> K
    K --> L{"找到进程？"}
    L -->|是| M["dequeue 选中的进程"]
    L -->|否| N["选 idleproc"]
    M --> O{"选中的是其他进程？"}
    N --> O
    O -->|是| P["proc_run 切换"]
    O -->|否| Q["恢复调用 schedule 前的中断状态"]
    P --> Q
```

#### Spec 与 Prompt 的设计思路

我把提示词分成进程刚创建和时钟已经开始运行两种场景。前者提醒 Agent 核对几个调度字段及节点的初始状态，后者明确节拍要通过调度类接口传递。补前序代码时只保留 Lab5 的相关逻辑，调度选人改用 Lab6 已提供的队列接口。

#### 最终提示词

~~~~markdown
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
~~~~

#### 实现迭代过程

1. 第一次整机编译时，移植过来的 `init_main()` 调用了 `sbi_shutdown()`，链接时找不到这个函数。Lab6 在 `sbi.h` 中提供了内联实现，补上头文件后消除了这处错误。
2. 正常构建还缺少 `default_sched_class`，评分构建也引用了 `stride_sched_class`。我在临时副本接入一个测试调度器，在入队时检查进程的队列状态，并观察时钟节拍能否到达调度类。

#### 最终结果

模块一联调时，我在 QEMU 中观察到测试调度器收到时钟节拍，子进程正常退出。三个模块合并后，正式评分中的主线测试全部通过。

### 功能模块二：Round Robin 调度算法

#### `schedule()` 函数的比较

Lab5 中，`schedule()` 通过遍历全局进程链表 `proc_list`，寻找下一个处于 `PROC_RUNNABLE` 状态的进程，最坏时间复杂度为 O(n)。

Lab6 引入运行队列 `run_queue` 和调度类 `sched_class`。调度时，先将仍可运行的当前进程重新入队，再通过 `pick_next()` 选择下一个进程，调用 `dequeue()` 将其出队，最后通过 `proc_run()` 完成进程切换。

这一改动将调度策略与调度框架分离，提高了调度效率和可扩展性，使 RR 和 Stride 等算法能够共用同一套调度框架。

如果不修改，原有调度函数将绕过调度类接口，导致新的调度算法无法生效，还可能造成运行队列状态不一致、进程重复入队等问题。

#### RR 调度模块的实现

RR 使用双向循环链表维护运行队列，按照先进先出的顺序调度进程。

|接口|实现方式及边界情况|
|---|---|
|`RR_init`|使用 `list_init()` 初始化空队列，将进程数量置零，未配置有效时间片时使用默认值。|
|`RR_enqueue`|使用 `list_add_before()` 将进程插入队尾。时间片耗尽或无效时重新分配，否则保留剩余时间片。通过断言防止重复入队。|
|`RR_dequeue`|使用 `list_del_init()` 删除并重新初始化节点，清空 `rq` 指针，减少进程数量，通过断言防止非法出队。|
|`RR_pick_next`|使用 `list_next()` 获取队首节点，通过 `le2proc()` 获取进程控制块。队列为空时返回 `NULL`，选择过程不修改队列。|
|`RR_proc_tick`|每次时钟中断将正数时间片减一，耗尽时设置 `need_resched = 1`，避免时间片减为负数。|

最后通过 `default_sched_class` 注册上述五个接口，由通用调度框架负责空闲进程处理和实际进程切换。所有操作的时间复杂度均为 O(1)。

#### QEMU 调度现象

在临时副本的 `sched_init()` 中选用 `default_sched_class`，先执行 `make build-priority`，再执行 `make qemu`。五个子进程的输出如下。

```
sched class: RR_scheduler
child pid 3, acc 908000, time 2010
child pid 4, acc 920000, time 2010
child pid 5, acc 932000, time 2020
child pid 6, acc 928000, time 2030
child pid 7, acc 928000, time 2030
sched result: 1 1 1 1 1
all user-mode processes have quit.
init check memory pass.
```

可以观察到，虽然五个子进程的优先级分别为 1、2、3、4、5，但累计计算次数基本相同，CPU 时间分配比例接近 \(1:1:1:1:1\)。

这是因为 RR 调度算法为每个进程分配相同长度的时间片，按照队列顺序轮流执行，不考虑进程优先级，体现了 RR 调度算法的公平性。

#### RR 调度算法的优缺点及时间片大小的影响

**优点：**

- 实现简单，调度开销较小。
- 各进程公平轮流使用 CPU，不易发生饥饿。
- 响应性较好，适用于分时系统。

**缺点：**

- 无法根据进程优先级分配 CPU 时间。
- 频繁的上下文切换会产生额外开销。
- 平均周转时间不一定最优，性能受时间片大小影响较大。

**时间片大小的影响：**

- **时间片过大**：上下文切换次数减少，但进程等待时间增加，响应速度下降，调度行为趋近于先来先服务（FCFS）。
- **时间片过小**：进程轮转更加频繁，响应速度提高，但上下文切换开销增大，降低有效 CPU 利用率。
- **时间片适中**：能够兼顾系统响应速度和 CPU 利用率。

本实验中 `MAX_TIME_SLICE` 为 5，每秒约产生 100 次时钟中断，一个完整时间片约为 50 ms。

#### 拓展思考

要支持优先级 RR，我会在提示词里要求为各优先级建立队列，先从最高优先级的非空队列取进程，同一优先级内继续轮转。还可以让等待过久的进程临时提升优先级，并测试低优先级进程最终能否运行。

当前实现按单核设计，关本地中断只能保护当前 CPU 的操作。要支持多核，提示词里需要明确每个 CPU 的运行队列及其锁，规定迁移时的加锁顺序，避免同一个进程被两个 CPU 同时选中，并加入负载均衡和并发入队测试。

#### 最终提示词

```markdown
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
```

### 功能模块三：Stride Scheduling 调度算法

#### 模块功能描述

```c
static int proc_stride_comp_f(void *a, void *b);
static void stride_init(struct run_queue *rq);
static void stride_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void stride_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *stride_pick_next(struct run_queue *rq);
static void stride_proc_tick(struct run_queue *rq, struct proc_struct *proc);
```

这六个函数在 `default_sched_stride.c` 中实现基于斜堆的 Stride 调度器，并封装为 `stride_sched_class` 接入统一调度框架。在 `sched_init` 中切换调度类后，内核按进程优先级比例分配 CPU 时间。

#### 实现思路

1. `stride_init` 初始化运行队列的链表头、将斜堆根指针 `lab6_run_pool` 置空并把进程计数清零，最大时间片未设置时补上默认值。
2. `stride_enqueue` 用 `skew_heap_insert` 把进程插入斜堆，若时间片无效或已用完则重置为队列上限，再同步 `rq` 和 `proc_num`；`stride_dequeue` 用 `skew_heap_remove` 移除节点并清空队列归属。
3. `stride_pick_next` 遇到空堆返回空指针，否则直接取出堆顶最小 stride 的进程，按 `BIG_STRIDE` 除以优先级累加它的 stride，优先级为零时直接加上 `BIG_STRIDE`。`stride_proc_tick` 每次扣减正数时间片，用完后置位 `need_resched`。
4. `proc_stride_comp_f` 把两个无符号 stride 的差转为有符号 32 位整数再返回正负或零，配合 `BIG_STRIDE` 取 32 位有符号上限，队列里任意两个进程的 stride 差不超过这个上限，无符号回绕后比较方向也不会反转。
5. 每次调度都会把最小 stride 的进程推高 `BIG_STRIDE` 除以优先级，经过足够多时间片后，所有可运行进程的 stride 会维持在相近水平，每个进程被选中的次数乘以各自步长大致相等，分到的时间片数目就和优先级成正比。

#### Spec 与 Prompt 的设计思路

提示词按调度流程提醒了斜堆操作、无符号溢出比较、优先级为零、时间片重置和调度类命名这几处容易出错的地方，并要求先对照 `skew_heap.h` 和测试文件确认返回值与名称，再在 `sched_init` 切换调度类。AI 生成的代码按这些要求完成了实现，比较函数返回了斜堆合并所需的三个离散值。

#### 最终提示词

~~~~markdown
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
~~~~

#### 实现迭代过程

1. 第一版按提示词写出 `default_sched_stride.c` 并在 `sched_init` 切换到 `stride_sched_class`。在 WSL 下编译遇到旧代码里的指针类型告警和评分脚本换行符问题，处理后正常通过了编译。
2. 第一次运行 `make grade` 时，Stride 调度器单元测试已经通过，但 `priority` 在第 100 个时钟节拍就提前退出了。排查发现 `trap.c` 里保留的 `print_ticks` 在评分宏开启时会主动触发异常，去掉该调用后 `priority` 得以跑满。
3. 重新在 QEMU 中运行 `priority`，五个优先级从 1 到 5 的子进程都正常结束。这次打印的归一化取整结果是 1 1 2 2 3，优先级较高的进程累计执行次数更多。

#### 最终结果

Stride 调度器的初始化、入队、出队、选人和时钟节拍逻辑全部通过验证，不同优先级进程获得的 CPU 时间与优先级大致成正比。

### Challenge 1：实现其他基本调度算法

#### 实现思路及适用范围

基于 ucore 的 `sched_class` 接口，通过改变进程选择策略、时间片分配方式和抢占条件，共实现及测试了以下 21 种调度算法。

| 算法类别    | 代表算法                       | 实现思路及适用范围                           |
| ------- | -------------------------- | ----------------------------------- |
| 顺序调度    | FIFO、LCFS                  | 根据进程到达顺序调度，实现简单，适合批处理系统。            |
| 作业长度调度  | SJF、LJF、SRTF、LRTF、HRRN、LAS | 根据服务时间、剩余时间或响应比选择进程，适合优化作业周转时间。     |
| 时间片轮转调度 | RR、WRR                     | 按固定或加权时间片轮流执行，适合分时系统。               |
| 优先级调度   | 静态优先级、抢占式优先级、AGING         | 优先执行重要任务，通过老化机制缓解饥饿，适合任务重要程度不同的系统。  |
| 多级队列调度  | MLQ、MLFQ                   | 将进程划分到不同等级的队列，适合交互式任务与计算密集型任务并存的系统。 |
| 随机与比例调度 | Random、Lottery、Stride      | 通过随机抽取或累计步长选择进程，适合公平或按权重分配 CPU 资源。  |
| 实时调度    | EDF、NEDF、LLF               | 根据截止时间或剩余松弛时间选择进程，适合实时系统。           |

#### 测试用例设计

在 QEMU 中运行 ucore，每组创建 5 个内核线程，通过改变到达时间、服务时间、权重和截止时间，设计了长短作业混合、分批到达、不同权重、紧急任务、优先级老化、等长作业及截止期冲突共 7 种测试场景，累计完成 161 组实验。

#### 实验结果及分析

部分代表性实测数据如下，时间单位为 tick。

|测试场景|算法|平均响应时间|平均周转时间|平均等待时间|切换次数|
|---|---|--:|--:|--:|--:|
|长短作业混合|FIFO|13.6|18.4|13.6|4|
|长短作业混合|SJF|4.0|8.8|4.0|4|
|分批到达|SRTF|0.8|7.6|3.0|6|
|分批到达|MLFQ|0.0|9.8|5.2|11|
|等长作业|RR1|2.0|28.0|22.0|29|
|等长作业|RR10|12.0|18.0|12.0|4|

根据实验结果可以得到以下结论。

- **等待时间**：SJF 相比 FIFO 将平均等待时间降低了 70.6%，有效缓解长作业阻塞短作业的问题。
- **响应速度**：MLFQ 在分批到达场景下平均响应时间为 0，但切换次数高于 SRTF，体现了响应速度与调度开销之间的权衡。
- **时间片大小**：RR 时间片从 1 增至 10 后，切换次数从 29 降至 4，但平均响应时间从 2 增至 12。
- **资源公平性**：前 15 个节拍内，RR1 的 CPU 分配比例为 `3:3:3:3:3`，WRR 和 Stride 均为 `1:2:3:4:5`，符合预设权重。
- **实时性**：截止期冲突测试中，SJF 有 2 个任务超期，而 EDF 和 LLF 均按时完成全部任务。

综上，调度算法的选择需要综合考虑响应时间、周转时间、公平性及调度开销，根据实际应用场景进行合理取舍。

## 五、测试与验证

在 `code` 目录先执行 `make build-priority`，再执行 `make qemu` 观察 Stride 调度，最后执行 `make grade` 评分。

**测试截图：**

![QEMU 运行 Stride 调度器结果](./Image/StrideQemu.png)

QEMU 中的进程正常退出，内存检查通过。图中归一化取整的结果为 `1 1 2 2 3`，复跑得到 `1 2 2 3 3`，两次的累计执行次数都随优先级提高而增加。

![make grade 评分结果](./Image/StrideGrade.png)

评分的四项检查全部通过，总分为 60/60。

## 六、实验总结与收获

### 对操作系统的理解

从 Lab5 遍历全局 `proc_list` 到 Lab6 引入 `run_queue` 和 `sched_class`，把机制与策略分开的好处一下子具体了起来。对比 `priority` 在 RR 下的 1 1 1 1 1 和在 Stride 下的 1 1 2 2 3，可以直观看到不同调度策略对 CPU 分配的影响，也体会到用斜堆和有符号差值处理无符号溢出的设计思路。

### AI 协作开发的经验

这次联调时发现两个细节：一是 `skew_heap_merge` 判断比较函数返回值等于负一而非小于零，提示词里提前提醒去核对头文件避免了一轮返工；二是 `trap.c` 保留的 `print_ticks` 在评分宏开启时会在第 100 拍触发异常，跑完 `make grade` 才定位到。给 Agent 下任务前先把接口边界和异常路径理清楚，比事后排查省事很多。
