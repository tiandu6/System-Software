# 实验报告

## 实验基本信息

| 项目 | 内容 |
|------|------|
| **实验名称** | Lab5 用户进程管理 |
| **小组成员** | 2511107-林永盛、2511592-陈逍宇、2513411-邱宇湛 |
| **完成日期** | 【待补：小组合并完成日期】 |

### 小组分工

| 成员 | 负责的练习/模块 |
|------|----------------|
| 2511107-林永盛 | 功能模块一、分支任务及对应报告 |
| 2511592-陈逍宇 | 【待补：最终分工】 |
| 2513411-邱宇湛 | 功能模块二、功能模块四、Challenge（用户程序的预加载）及对应报告 |

---

## 一、实验目的

1. 理解用户程序怎样通过系统调用进入内核，处理完成后怎样回到用户态。
2. 理解第一个用户进程的加载过程，以及进程的复制、退出和回收。
3. 用双重 GDB 观察 QEMU 如何模拟系统调用指令和异常返回指令。

---

## 二、实验环境

| 成员          | AI 编程工具           | 底层模型          | 备注  |
| ----------- | ----------------- | ------------- | --- |
| 2511107-林永盛 | Codex（终端 Agent）   | GPT-6.2 Sol   | 高   |
| 2511592-陈逍宇 | Codex（VS Code 插件） | GPT-6.2 Sol   | 中   |
| 2513411-邱宇湛 | antigravity CLI   | Gemini 4 Neon | 高   |

---

## 三、实验整体逻辑分析

### 2.1 本章节的逻辑主线

Lab4 里的线程都在内核态运行。Lab5 给用户程序建立自己的地址空间和栈，让程序能在用户态执行、通过系统调用请求内核服务，并在退出后由父进程回收。

### 2.2 功能的逐步实现

1. 接通系统调用分发和 Trap 返回，建立用户程序请求内核服务的入口。
2. 装入第一个用户程序的 ELF 文件，设置用户栈和入口，让它进入用户态。
3. 实现用户进程复制，让父子进程从同一次调用分别得到不同的返回值。
4. 完善退出、等待、主动让出 CPU 和终止进程的处理。

---

## 四、实验内容与实现

### 功能模块一：用户态系统调用功能

**负责人：** 2511107-林永盛

#### 模块功能描述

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

用户程序通过 `ecall` 请求内核服务。我们在 `trap.c` 接收异常，在 `syscall.c` 读取调用号、转发请求并写回结果。返回时，汇编代码恢复被打断的程序现场。

#### 实现思路

1. 识别用户态 `ecall`，先把返回位置移到下一条指令，再交给 `syscall`。非法或未实现的调用号统一返回错误。
2. 根据用户库的寄存器约定取参数。等待子进程时检查退出码写入地址，执行程序时检查输入范围。进程操作交给进程管理层，页表查看读取当前根页表并列出用户映射。
3. 恢复上下文时区分返回用户态和内核态。回用户态前保存下次进 Trap 要用的内核栈位置，回内核态时清空 `sscratch`。原来的栈指针最后恢复。
4. 修改用户库里共用的调用入口，让实际参数和空余参数都明确传入寄存器，调用结束后从返回寄存器读结果。用户程序调用的库接口保持原样。

#### Spec 与 Prompt 的设计思路

提示词主要交代了用户库的传参约定、非法编号的处理和两种返回路径的区别。用户指针按输入和输出分别检查权限。具体寄存器和栈的布局由 Agent 对照用户库和 Trap 入口确认。

#### 最终提示词

````markdown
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
````

#### 实现迭代过程

1. 最初检查用户库时，发现调用入口会固定读取五个变参，而 `getpid` 没有传参数，部分其他调用也传不满五个。返回值原来用八字节的存储指令写到 `int` 变量。我们把公共入口改成固定参数，空余参数补零，返回值直接从寄存器取。
2. 回填旧实验的 First-Fit 分配器后，编译发现 `free_area` 的定义和头文件声明的链接属性不同。按 Lab5 头文件保留的声明调整定义后，编译通过了这一步，链接时仍缺少队友模块的进程管理函数。
3. 整机评分在查找 `init_main` 时停止。我们用独立的 QEMU 测试程序验证本模块，测试程序链接项目里的 Trap 和系统调用代码，并为未完成的进程服务提供测试替身。通过这个程序观察了真实的用户态调用以及两种特权级的返回。

#### 最终结果

