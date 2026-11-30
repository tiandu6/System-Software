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
| 2513411-邱宇湛 | 【待补：最终分工】 |

---

## 一、实验目的

1. 理解用户程序怎样通过系统调用进入内核，处理完成后怎样回到用户态。
2. 理解第一个用户进程的加载过程，以及进程的复制、退出和回收。
3. 用双重 GDB 观察 QEMU 如何模拟系统调用指令和异常返回指令。

---

## 二、实验环境

| 成员 | AI 编程工具 | 底层模型 | 备注 |
|------|------------|---------|------|
| 2511107-林永盛 | Codex（终端 Agent） | GPT-6.2 Sol | 高 |
| 2511592-陈逍宇 | Codex（VS Code 插件） | GPT-6.2 Sol | 中 |
| 2513411-邱宇湛 | Codex（终端 Agent） | GPT-6.1 Sol | 高 |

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

【待补：模块二负责人填写】

### 功能模块三：复制用户进程功能

【待补：模块三负责人填写】

### 功能模块四：其余系统调用功能

【待补：模块四负责人填写】

### Challenge：写时复制

【待补：Challenge 负责人填写】

### Challenge：用户程序的预加载

【待补：Challenge 负责人填写】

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
