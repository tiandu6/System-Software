
obj/__user_spin.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	14c000ef          	jal	80016c <umain>
1:  j 1b
  800024:	a001                	j	800024 <_start+0x4>

0000000000800026 <__panic>:
#include <stdio.h>
#include <ulib.h>
#include <error.h>

void
__panic(const char *file, int line, const char *fmt, ...) {
  800026:	715d                	addi	sp,sp,-80
  800028:	e822                	sd	s0,16(sp)
  80002a:	fc3e                	sd	a5,56(sp)
  80002c:	8432                	mv	s0,a2
    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
  80002e:	103c                	addi	a5,sp,40
    cprintf("user panic at %s:%d:\n    ", file, line);
  800030:	862e                	mv	a2,a1
  800032:	85aa                	mv	a1,a0
  800034:	00000517          	auipc	a0,0x0
  800038:	61450513          	addi	a0,a0,1556 # 800648 <main+0xcc>
__panic(const char *file, int line, const char *fmt, ...) {
  80003c:	ec06                	sd	ra,24(sp)
  80003e:	f436                	sd	a3,40(sp)
  800040:	f83a                	sd	a4,48(sp)
  800042:	e0c2                	sd	a6,64(sp)
  800044:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  800046:	e43e                	sd	a5,8(sp)
    cprintf("user panic at %s:%d:\n    ", file, line);
  800048:	058000ef          	jal	8000a0 <cprintf>
    vcprintf(fmt, ap);
  80004c:	65a2                	ld	a1,8(sp)
  80004e:	8522                	mv	a0,s0
  800050:	030000ef          	jal	800080 <vcprintf>
    cprintf("\n");
  800054:	00000517          	auipc	a0,0x0
  800058:	61450513          	addi	a0,a0,1556 # 800668 <main+0xec>
  80005c:	044000ef          	jal	8000a0 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  800060:	5559                	li	a0,-10
  800062:	0ec000ef          	jal	80014e <exit>

0000000000800066 <cputch>:
/* *
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt) {
  800066:	1141                	addi	sp,sp,-16
  800068:	e022                	sd	s0,0(sp)
  80006a:	e406                	sd	ra,8(sp)
  80006c:	842e                	mv	s0,a1
    sys_putc(c);
  80006e:	0cc000ef          	jal	80013a <sys_putc>
    (*cnt) ++;
  800072:	401c                	lw	a5,0(s0)
}
  800074:	60a2                	ld	ra,8(sp)
    (*cnt) ++;
  800076:	2785                	addiw	a5,a5,1
  800078:	c01c                	sw	a5,0(s0)
}
  80007a:	6402                	ld	s0,0(sp)
  80007c:	0141                	addi	sp,sp,16
  80007e:	8082                	ret

0000000000800080 <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int
vcprintf(const char *fmt, va_list ap) {
  800080:	1101                	addi	sp,sp,-32
  800082:	862a                	mv	a2,a0
  800084:	86ae                	mv	a3,a1
    int cnt = 0;
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  800086:	00000517          	auipc	a0,0x0
  80008a:	fe050513          	addi	a0,a0,-32 # 800066 <cputch>
  80008e:	006c                	addi	a1,sp,12
vcprintf(const char *fmt, va_list ap) {
  800090:	ec06                	sd	ra,24(sp)
    int cnt = 0;
  800092:	c602                	sw	zero,12(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  800094:	152000ef          	jal	8001e6 <vprintfmt>
    return cnt;
}
  800098:	60e2                	ld	ra,24(sp)
  80009a:	4532                	lw	a0,12(sp)
  80009c:	6105                	addi	sp,sp,32
  80009e:	8082                	ret

00000000008000a0 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int
cprintf(const char *fmt, ...) {
  8000a0:	711d                	addi	sp,sp,-96
    va_list ap;

    va_start(ap, fmt);
  8000a2:	02810313          	addi	t1,sp,40
cprintf(const char *fmt, ...) {
  8000a6:	f42e                	sd	a1,40(sp)
  8000a8:	f832                	sd	a2,48(sp)
  8000aa:	fc36                	sd	a3,56(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  8000ac:	862a                	mv	a2,a0
  8000ae:	004c                	addi	a1,sp,4
  8000b0:	00000517          	auipc	a0,0x0
  8000b4:	fb650513          	addi	a0,a0,-74 # 800066 <cputch>
  8000b8:	869a                	mv	a3,t1
cprintf(const char *fmt, ...) {
  8000ba:	ec06                	sd	ra,24(sp)
  8000bc:	e0ba                	sd	a4,64(sp)
  8000be:	e4be                	sd	a5,72(sp)
  8000c0:	e8c2                	sd	a6,80(sp)
  8000c2:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
  8000c4:	e41a                	sd	t1,8(sp)
    int cnt = 0;
  8000c6:	c202                	sw	zero,4(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  8000c8:	11e000ef          	jal	8001e6 <vprintfmt>
    int cnt = vcprintf(fmt, ap);
    va_end(ap);

    return cnt;
}
  8000cc:	60e2                	ld	ra,24(sp)
  8000ce:	4512                	lw	a0,4(sp)
  8000d0:	6125                	addi	sp,sp,96
  8000d2:	8082                	ret

00000000008000d4 <sys_exit>:
                 "r"(a4), "r"(a5) : "memory");
    return (int)a0;
}

int
sys_exit(int64_t error_code) {
  8000d4:	85aa                	mv	a1,a0
    register uint64_t a2 asm("a2") = arg2;
  8000d6:	4601                	li	a2,0
    register uint64_t a0 asm("a0") = num;
  8000d8:	4505                	li	a0,1
    register uint64_t a3 asm("a3") = arg3;
  8000da:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  8000dc:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  8000de:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  8000e0:	00000073          	ecall
    return syscall(SYS_exit, error_code, 0, 0, 0, 0);
}
  8000e4:	2501                	sext.w	a0,a0
  8000e6:	8082                	ret

00000000008000e8 <sys_fork>:
    register uint64_t a0 asm("a0") = num;
  8000e8:	4509                	li	a0,2
    register uint64_t a1 asm("a1") = arg1;
  8000ea:	4581                	li	a1,0
    register uint64_t a2 asm("a2") = arg2;
  8000ec:	4601                	li	a2,0
    register uint64_t a3 asm("a3") = arg3;
  8000ee:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  8000f0:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  8000f2:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  8000f4:	00000073          	ecall

int
sys_fork(void) {
    return syscall(SYS_fork, 0, 0, 0, 0, 0);
}
  8000f8:	2501                	sext.w	a0,a0
  8000fa:	8082                	ret

00000000008000fc <sys_wait>:

int
sys_wait(int64_t pid, int *store) {
  8000fc:	87aa                	mv	a5,a0
  8000fe:	862e                	mv	a2,a1
    register uint64_t a0 asm("a0") = num;
  800100:	450d                	li	a0,3
    register uint64_t a1 asm("a1") = arg1;
  800102:	85be                	mv	a1,a5
    register uint64_t a3 asm("a3") = arg3;
  800104:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  800106:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  800108:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  80010a:	00000073          	ecall
    return syscall(SYS_wait, pid, (uintptr_t)store, 0, 0, 0);
}
  80010e:	2501                	sext.w	a0,a0
  800110:	8082                	ret

0000000000800112 <sys_yield>:
    register uint64_t a0 asm("a0") = num;
  800112:	4529                	li	a0,10
    register uint64_t a1 asm("a1") = arg1;
  800114:	4581                	li	a1,0
    register uint64_t a2 asm("a2") = arg2;
  800116:	4601                	li	a2,0
    register uint64_t a3 asm("a3") = arg3;
  800118:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  80011a:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  80011c:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  80011e:	00000073          	ecall

int
sys_yield(void) {
    return syscall(SYS_yield, 0, 0, 0, 0, 0);
}
  800122:	2501                	sext.w	a0,a0
  800124:	8082                	ret

0000000000800126 <sys_kill>:

int
sys_kill(int64_t pid) {
  800126:	85aa                	mv	a1,a0
    register uint64_t a2 asm("a2") = arg2;
  800128:	4601                	li	a2,0
    register uint64_t a0 asm("a0") = num;
  80012a:	4531                	li	a0,12
    register uint64_t a3 asm("a3") = arg3;
  80012c:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  80012e:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  800130:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  800132:	00000073          	ecall
    return syscall(SYS_kill, pid, 0, 0, 0, 0);
}
  800136:	2501                	sext.w	a0,a0
  800138:	8082                	ret

000000000080013a <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}

int
sys_putc(int64_t c) {
  80013a:	85aa                	mv	a1,a0
    register uint64_t a2 asm("a2") = arg2;
  80013c:	4601                	li	a2,0
    register uint64_t a0 asm("a0") = num;
  80013e:	4579                	li	a0,30
    register uint64_t a3 asm("a3") = arg3;
  800140:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  800142:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  800144:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  800146:	00000073          	ecall
    return syscall(SYS_putc, c, 0, 0, 0, 0);
}
  80014a:	2501                	sext.w	a0,a0
  80014c:	8082                	ret

000000000080014e <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  80014e:	1141                	addi	sp,sp,-16
  800150:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  800152:	f83ff0ef          	jal	8000d4 <sys_exit>
    cprintf("BUG: exit failed.\n");
  800156:	00000517          	auipc	a0,0x0
  80015a:	51a50513          	addi	a0,a0,1306 # 800670 <main+0xf4>
  80015e:	f43ff0ef          	jal	8000a0 <cprintf>
    while (1);
  800162:	a001                	j	800162 <exit+0x14>

0000000000800164 <fork>:
}

int
fork(void) {
    return sys_fork();
  800164:	b751                	j	8000e8 <sys_fork>

0000000000800166 <waitpid>:
    return sys_wait(0, NULL);
}

int
waitpid(int pid, int *store) {
    return sys_wait(pid, store);
  800166:	bf59                	j	8000fc <sys_wait>

0000000000800168 <yield>:
}

void
yield(void) {
    sys_yield();
  800168:	b76d                	j	800112 <sys_yield>

000000000080016a <kill>:
}

int
kill(int pid) {
    return sys_kill(pid);
  80016a:	bf75                	j	800126 <sys_kill>

000000000080016c <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  80016c:	1141                	addi	sp,sp,-16
  80016e:	e406                	sd	ra,8(sp)
    int ret = main();
  800170:	40c000ef          	jal	80057c <main>
    exit(ret);
  800174:	fdbff0ef          	jal	80014e <exit>

0000000000800178 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800178:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80017c:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  80017e:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800182:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  800184:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800188:	f022                	sd	s0,32(sp)
  80018a:	ec26                	sd	s1,24(sp)
  80018c:	e84a                	sd	s2,16(sp)
  80018e:	f406                	sd	ra,40(sp)
  800190:	84aa                	mv	s1,a0
  800192:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  800194:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  800198:	2a01                	sext.w	s4,s4
    if (num >= base) {
  80019a:	05067063          	bgeu	a2,a6,8001da <printnum+0x62>
  80019e:	e44e                	sd	s3,8(sp)
  8001a0:	89be                	mv	s3,a5
        while (-- width > 0)
  8001a2:	4785                	li	a5,1
  8001a4:	00e7d763          	bge	a5,a4,8001b2 <printnum+0x3a>
            putch(padc, putdat);
  8001a8:	85ca                	mv	a1,s2
  8001aa:	854e                	mv	a0,s3
        while (-- width > 0)
  8001ac:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  8001ae:	9482                	jalr	s1
        while (-- width > 0)
  8001b0:	fc65                	bnez	s0,8001a8 <printnum+0x30>
  8001b2:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8001b4:	1a02                	slli	s4,s4,0x20
  8001b6:	020a5a13          	srli	s4,s4,0x20
  8001ba:	00000797          	auipc	a5,0x0
  8001be:	4ce78793          	addi	a5,a5,1230 # 800688 <main+0x10c>
  8001c2:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8001c4:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001c6:	0007c503          	lbu	a0,0(a5)
}
  8001ca:	70a2                	ld	ra,40(sp)
  8001cc:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001ce:	85ca                	mv	a1,s2
  8001d0:	87a6                	mv	a5,s1
}
  8001d2:	6942                	ld	s2,16(sp)
  8001d4:	64e2                	ld	s1,24(sp)
  8001d6:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8001d8:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8001da:	03065633          	divu	a2,a2,a6
  8001de:	8722                	mv	a4,s0
  8001e0:	f99ff0ef          	jal	800178 <printnum>
  8001e4:	bfc1                	j	8001b4 <printnum+0x3c>

00000000008001e6 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8001e6:	7119                	addi	sp,sp,-128
  8001e8:	f4a6                	sd	s1,104(sp)
  8001ea:	f0ca                	sd	s2,96(sp)
  8001ec:	ecce                	sd	s3,88(sp)
  8001ee:	e8d2                	sd	s4,80(sp)
  8001f0:	e4d6                	sd	s5,72(sp)
  8001f2:	e0da                	sd	s6,64(sp)
  8001f4:	f862                	sd	s8,48(sp)
  8001f6:	fc86                	sd	ra,120(sp)
  8001f8:	f8a2                	sd	s0,112(sp)
  8001fa:	fc5e                	sd	s7,56(sp)
  8001fc:	f466                	sd	s9,40(sp)
  8001fe:	f06a                	sd	s10,32(sp)
  800200:	ec6e                	sd	s11,24(sp)
  800202:	892a                	mv	s2,a0
  800204:	84ae                	mv	s1,a1
  800206:	8c32                	mv	s8,a2
  800208:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80020a:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  80020e:	05500b13          	li	s6,85
  800212:	00000a97          	auipc	s5,0x0
  800216:	6a6a8a93          	addi	s5,s5,1702 # 8008b8 <main+0x33c>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80021a:	000c4503          	lbu	a0,0(s8)
  80021e:	001c0413          	addi	s0,s8,1
  800222:	01350a63          	beq	a0,s3,800236 <vprintfmt+0x50>
            if (ch == '\0') {
  800226:	cd0d                	beqz	a0,800260 <vprintfmt+0x7a>
            putch(ch, putdat);
  800228:	85a6                	mv	a1,s1
  80022a:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80022c:	00044503          	lbu	a0,0(s0)
  800230:	0405                	addi	s0,s0,1
  800232:	ff351ae3          	bne	a0,s3,800226 <vprintfmt+0x40>
        char padc = ' ';
  800236:	02000d93          	li	s11,32
        lflag = altflag = 0;
  80023a:	4b81                	li	s7,0
  80023c:	4601                	li	a2,0
        width = precision = -1;
  80023e:	5d7d                	li	s10,-1
  800240:	5cfd                	li	s9,-1
        switch (ch = *(unsigned char *)fmt ++) {
  800242:	00044683          	lbu	a3,0(s0)
  800246:	00140c13          	addi	s8,s0,1
  80024a:	fdd6859b          	addiw	a1,a3,-35
  80024e:	0ff5f593          	zext.b	a1,a1
  800252:	02bb6663          	bltu	s6,a1,80027e <vprintfmt+0x98>
  800256:	058a                	slli	a1,a1,0x2
  800258:	95d6                	add	a1,a1,s5
  80025a:	4198                	lw	a4,0(a1)
  80025c:	9756                	add	a4,a4,s5
  80025e:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  800260:	70e6                	ld	ra,120(sp)
  800262:	7446                	ld	s0,112(sp)
  800264:	74a6                	ld	s1,104(sp)
  800266:	7906                	ld	s2,96(sp)
  800268:	69e6                	ld	s3,88(sp)
  80026a:	6a46                	ld	s4,80(sp)
  80026c:	6aa6                	ld	s5,72(sp)
  80026e:	6b06                	ld	s6,64(sp)
  800270:	7be2                	ld	s7,56(sp)
  800272:	7c42                	ld	s8,48(sp)
  800274:	7ca2                	ld	s9,40(sp)
  800276:	7d02                	ld	s10,32(sp)
  800278:	6de2                	ld	s11,24(sp)
  80027a:	6109                	addi	sp,sp,128
  80027c:	8082                	ret
            putch('%', putdat);
  80027e:	85a6                	mv	a1,s1
  800280:	02500513          	li	a0,37
  800284:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  800286:	fff44703          	lbu	a4,-1(s0)
  80028a:	02500793          	li	a5,37
  80028e:	8c22                	mv	s8,s0
  800290:	f8f705e3          	beq	a4,a5,80021a <vprintfmt+0x34>
  800294:	02500713          	li	a4,37
  800298:	ffec4783          	lbu	a5,-2(s8)
  80029c:	1c7d                	addi	s8,s8,-1
  80029e:	fee79de3          	bne	a5,a4,800298 <vprintfmt+0xb2>
  8002a2:	bfa5                	j	80021a <vprintfmt+0x34>
                ch = *fmt;
  8002a4:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  8002a8:	4725                	li	a4,9
                precision = precision * 10 + ch - '0';
  8002aa:	fd068d1b          	addiw	s10,a3,-48
                if (ch < '0' || ch > '9') {
  8002ae:	fd07859b          	addiw	a1,a5,-48
                ch = *fmt;
  8002b2:	0007869b          	sext.w	a3,a5
        switch (ch = *(unsigned char *)fmt ++) {
  8002b6:	8462                	mv	s0,s8
                if (ch < '0' || ch > '9') {
  8002b8:	02b76563          	bltu	a4,a1,8002e2 <vprintfmt+0xfc>
  8002bc:	4525                	li	a0,9
                ch = *fmt;
  8002be:	00144783          	lbu	a5,1(s0)
                precision = precision * 10 + ch - '0';
  8002c2:	002d171b          	slliw	a4,s10,0x2
  8002c6:	01a7073b          	addw	a4,a4,s10
  8002ca:	0017171b          	slliw	a4,a4,0x1
  8002ce:	9f35                	addw	a4,a4,a3
                if (ch < '0' || ch > '9') {
  8002d0:	fd07859b          	addiw	a1,a5,-48
            for (precision = 0; ; ++ fmt) {
  8002d4:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8002d6:	fd070d1b          	addiw	s10,a4,-48
                ch = *fmt;
  8002da:	0007869b          	sext.w	a3,a5
                if (ch < '0' || ch > '9') {
  8002de:	feb570e3          	bgeu	a0,a1,8002be <vprintfmt+0xd8>
            if (width < 0)
  8002e2:	f60cd0e3          	bgez	s9,800242 <vprintfmt+0x5c>
                width = precision, precision = -1;
  8002e6:	8cea                	mv	s9,s10
  8002e8:	5d7d                	li	s10,-1
  8002ea:	bfa1                	j	800242 <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  8002ec:	8db6                	mv	s11,a3
  8002ee:	8462                	mv	s0,s8
  8002f0:	bf89                	j	800242 <vprintfmt+0x5c>
  8002f2:	8462                	mv	s0,s8
            altflag = 1;
  8002f4:	4b85                	li	s7,1
            goto reswitch;
  8002f6:	b7b1                	j	800242 <vprintfmt+0x5c>
    if (lflag >= 2) {
  8002f8:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002fa:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002fe:	00c7c463          	blt	a5,a2,800306 <vprintfmt+0x120>
    else if (lflag) {
  800302:	1a060163          	beqz	a2,8004a4 <vprintfmt+0x2be>
        return va_arg(*ap, unsigned long);
  800306:	000a3603          	ld	a2,0(s4)
  80030a:	46c1                	li	a3,16
  80030c:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  80030e:	000d879b          	sext.w	a5,s11
  800312:	8766                	mv	a4,s9
  800314:	85a6                	mv	a1,s1
  800316:	854a                	mv	a0,s2
  800318:	e61ff0ef          	jal	800178 <printnum>
            break;
  80031c:	bdfd                	j	80021a <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  80031e:	000a2503          	lw	a0,0(s4)
  800322:	85a6                	mv	a1,s1
  800324:	0a21                	addi	s4,s4,8
  800326:	9902                	jalr	s2
            break;
  800328:	bdcd                	j	80021a <vprintfmt+0x34>
    if (lflag >= 2) {
  80032a:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80032c:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800330:	00c7c463          	blt	a5,a2,800338 <vprintfmt+0x152>
    else if (lflag) {
  800334:	16060363          	beqz	a2,80049a <vprintfmt+0x2b4>
        return va_arg(*ap, unsigned long);
  800338:	000a3603          	ld	a2,0(s4)
  80033c:	46a9                	li	a3,10
  80033e:	8a3a                	mv	s4,a4
  800340:	b7f9                	j	80030e <vprintfmt+0x128>
            putch('0', putdat);
  800342:	85a6                	mv	a1,s1
  800344:	03000513          	li	a0,48
  800348:	9902                	jalr	s2
            putch('x', putdat);
  80034a:	85a6                	mv	a1,s1
  80034c:	07800513          	li	a0,120
  800350:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800352:	000a3603          	ld	a2,0(s4)
            goto number;
  800356:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800358:	0a21                	addi	s4,s4,8
            goto number;
  80035a:	bf55                	j	80030e <vprintfmt+0x128>
            putch(ch, putdat);
  80035c:	85a6                	mv	a1,s1
  80035e:	02500513          	li	a0,37
  800362:	9902                	jalr	s2
            break;
  800364:	bd5d                	j	80021a <vprintfmt+0x34>
            precision = va_arg(ap, int);
  800366:	000a2d03          	lw	s10,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  80036a:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  80036c:	0a21                	addi	s4,s4,8
            goto process_precision;
  80036e:	bf95                	j	8002e2 <vprintfmt+0xfc>
    if (lflag >= 2) {
  800370:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800372:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800376:	00c7c463          	blt	a5,a2,80037e <vprintfmt+0x198>
    else if (lflag) {
  80037a:	10060b63          	beqz	a2,800490 <vprintfmt+0x2aa>
        return va_arg(*ap, unsigned long);
  80037e:	000a3603          	ld	a2,0(s4)
  800382:	46a1                	li	a3,8
  800384:	8a3a                	mv	s4,a4
  800386:	b761                	j	80030e <vprintfmt+0x128>
            if (width < 0)
  800388:	fffcc793          	not	a5,s9
  80038c:	97fd                	srai	a5,a5,0x3f
  80038e:	00fcf7b3          	and	a5,s9,a5
  800392:	00078c9b          	sext.w	s9,a5
        switch (ch = *(unsigned char *)fmt ++) {
  800396:	8462                	mv	s0,s8
            goto reswitch;
  800398:	b56d                	j	800242 <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  80039a:	000a3403          	ld	s0,0(s4)
  80039e:	008a0793          	addi	a5,s4,8
  8003a2:	e43e                	sd	a5,8(sp)
  8003a4:	12040063          	beqz	s0,8004c4 <vprintfmt+0x2de>
            if (width > 0 && padc != '-') {
  8003a8:	0d905963          	blez	s9,80047a <vprintfmt+0x294>
  8003ac:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003b0:	00140a13          	addi	s4,s0,1
            if (width > 0 && padc != '-') {
  8003b4:	12fd9763          	bne	s11,a5,8004e2 <vprintfmt+0x2fc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003b8:	00044783          	lbu	a5,0(s0)
  8003bc:	0007851b          	sext.w	a0,a5
  8003c0:	cb9d                	beqz	a5,8003f6 <vprintfmt+0x210>
  8003c2:	547d                	li	s0,-1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003c4:	05e00d93          	li	s11,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003c8:	000d4563          	bltz	s10,8003d2 <vprintfmt+0x1ec>
  8003cc:	3d7d                	addiw	s10,s10,-1
  8003ce:	028d0263          	beq	s10,s0,8003f2 <vprintfmt+0x20c>
                    putch('?', putdat);
  8003d2:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003d4:	0c0b8d63          	beqz	s7,8004ae <vprintfmt+0x2c8>
  8003d8:	3781                	addiw	a5,a5,-32
  8003da:	0cfdfa63          	bgeu	s11,a5,8004ae <vprintfmt+0x2c8>
                    putch('?', putdat);
  8003de:	03f00513          	li	a0,63
  8003e2:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003e4:	000a4783          	lbu	a5,0(s4)
  8003e8:	3cfd                	addiw	s9,s9,-1
  8003ea:	0a05                	addi	s4,s4,1
  8003ec:	0007851b          	sext.w	a0,a5
  8003f0:	ffe1                	bnez	a5,8003c8 <vprintfmt+0x1e2>
            for (; width > 0; width --) {
  8003f2:	01905963          	blez	s9,800404 <vprintfmt+0x21e>
                putch(' ', putdat);
  8003f6:	85a6                	mv	a1,s1
  8003f8:	02000513          	li	a0,32
            for (; width > 0; width --) {
  8003fc:	3cfd                	addiw	s9,s9,-1
                putch(' ', putdat);
  8003fe:	9902                	jalr	s2
            for (; width > 0; width --) {
  800400:	fe0c9be3          	bnez	s9,8003f6 <vprintfmt+0x210>
            if ((p = va_arg(ap, char *)) == NULL) {
  800404:	6a22                	ld	s4,8(sp)
  800406:	bd11                	j	80021a <vprintfmt+0x34>
    if (lflag >= 2) {
  800408:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80040a:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  80040e:	00c7c363          	blt	a5,a2,800414 <vprintfmt+0x22e>
    else if (lflag) {
  800412:	ce25                	beqz	a2,80048a <vprintfmt+0x2a4>
        return va_arg(*ap, long);
  800414:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800418:	08044d63          	bltz	s0,8004b2 <vprintfmt+0x2cc>
            num = getint(&ap, lflag);
  80041c:	8622                	mv	a2,s0
  80041e:	8a5e                	mv	s4,s7
  800420:	46a9                	li	a3,10
  800422:	b5f5                	j	80030e <vprintfmt+0x128>
            if (err < 0) {
  800424:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800428:	4661                	li	a2,24
            if (err < 0) {
  80042a:	41f7d71b          	sraiw	a4,a5,0x1f
  80042e:	8fb9                	xor	a5,a5,a4
  800430:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800434:	02d64663          	blt	a2,a3,800460 <vprintfmt+0x27a>
  800438:	00369713          	slli	a4,a3,0x3
  80043c:	00000797          	auipc	a5,0x0
  800440:	5d478793          	addi	a5,a5,1492 # 800a10 <error_string>
  800444:	97ba                	add	a5,a5,a4
  800446:	639c                	ld	a5,0(a5)
  800448:	cf81                	beqz	a5,800460 <vprintfmt+0x27a>
                printfmt(putch, putdat, "%s", p);
  80044a:	86be                	mv	a3,a5
  80044c:	00000617          	auipc	a2,0x0
  800450:	26c60613          	addi	a2,a2,620 # 8006b8 <main+0x13c>
  800454:	85a6                	mv	a1,s1
  800456:	854a                	mv	a0,s2
  800458:	0e8000ef          	jal	800540 <printfmt>
            err = va_arg(ap, int);
  80045c:	0a21                	addi	s4,s4,8
  80045e:	bb75                	j	80021a <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  800460:	00000617          	auipc	a2,0x0
  800464:	24860613          	addi	a2,a2,584 # 8006a8 <main+0x12c>
  800468:	85a6                	mv	a1,s1
  80046a:	854a                	mv	a0,s2
  80046c:	0d4000ef          	jal	800540 <printfmt>
            err = va_arg(ap, int);
  800470:	0a21                	addi	s4,s4,8
  800472:	b365                	j	80021a <vprintfmt+0x34>
            lflag ++;
  800474:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  800476:	8462                	mv	s0,s8
            goto reswitch;
  800478:	b3e9                	j	800242 <vprintfmt+0x5c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80047a:	00044783          	lbu	a5,0(s0)
  80047e:	0007851b          	sext.w	a0,a5
  800482:	d3c9                	beqz	a5,800404 <vprintfmt+0x21e>
  800484:	00140a13          	addi	s4,s0,1
  800488:	bf2d                	j	8003c2 <vprintfmt+0x1dc>
        return va_arg(*ap, int);
  80048a:	000a2403          	lw	s0,0(s4)
  80048e:	b769                	j	800418 <vprintfmt+0x232>
        return va_arg(*ap, unsigned int);
  800490:	000a6603          	lwu	a2,0(s4)
  800494:	46a1                	li	a3,8
  800496:	8a3a                	mv	s4,a4
  800498:	bd9d                	j	80030e <vprintfmt+0x128>
  80049a:	000a6603          	lwu	a2,0(s4)
  80049e:	46a9                	li	a3,10
  8004a0:	8a3a                	mv	s4,a4
  8004a2:	b5b5                	j	80030e <vprintfmt+0x128>
  8004a4:	000a6603          	lwu	a2,0(s4)
  8004a8:	46c1                	li	a3,16
  8004aa:	8a3a                	mv	s4,a4
  8004ac:	b58d                	j	80030e <vprintfmt+0x128>
                    putch(ch, putdat);
  8004ae:	9902                	jalr	s2
  8004b0:	bf15                	j	8003e4 <vprintfmt+0x1fe>
                putch('-', putdat);
  8004b2:	85a6                	mv	a1,s1
  8004b4:	02d00513          	li	a0,45
  8004b8:	9902                	jalr	s2
                num = -(long long)num;
  8004ba:	40800633          	neg	a2,s0
  8004be:	8a5e                	mv	s4,s7
  8004c0:	46a9                	li	a3,10
  8004c2:	b5b1                	j	80030e <vprintfmt+0x128>
            if (width > 0 && padc != '-') {
  8004c4:	01905663          	blez	s9,8004d0 <vprintfmt+0x2ea>
  8004c8:	02d00793          	li	a5,45
  8004cc:	04fd9263          	bne	s11,a5,800510 <vprintfmt+0x32a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004d0:	02800793          	li	a5,40
  8004d4:	00000a17          	auipc	s4,0x0
  8004d8:	1cda0a13          	addi	s4,s4,461 # 8006a1 <main+0x125>
  8004dc:	02800513          	li	a0,40
  8004e0:	b5cd                	j	8003c2 <vprintfmt+0x1dc>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004e2:	85ea                	mv	a1,s10
  8004e4:	8522                	mv	a0,s0
  8004e6:	07a000ef          	jal	800560 <strnlen>
  8004ea:	40ac8cbb          	subw	s9,s9,a0
  8004ee:	01905963          	blez	s9,800500 <vprintfmt+0x31a>
                    putch(padc, putdat);
  8004f2:	2d81                	sext.w	s11,s11
  8004f4:	85a6                	mv	a1,s1
  8004f6:	856e                	mv	a0,s11
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004f8:	3cfd                	addiw	s9,s9,-1
                    putch(padc, putdat);
  8004fa:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004fc:	fe0c9ce3          	bnez	s9,8004f4 <vprintfmt+0x30e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800500:	00044783          	lbu	a5,0(s0)
  800504:	0007851b          	sext.w	a0,a5
  800508:	ea079de3          	bnez	a5,8003c2 <vprintfmt+0x1dc>
            if ((p = va_arg(ap, char *)) == NULL) {
  80050c:	6a22                	ld	s4,8(sp)
  80050e:	b331                	j	80021a <vprintfmt+0x34>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800510:	85ea                	mv	a1,s10
  800512:	00000517          	auipc	a0,0x0
  800516:	18e50513          	addi	a0,a0,398 # 8006a0 <main+0x124>
  80051a:	046000ef          	jal	800560 <strnlen>
  80051e:	40ac8cbb          	subw	s9,s9,a0
                p = "(null)";
  800522:	00000417          	auipc	s0,0x0
  800526:	17e40413          	addi	s0,s0,382 # 8006a0 <main+0x124>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80052a:	00000a17          	auipc	s4,0x0
  80052e:	177a0a13          	addi	s4,s4,375 # 8006a1 <main+0x125>
  800532:	02800793          	li	a5,40
  800536:	02800513          	li	a0,40
                for (width -= strnlen(p, precision); width > 0; width --) {
  80053a:	fb904ce3          	bgtz	s9,8004f2 <vprintfmt+0x30c>
  80053e:	b551                	j	8003c2 <vprintfmt+0x1dc>

0000000000800540 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800540:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  800542:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800546:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800548:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80054a:	ec06                	sd	ra,24(sp)
  80054c:	f83a                	sd	a4,48(sp)
  80054e:	fc3e                	sd	a5,56(sp)
  800550:	e0c2                	sd	a6,64(sp)
  800552:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  800554:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800556:	c91ff0ef          	jal	8001e6 <vprintfmt>
}
  80055a:	60e2                	ld	ra,24(sp)
  80055c:	6161                	addi	sp,sp,80
  80055e:	8082                	ret

0000000000800560 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800560:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  800562:	e589                	bnez	a1,80056c <strnlen+0xc>
  800564:	a811                	j	800578 <strnlen+0x18>
        cnt ++;
  800566:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800568:	00f58863          	beq	a1,a5,800578 <strnlen+0x18>
  80056c:	00f50733          	add	a4,a0,a5
  800570:	00074703          	lbu	a4,0(a4)
  800574:	fb6d                	bnez	a4,800566 <strnlen+0x6>
  800576:	85be                	mv	a1,a5
    }
    return cnt;
}
  800578:	852e                	mv	a0,a1
  80057a:	8082                	ret

000000000080057c <main>:
#include <stdio.h>
#include <ulib.h>

int
main(void) {
  80057c:	1141                	addi	sp,sp,-16
    int pid, ret;
    cprintf("I am the parent. Forking the child...\n");
  80057e:	00000517          	auipc	a0,0x0
  800582:	20250513          	addi	a0,a0,514 # 800780 <main+0x204>
main(void) {
  800586:	e406                	sd	ra,8(sp)
  800588:	e022                	sd	s0,0(sp)
    cprintf("I am the parent. Forking the child...\n");
  80058a:	b17ff0ef          	jal	8000a0 <cprintf>
    if ((pid = fork()) == 0) {
  80058e:	bd7ff0ef          	jal	800164 <fork>
  800592:	e901                	bnez	a0,8005a2 <main+0x26>
        cprintf("I am the child. spinning ...\n");
  800594:	00000517          	auipc	a0,0x0
  800598:	21450513          	addi	a0,a0,532 # 8007a8 <main+0x22c>
  80059c:	b05ff0ef          	jal	8000a0 <cprintf>
        while (1);
  8005a0:	a001                	j	8005a0 <main+0x24>
    }
    cprintf("I am the parent. Running the child...\n");
  8005a2:	842a                	mv	s0,a0
  8005a4:	00000517          	auipc	a0,0x0
  8005a8:	22450513          	addi	a0,a0,548 # 8007c8 <main+0x24c>
  8005ac:	af5ff0ef          	jal	8000a0 <cprintf>

    yield();
  8005b0:	bb9ff0ef          	jal	800168 <yield>
    yield();
  8005b4:	bb5ff0ef          	jal	800168 <yield>
    yield();
  8005b8:	bb1ff0ef          	jal	800168 <yield>

    cprintf("I am the parent.  Killing the child...\n");
  8005bc:	00000517          	auipc	a0,0x0
  8005c0:	23450513          	addi	a0,a0,564 # 8007f0 <main+0x274>
  8005c4:	addff0ef          	jal	8000a0 <cprintf>

    assert((ret = kill(pid)) == 0);
  8005c8:	8522                	mv	a0,s0
  8005ca:	ba1ff0ef          	jal	80016a <kill>
  8005ce:	ed31                	bnez	a0,80062a <main+0xae>
    cprintf("kill returns %d\n", ret);
  8005d0:	4581                	li	a1,0
  8005d2:	00000517          	auipc	a0,0x0
  8005d6:	28650513          	addi	a0,a0,646 # 800858 <main+0x2dc>
  8005da:	ac7ff0ef          	jal	8000a0 <cprintf>

    assert((ret = waitpid(pid, NULL)) == 0);
  8005de:	4581                	li	a1,0
  8005e0:	8522                	mv	a0,s0
  8005e2:	b85ff0ef          	jal	800166 <waitpid>
  8005e6:	e11d                	bnez	a0,80060c <main+0x90>
    cprintf("wait returns %d\n", ret);
  8005e8:	4581                	li	a1,0
  8005ea:	00000517          	auipc	a0,0x0
  8005ee:	2a650513          	addi	a0,a0,678 # 800890 <main+0x314>
  8005f2:	aafff0ef          	jal	8000a0 <cprintf>

    cprintf("spin may pass.\n");
  8005f6:	00000517          	auipc	a0,0x0
  8005fa:	2b250513          	addi	a0,a0,690 # 8008a8 <main+0x32c>
  8005fe:	aa3ff0ef          	jal	8000a0 <cprintf>
    return 0;
}
  800602:	60a2                	ld	ra,8(sp)
  800604:	6402                	ld	s0,0(sp)
  800606:	4501                	li	a0,0
  800608:	0141                	addi	sp,sp,16
  80060a:	8082                	ret
    assert((ret = waitpid(pid, NULL)) == 0);
  80060c:	00000697          	auipc	a3,0x0
  800610:	26468693          	addi	a3,a3,612 # 800870 <main+0x2f4>
  800614:	00000617          	auipc	a2,0x0
  800618:	21c60613          	addi	a2,a2,540 # 800830 <main+0x2b4>
  80061c:	45dd                	li	a1,23
  80061e:	00000517          	auipc	a0,0x0
  800622:	22a50513          	addi	a0,a0,554 # 800848 <main+0x2cc>
  800626:	a01ff0ef          	jal	800026 <__panic>
    assert((ret = kill(pid)) == 0);
  80062a:	00000697          	auipc	a3,0x0
  80062e:	1ee68693          	addi	a3,a3,494 # 800818 <main+0x29c>
  800632:	00000617          	auipc	a2,0x0
  800636:	1fe60613          	addi	a2,a2,510 # 800830 <main+0x2b4>
  80063a:	45d1                	li	a1,20
  80063c:	00000517          	auipc	a0,0x0
  800640:	20c50513          	addi	a0,a0,524 # 800848 <main+0x2cc>
  800644:	9e3ff0ef          	jal	800026 <__panic>
