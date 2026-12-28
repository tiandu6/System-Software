
obj/__user_waitkill.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	162000ef          	jal	800182 <umain>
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
  800038:	69450513          	addi	a0,a0,1684 # 8006c8 <main+0xae>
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
  800058:	7ac50513          	addi	a0,a0,1964 # 800800 <main+0x1e6>
  80005c:	044000ef          	jal	8000a0 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  800060:	5559                	li	a0,-10
  800062:	100000ef          	jal	800162 <exit>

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
  80006e:	0e0000ef          	jal	80014e <sys_putc>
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
  800094:	168000ef          	jal	8001fc <vprintfmt>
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
  8000c8:	134000ef          	jal	8001fc <vprintfmt>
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

000000000080013a <sys_getpid>:
    register uint64_t a0 asm("a0") = num;
  80013a:	4549                	li	a0,18
    register uint64_t a1 asm("a1") = arg1;
  80013c:	4581                	li	a1,0
    register uint64_t a2 asm("a2") = arg2;
  80013e:	4601                	li	a2,0
    register uint64_t a3 asm("a3") = arg3;
  800140:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  800142:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  800144:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  800146:	00000073          	ecall

int
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}
  80014a:	2501                	sext.w	a0,a0
  80014c:	8082                	ret

000000000080014e <sys_putc>:

int
sys_putc(int64_t c) {
  80014e:	85aa                	mv	a1,a0
    register uint64_t a2 asm("a2") = arg2;
  800150:	4601                	li	a2,0
    register uint64_t a0 asm("a0") = num;
  800152:	4579                	li	a0,30
    register uint64_t a3 asm("a3") = arg3;
  800154:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  800156:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  800158:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  80015a:	00000073          	ecall
    return syscall(SYS_putc, c, 0, 0, 0, 0);
}
  80015e:	2501                	sext.w	a0,a0
  800160:	8082                	ret

0000000000800162 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  800162:	1141                	addi	sp,sp,-16
  800164:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  800166:	f6fff0ef          	jal	8000d4 <sys_exit>
    cprintf("BUG: exit failed.\n");
  80016a:	00000517          	auipc	a0,0x0
  80016e:	57e50513          	addi	a0,a0,1406 # 8006e8 <main+0xce>
  800172:	f2fff0ef          	jal	8000a0 <cprintf>
    while (1);
  800176:	a001                	j	800176 <exit+0x14>

0000000000800178 <fork>:
}

int
fork(void) {
    return sys_fork();
  800178:	bf85                	j	8000e8 <sys_fork>

000000000080017a <waitpid>:
    return sys_wait(0, NULL);
}

int
waitpid(int pid, int *store) {
    return sys_wait(pid, store);
  80017a:	b749                	j	8000fc <sys_wait>

000000000080017c <yield>:
}

void
yield(void) {
    sys_yield();
  80017c:	bf59                	j	800112 <sys_yield>

000000000080017e <kill>:
}

int
kill(int pid) {
    return sys_kill(pid);
  80017e:	b765                	j	800126 <sys_kill>

0000000000800180 <getpid>:
}

