# 功能模块一：用户态系统调用功能

## [PROMPT]

帮我直接改 Lab5 的 `kern/trap/trap.c`、`kern/trap/trapentry.S` 和 `kern/syscall/syscall.c`，接通用户态系统调用。保留 lab5 标记，本模块的 YOUR CODE 换成 2511107。队友模块、Makefile 和评测脚本保持原样。

## [RELY]

Lab3 已做过 Trap 保存与返回。先看 `trap.h`、`proc.h` 和 `vmm.h`。用 `unistd.h` 和 `user/libs/syscall.c` 确认编号和传参。

## [GUARANTEE]

```c
void exception_handler(struct trapframe *tf);
void syscall(void);
static int sys_exit(uint64_t arg[]);
static int sys_fork(uint64_t arg[]);
static int sys_wait(uint64_t arg[]);
static int sys_exec(uint64_t arg[]);
static int sys_yield(uint64_t arg[]);
static int sys_kill(uint64_t arg[]);
static int sys_getpid(uint64_t arg[]);
static int sys_putc(uint64_t arg[]);
static int sys_pgdir(uint64_t arg[]);
```

## [SPECIFICATION]

- 从 `ecall` 的下一条指令继续。按编号分发并写回结果，非法编号和空表项返回错误。
- 输入区间检查可读，输出指针检查可写。进程操作交给已有接口。
- 让 `RESTORE_ALL` 配合入口的换栈约定。检查用户库的传参和返回值宽度。

写完跑 `make qemu` 和 `make grade`，把结果和发现的问题告诉我。

---

# 功能模块二：创建加载第一个用户进程功能

## [PROMPT]

帮我补全 Lab5 模块二的用户进程创建与加载，改 `proc.c` 里对应的函数。保留 lab5 function2 标记，把 YOUR CODE 换成 2513411。队友的模块、`Makefile` 和评测脚本不要动。

## [RELY]

模块一的系统调用入口和 Trap 返回已经做好，模块三还没补完。进程结构体、页表、ELF 和 Trap 定义在 `proc.h`、`vmm.h`、`pmm.h`、`elf.h`、`trap.c` 和 `trapentry.S` 里，你先看一下。

## [GUARANTEE]

```c
static int init_main(void *arg);
static struct proc_struct *alloc_proc(void);
int kernel_thread(int (*fn)(void *), void *arg, uint32_t clone_flags);
int do_wait(int pid, int *code_store);
static int user_main(void *arg);
static int kernel_execve(const char *name, unsigned char *binary, size_t size);
int do_execve(const char *name, size_t len, unsigned char *binary, size_t size);
static int load_icode(unsigned char *binary, size_t size);
```

## [SPECIFICATION]

我理解的流程是：`init_main` 创建 `user_main`，`user_main` 通过 `kernel_execve` 装入第一个用户程序并切进用户态，最后 `init_main` 等待并回收退出的子进程。需要注意：

- `alloc_proc` 要把 Lab5 新增的进程关系、退出码和等待状态一起初始化。
- 队友的 `trap.c` 没用断点异常做内核加载，`kernel_execve` 装完程序后要直接走 `forkrets` 进用户态，并接上 `trapentry.S` 的换栈约定。
- `do_execve` 可能从内核线程或用户态进入，先存下程序名并释放旧地址空间，再装新程序。
- `load_icode` 解析 ELF 时要检查头部和段边界，处理段起点不在页边界和零初始化区域，建好用户栈和页表，失败时回滚已分配资源。
- `do_wait` 先检查退出码指针可写，在关中断保护下回收僵尸进程。
- `init_main` 要能配合 `inject.py` 注入测试，收尾按 `grade.sh` 检查进程和内存状态。

写完后编译测试，缺模块三时告诉我怎么验证，有我没想到的地方也一起说。

---

# 功能模块三：复制用户进程功能

## [PROMPT]

在当前目录中中完成 lab5 的进程复制链路。普通用户进程调用 `fork` 后，父进程得到子进程 PID，子进程第一次被调度时从同一系统调用返回 `0`。两者最初看到相同的程序和数据，随后对私有页面的写入互不影响。创建入口还须支持 `CLONE_VM` 共享地址空间，以及父进程没有用户地址空间时的内核线程创建。

直接修改 `[GUARANTEE]` 列出的四个函数，分别放在对应 `.c` 文件中，保持函数签名和现有调用约定。当前工程包含多个 lab5 占位区，先按函数声明、调用点和相邻注释确认位置。其他实验函数即使尚未实现，也不属于本次修改范围。

