
obj/__user_yield.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	0be000ef          	jal	8000de <umain>
1:  j 1b
  800024:	a001                	j	800024 <_start+0x4>

0000000000800026 <cputch>:
/* *
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt) {
  800026:	1141                	addi	sp,sp,-16
  800028:	e022                	sd	s0,0(sp)
  80002a:	e406                	sd	ra,8(sp)
  80002c:	842e                	mv	s0,a1
    sys_putc(c);
  80002e:	082000ef          	jal	8000b0 <sys_putc>
    (*cnt) ++;
  800032:	401c                	lw	a5,0(s0)
}
  800034:	60a2                	ld	ra,8(sp)
    (*cnt) ++;
  800036:	2785                	addiw	a5,a5,1
  800038:	c01c                	sw	a5,0(s0)
}
  80003a:	6402                	ld	s0,0(sp)
  80003c:	0141                	addi	sp,sp,16
  80003e:	8082                	ret

0000000000800040 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int
cprintf(const char *fmt, ...) {
  800040:	711d                	addi	sp,sp,-96
    va_list ap;

    va_start(ap, fmt);
  800042:	02810313          	addi	t1,sp,40
cprintf(const char *fmt, ...) {
  800046:	f42e                	sd	a1,40(sp)
  800048:	f832                	sd	a2,48(sp)
  80004a:	fc36                	sd	a3,56(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  80004c:	862a                	mv	a2,a0
  80004e:	004c                	addi	a1,sp,4
  800050:	00000517          	auipc	a0,0x0
  800054:	fd650513          	addi	a0,a0,-42 # 800026 <cputch>
  800058:	869a                	mv	a3,t1
cprintf(const char *fmt, ...) {
  80005a:	ec06                	sd	ra,24(sp)
  80005c:	e0ba                	sd	a4,64(sp)
  80005e:	e4be                	sd	a5,72(sp)
  800060:	e8c2                	sd	a6,80(sp)
  800062:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
  800064:	e41a                	sd	t1,8(sp)
    int cnt = 0;
  800066:	c202                	sw	zero,4(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
  800068:	0f0000ef          	jal	800158 <vprintfmt>
    int cnt = vcprintf(fmt, ap);
    va_end(ap);

    return cnt;
}
  80006c:	60e2                	ld	ra,24(sp)
  80006e:	4512                	lw	a0,4(sp)
  800070:	6125                	addi	sp,sp,96
  800072:	8082                	ret

0000000000800074 <sys_exit>:
                 "r"(a4), "r"(a5) : "memory");
    return (int)a0;
}

int
sys_exit(int64_t error_code) {
  800074:	85aa                	mv	a1,a0
    register uint64_t a2 asm("a2") = arg2;
  800076:	4601                	li	a2,0
    register uint64_t a0 asm("a0") = num;
  800078:	4505                	li	a0,1
    register uint64_t a3 asm("a3") = arg3;
  80007a:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  80007c:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  80007e:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  800080:	00000073          	ecall
    return syscall(SYS_exit, error_code, 0, 0, 0, 0);
}
  800084:	2501                	sext.w	a0,a0
  800086:	8082                	ret

0000000000800088 <sys_yield>:
    register uint64_t a0 asm("a0") = num;
  800088:	4529                	li	a0,10
    register uint64_t a1 asm("a1") = arg1;
  80008a:	4581                	li	a1,0
    register uint64_t a2 asm("a2") = arg2;
  80008c:	4601                	li	a2,0
    register uint64_t a3 asm("a3") = arg3;
  80008e:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  800090:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  800092:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  800094:	00000073          	ecall
}

int
sys_yield(void) {
    return syscall(SYS_yield, 0, 0, 0, 0, 0);
}
  800098:	2501                	sext.w	a0,a0
  80009a:	8082                	ret

000000000080009c <sys_getpid>:
    register uint64_t a0 asm("a0") = num;
  80009c:	4549                	li	a0,18
    register uint64_t a1 asm("a1") = arg1;
  80009e:	4581                	li	a1,0
    register uint64_t a2 asm("a2") = arg2;
  8000a0:	4601                	li	a2,0
    register uint64_t a3 asm("a3") = arg3;
  8000a2:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  8000a4:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  8000a6:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  8000a8:	00000073          	ecall
}

int
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}
  8000ac:	2501                	sext.w	a0,a0
  8000ae:	8082                	ret

00000000008000b0 <sys_putc>:

int
sys_putc(int64_t c) {
  8000b0:	85aa                	mv	a1,a0
    register uint64_t a2 asm("a2") = arg2;
  8000b2:	4601                	li	a2,0
    register uint64_t a0 asm("a0") = num;
  8000b4:	4579                	li	a0,30
    register uint64_t a3 asm("a3") = arg3;
  8000b6:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  8000b8:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  8000ba:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  8000bc:	00000073          	ecall
    return syscall(SYS_putc, c, 0, 0, 0, 0);
}
  8000c0:	2501                	sext.w	a0,a0
  8000c2:	8082                	ret

00000000008000c4 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8000c4:	1141                	addi	sp,sp,-16
  8000c6:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  8000c8:	fadff0ef          	jal	800074 <sys_exit>
    cprintf("BUG: exit failed.\n");
  8000cc:	00000517          	auipc	a0,0x0
  8000d0:	49450513          	addi	a0,a0,1172 # 800560 <main+0x72>
  8000d4:	f6dff0ef          	jal	800040 <cprintf>
    while (1);
  8000d8:	a001                	j	8000d8 <exit+0x14>

00000000008000da <yield>:
    return sys_wait(pid, store);
}

void
yield(void) {
    sys_yield();
  8000da:	b77d                	j	800088 <sys_yield>

00000000008000dc <getpid>:
    return sys_kill(pid);
}

int
getpid(void) {
    return sys_getpid();
  8000dc:	b7c1                	j	80009c <sys_getpid>

00000000008000de <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  8000de:	1141                	addi	sp,sp,-16
  8000e0:	e406                	sd	ra,8(sp)
    int ret = main();
  8000e2:	40c000ef          	jal	8004ee <main>
    exit(ret);
  8000e6:	fdfff0ef          	jal	8000c4 <exit>

00000000008000ea <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  8000ea:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000ee:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  8000f0:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000f4:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  8000f6:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  8000fa:	f022                	sd	s0,32(sp)
  8000fc:	ec26                	sd	s1,24(sp)
  8000fe:	e84a                	sd	s2,16(sp)
  800100:	f406                	sd	ra,40(sp)
  800102:	84aa                	mv	s1,a0
  800104:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  800106:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  80010a:	2a01                	sext.w	s4,s4
    if (num >= base) {
  80010c:	05067063          	bgeu	a2,a6,80014c <printnum+0x62>
  800110:	e44e                	sd	s3,8(sp)
  800112:	89be                	mv	s3,a5
        while (-- width > 0)
  800114:	4785                	li	a5,1
  800116:	00e7d763          	bge	a5,a4,800124 <printnum+0x3a>
            putch(padc, putdat);
  80011a:	85ca                	mv	a1,s2
  80011c:	854e                	mv	a0,s3
        while (-- width > 0)
  80011e:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  800120:	9482                	jalr	s1
        while (-- width > 0)
  800122:	fc65                	bnez	s0,80011a <printnum+0x30>
  800124:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  800126:	1a02                	slli	s4,s4,0x20
  800128:	020a5a13          	srli	s4,s4,0x20
  80012c:	00000797          	auipc	a5,0x0
  800130:	44c78793          	addi	a5,a5,1100 # 800578 <main+0x8a>
  800134:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  800136:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  800138:	0007c503          	lbu	a0,0(a5)
}
  80013c:	70a2                	ld	ra,40(sp)
  80013e:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800140:	85ca                	mv	a1,s2
  800142:	87a6                	mv	a5,s1
}
  800144:	6942                	ld	s2,16(sp)
  800146:	64e2                	ld	s1,24(sp)
  800148:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  80014a:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  80014c:	03065633          	divu	a2,a2,a6
  800150:	8722                	mv	a4,s0
  800152:	f99ff0ef          	jal	8000ea <printnum>
  800156:	bfc1                	j	800126 <printnum+0x3c>

0000000000800158 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  800158:	7119                	addi	sp,sp,-128
  80015a:	f4a6                	sd	s1,104(sp)
  80015c:	f0ca                	sd	s2,96(sp)
  80015e:	ecce                	sd	s3,88(sp)
  800160:	e8d2                	sd	s4,80(sp)
  800162:	e4d6                	sd	s5,72(sp)
  800164:	e0da                	sd	s6,64(sp)
  800166:	f862                	sd	s8,48(sp)
  800168:	fc86                	sd	ra,120(sp)
  80016a:	f8a2                	sd	s0,112(sp)
  80016c:	fc5e                	sd	s7,56(sp)
  80016e:	f466                	sd	s9,40(sp)
  800170:	f06a                	sd	s10,32(sp)
  800172:	ec6e                	sd	s11,24(sp)
  800174:	892a                	mv	s2,a0
  800176:	84ae                	mv	s1,a1
  800178:	8c32                	mv	s8,a2
  80017a:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80017c:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  800180:	05500b13          	li	s6,85
  800184:	00000a97          	auipc	s5,0x0
  800188:	56ca8a93          	addi	s5,s5,1388 # 8006f0 <main+0x202>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80018c:	000c4503          	lbu	a0,0(s8)
  800190:	001c0413          	addi	s0,s8,1
  800194:	01350a63          	beq	a0,s3,8001a8 <vprintfmt+0x50>
            if (ch == '\0') {
  800198:	cd0d                	beqz	a0,8001d2 <vprintfmt+0x7a>
            putch(ch, putdat);
  80019a:	85a6                	mv	a1,s1
  80019c:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  80019e:	00044503          	lbu	a0,0(s0)
  8001a2:	0405                	addi	s0,s0,1
  8001a4:	ff351ae3          	bne	a0,s3,800198 <vprintfmt+0x40>
        char padc = ' ';
  8001a8:	02000d93          	li	s11,32
        lflag = altflag = 0;
  8001ac:	4b81                	li	s7,0
  8001ae:	4601                	li	a2,0
        width = precision = -1;
  8001b0:	5d7d                	li	s10,-1
  8001b2:	5cfd                	li	s9,-1
        switch (ch = *(unsigned char *)fmt ++) {
  8001b4:	00044683          	lbu	a3,0(s0)
  8001b8:	00140c13          	addi	s8,s0,1
  8001bc:	fdd6859b          	addiw	a1,a3,-35
  8001c0:	0ff5f593          	zext.b	a1,a1
  8001c4:	02bb6663          	bltu	s6,a1,8001f0 <vprintfmt+0x98>
  8001c8:	058a                	slli	a1,a1,0x2
  8001ca:	95d6                	add	a1,a1,s5
  8001cc:	4198                	lw	a4,0(a1)
  8001ce:	9756                	add	a4,a4,s5
  8001d0:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  8001d2:	70e6                	ld	ra,120(sp)
  8001d4:	7446                	ld	s0,112(sp)
  8001d6:	74a6                	ld	s1,104(sp)
  8001d8:	7906                	ld	s2,96(sp)
  8001da:	69e6                	ld	s3,88(sp)
  8001dc:	6a46                	ld	s4,80(sp)
  8001de:	6aa6                	ld	s5,72(sp)
  8001e0:	6b06                	ld	s6,64(sp)
  8001e2:	7be2                	ld	s7,56(sp)
  8001e4:	7c42                	ld	s8,48(sp)
  8001e6:	7ca2                	ld	s9,40(sp)
  8001e8:	7d02                	ld	s10,32(sp)
  8001ea:	6de2                	ld	s11,24(sp)
  8001ec:	6109                	addi	sp,sp,128
  8001ee:	8082                	ret
            putch('%', putdat);
  8001f0:	85a6                	mv	a1,s1
  8001f2:	02500513          	li	a0,37
  8001f6:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  8001f8:	fff44703          	lbu	a4,-1(s0)
  8001fc:	02500793          	li	a5,37
  800200:	8c22                	mv	s8,s0
  800202:	f8f705e3          	beq	a4,a5,80018c <vprintfmt+0x34>
  800206:	02500713          	li	a4,37
  80020a:	ffec4783          	lbu	a5,-2(s8)
  80020e:	1c7d                	addi	s8,s8,-1
  800210:	fee79de3          	bne	a5,a4,80020a <vprintfmt+0xb2>
  800214:	bfa5                	j	80018c <vprintfmt+0x34>
                ch = *fmt;
  800216:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  80021a:	4725                	li	a4,9
                precision = precision * 10 + ch - '0';
  80021c:	fd068d1b          	addiw	s10,a3,-48
                if (ch < '0' || ch > '9') {
  800220:	fd07859b          	addiw	a1,a5,-48
                ch = *fmt;
  800224:	0007869b          	sext.w	a3,a5
        switch (ch = *(unsigned char *)fmt ++) {
  800228:	8462                	mv	s0,s8
                if (ch < '0' || ch > '9') {
  80022a:	02b76563          	bltu	a4,a1,800254 <vprintfmt+0xfc>
  80022e:	4525                	li	a0,9
                ch = *fmt;
  800230:	00144783          	lbu	a5,1(s0)
                precision = precision * 10 + ch - '0';
  800234:	002d171b          	slliw	a4,s10,0x2
  800238:	01a7073b          	addw	a4,a4,s10
  80023c:	0017171b          	slliw	a4,a4,0x1
  800240:	9f35                	addw	a4,a4,a3
                if (ch < '0' || ch > '9') {
  800242:	fd07859b          	addiw	a1,a5,-48
            for (precision = 0; ; ++ fmt) {
  800246:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  800248:	fd070d1b          	addiw	s10,a4,-48
                ch = *fmt;
  80024c:	0007869b          	sext.w	a3,a5
                if (ch < '0' || ch > '9') {
  800250:	feb570e3          	bgeu	a0,a1,800230 <vprintfmt+0xd8>
            if (width < 0)
  800254:	f60cd0e3          	bgez	s9,8001b4 <vprintfmt+0x5c>
                width = precision, precision = -1;
  800258:	8cea                	mv	s9,s10
  80025a:	5d7d                	li	s10,-1
  80025c:	bfa1                	j	8001b4 <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  80025e:	8db6                	mv	s11,a3
  800260:	8462                	mv	s0,s8
  800262:	bf89                	j	8001b4 <vprintfmt+0x5c>
  800264:	8462                	mv	s0,s8
            altflag = 1;
  800266:	4b85                	li	s7,1
            goto reswitch;
  800268:	b7b1                	j	8001b4 <vprintfmt+0x5c>
    if (lflag >= 2) {
  80026a:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80026c:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800270:	00c7c463          	blt	a5,a2,800278 <vprintfmt+0x120>
    else if (lflag) {
  800274:	1a060163          	beqz	a2,800416 <vprintfmt+0x2be>
        return va_arg(*ap, unsigned long);
  800278:	000a3603          	ld	a2,0(s4)
  80027c:	46c1                	li	a3,16
  80027e:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  800280:	000d879b          	sext.w	a5,s11
  800284:	8766                	mv	a4,s9
  800286:	85a6                	mv	a1,s1
  800288:	854a                	mv	a0,s2
  80028a:	e61ff0ef          	jal	8000ea <printnum>
            break;
  80028e:	bdfd                	j	80018c <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  800290:	000a2503          	lw	a0,0(s4)
  800294:	85a6                	mv	a1,s1
  800296:	0a21                	addi	s4,s4,8
  800298:	9902                	jalr	s2
            break;
  80029a:	bdcd                	j	80018c <vprintfmt+0x34>
    if (lflag >= 2) {
  80029c:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80029e:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002a2:	00c7c463          	blt	a5,a2,8002aa <vprintfmt+0x152>
    else if (lflag) {
  8002a6:	16060363          	beqz	a2,80040c <vprintfmt+0x2b4>
        return va_arg(*ap, unsigned long);
  8002aa:	000a3603          	ld	a2,0(s4)
  8002ae:	46a9                	li	a3,10
  8002b0:	8a3a                	mv	s4,a4
  8002b2:	b7f9                	j	800280 <vprintfmt+0x128>
            putch('0', putdat);
  8002b4:	85a6                	mv	a1,s1
  8002b6:	03000513          	li	a0,48
  8002ba:	9902                	jalr	s2
            putch('x', putdat);
  8002bc:	85a6                	mv	a1,s1
  8002be:	07800513          	li	a0,120
  8002c2:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002c4:	000a3603          	ld	a2,0(s4)
            goto number;
  8002c8:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002ca:	0a21                	addi	s4,s4,8
            goto number;
  8002cc:	bf55                	j	800280 <vprintfmt+0x128>
            putch(ch, putdat);
  8002ce:	85a6                	mv	a1,s1
  8002d0:	02500513          	li	a0,37
  8002d4:	9902                	jalr	s2
            break;
  8002d6:	bd5d                	j	80018c <vprintfmt+0x34>
            precision = va_arg(ap, int);
  8002d8:	000a2d03          	lw	s10,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8002dc:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  8002de:	0a21                	addi	s4,s4,8
            goto process_precision;
  8002e0:	bf95                	j	800254 <vprintfmt+0xfc>
    if (lflag >= 2) {
  8002e2:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002e4:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002e8:	00c7c463          	blt	a5,a2,8002f0 <vprintfmt+0x198>
    else if (lflag) {
  8002ec:	10060b63          	beqz	a2,800402 <vprintfmt+0x2aa>
        return va_arg(*ap, unsigned long);
  8002f0:	000a3603          	ld	a2,0(s4)
  8002f4:	46a1                	li	a3,8
  8002f6:	8a3a                	mv	s4,a4
  8002f8:	b761                	j	800280 <vprintfmt+0x128>
            if (width < 0)
  8002fa:	fffcc793          	not	a5,s9
  8002fe:	97fd                	srai	a5,a5,0x3f
  800300:	00fcf7b3          	and	a5,s9,a5
  800304:	00078c9b          	sext.w	s9,a5
        switch (ch = *(unsigned char *)fmt ++) {
  800308:	8462                	mv	s0,s8
            goto reswitch;
  80030a:	b56d                	j	8001b4 <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  80030c:	000a3403          	ld	s0,0(s4)
  800310:	008a0793          	addi	a5,s4,8
  800314:	e43e                	sd	a5,8(sp)
  800316:	12040063          	beqz	s0,800436 <vprintfmt+0x2de>
            if (width > 0 && padc != '-') {
  80031a:	0d905963          	blez	s9,8003ec <vprintfmt+0x294>
  80031e:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800322:	00140a13          	addi	s4,s0,1
            if (width > 0 && padc != '-') {
  800326:	12fd9763          	bne	s11,a5,800454 <vprintfmt+0x2fc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80032a:	00044783          	lbu	a5,0(s0)
  80032e:	0007851b          	sext.w	a0,a5
  800332:	cb9d                	beqz	a5,800368 <vprintfmt+0x210>
  800334:	547d                	li	s0,-1
                if (altflag && (ch < ' ' || ch > '~')) {
  800336:	05e00d93          	li	s11,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80033a:	000d4563          	bltz	s10,800344 <vprintfmt+0x1ec>
  80033e:	3d7d                	addiw	s10,s10,-1
  800340:	028d0263          	beq	s10,s0,800364 <vprintfmt+0x20c>
                    putch('?', putdat);
  800344:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  800346:	0c0b8d63          	beqz	s7,800420 <vprintfmt+0x2c8>
  80034a:	3781                	addiw	a5,a5,-32
  80034c:	0cfdfa63          	bgeu	s11,a5,800420 <vprintfmt+0x2c8>
                    putch('?', putdat);
  800350:	03f00513          	li	a0,63
  800354:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800356:	000a4783          	lbu	a5,0(s4)
  80035a:	3cfd                	addiw	s9,s9,-1
  80035c:	0a05                	addi	s4,s4,1
  80035e:	0007851b          	sext.w	a0,a5
  800362:	ffe1                	bnez	a5,80033a <vprintfmt+0x1e2>
            for (; width > 0; width --) {
  800364:	01905963          	blez	s9,800376 <vprintfmt+0x21e>
                putch(' ', putdat);
  800368:	85a6                	mv	a1,s1
  80036a:	02000513          	li	a0,32
            for (; width > 0; width --) {
  80036e:	3cfd                	addiw	s9,s9,-1
                putch(' ', putdat);
  800370:	9902                	jalr	s2
            for (; width > 0; width --) {
  800372:	fe0c9be3          	bnez	s9,800368 <vprintfmt+0x210>
            if ((p = va_arg(ap, char *)) == NULL) {
  800376:	6a22                	ld	s4,8(sp)
  800378:	bd11                	j	80018c <vprintfmt+0x34>
    if (lflag >= 2) {
  80037a:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80037c:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  800380:	00c7c363          	blt	a5,a2,800386 <vprintfmt+0x22e>
    else if (lflag) {
  800384:	ce25                	beqz	a2,8003fc <vprintfmt+0x2a4>
        return va_arg(*ap, long);
  800386:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  80038a:	08044d63          	bltz	s0,800424 <vprintfmt+0x2cc>
            num = getint(&ap, lflag);
  80038e:	8622                	mv	a2,s0
  800390:	8a5e                	mv	s4,s7
  800392:	46a9                	li	a3,10
  800394:	b5f5                	j	800280 <vprintfmt+0x128>
            if (err < 0) {
  800396:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80039a:	4661                	li	a2,24
            if (err < 0) {
  80039c:	41f7d71b          	sraiw	a4,a5,0x1f
  8003a0:	8fb9                	xor	a5,a5,a4
  8003a2:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003a6:	02d64663          	blt	a2,a3,8003d2 <vprintfmt+0x27a>
  8003aa:	00369713          	slli	a4,a3,0x3
  8003ae:	00000797          	auipc	a5,0x0
  8003b2:	49a78793          	addi	a5,a5,1178 # 800848 <error_string>
  8003b6:	97ba                	add	a5,a5,a4
  8003b8:	639c                	ld	a5,0(a5)
  8003ba:	cf81                	beqz	a5,8003d2 <vprintfmt+0x27a>
                printfmt(putch, putdat, "%s", p);
  8003bc:	86be                	mv	a3,a5
  8003be:	00000617          	auipc	a2,0x0
  8003c2:	1f260613          	addi	a2,a2,498 # 8005b0 <main+0xc2>
  8003c6:	85a6                	mv	a1,s1
  8003c8:	854a                	mv	a0,s2
  8003ca:	0e8000ef          	jal	8004b2 <printfmt>
            err = va_arg(ap, int);
  8003ce:	0a21                	addi	s4,s4,8
  8003d0:	bb75                	j	80018c <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  8003d2:	00000617          	auipc	a2,0x0
  8003d6:	1ce60613          	addi	a2,a2,462 # 8005a0 <main+0xb2>
  8003da:	85a6                	mv	a1,s1
  8003dc:	854a                	mv	a0,s2
  8003de:	0d4000ef          	jal	8004b2 <printfmt>
            err = va_arg(ap, int);
  8003e2:	0a21                	addi	s4,s4,8
  8003e4:	b365                	j	80018c <vprintfmt+0x34>
            lflag ++;
  8003e6:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  8003e8:	8462                	mv	s0,s8
            goto reswitch;
  8003ea:	b3e9                	j	8001b4 <vprintfmt+0x5c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003ec:	00044783          	lbu	a5,0(s0)
  8003f0:	0007851b          	sext.w	a0,a5
  8003f4:	d3c9                	beqz	a5,800376 <vprintfmt+0x21e>
  8003f6:	00140a13          	addi	s4,s0,1
  8003fa:	bf2d                	j	800334 <vprintfmt+0x1dc>
        return va_arg(*ap, int);
  8003fc:	000a2403          	lw	s0,0(s4)
  800400:	b769                	j	80038a <vprintfmt+0x232>
        return va_arg(*ap, unsigned int);
  800402:	000a6603          	lwu	a2,0(s4)
  800406:	46a1                	li	a3,8
  800408:	8a3a                	mv	s4,a4
  80040a:	bd9d                	j	800280 <vprintfmt+0x128>
  80040c:	000a6603          	lwu	a2,0(s4)
  800410:	46a9                	li	a3,10
  800412:	8a3a                	mv	s4,a4
  800414:	b5b5                	j	800280 <vprintfmt+0x128>
  800416:	000a6603          	lwu	a2,0(s4)
  80041a:	46c1                	li	a3,16
  80041c:	8a3a                	mv	s4,a4
  80041e:	b58d                	j	800280 <vprintfmt+0x128>
                    putch(ch, putdat);
  800420:	9902                	jalr	s2
  800422:	bf15                	j	800356 <vprintfmt+0x1fe>
                putch('-', putdat);
  800424:	85a6                	mv	a1,s1
  800426:	02d00513          	li	a0,45
  80042a:	9902                	jalr	s2
                num = -(long long)num;
  80042c:	40800633          	neg	a2,s0
  800430:	8a5e                	mv	s4,s7
  800432:	46a9                	li	a3,10
  800434:	b5b1                	j	800280 <vprintfmt+0x128>
            if (width > 0 && padc != '-') {
  800436:	01905663          	blez	s9,800442 <vprintfmt+0x2ea>
  80043a:	02d00793          	li	a5,45
  80043e:	04fd9263          	bne	s11,a5,800482 <vprintfmt+0x32a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800442:	02800793          	li	a5,40
  800446:	00000a17          	auipc	s4,0x0
  80044a:	14ba0a13          	addi	s4,s4,331 # 800591 <main+0xa3>
  80044e:	02800513          	li	a0,40
  800452:	b5cd                	j	800334 <vprintfmt+0x1dc>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800454:	85ea                	mv	a1,s10
  800456:	8522                	mv	a0,s0
  800458:	07a000ef          	jal	8004d2 <strnlen>
  80045c:	40ac8cbb          	subw	s9,s9,a0
  800460:	01905963          	blez	s9,800472 <vprintfmt+0x31a>
                    putch(padc, putdat);
  800464:	2d81                	sext.w	s11,s11
  800466:	85a6                	mv	a1,s1
  800468:	856e                	mv	a0,s11
                for (width -= strnlen(p, precision); width > 0; width --) {
  80046a:	3cfd                	addiw	s9,s9,-1
                    putch(padc, putdat);
  80046c:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  80046e:	fe0c9ce3          	bnez	s9,800466 <vprintfmt+0x30e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800472:	00044783          	lbu	a5,0(s0)
  800476:	0007851b          	sext.w	a0,a5
  80047a:	ea079de3          	bnez	a5,800334 <vprintfmt+0x1dc>
            if ((p = va_arg(ap, char *)) == NULL) {
  80047e:	6a22                	ld	s4,8(sp)
  800480:	b331                	j	80018c <vprintfmt+0x34>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800482:	85ea                	mv	a1,s10
  800484:	00000517          	auipc	a0,0x0
  800488:	10c50513          	addi	a0,a0,268 # 800590 <main+0xa2>
  80048c:	046000ef          	jal	8004d2 <strnlen>
  800490:	40ac8cbb          	subw	s9,s9,a0
                p = "(null)";
  800494:	00000417          	auipc	s0,0x0
  800498:	0fc40413          	addi	s0,s0,252 # 800590 <main+0xa2>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80049c:	00000a17          	auipc	s4,0x0
  8004a0:	0f5a0a13          	addi	s4,s4,245 # 800591 <main+0xa3>
  8004a4:	02800793          	li	a5,40
  8004a8:	02800513          	li	a0,40
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004ac:	fb904ce3          	bgtz	s9,800464 <vprintfmt+0x30c>
  8004b0:	b551                	j	800334 <vprintfmt+0x1dc>

00000000008004b2 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004b2:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  8004b4:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004b8:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004ba:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004bc:	ec06                	sd	ra,24(sp)
  8004be:	f83a                	sd	a4,48(sp)
  8004c0:	fc3e                	sd	a5,56(sp)
  8004c2:	e0c2                	sd	a6,64(sp)
  8004c4:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  8004c6:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004c8:	c91ff0ef          	jal	800158 <vprintfmt>
}
  8004cc:	60e2                	ld	ra,24(sp)
  8004ce:	6161                	addi	sp,sp,80
  8004d0:	8082                	ret

00000000008004d2 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  8004d2:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  8004d4:	e589                	bnez	a1,8004de <strnlen+0xc>
  8004d6:	a811                	j	8004ea <strnlen+0x18>
        cnt ++;
  8004d8:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  8004da:	00f58863          	beq	a1,a5,8004ea <strnlen+0x18>
  8004de:	00f50733          	add	a4,a0,a5
  8004e2:	00074703          	lbu	a4,0(a4)
  8004e6:	fb6d                	bnez	a4,8004d8 <strnlen+0x6>
  8004e8:	85be                	mv	a1,a5
    }
    return cnt;
}
  8004ea:	852e                	mv	a0,a1
  8004ec:	8082                	ret

00000000008004ee <main>:
#include <ulib.h>
#include <stdio.h>

int
main(void) {
  8004ee:	1101                	addi	sp,sp,-32
  8004f0:	ec06                	sd	ra,24(sp)
  8004f2:	e822                	sd	s0,16(sp)
  8004f4:	e426                	sd	s1,8(sp)
  8004f6:	e04a                	sd	s2,0(sp)
    int i;
    cprintf("Hello, I am process %d.\n", getpid());
  8004f8:	be5ff0ef          	jal	8000dc <getpid>
  8004fc:	85aa                	mv	a1,a0
  8004fe:	00000517          	auipc	a0,0x0
  800502:	17a50513          	addi	a0,a0,378 # 800678 <main+0x18a>
  800506:	b3bff0ef          	jal	800040 <cprintf>
    for (i = 0; i < 5; i ++) {
  80050a:	4401                	li	s0,0
        yield();
        cprintf("Back in process %d, iteration %d.\n", getpid(), i);
  80050c:	00000917          	auipc	s2,0x0
  800510:	18c90913          	addi	s2,s2,396 # 800698 <main+0x1aa>
    for (i = 0; i < 5; i ++) {
  800514:	4495                	li	s1,5
        yield();
  800516:	bc5ff0ef          	jal	8000da <yield>
        cprintf("Back in process %d, iteration %d.\n", getpid(), i);
  80051a:	bc3ff0ef          	jal	8000dc <getpid>
  80051e:	85aa                	mv	a1,a0
  800520:	8622                	mv	a2,s0
  800522:	854a                	mv	a0,s2
    for (i = 0; i < 5; i ++) {
  800524:	2405                	addiw	s0,s0,1
        cprintf("Back in process %d, iteration %d.\n", getpid(), i);
  800526:	b1bff0ef          	jal	800040 <cprintf>
    for (i = 0; i < 5; i ++) {
  80052a:	fe9416e3          	bne	s0,s1,800516 <main+0x28>
    }
    cprintf("All done in process %d.\n", getpid());
  80052e:	bafff0ef          	jal	8000dc <getpid>
  800532:	85aa                	mv	a1,a0
  800534:	00000517          	auipc	a0,0x0
  800538:	18c50513          	addi	a0,a0,396 # 8006c0 <main+0x1d2>
  80053c:	b05ff0ef          	jal	800040 <cprintf>
    cprintf("yield pass.\n");
  800540:	00000517          	auipc	a0,0x0
  800544:	1a050513          	addi	a0,a0,416 # 8006e0 <main+0x1f2>
  800548:	af9ff0ef          	jal	800040 <cprintf>
    return 0;
}
  80054c:	60e2                	ld	ra,24(sp)
  80054e:	6442                	ld	s0,16(sp)
  800550:	64a2                	ld	s1,8(sp)
  800552:	6902                	ld	s2,0(sp)
  800554:	4501                	li	a0,0
  800556:	6105                	addi	sp,sp,32
  800558:	8082                	ret
