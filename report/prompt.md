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