独立 QEMU 测试通过了重复调用 `getpid`、非法编号、非法等待指针和 Trap 返回检查。整机运行与评分等待小组合并后验证。

### 功能模块二：创建加载第一个用户进程功能

**负责人：** 2513411-邱宇湛

#### 模块功能描述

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

这组函数在 `proc.c` 中完成从内核线程到第一个用户进程的过渡。初始化线程先创建过渡线程，再装入内置的用户程序并切换进用户态，最后等待并回收退出的子进程。

#### 实现思路

1. 分配进程控制块时在原有基础上清零进程树指针、退出码和等待状态，创建内核线程时准备好入口现场并转交进程复制函数。
2. `do_execve` 兼容内核与用户两种调用来源，先校验并保存程序名，切回内核页表后按引用计数释放旧地址空间，再调用程序装载函数。
3. `load_icode` 检查 ELF 头和程序段范围，逐段建立虚拟内存区域、拷贝段内容并清零未初始化部分，随后映射用户栈、切换页表，并在内核栈顶布置用户态现场；中途失败时逐层回收已分配资源。
4. `kernel_execve` 装载完成后关中断，直接经 `forkrets` 走通用异常返回路径进入用户态。过渡线程按编译宏选取程序，初始化线程循环 `do_wait` 回收僵尸子进程，最后核对进程表和内核堆。

#### Spec 与 Prompt 的设计思路

提示词重点交代了四件事：改走 `forkrets` 接上队友的换栈约定，程序替换要同时兼容内核和用户调用，装载函数处理非页边界起点与失败回滚，以及初始化线程配合测试注入和收尾检查。具体寄存器位和页表宏交给 Agent 看头文件自行确认。

#### 最终提示词

````markdown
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
````

#### 实现迭代过程

1. 编码前核对了队友的异常处理和汇编入口，确认没有使用断点异常加载路径，因此先在内核栈顶设好现场，装完程序后直接跳进 `forkrets`。另确认工程用 `lsatp` 切页表，且内核堆不归还扩容整页，收尾只校验进程树和堆分配量。
2. 单独编译 `proc.c` 无警告通过，整机编译排除旧骨架文件的编译兼容问题后，在链接阶段因缺少队友负责的模块三进程复制函数而停住。
3. 我们在仓库外的临时副本中补上临时模块三函数跑整机测试，默认用户程序能正常进入用户态并完成回收，三项注入内核检查全部通过。高优化下测试程序 `divzero` 的除零运算被编译器优化掉了，`forktest` 偶尔出现输出交错，关闭优化后全部十三个用户程序和三项内核检查均通过。

#### 最终结果

单独编译无警告，在补齐临时模块三的隔离环境中，首个用户程序的加载、切用户态和退出回收均按预期运行，全部测试通过。整机联调待模块三合并后完成。

### 功能模块三：复制用户进程功能

【待补：模块三负责人填写】

### 功能模块四：其余系统调用功能

**负责人：** 2513411-邱宇湛

#### 模块功能描述

```c
int do_exit(int error_code);
int do_yield(void);
int do_kill(int pid);
```

这三个函数在 `proc.c` 中实现进程退出、主动让出处理器和终止指定进程的内核处理。它们承接模块一的系统调用入口，并与模块二的等待回收以及调度器配合，完成用户进程的结束与清理。

#### 实现思路

1. `do_exit` 先禁止空闲线程和初始化进程退出，再切回内核根页表，按引用计数决定是否释放当前进程的用户地址空间，将内核栈和进程控制块留给父进程回收。
2. 清理完用户空间后，把当前进程设为僵尸态并保存退出码，在关中断的临界区内唤醒正在等待子进程的父进程；若当前进程还有子进程，就把它们依次托管给初始化进程，碰到已是僵尸态且对方正在等待的情况也顺手唤醒，最后交由调度器且不再返回。
3. `do_yield` 直接将当前进程标记为需要重新调度，由后续调度时机完成切换。
4. `do_kill` 按进程号查找目标进程，找不到时返回非法参数错误，找到后若目标尚未退出就打上退出标记，目标处于可中断等待时立即唤醒，等它回到异常返回路径或从睡眠醒来后自行退出。

#### Spec 与 Prompt 的设计思路

提示词重点提醒了退出资源分两步回收、孤儿进程托管时的关中断保护与二次唤醒，以及找不到进程时的返回值要和 `test_lab5.c` 保持一致。具体状态位和链表指针操作留给 Agent 读完头文件后自己决定。

#### 最终提示词

````markdown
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
````

#### 实现迭代过程

