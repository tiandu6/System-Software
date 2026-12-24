
obj/__user_exit.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	13c000ef          	jal	80015c <umain>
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
  800038:	64c50513          	addi	a0,a0,1612 # 800680 <main+0x114>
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
  800058:	64c50513          	addi	a0,a0,1612 # 8006a0 <main+0x134>
  80005c:	044000ef          	jal	8000a0 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  800060:	5559                	li	a0,-10
  800062:	0d8000ef          	jal	80013a <exit>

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
  80006e:	0b8000ef          	jal	800126 <sys_putc>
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
  800094:	142000ef          	jal	8001d6 <vprintfmt>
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
  8000c8:	10e000ef          	jal	8001d6 <vprintfmt>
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

0000000000800126 <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}

int
sys_putc(int64_t c) {
  800126:	85aa                	mv	a1,a0
    register uint64_t a2 asm("a2") = arg2;
  800128:	4601                	li	a2,0
    register uint64_t a0 asm("a0") = num;
  80012a:	4579                	li	a0,30
    register uint64_t a3 asm("a3") = arg3;
  80012c:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  80012e:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  800130:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  800132:	00000073          	ecall
    return syscall(SYS_putc, c, 0, 0, 0, 0);
}
  800136:	2501                	sext.w	a0,a0
  800138:	8082                	ret

000000000080013a <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  80013a:	1141                	addi	sp,sp,-16
  80013c:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  80013e:	f97ff0ef          	jal	8000d4 <sys_exit>
    cprintf("BUG: exit failed.\n");
  800142:	00000517          	auipc	a0,0x0
  800146:	56650513          	addi	a0,a0,1382 # 8006a8 <main+0x13c>
  80014a:	f57ff0ef          	jal	8000a0 <cprintf>
    while (1);
  80014e:	a001                	j	80014e <exit+0x14>

0000000000800150 <fork>:
}

int
fork(void) {
    return sys_fork();
  800150:	bf61                	j	8000e8 <sys_fork>

0000000000800152 <wait>:
}

int
wait(void) {
    return sys_wait(0, NULL);
  800152:	4581                	li	a1,0
  800154:	4501                	li	a0,0
  800156:	b75d                	j	8000fc <sys_wait>

0000000000800158 <waitpid>:
}

int
waitpid(int pid, int *store) {
    return sys_wait(pid, store);
  800158:	b755                	j	8000fc <sys_wait>

000000000080015a <yield>:
}

void
yield(void) {
    sys_yield();
  80015a:	bf65                	j	800112 <sys_yield>

000000000080015c <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  80015c:	1141                	addi	sp,sp,-16
  80015e:	e406                	sd	ra,8(sp)
    int ret = main();
  800160:	40c000ef          	jal	80056c <main>
    exit(ret);
  800164:	fd7ff0ef          	jal	80013a <exit>

0000000000800168 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800168:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80016c:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  80016e:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800172:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  800174:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800178:	f022                	sd	s0,32(sp)
  80017a:	ec26                	sd	s1,24(sp)
  80017c:	e84a                	sd	s2,16(sp)
  80017e:	f406                	sd	ra,40(sp)
  800180:	84aa                	mv	s1,a0
  800182:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  800184:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  800188:	2a01                	sext.w	s4,s4
    if (num >= base) {
  80018a:	05067063          	bgeu	a2,a6,8001ca <printnum+0x62>
  80018e:	e44e                	sd	s3,8(sp)
  800190:	89be                	mv	s3,a5
        while (-- width > 0)
  800192:	4785                	li	a5,1
  800194:	00e7d763          	bge	a5,a4,8001a2 <printnum+0x3a>
            putch(padc, putdat);
  800198:	85ca                	mv	a1,s2
  80019a:	854e                	mv	a0,s3
        while (-- width > 0)
  80019c:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  80019e:	9482                	jalr	s1
        while (-- width > 0)
  8001a0:	fc65                	bnez	s0,800198 <printnum+0x30>
  8001a2:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8001a4:	1a02                	slli	s4,s4,0x20
  8001a6:	020a5a13          	srli	s4,s4,0x20
  8001aa:	00000797          	auipc	a5,0x0
  8001ae:	51678793          	addi	a5,a5,1302 # 8006c0 <main+0x154>
  8001b2:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8001b4:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001b6:	0007c503          	lbu	a0,0(a5)
}
  8001ba:	70a2                	ld	ra,40(sp)
  8001bc:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001be:	85ca                	mv	a1,s2
  8001c0:	87a6                	mv	a5,s1
}
  8001c2:	6942                	ld	s2,16(sp)
  8001c4:	64e2                	ld	s1,24(sp)
  8001c6:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8001c8:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8001ca:	03065633          	divu	a2,a2,a6
  8001ce:	8722                	mv	a4,s0
  8001d0:	f99ff0ef          	jal	800168 <printnum>
  8001d4:	bfc1                	j	8001a4 <printnum+0x3c>