完成后说明修改位置、失败时各层负责回收的资源，以及实际运行的验证命令和结果。使用现有 `Makefile` 构建，并在环境允许时执行 `make grade`。若其他实验占位或工具链问题阻塞验证，报告首个具体错误，并区分已经验证的行为与仍待验证的行为。

## [RELY]

- `alloc_proc`、`setup_kstack` 和 `copy_thread` 分别负责 PCB、内核栈和初始执行上下文。现有 `copy_thread(proc, stack, tf)` 会把 trapframe 复制到子进程内核栈，将 `gpr.a0` 置零，按 `stack` 设置栈指针，并将首次调度入口设为 `forkret`。
- `get_pid` 分配 PID，`hash_proc` 建立 PID 索引。现有 `set_links` 会把子进程加入 `proc_list`、维护父子及兄弟关系，并递增 `nr_process`。调用前必须设置 `proc->parent`。`wakeup_proc` 负责使已初始化的进程进入可运行状态。
- `mm_create`、`setup_pgdir`、`dup_mmap` 分别建立地址空间对象、根页表和用户映射。`lock_mm`、`unlock_mm` 保护源地址空间，`mm_count_inc` 记录进程对地址空间的持有。清理时核对 `exit_mmap`、`put_pgdir`、`mm_destroy` 各自释放的资源及调用前提。
- `vma_create`、`insert_vma_struct` 用于建立和登记目标 VMA。`get_pte`、`pte2page`、`page2kva`、`alloc_page`、`page_insert` 用于查询源映射、访问物理页内容和安装目标映射。工程中的 `PTE_USER` 是包含 `R/W/X/U/V` 的掩码，应从源 PTE 提取实际权限。
- `tools/grade.sh` 包含 `forktest`，成功检查项包含 `forktest pass.`。该用例可验证进程创建路径，页面隔离、权限和失败清理还需结合对应状态或独立用例核对。

## [GUARANTEE]

| 文件                    | 函数签名                                                                                 | 交付目标                  |
| --------------------- | ------------------------------------------------------------------------------------ | --------------------- |
| `kern/process/proc.c` | `int do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf)`           | 完成子进程构造、登记和唤醒         |
| `kern/process/proc.c` | `static int copy_mm(uint32_t clone_flags, struct proc_struct *proc)`                 | 处理无用户地址空间、共享和独立复制三条路径 |
| `kern/mm/vmm.c`       | `int dup_mmap(struct mm_struct *to, struct mm_struct *from)`                         | 复制 VMA 元数据及其范围内的用户映射  |
| `kern/mm/pmm.c`       | `int copy_range(pde_t *to, pde_t *from, uintptr_t start, uintptr_t end, bool share)` | 按页处理指定半开区间内的有效源映射     |

## [SPECIFICATION]

### `do_fork`

- **Pre-Condition**　`current` 是创建者，`tf` 指向有效的父执行现场。`stack` 按现有 `copy_thread` 约定传递，包括内核线程使用的零值。进程数达到上限、PCB 分配失败和后续资源不足都是可达情况。
- **Post-Condition**　成功时，子进程拥有独立的 PCB、内核栈和 trapframe。其父指针指向 `current`，地址空间已由 `copy_mm` 准备好，保存的上下文可由调度器直接恢复。子进程具有唯一 PID，可按 PID 查到，已接入进程树并处于可运行状态。父调用返回该 PID，子返回值由 `copy_thread` 建立。
- **Requirements**　在发布子进程前完成所有可能失败的构造步骤。在工程既有的中断保护临界区内完成 PID 分配、哈希登记与关系链接，由 `set_links` 统一维护链表和进程数。完成登记后再调用 `wakeup_proc`。达到进程上限时返回 `-E_NO_FREE_PROC`，资源不足时返回相应负错误码。失败后释放已经取得的资源，进程树、哈希表、进程数和调度器中均不得留下半初始化的子进程。

### `copy_mm`

- **Pre-Condition**　`proc` 是尚未发布的子进程 PCB，保留 `alloc_proc` 建立的初始地址空间状态。按 `current->mm` 和 `clone_flags & CLONE_VM` 选择路径。
- **Post-Condition**
  1. `current->mm == NULL` 时，返回 `0`。子进程保持无用户 `mm` 的状态，沿用工程为内核线程准备的页表根，无需分配用户页表。
  2. 父进程有 `mm` 且设置 `CLONE_VM` 时，返回 `0`。父子持有同一个 `mm`，使用同一页表根，`mm` 引用计数恰好增加一次。
  3. 父进程有 `mm` 且未设置 `CLONE_VM` 时，创建新的 `mm` 和页表根，在持有源 `mm` 锁期间调用 `dup_mmap`。复制成功后，将新 `mm` 及对应页表根一次性提交给子 PCB，并建立子进程持有的首个引用。父 `mm` 的引用计数保持原值。