1. 写代码前核对了内核测试文件和异常处理逻辑，确认测试要求查无进程时返回非法参数错误，同时返回用户态前会检查退出标记并转入退出处理，所以终止函数只需设置标记并在可中断睡眠时唤醒目标。
2. 单独编译通过后，在仓库外补齐临时模块三的隔离副本中运行整机验证。让出、退出、父进程回收和异常终止对应的用户程序均正常跑完，注入的进程控制内核检查也一次通过。
3. 整套测试中顺带检查了多进程并发退出的回收情况，关闭编译器优化干扰后，`forktest` 创建的三十二个子进程都能正常退出并由父进程或初始化进程回收，没有残留僵尸进程和内存泄漏。

#### 最终结果

三个函数在单独编译和隔离环境整机测试中全部通过，主动让出、终止、孤儿托管和僵尸回收行为均符合预期。最终整机测试待小组合并模块三后统一运行。

### Challenge：写时复制

【待补：Challenge 负责人填写】

### Challenge：用户程序的预加载

**负责人：** 2513411-邱宇湛

在 Lab5 中，用户程序在内核启动前就已随内核镜像进入内存。`Makefile` 先把用户程序链接成 ELF 文件，构建内核时再用 `--format=binary` 把这些二进制直接打包进内核文件并生成起止符号，随后转为 `ucore.img`，由 QEMU 启动时整块载入物理内存。等到 `KERNEL_EXECVE` 调到 `load_icode` 时，内核直接读取内存符号指向的数据并映射到新进程地址空间。

常用操作系统把可执行文件放在磁盘文件系统里，调用 `exec` 时才经文件系统和磁盘驱动从外存读入，通常还配合按需分页。Lab5 预先打包进内核，是因为这一阶段还没有磁盘驱动和文件系统，可以直接绕开外存读写，把重点放在用户态切换、系统调用和进程管理上。

### 练习：GDB 调试系统调用及返回

**负责人：** 2511107-林永盛

我们启动带符号的 QEMU，用一个 GDB 调试 QEMU 本身，另一个通过远程连接调试测试内核。测试内核链接了本模块的代码。用户侧用 `add-symbol-file user.elf` 加载符号，再用反汇编找到 `getpid` 实际执行的 `ecall`。

断在 `ecall` 时，`a0` 是调用号 18，地址是 `0x800176`。主机 GDB 看到 QEMU 执行了 `trans_ecall`，并在 `riscv_cpu_do_interrupt` 的处理过程中把异常交给 S 态。进入内核后，`trapframe` 里的异常号是 8，保存的用户栈与当前内核栈地址不同。到 `sret` 时，`a0` 已变成测试进程的 PID 42。QEMU 的 `helper_sret` 根据原特权级和 `sepc` 返回，用户侧在 `0x80017a` 停下并读到 42。

TCG 先把客户机指令翻译为中间操作，再生成宿主机执行的代码。`ecall` 的翻译会生成引发异常的操作，`sret` 的翻译会生成对返回辅助函数的调用。Lab2 的地址翻译实验也运行在 QEMU 的 TCG 模式下，当时跟踪的是地址转换，本次跟踪的是两条指令触发的特权级切换。[QEMU TCG 文档](https://qemu.readthedocs.io/en/v9.2.4/devel/tcg.html) [RISC-V 指令翻译](https://github.com/qemu/qemu/blob/v4.1.1/target/riscv/insn_trans/trans_privileged.inc.c)

调试时，用户侧直接读 `sepc` 报了远程寄存器读取错误，单步 `sret` 还遇到连接提前结束。我们让 AI 对照 QEMU 源码找适合观察的函数。后来改成在内核异常处理函数读取保存的现场，在返回地址设断点，同时从 QEMU 的 CPU 状态取寄存器值，就跟完了这次调用。

---

## 五、测试与验证

**测试截图：**

【待补：小组合并后插入整机测试截图。】

---

## 六、实验总结与收获

### 对操作系统的理解

双重 GDB 把硬件与内核各自做的事分开了。QEMU 模拟硬件记录 `ecall` 的地址并切到 S 态，内核把返回位置移到下一条指令，最后 `sret` 按更新后的地址回到用户态。比较两次停下时的栈指针，也能看到陷入时换到了内核栈。

### AI 协作开发的经验

写提示词时，我们把两条返回路径和用户指针权限单独写出来。调试遇到寄存器读取失败时，让 AI 根据实际报错和 QEMU 源码换观察点，比反复重试同一条 GDB 命令更直接。