int
getpid(void) {
    return sys_getpid();
  800180:	bf6d                	j	80013a <sys_getpid>

0000000000800182 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800182:	1141                	addi	sp,sp,-16
  800184:	e406                	sd	ra,8(sp)
    int ret = main();
  800186:	494000ef          	jal	80061a <main>
    exit(ret);
  80018a:	fd9ff0ef          	jal	800162 <exit>

000000000080018e <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  80018e:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800192:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800194:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800198:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80019a:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  80019e:	f022                	sd	s0,32(sp)
  8001a0:	ec26                	sd	s1,24(sp)
  8001a2:	e84a                	sd	s2,16(sp)
  8001a4:	f406                	sd	ra,40(sp)
  8001a6:	84aa                	mv	s1,a0
  8001a8:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  8001aa:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  8001ae:	2a01                	sext.w	s4,s4
    if (num >= base) {
  8001b0:	05067063          	bgeu	a2,a6,8001f0 <printnum+0x62>
  8001b4:	e44e                	sd	s3,8(sp)
  8001b6:	89be                	mv	s3,a5
        while (-- width > 0)
  8001b8:	4785                	li	a5,1
  8001ba:	00e7d763          	bge	a5,a4,8001c8 <printnum+0x3a>
            putch(padc, putdat);
  8001be:	85ca                	mv	a1,s2
  8001c0:	854e                	mv	a0,s3
        while (-- width > 0)
  8001c2:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  8001c4:	9482                	jalr	s1
        while (-- width > 0)
  8001c6:	fc65                	bnez	s0,8001be <printnum+0x30>
  8001c8:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8001ca:	1a02                	slli	s4,s4,0x20
  8001cc:	020a5a13          	srli	s4,s4,0x20
  8001d0:	00000797          	auipc	a5,0x0
  8001d4:	53078793          	addi	a5,a5,1328 # 800700 <main+0xe6>
  8001d8:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8001da:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001dc:	0007c503          	lbu	a0,0(a5)
}
  8001e0:	70a2                	ld	ra,40(sp)
  8001e2:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001e4:	85ca                	mv	a1,s2
  8001e6:	87a6                	mv	a5,s1
}
  8001e8:	6942                	ld	s2,16(sp)
  8001ea:	64e2                	ld	s1,24(sp)
  8001ec:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8001ee:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8001f0:	03065633          	divu	a2,a2,a6
  8001f4:	8722                	mv	a4,s0
  8001f6:	f99ff0ef          	jal	80018e <printnum>
  8001fa:	bfc1                	j	8001ca <printnum+0x3c>