- **Requirements**　所有取得源锁的路径都必须解锁。私有复制失败时，按实际完成阶段释放部分映射、页表及 `mm`，保留有效的错误码。返回时子 PCB 不得持有已释放对象。共享路径的引用计数与独立复制路径的物理页引用计数分别维护。

### `dup_mmap`

- **Pre-Condition**　`from` 是稳定的源地址空间；普通 fork 调用者已持有其锁。`to` 是新建的独立地址空间，已有可用页表根，用户 VMA 列表为空。
- **Post-Condition**　成功返回 `0`。`from` 中每个 VMA 在 `to` 中恰有一个独立节点，起始地址、结束地址和 `vm_flags` 相同。目标节点归属 `to`，按虚拟地址有序且互不重叠，VMA 计数与实际节点数一致。每个区间通过 `copy_range` 完成普通 fork 的私有页复制。空源列表也应成功。
- **Requirements**　通过现有 VMA 插入接口维护链表和元数据。安排好目标 VMA 登记与页复制的顺序，使某个 VMA 只复制了一部分页面时，清理路径仍能找到这些映射。节点分配或页面复制失败即返回负错误码，并确保已建资源能被 `copy_mm` 的失败路径恰好回收一次。源 VMA 和源页表保持有效。

### `copy_range`

- **Pre-Condition**　`from`、`to` 是有效页表根。普通 fork 提供页对齐的用户虚拟地址区间 `[start, end)`，目标区间尚无用户映射。
- **Post-Condition**　成功返回 `0`。在普通 fork 的 `share == false` 路径，对每个有效源页，在目标的同一虚拟地址建立指向不同物理页的映射，完整复制 `PGSIZE` 字节。目标用户读、写、执行权限与源 PTE 一致，只读页保持只读。源页表项缺失或无有效映射时，该地址在目标中也保持未映射。恰好一页的区间只复制一页，地址 `end` 不参与复制。
- **Requirements**　查询源 PTE 时禁止隐式创建源页表。通过 `page_insert` 安装目标页并遵守其引用计数约定。分配或插入失败时返回负错误码，立即释放尚未成功映射的新页，已安装的映射交由约定的上层清理路径处理。保留 `share` 参数，按仓库实际调用点核对其页级语义；`CLONE_VM` 的整地址空间共享应在 `copy_mm` 中直接完成。验收普通 fork 时，至少核对同一虚拟地址的初始字节、父子物理页身份、写入后的隔离效果，以及跨越未映射空洞时空洞两侧的有效页是否都被复制。

# 功能模块四：其余系统调用功能

## [PROMPT]

帮我补全 Lab5 模块四的进程退出、让出和终止，改 `proc.c` 里模块四的位置。保留 lab5 function4 标记，把 YOUR CODE 换成 2513411。其他模块、`Makefile` 和评测脚本不要动。

## [RELY]

模块一的系统调用入口和模块二的 `do_wait` 会和这里配合。进程状态、等待标记、进程树指针和开关中断宏在 `proc.h`、`proc.c`、`sync.h` 和 `test_lab5.c` 里，写之前先看一下。

## [GUARANTEE]

```c
int do_exit(int error_code);
int do_yield(void);
int do_kill(int pid);
```

## [SPECIFICATION]

这三个函数分别负责结束当前进程、主动让出处理器和终止指定进程。需要注意：

- `do_exit` 不能让 `idleproc` 和 `initproc` 退出。退出前切回内核页表，按引用计数释放用户地址空间，内核栈和控制块留给父进程回收。
- 设为僵尸态并记录退出码后，在关中断下唤醒等待的父进程，把子进程托管给 `initproc`；托管过去的子进程已是僵尸态且 `initproc` 在等时也要唤醒它，最后交调度器不再返回。
- `do_yield` 把当前进程标成需要重新调度。
- `do_kill` 找不到进程时的返回值要和 `test_lab5.c` 一致，找到后加退出标记，目标在可中断等待时唤醒它。

