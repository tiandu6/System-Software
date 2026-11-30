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