00000000008001d6 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8001d6:	7119                	addi	sp,sp,-128
  8001d8:	f4a6                	sd	s1,104(sp)
  8001da:	f0ca                	sd	s2,96(sp)
  8001dc:	ecce                	sd	s3,88(sp)
  8001de:	e8d2                	sd	s4,80(sp)
  8001e0:	e4d6                	sd	s5,72(sp)
  8001e2:	e0da                	sd	s6,64(sp)
  8001e4:	f862                	sd	s8,48(sp)
  8001e6:	fc86                	sd	ra,120(sp)
  8001e8:	f8a2                	sd	s0,112(sp)
  8001ea:	fc5e                	sd	s7,56(sp)
  8001ec:	f466                	sd	s9,40(sp)
  8001ee:	f06a                	sd	s10,32(sp)
  8001f0:	ec6e                	sd	s11,24(sp)
  8001f2:	892a                	mv	s2,a0
  8001f4:	84ae                	mv	s1,a1
  8001f6:	8c32                	mv	s8,a2
  8001f8:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001fa:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  8001fe:	05500b13          	li	s6,85
  800202:	00000a97          	auipc	s5,0x0
  800206:	6e2a8a93          	addi	s5,s5,1762 # 8008e4 <main+0x378>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80020a:	000c4503          	lbu	a0,0(s8)
  80020e:	001c0413          	addi	s0,s8,1
  800212:	01350a63          	beq	a0,s3,800226 <vprintfmt+0x50>
            if (ch == '\0') {
  800216:	cd0d                	beqz	a0,800250 <vprintfmt+0x7a>
            putch(ch, putdat);
  800218:	85a6                	mv	a1,s1
  80021a:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80021c:	00044503          	lbu	a0,0(s0)
  800220:	0405                	addi	s0,s0,1
  800222:	ff351ae3          	bne	a0,s3,800216 <vprintfmt+0x40>
        char padc = ' ';
  800226:	02000d93          	li	s11,32
        lflag = altflag = 0;
  80022a:	4b81                	li	s7,0
  80022c:	4601                	li	a2,0
        width = precision = -1;
  80022e:	5d7d                	li	s10,-1
  800230:	5cfd                	li	s9,-1
        switch (ch = *(unsigned char *)fmt ++) {
  800232:	00044683          	lbu	a3,0(s0)
  800236:	00140c13          	addi	s8,s0,1
  80023a:	fdd6859b          	addiw	a1,a3,-35
  80023e:	0ff5f593          	zext.b	a1,a1
  800242:	02bb6663          	bltu	s6,a1,80026e <vprintfmt+0x98>
  800246:	058a                	slli	a1,a1,0x2
  800248:	95d6                	add	a1,a1,s5
  80024a:	4198                	lw	a4,0(a1)
  80024c:	9756                	add	a4,a4,s5
  80024e:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  800250:	70e6                	ld	ra,120(sp)
  800252:	7446                	ld	s0,112(sp)
  800254:	74a6                	ld	s1,104(sp)
  800256:	7906                	ld	s2,96(sp)
  800258:	69e6                	ld	s3,88(sp)
  80025a:	6a46                	ld	s4,80(sp)
  80025c:	6aa6                	ld	s5,72(sp)
  80025e:	6b06                	ld	s6,64(sp)
  800260:	7be2                	ld	s7,56(sp)
  800262:	7c42                	ld	s8,48(sp)
  800264:	7ca2                	ld	s9,40(sp)
  800266:	7d02                	ld	s10,32(sp)
  800268:	6de2                	ld	s11,24(sp)
  80026a:	6109                	addi	sp,sp,128
  80026c:	8082                	ret
            putch('%', putdat);
  80026e:	85a6                	mv	a1,s1
  800270:	02500513          	li	a0,37
  800274:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  800276:	fff44703          	lbu	a4,-1(s0)
  80027a:	02500793          	li	a5,37
  80027e:	8c22                	mv	s8,s0
  800280:	f8f705e3          	beq	a4,a5,80020a <vprintfmt+0x34>
  800284:	02500713          	li	a4,37
  800288:	ffec4783          	lbu	a5,-2(s8)
  80028c:	1c7d                	addi	s8,s8,-1
  80028e:	fee79de3          	bne	a5,a4,800288 <vprintfmt+0xb2>
  800292:	bfa5                	j	80020a <vprintfmt+0x34>
                ch = *fmt;
  800294:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  800298:	4725                	li	a4,9
                precision = precision * 10 + ch - '0';
  80029a:	fd068d1b          	addiw	s10,a3,-48
                if (ch < '0' || ch > '9') {
  80029e:	fd07859b          	addiw	a1,a5,-48
                ch = *fmt;
  8002a2:	0007869b          	sext.w	a3,a5
        switch (ch = *(unsigned char *)fmt ++) {
  8002a6:	8462                	mv	s0,s8
                if (ch < '0' || ch > '9') {
  8002a8:	02b76563          	bltu	a4,a1,8002d2 <vprintfmt+0xfc>
  8002ac:	4525                	li	a0,9
                ch = *fmt;
  8002ae:	00144783          	lbu	a5,1(s0)
                precision = precision * 10 + ch - '0';
  8002b2:	002d171b          	slliw	a4,s10,0x2
  8002b6:	01a7073b          	addw	a4,a4,s10
  8002ba:	0017171b          	slliw	a4,a4,0x1
  8002be:	9f35                	addw	a4,a4,a3
                if (ch < '0' || ch > '9') {
  8002c0:	fd07859b          	addiw	a1,a5,-48
            for (precision = 0; ; ++ fmt) {
  8002c4:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8002c6:	fd070d1b          	addiw	s10,a4,-48
                ch = *fmt;
  8002ca:	0007869b          	sext.w	a3,a5
                if (ch < '0' || ch > '9') {
  8002ce:	feb570e3          	bgeu	a0,a1,8002ae <vprintfmt+0xd8>
            if (width < 0)
  8002d2:	f60cd0e3          	bgez	s9,800232 <vprintfmt+0x5c>
                width = precision, precision = -1;
  8002d6:	8cea                	mv	s9,s10
  8002d8:	5d7d                	li	s10,-1
  8002da:	bfa1                	j	800232 <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  8002dc:	8db6                	mv	s11,a3
  8002de:	8462                	mv	s0,s8
  8002e0:	bf89                	j	800232 <vprintfmt+0x5c>
  8002e2:	8462                	mv	s0,s8
            altflag = 1;
  8002e4:	4b85                	li	s7,1
            goto reswitch;
  8002e6:	b7b1                	j	800232 <vprintfmt+0x5c>
    if (lflag >= 2) {
  8002e8:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002ea:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002ee:	00c7c463          	blt	a5,a2,8002f6 <vprintfmt+0x120>
    else if (lflag) {
  8002f2:	1a060163          	beqz	a2,800494 <vprintfmt+0x2be>
        return va_arg(*ap, unsigned long);
  8002f6:	000a3603          	ld	a2,0(s4)
  8002fa:	46c1                	li	a3,16
  8002fc:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  8002fe:	000d879b          	sext.w	a5,s11
  800302:	8766                	mv	a4,s9
  800304:	85a6                	mv	a1,s1
  800306:	854a                	mv	a0,s2
  800308:	e61ff0ef          	jal	800168 <printnum>
            break;
  80030c:	bdfd                	j	80020a <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  80030e:	000a2503          	lw	a0,0(s4)
  800312:	85a6                	mv	a1,s1
  800314:	0a21                	addi	s4,s4,8
  800316:	9902                	jalr	s2
            break;
  800318:	bdcd                	j	80020a <vprintfmt+0x34>
    if (lflag >= 2) {
  80031a:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80031c:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800320:	00c7c463          	blt	a5,a2,800328 <vprintfmt+0x152>
    else if (lflag) {
  800324:	16060363          	beqz	a2,80048a <vprintfmt+0x2b4>
        return va_arg(*ap, unsigned long);
  800328:	000a3603          	ld	a2,0(s4)
  80032c:	46a9                	li	a3,10
  80032e:	8a3a                	mv	s4,a4
  800330:	b7f9                	j	8002fe <vprintfmt+0x128>
            putch('0', putdat);
  800332:	85a6                	mv	a1,s1
  800334:	03000513          	li	a0,48
  800338:	9902                	jalr	s2
            putch('x', putdat);
  80033a:	85a6                	mv	a1,s1
  80033c:	07800513          	li	a0,120
  800340:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800342:	000a3603          	ld	a2,0(s4)
            goto number;
  800346:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800348:	0a21                	addi	s4,s4,8
            goto number;
  80034a:	bf55                	j	8002fe <vprintfmt+0x128>
            putch(ch, putdat);
  80034c:	85a6                	mv	a1,s1
  80034e:	02500513          	li	a0,37
  800352:	9902                	jalr	s2
            break;
  800354:	bd5d                	j	80020a <vprintfmt+0x34>
            precision = va_arg(ap, int);
  800356:	000a2d03          	lw	s10,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  80035a:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  80035c:	0a21                	addi	s4,s4,8
            goto process_precision;
  80035e:	bf95                	j	8002d2 <vprintfmt+0xfc>
    if (lflag >= 2) {
  800360:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800362:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800366:	00c7c463          	blt	a5,a2,80036e <vprintfmt+0x198>
    else if (lflag) {
  80036a:	10060b63          	beqz	a2,800480 <vprintfmt+0x2aa>
        return va_arg(*ap, unsigned long);
  80036e:	000a3603          	ld	a2,0(s4)
  800372:	46a1                	li	a3,8
  800374:	8a3a                	mv	s4,a4
  800376:	b761                	j	8002fe <vprintfmt+0x128>
            if (width < 0)
  800378:	fffcc793          	not	a5,s9
  80037c:	97fd                	srai	a5,a5,0x3f
  80037e:	00fcf7b3          	and	a5,s9,a5
  800382:	00078c9b          	sext.w	s9,a5
        switch (ch = *(unsigned char *)fmt ++) {
  800386:	8462                	mv	s0,s8
            goto reswitch;
  800388:	b56d                	j	800232 <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  80038a:	000a3403          	ld	s0,0(s4)
  80038e:	008a0793          	addi	a5,s4,8
  800392:	e43e                	sd	a5,8(sp)
  800394:	12040063          	beqz	s0,8004b4 <vprintfmt+0x2de>
            if (width > 0 && padc != '-') {
  800398:	0d905963          	blez	s9,80046a <vprintfmt+0x294>
  80039c:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003a0:	00140a13          	addi	s4,s0,1
            if (width > 0 && padc != '-') {
  8003a4:	12fd9763          	bne	s11,a5,8004d2 <vprintfmt+0x2fc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003a8:	00044783          	lbu	a5,0(s0)
  8003ac:	0007851b          	sext.w	a0,a5
  8003b0:	cb9d                	beqz	a5,8003e6 <vprintfmt+0x210>
  8003b2:	547d                	li	s0,-1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003b4:	05e00d93          	li	s11,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003b8:	000d4563          	bltz	s10,8003c2 <vprintfmt+0x1ec>
  8003bc:	3d7d                	addiw	s10,s10,-1
  8003be:	028d0263          	beq	s10,s0,8003e2 <vprintfmt+0x20c>
                    putch('?', putdat);
  8003c2:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003c4:	0c0b8d63          	beqz	s7,80049e <vprintfmt+0x2c8>
  8003c8:	3781                	addiw	a5,a5,-32
  8003ca:	0cfdfa63          	bgeu	s11,a5,80049e <vprintfmt+0x2c8>
                    putch('?', putdat);
  8003ce:	03f00513          	li	a0,63
  8003d2:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003d4:	000a4783          	lbu	a5,0(s4)
  8003d8:	3cfd                	addiw	s9,s9,-1
  8003da:	0a05                	addi	s4,s4,1
  8003dc:	0007851b          	sext.w	a0,a5
  8003e0:	ffe1                	bnez	a5,8003b8 <vprintfmt+0x1e2>
            for (; width > 0; width --) {
  8003e2:	01905963          	blez	s9,8003f4 <vprintfmt+0x21e>
                putch(' ', putdat);
  8003e6:	85a6                	mv	a1,s1
  8003e8:	02000513          	li	a0,32
            for (; width > 0; width --) {
  8003ec:	3cfd                	addiw	s9,s9,-1
                putch(' ', putdat);
  8003ee:	9902                	jalr	s2
            for (; width > 0; width --) {
  8003f0:	fe0c9be3          	bnez	s9,8003e6 <vprintfmt+0x210>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003f4:	6a22                	ld	s4,8(sp)
  8003f6:	bd11                	j	80020a <vprintfmt+0x34>
    if (lflag >= 2) {
  8003f8:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8003fa:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  8003fe:	00c7c363          	blt	a5,a2,800404 <vprintfmt+0x22e>
    else if (lflag) {
  800402:	ce25                	beqz	a2,80047a <vprintfmt+0x2a4>
        return va_arg(*ap, long);
  800404:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800408:	08044d63          	bltz	s0,8004a2 <vprintfmt+0x2cc>
            num = getint(&ap, lflag);
  80040c:	8622                	mv	a2,s0
  80040e:	8a5e                	mv	s4,s7
  800410:	46a9                	li	a3,10
  800412:	b5f5                	j	8002fe <vprintfmt+0x128>
            if (err < 0) {
  800414:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800418:	4661                	li	a2,24
            if (err < 0) {
  80041a:	41f7d71b          	sraiw	a4,a5,0x1f
  80041e:	8fb9                	xor	a5,a5,a4
  800420:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800424:	02d64663          	blt	a2,a3,800450 <vprintfmt+0x27a>
  800428:	00369713          	slli	a4,a3,0x3
  80042c:	00000797          	auipc	a5,0x0
  800430:	61478793          	addi	a5,a5,1556 # 800a40 <error_string>
  800434:	97ba                	add	a5,a5,a4
  800436:	639c                	ld	a5,0(a5)
  800438:	cf81                	beqz	a5,800450 <vprintfmt+0x27a>
                printfmt(putch, putdat, "%s", p);
  80043a:	86be                	mv	a3,a5
  80043c:	00000617          	auipc	a2,0x0
  800440:	2b460613          	addi	a2,a2,692 # 8006f0 <main+0x184>
  800444:	85a6                	mv	a1,s1
  800446:	854a                	mv	a0,s2
  800448:	0e8000ef          	jal	800530 <printfmt>
            err = va_arg(ap, int);
  80044c:	0a21                	addi	s4,s4,8
  80044e:	bb75                	j	80020a <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  800450:	00000617          	auipc	a2,0x0
  800454:	29060613          	addi	a2,a2,656 # 8006e0 <main+0x174>
  800458:	85a6                	mv	a1,s1
  80045a:	854a                	mv	a0,s2
  80045c:	0d4000ef          	jal	800530 <printfmt>
            err = va_arg(ap, int);
  800460:	0a21                	addi	s4,s4,8
  800462:	b365                	j	80020a <vprintfmt+0x34>
            lflag ++;
  800464:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  800466:	8462                	mv	s0,s8
            goto reswitch;
  800468:	b3e9                	j	800232 <vprintfmt+0x5c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80046a:	00044783          	lbu	a5,0(s0)
  80046e:	0007851b          	sext.w	a0,a5
  800472:	d3c9                	beqz	a5,8003f4 <vprintfmt+0x21e>
  800474:	00140a13          	addi	s4,s0,1
  800478:	bf2d                	j	8003b2 <vprintfmt+0x1dc>
        return va_arg(*ap, int);
  80047a:	000a2403          	lw	s0,0(s4)
  80047e:	b769                	j	800408 <vprintfmt+0x232>
        return va_arg(*ap, unsigned int);
  800480:	000a6603          	lwu	a2,0(s4)
  800484:	46a1                	li	a3,8
  800486:	8a3a                	mv	s4,a4
  800488:	bd9d                	j	8002fe <vprintfmt+0x128>
  80048a:	000a6603          	lwu	a2,0(s4)
  80048e:	46a9                	li	a3,10
  800490:	8a3a                	mv	s4,a4
  800492:	b5b5                	j	8002fe <vprintfmt+0x128>
  800494:	000a6603          	lwu	a2,0(s4)
  800498:	46c1                	li	a3,16
  80049a:	8a3a                	mv	s4,a4
  80049c:	b58d                	j	8002fe <vprintfmt+0x128>
                    putch(ch, putdat);
  80049e:	9902                	jalr	s2
  8004a0:	bf15                	j	8003d4 <vprintfmt+0x1fe>
                putch('-', putdat);
  8004a2:	85a6                	mv	a1,s1
  8004a4:	02d00513          	li	a0,45
  8004a8:	9902                	jalr	s2
                num = -(long long)num;
  8004aa:	40800633          	neg	a2,s0
  8004ae:	8a5e                	mv	s4,s7
  8004b0:	46a9                	li	a3,10
  8004b2:	b5b1                	j	8002fe <vprintfmt+0x128>
            if (width > 0 && padc != '-') {
  8004b4:	01905663          	blez	s9,8004c0 <vprintfmt+0x2ea>
  8004b8:	02d00793          	li	a5,45
  8004bc:	04fd9263          	bne	s11,a5,800500 <vprintfmt+0x32a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004c0:	02800793          	li	a5,40
  8004c4:	00000a17          	auipc	s4,0x0
  8004c8:	215a0a13          	addi	s4,s4,533 # 8006d9 <main+0x16d>
  8004cc:	02800513          	li	a0,40
  8004d0:	b5cd                	j	8003b2 <vprintfmt+0x1dc>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004d2:	85ea                	mv	a1,s10
  8004d4:	8522                	mv	a0,s0
  8004d6:	07a000ef          	jal	800550 <strnlen>
  8004da:	40ac8cbb          	subw	s9,s9,a0
  8004de:	01905963          	blez	s9,8004f0 <vprintfmt+0x31a>
                    putch(padc, putdat);
  8004e2:	2d81                	sext.w	s11,s11
  8004e4:	85a6                	mv	a1,s1
  8004e6:	856e                	mv	a0,s11
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004e8:	3cfd                	addiw	s9,s9,-1
                    putch(padc, putdat);
  8004ea:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004ec:	fe0c9ce3          	bnez	s9,8004e4 <vprintfmt+0x30e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004f0:	00044783          	lbu	a5,0(s0)
  8004f4:	0007851b          	sext.w	a0,a5
  8004f8:	ea079de3          	bnez	a5,8003b2 <vprintfmt+0x1dc>
            if ((p = va_arg(ap, char *)) == NULL) {
  8004fc:	6a22                	ld	s4,8(sp)
  8004fe:	b331                	j	80020a <vprintfmt+0x34>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800500:	85ea                	mv	a1,s10
  800502:	00000517          	auipc	a0,0x0
  800506:	1d650513          	addi	a0,a0,470 # 8006d8 <main+0x16c>
  80050a:	046000ef          	jal	800550 <strnlen>
  80050e:	40ac8cbb          	subw	s9,s9,a0
                p = "(null)";
  800512:	00000417          	auipc	s0,0x0
  800516:	1c640413          	addi	s0,s0,454 # 8006d8 <main+0x16c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80051a:	00000a17          	auipc	s4,0x0
  80051e:	1bfa0a13          	addi	s4,s4,447 # 8006d9 <main+0x16d>
  800522:	02800793          	li	a5,40
  800526:	02800513          	li	a0,40
                for (width -= strnlen(p, precision); width > 0; width --) {
  80052a:	fb904ce3          	bgtz	s9,8004e2 <vprintfmt+0x30c>
  80052e:	b551                	j	8003b2 <vprintfmt+0x1dc>

0000000000800530 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800530:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  800532:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800536:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800538:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80053a:	ec06                	sd	ra,24(sp)
  80053c:	f83a                	sd	a4,48(sp)
  80053e:	fc3e                	sd	a5,56(sp)
  800540:	e0c2                	sd	a6,64(sp)
  800542:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  800544:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800546:	c91ff0ef          	jal	8001d6 <vprintfmt>
}
  80054a:	60e2                	ld	ra,24(sp)
  80054c:	6161                	addi	sp,sp,80
  80054e:	8082                	ret

0000000000800550 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800550:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  800552:	e589                	bnez	a1,80055c <strnlen+0xc>
  800554:	a811                	j	800568 <strnlen+0x18>
        cnt ++;
  800556:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800558:	00f58863          	beq	a1,a5,800568 <strnlen+0x18>
  80055c:	00f50733          	add	a4,a0,a5
  800560:	00074703          	lbu	a4,0(a4)
  800564:	fb6d                	bnez	a4,800556 <strnlen+0x6>
  800566:	85be                	mv	a1,a5
    }
    return cnt;
}
  800568:	852e                	mv	a0,a1
  80056a:	8082                	ret

000000000080056c <main>:
#include <ulib.h>

int magic = -0x10384;

int
main(void) {
  80056c:	1101                	addi	sp,sp,-32
    int pid, code;
    cprintf("I am the parent. Forking the child...\n");
  80056e:	00000517          	auipc	a0,0x0
  800572:	24a50513          	addi	a0,a0,586 # 8007b8 <main+0x24c>
main(void) {
  800576:	ec06                	sd	ra,24(sp)
  800578:	e822                	sd	s0,16(sp)
    cprintf("I am the parent. Forking the child...\n");
  80057a:	b27ff0ef          	jal	8000a0 <cprintf>
    if ((pid = fork()) == 0) {
  80057e:	bd3ff0ef          	jal	800150 <fork>
  800582:	c561                	beqz	a0,80064a <main+0xde>
  800584:	842a                	mv	s0,a0
        yield();
        yield();
        exit(magic);
    }
    else {
        cprintf("I am parent, fork a child pid %d\n",pid);
  800586:	85aa                	mv	a1,a0
  800588:	00000517          	auipc	a0,0x0
  80058c:	27050513          	addi	a0,a0,624 # 8007f8 <main+0x28c>
  800590:	b11ff0ef          	jal	8000a0 <cprintf>
    }
    assert(pid > 0);
  800594:	08805c63          	blez	s0,80062c <main+0xc0>
    cprintf("I am the parent, waiting now..\n");
  800598:	00000517          	auipc	a0,0x0
  80059c:	2b850513          	addi	a0,a0,696 # 800850 <main+0x2e4>
  8005a0:	b01ff0ef          	jal	8000a0 <cprintf>

    assert(waitpid(pid, &code) == 0 && code == magic);
  8005a4:	006c                	addi	a1,sp,12
  8005a6:	8522                	mv	a0,s0
  8005a8:	bb1ff0ef          	jal	800158 <waitpid>
  8005ac:	e131                	bnez	a0,8005f0 <main+0x84>
  8005ae:	4732                	lw	a4,12(sp)
  8005b0:	00001797          	auipc	a5,0x1
  8005b4:	a507a783          	lw	a5,-1456(a5) # 801000 <magic>
  8005b8:	02f71c63          	bne	a4,a5,8005f0 <main+0x84>
    assert(waitpid(pid, &code) != 0 && wait() != 0);
  8005bc:	006c                	addi	a1,sp,12
  8005be:	8522                	mv	a0,s0
  8005c0:	b99ff0ef          	jal	800158 <waitpid>
  8005c4:	c529                	beqz	a0,80060e <main+0xa2>
  8005c6:	b8dff0ef          	jal	800152 <wait>
  8005ca:	c131                	beqz	a0,80060e <main+0xa2>
    cprintf("waitpid %d ok.\n", pid);
  8005cc:	85a2                	mv	a1,s0
  8005ce:	00000517          	auipc	a0,0x0
  8005d2:	2fa50513          	addi	a0,a0,762 # 8008c8 <main+0x35c>
  8005d6:	acbff0ef          	jal	8000a0 <cprintf>

    cprintf("exit pass.\n");
  8005da:	00000517          	auipc	a0,0x0
  8005de:	2fe50513          	addi	a0,a0,766 # 8008d8 <main+0x36c>
  8005e2:	abfff0ef          	jal	8000a0 <cprintf>
    return 0;
}
  8005e6:	60e2                	ld	ra,24(sp)
  8005e8:	6442                	ld	s0,16(sp)
  8005ea:	4501                	li	a0,0
  8005ec:	6105                	addi	sp,sp,32
  8005ee:	8082                	ret
    assert(waitpid(pid, &code) == 0 && code == magic);
  8005f0:	00000697          	auipc	a3,0x0
  8005f4:	28068693          	addi	a3,a3,640 # 800870 <main+0x304>
  8005f8:	00000617          	auipc	a2,0x0
  8005fc:	23060613          	addi	a2,a2,560 # 800828 <main+0x2bc>
  800600:	45ed                	li	a1,27
  800602:	00000517          	auipc	a0,0x0
  800606:	23e50513          	addi	a0,a0,574 # 800840 <main+0x2d4>
  80060a:	a1dff0ef          	jal	800026 <__panic>
    assert(waitpid(pid, &code) != 0 && wait() != 0);
  80060e:	00000697          	auipc	a3,0x0
  800612:	29268693          	addi	a3,a3,658 # 8008a0 <main+0x334>
  800616:	00000617          	auipc	a2,0x0
  80061a:	21260613          	addi	a2,a2,530 # 800828 <main+0x2bc>
  80061e:	45f1                	li	a1,28
  800620:	00000517          	auipc	a0,0x0
  800624:	22050513          	addi	a0,a0,544 # 800840 <main+0x2d4>
  800628:	9ffff0ef          	jal	800026 <__panic>
    assert(pid > 0);
  80062c:	00000697          	auipc	a3,0x0
  800630:	1f468693          	addi	a3,a3,500 # 800820 <main+0x2b4>
  800634:	00000617          	auipc	a2,0x0
  800638:	1f460613          	addi	a2,a2,500 # 800828 <main+0x2bc>
  80063c:	45e1                	li	a1,24
  80063e:	00000517          	auipc	a0,0x0
  800642:	20250513          	addi	a0,a0,514 # 800840 <main+0x2d4>
  800646:	9e1ff0ef          	jal	800026 <__panic>
        cprintf("I am the child.\n");
  80064a:	00000517          	auipc	a0,0x0
  80064e:	19650513          	addi	a0,a0,406 # 8007e0 <main+0x274>
  800652:	a4fff0ef          	jal	8000a0 <cprintf>
        yield();
  800656:	b05ff0ef          	jal	80015a <yield>
        yield();
  80065a:	b01ff0ef          	jal	80015a <yield>
        yield();
  80065e:	afdff0ef          	jal	80015a <yield>
        yield();
  800662:	af9ff0ef          	jal	80015a <yield>
        yield();
  800666:	af5ff0ef          	jal	80015a <yield>
        yield();
  80066a:	af1ff0ef          	jal	80015a <yield>
        yield();
  80066e:	aedff0ef          	jal	80015a <yield>
        exit(magic);
  800672:	00001517          	auipc	a0,0x1
  800676:	98e52503          	lw	a0,-1650(a0) # 801000 <magic>
  80067a:	ac1ff0ef          	jal	80013a <exit>