写完后编译并跑 `make qemu` 和 `make grade`，把结果和漏掉的问题告诉我。

# Challege（Copy on Write）

## [PROMPT]

在当前目录的 ucore lab5 中实现 **Copy on Write（COW，写时复制）**。普通 `fork` 成功后，父子进程各自拥有独立的 VMA 和页表，起初共享已映射的用户物理页。对原本可写的私有页，父子任一方首次写入时才建立可写的私有映射。原本只读的代码和数据始终保持只读。

请直接完成三项交付：

1. **实现代码**：修改实际的 fork、页表、异常处理和内核写用户空间路径，保持普通 `fork`、`CLONE_VM` 和内核线程的既有接口语义。
2. **测试用例**：提交可重复运行的用户态测试和必要的内核级测试。用户态测试验证父子进程看到的数据，内核级测试验证物理页身份、PTE 权限、引用计数和失败回收。
3. **设计报告**：提交一份 Markdown 报告，包含状态转换表、关键实现位置、Dirty COW 的成因与防护说明、测试命令和实际结果。最终回复给出修改文件和报告路径。

## [RELY]

- **fork 路径**：`kern/process/proc.c` 中的 `copy_mm` 已区分无用户 `mm`、`CLONE_VM` 和普通 fork。普通 fork 持有源 `mm` 锁，经 `dup_mmap` 调用 `copy_range`，目前会分配新页并复制 `PGSIZE` 字节。将这条路径改为延迟复制。`CLONE_VM` 已直接共享整个 `mm`，应保留其写入互相可见的语义。
- **页表和引用**：`kern/mm/mmu.h` 和 `libs/riscv.h` 定义了 `PTE_SOFT`。核对已有用途后，用一个空闲的软件位表示 `PTE_COW`。`PTE_USER` 不包含软件位，处理重复 fork 时须显式保留 COW 状态。先核对 `page_insert` 对同页改权限和换页映射的引用计数行为，避免重复增减。
- **异常和内核代写**：从 `kern/trap/trap.c` 的实际异常分派接入 `CAUSE_STORE_PAGE_FAULT`。`vmm.c` 的注释提到了 `do_pgfault`，实现前须核对是否存在可调用的函数。当前 `copy_to_user` 在 `user_mem_check` 后直接 `memcpy`，`do_wait` 也涉及向用户地址写退出状态，两条路径都要检查。
- **验证基线**：当前仓库在 WSL Ubuntu 中使用 `make grade` 已取得 **130/130**。保留原评分断言，用独立可复现的入口运行新增 COW 测试。原有 `forktest` 能验证创建与回收，但仅凭它通过，无法区分立即复制与写时复制。

## [GUARANTEE]

实现必须维持以下五条不变量，并在报告中指出每条由哪段代码建立、由哪个测试验证。

1. **写权限有来源。** 只有原本允许私有写入的用户映射才能进入 COW。真正只读的映射即使只剩一个引用，写入也必须走原有保护异常路径。
2. **共享期间写入隔离。** 普通 fork 返回时，共享私有数据页的父子 PTE 均已撤销写权限，旧的可写 TLB 翻译已失效。父进程先写和子进程先写都应得到正确结果。
3. **按页延迟复制。** fork 可以分配 PCB、内核栈、VMA 和页表页；对已映射的私有用户数据页，fork 本身不复制页内容。首次写入最多复制被写的那一页；同一进程对已拆分页面再次写入，无需再次复制。
4. **所有写入入口遵守相同权限。** 用户指令和内核代表用户进行的写入都必须验证 VMA 权限、当前 PTE 和页面归属。通过内核直接映射取得页地址，不会自动获得修改该共享页的授权。
5. **失败可以恢复。** fork 中途失败、写缺页分配失败、进程退出或解除映射后，剩余映射的数据、权限和引用计数必须一致。若 fork 失败后父进程保留合法的单引用 COW 映射，后续写入必须能够恢复，无需额外分配数据页。

## [SPECIFICATION]

### 1. 普通 fork 与映射建立

按 VMA 遍历 `[vm_start, vm_end)`，区分四类源页：

| 源页状态 | fork 后应有的行为 |
|---|---|
| 原本可写的私有页 | 父子映射同一物理页，双方清除 `PTE_W`、设置 `PTE_COW`，增加一个映射引用 |
| 已经是 COW 的页 | 子进程继承同一物理页和 COW 标记；父进程保持 COW，支持连续和嵌套 fork |
| 真正只读的页 | 可以共享物理页，保留原读、执行权限，两边均无 `PTE_W` 和 `PTE_COW` |
| 未映射的空洞 | 保留空洞；遍历仍能找到空洞之后的有效页 |

