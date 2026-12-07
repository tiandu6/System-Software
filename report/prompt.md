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