00000000008001fc <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8001fc:	7119                	addi	sp,sp,-128
  8001fe:	f4a6                	sd	s1,104(sp)
  800200:	f0ca                	sd	s2,96(sp)
  800202:	ecce                	sd	s3,88(sp)
  800204:	e8d2                	sd	s4,80(sp)
  800206:	e4d6                	sd	s5,72(sp)
  800208:	e0da                	sd	s6,64(sp)
  80020a:	f862                	sd	s8,48(sp)
  80020c:	fc86                	sd	ra,120(sp)
  80020e:	f8a2                	sd	s0,112(sp)
  800210:	fc5e                	sd	s7,56(sp)
  800212:	f466                	sd	s9,40(sp)
  800214:	f06a                	sd	s10,32(sp)
  800216:	ec6e                	sd	s11,24(sp)
  800218:	892a                	mv	s2,a0
  80021a:	84ae                	mv	s1,a1
  80021c:	8c32                	mv	s8,a2
  80021e:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800220:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  800224:	05500b13          	li	s6,85
  800228:	00000a97          	auipc	s5,0x0
  80022c:	68ca8a93          	addi	s5,s5,1676 # 8008b4 <main+0x29a>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800230:	000c4503          	lbu	a0,0(s8)
  800234:	001c0413          	addi	s0,s8,1
  800238:	01350a63          	beq	a0,s3,80024c <vprintfmt+0x50>
            if (ch == '\0') {
  80023c:	cd0d                	beqz	a0,800276 <vprintfmt+0x7a>
            putch(ch, putdat);
  80023e:	85a6                	mv	a1,s1
  800240:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800242:	00044503          	lbu	a0,0(s0)
  800246:	0405                	addi	s0,s0,1
  800248:	ff351ae3          	bne	a0,s3,80023c <vprintfmt+0x40>
        char padc = ' ';
  80024c:	02000d93          	li	s11,32
        lflag = altflag = 0;
  800250:	4b81                	li	s7,0
  800252:	4601                	li	a2,0
        width = precision = -1;
  800254:	5d7d                	li	s10,-1
  800256:	5cfd                	li	s9,-1
        switch (ch = *(unsigned char *)fmt ++) {
  800258:	00044683          	lbu	a3,0(s0)
  80025c:	00140c13          	addi	s8,s0,1
  800260:	fdd6859b          	addiw	a1,a3,-35
  800264:	0ff5f593          	zext.b	a1,a1
  800268:	02bb6663          	bltu	s6,a1,800294 <vprintfmt+0x98>
  80026c:	058a                	slli	a1,a1,0x2
  80026e:	95d6                	add	a1,a1,s5
  800270:	4198                	lw	a4,0(a1)
  800272:	9756                	add	a4,a4,s5
  800274:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  800276:	70e6                	ld	ra,120(sp)
  800278:	7446                	ld	s0,112(sp)
  80027a:	74a6                	ld	s1,104(sp)
  80027c:	7906                	ld	s2,96(sp)
  80027e:	69e6                	ld	s3,88(sp)
  800280:	6a46                	ld	s4,80(sp)
  800282:	6aa6                	ld	s5,72(sp)
  800284:	6b06                	ld	s6,64(sp)
  800286:	7be2                	ld	s7,56(sp)
  800288:	7c42                	ld	s8,48(sp)
  80028a:	7ca2                	ld	s9,40(sp)
  80028c:	7d02                	ld	s10,32(sp)
  80028e:	6de2                	ld	s11,24(sp)
  800290:	6109                	addi	sp,sp,128
  800292:	8082                	ret
            putch('%', putdat);
  800294:	85a6                	mv	a1,s1
  800296:	02500513          	li	a0,37
  80029a:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  80029c:	fff44703          	lbu	a4,-1(s0)
  8002a0:	02500793          	li	a5,37
  8002a4:	8c22                	mv	s8,s0
  8002a6:	f8f705e3          	beq	a4,a5,800230 <vprintfmt+0x34>
  8002aa:	02500713          	li	a4,37
  8002ae:	ffec4783          	lbu	a5,-2(s8)
  8002b2:	1c7d                	addi	s8,s8,-1
  8002b4:	fee79de3          	bne	a5,a4,8002ae <vprintfmt+0xb2>
  8002b8:	bfa5                	j	800230 <vprintfmt+0x34>
                ch = *fmt;
  8002ba:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  8002be:	4725                	li	a4,9
                precision = precision * 10 + ch - '0';
  8002c0:	fd068d1b          	addiw	s10,a3,-48
                if (ch < '0' || ch > '9') {
  8002c4:	fd07859b          	addiw	a1,a5,-48
                ch = *fmt;
  8002c8:	0007869b          	sext.w	a3,a5
        switch (ch = *(unsigned char *)fmt ++) {
  8002cc:	8462                	mv	s0,s8
                if (ch < '0' || ch > '9') {
  8002ce:	02b76563          	bltu	a4,a1,8002f8 <vprintfmt+0xfc>
  8002d2:	4525                	li	a0,9
                ch = *fmt;
  8002d4:	00144783          	lbu	a5,1(s0)
                precision = precision * 10 + ch - '0';
  8002d8:	002d171b          	slliw	a4,s10,0x2
  8002dc:	01a7073b          	addw	a4,a4,s10
  8002e0:	0017171b          	slliw	a4,a4,0x1
  8002e4:	9f35                	addw	a4,a4,a3
                if (ch < '0' || ch > '9') {
  8002e6:	fd07859b          	addiw	a1,a5,-48
            for (precision = 0; ; ++ fmt) {
  8002ea:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8002ec:	fd070d1b          	addiw	s10,a4,-48
                ch = *fmt;
  8002f0:	0007869b          	sext.w	a3,a5
                if (ch < '0' || ch > '9') {
  8002f4:	feb570e3          	bgeu	a0,a1,8002d4 <vprintfmt+0xd8>
            if (width < 0)
  8002f8:	f60cd0e3          	bgez	s9,800258 <vprintfmt+0x5c>
                width = precision, precision = -1;
  8002fc:	8cea                	mv	s9,s10
  8002fe:	5d7d                	li	s10,-1
  800300:	bfa1                	j	800258 <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  800302:	8db6                	mv	s11,a3
  800304:	8462                	mv	s0,s8
  800306:	bf89                	j	800258 <vprintfmt+0x5c>
  800308:	8462                	mv	s0,s8
            altflag = 1;
  80030a:	4b85                	li	s7,1
            goto reswitch;
  80030c:	b7b1                	j	800258 <vprintfmt+0x5c>
    if (lflag >= 2) {
  80030e:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800310:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800314:	00c7c463          	blt	a5,a2,80031c <vprintfmt+0x120>
    else if (lflag) {
  800318:	1a060163          	beqz	a2,8004ba <vprintfmt+0x2be>
        return va_arg(*ap, unsigned long);
  80031c:	000a3603          	ld	a2,0(s4)
  800320:	46c1                	li	a3,16
  800322:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  800324:	000d879b          	sext.w	a5,s11
  800328:	8766                	mv	a4,s9
  80032a:	85a6                	mv	a1,s1
  80032c:	854a                	mv	a0,s2
  80032e:	e61ff0ef          	jal	80018e <printnum>
            break;
  800332:	bdfd                	j	800230 <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  800334:	000a2503          	lw	a0,0(s4)
  800338:	85a6                	mv	a1,s1
  80033a:	0a21                	addi	s4,s4,8
  80033c:	9902                	jalr	s2
            break;
  80033e:	bdcd                	j	800230 <vprintfmt+0x34>
    if (lflag >= 2) {
  800340:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800342:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800346:	00c7c463          	blt	a5,a2,80034e <vprintfmt+0x152>
    else if (lflag) {
  80034a:	16060363          	beqz	a2,8004b0 <vprintfmt+0x2b4>
        return va_arg(*ap, unsigned long);
  80034e:	000a3603          	ld	a2,0(s4)
  800352:	46a9                	li	a3,10
  800354:	8a3a                	mv	s4,a4
  800356:	b7f9                	j	800324 <vprintfmt+0x128>
            putch('0', putdat);
  800358:	85a6                	mv	a1,s1
  80035a:	03000513          	li	a0,48
  80035e:	9902                	jalr	s2
            putch('x', putdat);
  800360:	85a6                	mv	a1,s1
  800362:	07800513          	li	a0,120
  800366:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800368:	000a3603          	ld	a2,0(s4)
            goto number;
  80036c:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80036e:	0a21                	addi	s4,s4,8
            goto number;
  800370:	bf55                	j	800324 <vprintfmt+0x128>
            putch(ch, putdat);
  800372:	85a6                	mv	a1,s1
  800374:	02500513          	li	a0,37
  800378:	9902                	jalr	s2
            break;
  80037a:	bd5d                	j	800230 <vprintfmt+0x34>
            precision = va_arg(ap, int);
  80037c:	000a2d03          	lw	s10,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  800380:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  800382:	0a21                	addi	s4,s4,8
            goto process_precision;
  800384:	bf95                	j	8002f8 <vprintfmt+0xfc>
    if (lflag >= 2) {
  800386:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800388:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  80038c:	00c7c463          	blt	a5,a2,800394 <vprintfmt+0x198>
    else if (lflag) {
  800390:	10060b63          	beqz	a2,8004a6 <vprintfmt+0x2aa>
        return va_arg(*ap, unsigned long);
  800394:	000a3603          	ld	a2,0(s4)
  800398:	46a1                	li	a3,8
  80039a:	8a3a                	mv	s4,a4
  80039c:	b761                	j	800324 <vprintfmt+0x128>
            if (width < 0)
  80039e:	fffcc793          	not	a5,s9
  8003a2:	97fd                	srai	a5,a5,0x3f
  8003a4:	00fcf7b3          	and	a5,s9,a5
  8003a8:	00078c9b          	sext.w	s9,a5
        switch (ch = *(unsigned char *)fmt ++) {
  8003ac:	8462                	mv	s0,s8
            goto reswitch;
  8003ae:	b56d                	j	800258 <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003b0:	000a3403          	ld	s0,0(s4)
  8003b4:	008a0793          	addi	a5,s4,8
  8003b8:	e43e                	sd	a5,8(sp)
  8003ba:	12040063          	beqz	s0,8004da <vprintfmt+0x2de>
            if (width > 0 && padc != '-') {
  8003be:	0d905963          	blez	s9,800490 <vprintfmt+0x294>
  8003c2:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003c6:	00140a13          	addi	s4,s0,1
            if (width > 0 && padc != '-') {
  8003ca:	12fd9763          	bne	s11,a5,8004f8 <vprintfmt+0x2fc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003ce:	00044783          	lbu	a5,0(s0)
  8003d2:	0007851b          	sext.w	a0,a5
  8003d6:	cb9d                	beqz	a5,80040c <vprintfmt+0x210>
  8003d8:	547d                	li	s0,-1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003da:	05e00d93          	li	s11,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003de:	000d4563          	bltz	s10,8003e8 <vprintfmt+0x1ec>
  8003e2:	3d7d                	addiw	s10,s10,-1
  8003e4:	028d0263          	beq	s10,s0,800408 <vprintfmt+0x20c>
                    putch('?', putdat);
  8003e8:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003ea:	0c0b8d63          	beqz	s7,8004c4 <vprintfmt+0x2c8>
  8003ee:	3781                	addiw	a5,a5,-32
  8003f0:	0cfdfa63          	bgeu	s11,a5,8004c4 <vprintfmt+0x2c8>
                    putch('?', putdat);
  8003f4:	03f00513          	li	a0,63
  8003f8:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003fa:	000a4783          	lbu	a5,0(s4)
  8003fe:	3cfd                	addiw	s9,s9,-1
  800400:	0a05                	addi	s4,s4,1
  800402:	0007851b          	sext.w	a0,a5
  800406:	ffe1                	bnez	a5,8003de <vprintfmt+0x1e2>
            for (; width > 0; width --) {
  800408:	01905963          	blez	s9,80041a <vprintfmt+0x21e>
                putch(' ', putdat);
  80040c:	85a6                	mv	a1,s1
  80040e:	02000513          	li	a0,32
            for (; width > 0; width --) {
  800412:	3cfd                	addiw	s9,s9,-1
                putch(' ', putdat);
  800414:	9902                	jalr	s2
            for (; width > 0; width --) {
  800416:	fe0c9be3          	bnez	s9,80040c <vprintfmt+0x210>
            if ((p = va_arg(ap, char *)) == NULL) {
  80041a:	6a22                	ld	s4,8(sp)
  80041c:	bd11                	j	800230 <vprintfmt+0x34>
    if (lflag >= 2) {
  80041e:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800420:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  800424:	00c7c363          	blt	a5,a2,80042a <vprintfmt+0x22e>
    else if (lflag) {
  800428:	ce25                	beqz	a2,8004a0 <vprintfmt+0x2a4>
        return va_arg(*ap, long);
  80042a:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  80042e:	08044d63          	bltz	s0,8004c8 <vprintfmt+0x2cc>
            num = getint(&ap, lflag);
  800432:	8622                	mv	a2,s0
  800434:	8a5e                	mv	s4,s7
  800436:	46a9                	li	a3,10
  800438:	b5f5                	j	800324 <vprintfmt+0x128>
            if (err < 0) {
  80043a:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80043e:	4661                	li	a2,24
            if (err < 0) {
  800440:	41f7d71b          	sraiw	a4,a5,0x1f
  800444:	8fb9                	xor	a5,a5,a4
  800446:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80044a:	02d64663          	blt	a2,a3,800476 <vprintfmt+0x27a>
  80044e:	00369713          	slli	a4,a3,0x3
  800452:	00000797          	auipc	a5,0x0
  800456:	5be78793          	addi	a5,a5,1470 # 800a10 <error_string>
  80045a:	97ba                	add	a5,a5,a4
  80045c:	639c                	ld	a5,0(a5)
  80045e:	cf81                	beqz	a5,800476 <vprintfmt+0x27a>
                printfmt(putch, putdat, "%s", p);
  800460:	86be                	mv	a3,a5
  800462:	00000617          	auipc	a2,0x0
  800466:	2ce60613          	addi	a2,a2,718 # 800730 <main+0x116>
  80046a:	85a6                	mv	a1,s1
  80046c:	854a                	mv	a0,s2
  80046e:	0e8000ef          	jal	800556 <printfmt>
            err = va_arg(ap, int);
  800472:	0a21                	addi	s4,s4,8
  800474:	bb75                	j	800230 <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  800476:	00000617          	auipc	a2,0x0
  80047a:	2aa60613          	addi	a2,a2,682 # 800720 <main+0x106>
  80047e:	85a6                	mv	a1,s1
  800480:	854a                	mv	a0,s2
  800482:	0d4000ef          	jal	800556 <printfmt>
            err = va_arg(ap, int);
  800486:	0a21                	addi	s4,s4,8
  800488:	b365                	j	800230 <vprintfmt+0x34>
            lflag ++;
  80048a:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  80048c:	8462                	mv	s0,s8
            goto reswitch;
  80048e:	b3e9                	j	800258 <vprintfmt+0x5c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800490:	00044783          	lbu	a5,0(s0)
  800494:	0007851b          	sext.w	a0,a5
  800498:	d3c9                	beqz	a5,80041a <vprintfmt+0x21e>
  80049a:	00140a13          	addi	s4,s0,1
  80049e:	bf2d                	j	8003d8 <vprintfmt+0x1dc>
        return va_arg(*ap, int);
  8004a0:	000a2403          	lw	s0,0(s4)
  8004a4:	b769                	j	80042e <vprintfmt+0x232>
        return va_arg(*ap, unsigned int);
  8004a6:	000a6603          	lwu	a2,0(s4)
  8004aa:	46a1                	li	a3,8
  8004ac:	8a3a                	mv	s4,a4
  8004ae:	bd9d                	j	800324 <vprintfmt+0x128>
  8004b0:	000a6603          	lwu	a2,0(s4)
  8004b4:	46a9                	li	a3,10
  8004b6:	8a3a                	mv	s4,a4
  8004b8:	b5b5                	j	800324 <vprintfmt+0x128>
  8004ba:	000a6603          	lwu	a2,0(s4)
  8004be:	46c1                	li	a3,16
  8004c0:	8a3a                	mv	s4,a4
  8004c2:	b58d                	j	800324 <vprintfmt+0x128>
                    putch(ch, putdat);
  8004c4:	9902                	jalr	s2
  8004c6:	bf15                	j	8003fa <vprintfmt+0x1fe>
                putch('-', putdat);
  8004c8:	85a6                	mv	a1,s1
  8004ca:	02d00513          	li	a0,45
  8004ce:	9902                	jalr	s2
                num = -(long long)num;
  8004d0:	40800633          	neg	a2,s0
  8004d4:	8a5e                	mv	s4,s7
  8004d6:	46a9                	li	a3,10
  8004d8:	b5b1                	j	800324 <vprintfmt+0x128>
            if (width > 0 && padc != '-') {
  8004da:	01905663          	blez	s9,8004e6 <vprintfmt+0x2ea>
  8004de:	02d00793          	li	a5,45
  8004e2:	04fd9263          	bne	s11,a5,800526 <vprintfmt+0x32a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004e6:	02800793          	li	a5,40
  8004ea:	00000a17          	auipc	s4,0x0
  8004ee:	22fa0a13          	addi	s4,s4,559 # 800719 <main+0xff>
  8004f2:	02800513          	li	a0,40
  8004f6:	b5cd                	j	8003d8 <vprintfmt+0x1dc>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004f8:	85ea                	mv	a1,s10
  8004fa:	8522                	mv	a0,s0
  8004fc:	07a000ef          	jal	800576 <strnlen>
  800500:	40ac8cbb          	subw	s9,s9,a0
  800504:	01905963          	blez	s9,800516 <vprintfmt+0x31a>
                    putch(padc, putdat);
  800508:	2d81                	sext.w	s11,s11
  80050a:	85a6                	mv	a1,s1
  80050c:	856e                	mv	a0,s11
                for (width -= strnlen(p, precision); width > 0; width --) {
  80050e:	3cfd                	addiw	s9,s9,-1
                    putch(padc, putdat);
  800510:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  800512:	fe0c9ce3          	bnez	s9,80050a <vprintfmt+0x30e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800516:	00044783          	lbu	a5,0(s0)
  80051a:	0007851b          	sext.w	a0,a5
  80051e:	ea079de3          	bnez	a5,8003d8 <vprintfmt+0x1dc>
            if ((p = va_arg(ap, char *)) == NULL) {
  800522:	6a22                	ld	s4,8(sp)
  800524:	b331                	j	800230 <vprintfmt+0x34>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800526:	85ea                	mv	a1,s10
  800528:	00000517          	auipc	a0,0x0
  80052c:	1f050513          	addi	a0,a0,496 # 800718 <main+0xfe>
  800530:	046000ef          	jal	800576 <strnlen>
  800534:	40ac8cbb          	subw	s9,s9,a0
                p = "(null)";
  800538:	00000417          	auipc	s0,0x0
  80053c:	1e040413          	addi	s0,s0,480 # 800718 <main+0xfe>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800540:	00000a17          	auipc	s4,0x0
  800544:	1d9a0a13          	addi	s4,s4,473 # 800719 <main+0xff>
  800548:	02800793          	li	a5,40
  80054c:	02800513          	li	a0,40
                for (width -= strnlen(p, precision); width > 0; width --) {
  800550:	fb904ce3          	bgtz	s9,800508 <vprintfmt+0x30c>
  800554:	b551                	j	8003d8 <vprintfmt+0x1dc>

0000000000800556 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800556:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  800558:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80055c:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80055e:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800560:	ec06                	sd	ra,24(sp)
  800562:	f83a                	sd	a4,48(sp)
  800564:	fc3e                	sd	a5,56(sp)
  800566:	e0c2                	sd	a6,64(sp)
  800568:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  80056a:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80056c:	c91ff0ef          	jal	8001fc <vprintfmt>
}
  800570:	60e2                	ld	ra,24(sp)
  800572:	6161                	addi	sp,sp,80
  800574:	8082                	ret

0000000000800576 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800576:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  800578:	e589                	bnez	a1,800582 <strnlen+0xc>
  80057a:	a811                	j	80058e <strnlen+0x18>
        cnt ++;
  80057c:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  80057e:	00f58863          	beq	a1,a5,80058e <strnlen+0x18>
  800582:	00f50733          	add	a4,a0,a5
  800586:	00074703          	lbu	a4,0(a4)
  80058a:	fb6d                	bnez	a4,80057c <strnlen+0x6>
  80058c:	85be                	mv	a1,a5
    }
    return cnt;
}
  80058e:	852e                	mv	a0,a1
  800590:	8082                	ret

0000000000800592 <do_yield>:
#include <ulib.h>
#include <stdio.h>

void
do_yield(void) {
  800592:	1141                	addi	sp,sp,-16
  800594:	e406                	sd	ra,8(sp)
    yield();
  800596:	be7ff0ef          	jal	80017c <yield>
    yield();
  80059a:	be3ff0ef          	jal	80017c <yield>
    yield();
  80059e:	bdfff0ef          	jal	80017c <yield>
    yield();
  8005a2:	bdbff0ef          	jal	80017c <yield>
    yield();
  8005a6:	bd7ff0ef          	jal	80017c <yield>
    yield();
}
  8005aa:	60a2                	ld	ra,8(sp)
  8005ac:	0141                	addi	sp,sp,16
    yield();
  8005ae:	b6f9                	j	80017c <yield>

00000000008005b0 <loop>:

int parent, pid1, pid2;

void
loop(void) {
  8005b0:	1141                	addi	sp,sp,-16
    cprintf("child 1.\n");
  8005b2:	00000517          	auipc	a0,0x0
  8005b6:	24650513          	addi	a0,a0,582 # 8007f8 <main+0x1de>
loop(void) {
  8005ba:	e406                	sd	ra,8(sp)
    cprintf("child 1.\n");
  8005bc:	ae5ff0ef          	jal	8000a0 <cprintf>
    while (1);
  8005c0:	a001                	j	8005c0 <loop+0x10>

00000000008005c2 <work>:
}

void
work(void) {
  8005c2:	1141                	addi	sp,sp,-16
    cprintf("child 2.\n");
  8005c4:	00000517          	auipc	a0,0x0
  8005c8:	24450513          	addi	a0,a0,580 # 800808 <main+0x1ee>
work(void) {
  8005cc:	e406                	sd	ra,8(sp)
    cprintf("child 2.\n");
  8005ce:	ad3ff0ef          	jal	8000a0 <cprintf>
    do_yield();
  8005d2:	fc1ff0ef          	jal	800592 <do_yield>
    if (kill(parent) == 0) {
  8005d6:	00001517          	auipc	a0,0x1
  8005da:	a3252503          	lw	a0,-1486(a0) # 801008 <parent>
  8005de:	ba1ff0ef          	jal	80017e <kill>
  8005e2:	e105                	bnez	a0,800602 <work+0x40>
        cprintf("kill parent ok.\n");
  8005e4:	00000517          	auipc	a0,0x0
  8005e8:	23450513          	addi	a0,a0,564 # 800818 <main+0x1fe>
  8005ec:	ab5ff0ef          	jal	8000a0 <cprintf>
        do_yield();
  8005f0:	fa3ff0ef          	jal	800592 <do_yield>
        if (kill(pid1) == 0) {
  8005f4:	00001517          	auipc	a0,0x1
  8005f8:	a1052503          	lw	a0,-1520(a0) # 801004 <pid1>
  8005fc:	b83ff0ef          	jal	80017e <kill>
  800600:	c501                	beqz	a0,800608 <work+0x46>
            cprintf("kill child1 ok.\n");
            exit(0);
        }
    }
    exit(-1);
  800602:	557d                	li	a0,-1
  800604:	b5fff0ef          	jal	800162 <exit>
            cprintf("kill child1 ok.\n");
  800608:	00000517          	auipc	a0,0x0
  80060c:	22850513          	addi	a0,a0,552 # 800830 <main+0x216>
  800610:	a91ff0ef          	jal	8000a0 <cprintf>
            exit(0);
  800614:	4501                	li	a0,0
  800616:	b4dff0ef          	jal	800162 <exit>

000000000080061a <main>:
}

int
main(void) {
  80061a:	1141                	addi	sp,sp,-16
  80061c:	e406                	sd	ra,8(sp)
  80061e:	e022                	sd	s0,0(sp)
    parent = getpid();
  800620:	b61ff0ef          	jal	800180 <getpid>
  800624:	00001797          	auipc	a5,0x1
  800628:	9ea7a223          	sw	a0,-1564(a5) # 801008 <parent>
    if ((pid1 = fork()) == 0) {
  80062c:	00001417          	auipc	s0,0x1
  800630:	9d840413          	addi	s0,s0,-1576 # 801004 <pid1>
  800634:	b45ff0ef          	jal	800178 <fork>
  800638:	c008                	sw	a0,0(s0)
  80063a:	c13d                	beqz	a0,8006a0 <main+0x86>
        loop();
    }

    assert(pid1 > 0);
  80063c:	04a05263          	blez	a0,800680 <main+0x66>

    if ((pid2 = fork()) == 0) {
  800640:	b39ff0ef          	jal	800178 <fork>
  800644:	00001797          	auipc	a5,0x1
  800648:	9aa7ae23          	sw	a0,-1604(a5) # 801000 <pid2>
  80064c:	c93d                	beqz	a0,8006c2 <main+0xa8>
        work();
    }
    if (pid2 > 0) {
  80064e:	04a05b63          	blez	a0,8006a4 <main+0x8a>
        cprintf("wait child 1.\n");
  800652:	00000517          	auipc	a0,0x0
  800656:	22e50513          	addi	a0,a0,558 # 800880 <main+0x266>
  80065a:	a47ff0ef          	jal	8000a0 <cprintf>
        waitpid(pid1, NULL);
  80065e:	4008                	lw	a0,0(s0)
  800660:	4581                	li	a1,0
  800662:	b19ff0ef          	jal	80017a <waitpid>
        panic("waitpid %d returns\n", pid1);
  800666:	4014                	lw	a3,0(s0)
  800668:	00000617          	auipc	a2,0x0
  80066c:	22860613          	addi	a2,a2,552 # 800890 <main+0x276>
  800670:	03400593          	li	a1,52
  800674:	00000517          	auipc	a0,0x0
  800678:	1fc50513          	addi	a0,a0,508 # 800870 <main+0x256>
  80067c:	9abff0ef          	jal	800026 <__panic>
    assert(pid1 > 0);
  800680:	00000697          	auipc	a3,0x0
  800684:	1c868693          	addi	a3,a3,456 # 800848 <main+0x22e>
  800688:	00000617          	auipc	a2,0x0
  80068c:	1d060613          	addi	a2,a2,464 # 800858 <main+0x23e>
  800690:	02c00593          	li	a1,44
  800694:	00000517          	auipc	a0,0x0
  800698:	1dc50513          	addi	a0,a0,476 # 800870 <main+0x256>
  80069c:	98bff0ef          	jal	800026 <__panic>
        loop();
  8006a0:	f11ff0ef          	jal	8005b0 <loop>
    }
    else {
        kill(pid1);
  8006a4:	4008                	lw	a0,0(s0)
  8006a6:	ad9ff0ef          	jal	80017e <kill>
    }
    panic("FAIL: T.T\n");
  8006aa:	00000617          	auipc	a2,0x0
  8006ae:	1fe60613          	addi	a2,a2,510 # 8008a8 <main+0x28e>
  8006b2:	03900593          	li	a1,57
  8006b6:	00000517          	auipc	a0,0x0
  8006ba:	1ba50513          	addi	a0,a0,442 # 800870 <main+0x256>
  8006be:	969ff0ef          	jal	800026 <__panic>
        work();
  8006c2:	f01ff0ef          	jal	8005c2 <work>