保留无关的有效 PTE 属性。说明父 PTE 降权、子映射建立、TLB 失效和子进程发布的先后关系。如果多个 VMA 共用中间页表，核对失败回滚和退出清理都能分别回收各自的映射。

### 2. 写缺页与内核代写

从故障地址取得页对齐地址，在适当的同步保护下核对：这是写访问，地址位于允许写入的用户 VMA，当前 PTE 是有效用户叶子映射，并带有 COW 标记。区分两条成功路径：

- **多个有效共享引用**：分配新页，复制完整 `PGSIZE`，将故障进程的 PTE 换为新页，恢复写权限并清除 COW 标记。其他进程继续引用原页。
- **当前映射已独占原页**：在工程的引用计数和页面归属足以证明独占时，原地恢复写权限并清除 COW 标记。测试应验证物理页号保持不变。

两条路径都要同步相应的 TLB。成功处理后重试原写指令，保留故障时的 `epc`。读缺页、取指缺页、非法地址和真正只读页继续走各自已有的异常路径。分配失败时，旧 PTE、旧页内容和引用关系仍须有效。

核对 `copy_to_user` 和 `do_wait` 的实际调用点，让内核写入用户缓冲区时复用同一套 COW 判定。对于跨页缓冲区，逐页检查和准备映射，处理长度与地址溢出；报告中写明发生中途失败时调用者可观察到什么。说明使用哪些锁或临界区，以及允许阻塞、释放锁或重试后须重新检查哪些状态。

### 3. 测试与验收

至少提交以下用例，每个用例都要有明确断言：

| 用例 | 必须观察到的结果 |
|---|---|
| fork 后只读 | 父子对应 PTE 指向同一物理页；原可写页双方均为只读 COW；用户数据页复制次数为零 |
| 父先写、子先写 | 分别验证两种顺序。写入方读到新值，另一方保留旧值。覆盖父进程在 fork 前已写过该页的情形，以检验 TLB 降权 |
| 多页与重复写 | 连续写同一页只拆分一次；相邻未写页继续共享；跨页写入后两页内容及归属均正确 |
| 嵌套 fork 与退出 | 三个进程可共享同一页。不同退出顺序下引用计数正确；仅剩一个引用时写入沿用原物理页 |
| 只读页、空洞与共享地址空间 | 写真正只读页时权限不提升；空洞仍未映射；`CLONE_VM` 上对可写页的修改对共享者可见 |
| 内核代写 | 通过实际系统调用写入处于 COW 状态的用户缓冲区，例如 `wait` 写回退出状态。验证返回值、写入内容及另一进程的数据隔离 |
| 资源不足 | 在可控测试点分别触发 fork 建图失败和写缺页分配失败。验证原数据仍可读、无意外可写映射，清理后页引用和空闲页数回到对应基线 |

测试父子写入顺序时使用确定性的同步方式。测试物理页归属时使用内核断言或测试专用观测点。分别记录原有 `make grade` 的结果和新增用例的结果。

### 4. 设计报告与 Dirty COW 分析

以**单个进程对一个虚拟页的映射**为状态机对象，把物理页上的其他引用作为转换条件。至少描述未映射、真正只读、私有可写、多引用 COW、单引用 COW 五种状态。状态转换表应列出“当前状态、事件、判定条件、PTE 与引用计数变化、TLB 动作、下一状态”。覆盖 fork、重复 fork、用户写、内核代写、其他引用退出、当前映射解除及分配失败。用一个父子示例标出各阶段的虚拟地址、物理页身份和写权限。

Dirty COW（CVE-2016-5195）涉及 Linux 在处理私有只读映射的 COW 时发生竞态，使原本受保护的映射可能被写入。报告应核对 ucore 与 Linux 相关路径的差异，明确本实验能验证的对应机制。参考 [Dirty COW 官方说明](https://dirtycow.ninja/)。

对“能否模拟”的回答采用**权限状态模型和防御性回归测试**：用普通匿名测试页表示“先前检查过的映射”和“提交写入时的当前映射”，改变模型中的映射身份或权限，断言旧的检查结果无法授权对当前共享页或只读页写入，原页内容保持不变。解释哪一步重新验证权限和页面身份、如何保护检查到提交之间的状态，以及测试实际证实了什么。将这一结果准确表述为对同类隔离不变量的验证。