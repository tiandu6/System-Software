
obj/__user_hello.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	0a8000ef          	jal	8000c8 <umain>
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
  80002e:	06e000ef          	jal	80009c <sys_putc>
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
  800068:	0da000ef          	jal	800142 <vprintfmt>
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

0000000000800088 <sys_getpid>:
    register uint64_t a0 asm("a0") = num;
  800088:	4549                	li	a0,18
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
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}
  800098:	2501                	sext.w	a0,a0
  80009a:	8082                	ret

000000000080009c <sys_putc>:

int
sys_putc(int64_t c) {
  80009c:	85aa                	mv	a1,a0
    register uint64_t a2 asm("a2") = arg2;
  80009e:	4601                	li	a2,0
    register uint64_t a0 asm("a0") = num;
  8000a0:	4579                	li	a0,30
    register uint64_t a3 asm("a3") = arg3;
  8000a2:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  8000a4:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  8000a6:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  8000a8:	00000073          	ecall
    return syscall(SYS_putc, c, 0, 0, 0, 0);
}
  8000ac:	2501                	sext.w	a0,a0
  8000ae:	8082                	ret

00000000008000b0 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8000b0:	1141                	addi	sp,sp,-16
  8000b2:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  8000b4:	fc1ff0ef          	jal	800074 <sys_exit>
    cprintf("BUG: exit failed.\n");
  8000b8:	00000517          	auipc	a0,0x0
  8000bc:	45850513          	addi	a0,a0,1112 # 800510 <main+0x38>
  8000c0:	f81ff0ef          	jal	800040 <cprintf>
    while (1);
  8000c4:	a001                	j	8000c4 <exit+0x14>

00000000008000c6 <getpid>:
    return sys_kill(pid);
}

int
getpid(void) {
    return sys_getpid();
  8000c6:	b7c9                	j	800088 <sys_getpid>

00000000008000c8 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  8000c8:	1141                	addi	sp,sp,-16
  8000ca:	e406                	sd	ra,8(sp)
    int ret = main();
  8000cc:	40c000ef          	jal	8004d8 <main>
    exit(ret);
  8000d0:	fe1ff0ef          	jal	8000b0 <exit>

00000000008000d4 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  8000d4:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000d8:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  8000da:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000de:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  8000e0:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  8000e4:	f022                	sd	s0,32(sp)
  8000e6:	ec26                	sd	s1,24(sp)
  8000e8:	e84a                	sd	s2,16(sp)
  8000ea:	f406                	sd	ra,40(sp)
  8000ec:	84aa                	mv	s1,a0
  8000ee:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  8000f0:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  8000f4:	2a01                	sext.w	s4,s4
    if (num >= base) {
  8000f6:	05067063          	bgeu	a2,a6,800136 <printnum+0x62>
  8000fa:	e44e                	sd	s3,8(sp)
  8000fc:	89be                	mv	s3,a5
        while (-- width > 0)
  8000fe:	4785                	li	a5,1
  800100:	00e7d763          	bge	a5,a4,80010e <printnum+0x3a>
            putch(padc, putdat);
  800104:	85ca                	mv	a1,s2
  800106:	854e                	mv	a0,s3
        while (-- width > 0)
  800108:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  80010a:	9482                	jalr	s1
        while (-- width > 0)
  80010c:	fc65                	bnez	s0,800104 <printnum+0x30>
  80010e:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  800110:	1a02                	slli	s4,s4,0x20
  800112:	020a5a13          	srli	s4,s4,0x20
  800116:	00000797          	auipc	a5,0x0
  80011a:	41278793          	addi	a5,a5,1042 # 800528 <main+0x50>
  80011e:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  800120:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  800122:	0007c503          	lbu	a0,0(a5)
}
  800126:	70a2                	ld	ra,40(sp)
  800128:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  80012a:	85ca                	mv	a1,s2
  80012c:	87a6                	mv	a5,s1
}
  80012e:	6942                	ld	s2,16(sp)
  800130:	64e2                	ld	s1,24(sp)
  800132:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  800134:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  800136:	03065633          	divu	a2,a2,a6
  80013a:	8722                	mv	a4,s0
  80013c:	f99ff0ef          	jal	8000d4 <printnum>
  800140:	bfc1                	j	800110 <printnum+0x3c>

0000000000800142 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  800142:	7119                	addi	sp,sp,-128
  800144:	f4a6                	sd	s1,104(sp)
  800146:	f0ca                	sd	s2,96(sp)
  800148:	ecce                	sd	s3,88(sp)
  80014a:	e8d2                	sd	s4,80(sp)
  80014c:	e4d6                	sd	s5,72(sp)
  80014e:	e0da                	sd	s6,64(sp)
  800150:	f862                	sd	s8,48(sp)
  800152:	fc86                	sd	ra,120(sp)
  800154:	f8a2                	sd	s0,112(sp)
  800156:	fc5e                	sd	s7,56(sp)
  800158:	f466                	sd	s9,40(sp)
  80015a:	f06a                	sd	s10,32(sp)
  80015c:	ec6e                	sd	s11,24(sp)
  80015e:	892a                	mv	s2,a0
  800160:	84ae                	mv	s1,a1
  800162:	8c32                	mv	s8,a2
  800164:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800166:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  80016a:	05500b13          	li	s6,85
  80016e:	00000a97          	auipc	s5,0x0
  800172:	4f2a8a93          	addi	s5,s5,1266 # 800660 <main+0x188>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800176:	000c4503          	lbu	a0,0(s8)
  80017a:	001c0413          	addi	s0,s8,1
  80017e:	01350a63          	beq	a0,s3,800192 <vprintfmt+0x50>
            if (ch == '\0') {
  800182:	cd0d                	beqz	a0,8001bc <vprintfmt+0x7a>
            putch(ch, putdat);
  800184:	85a6                	mv	a1,s1
  800186:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800188:	00044503          	lbu	a0,0(s0)
  80018c:	0405                	addi	s0,s0,1
  80018e:	ff351ae3          	bne	a0,s3,800182 <vprintfmt+0x40>
        char padc = ' ';
  800192:	02000d93          	li	s11,32
        lflag = altflag = 0;
  800196:	4b81                	li	s7,0
  800198:	4601                	li	a2,0
        width = precision = -1;
  80019a:	5d7d                	li	s10,-1
  80019c:	5cfd                	li	s9,-1
        switch (ch = *(unsigned char *)fmt ++) {
  80019e:	00044683          	lbu	a3,0(s0)
  8001a2:	00140c13          	addi	s8,s0,1
  8001a6:	fdd6859b          	addiw	a1,a3,-35
  8001aa:	0ff5f593          	zext.b	a1,a1
  8001ae:	02bb6663          	bltu	s6,a1,8001da <vprintfmt+0x98>
  8001b2:	058a                	slli	a1,a1,0x2
  8001b4:	95d6                	add	a1,a1,s5
  8001b6:	4198                	lw	a4,0(a1)
  8001b8:	9756                	add	a4,a4,s5
  8001ba:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  8001bc:	70e6                	ld	ra,120(sp)
  8001be:	7446                	ld	s0,112(sp)
  8001c0:	74a6                	ld	s1,104(sp)
  8001c2:	7906                	ld	s2,96(sp)
  8001c4:	69e6                	ld	s3,88(sp)
  8001c6:	6a46                	ld	s4,80(sp)
  8001c8:	6aa6                	ld	s5,72(sp)
  8001ca:	6b06                	ld	s6,64(sp)
  8001cc:	7be2                	ld	s7,56(sp)
  8001ce:	7c42                	ld	s8,48(sp)
  8001d0:	7ca2                	ld	s9,40(sp)
  8001d2:	7d02                	ld	s10,32(sp)
  8001d4:	6de2                	ld	s11,24(sp)
  8001d6:	6109                	addi	sp,sp,128
  8001d8:	8082                	ret
            putch('%', putdat);
  8001da:	85a6                	mv	a1,s1
  8001dc:	02500513          	li	a0,37
  8001e0:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  8001e2:	fff44703          	lbu	a4,-1(s0)
  8001e6:	02500793          	li	a5,37
  8001ea:	8c22                	mv	s8,s0
  8001ec:	f8f705e3          	beq	a4,a5,800176 <vprintfmt+0x34>
  8001f0:	02500713          	li	a4,37
  8001f4:	ffec4783          	lbu	a5,-2(s8)
  8001f8:	1c7d                	addi	s8,s8,-1
  8001fa:	fee79de3          	bne	a5,a4,8001f4 <vprintfmt+0xb2>
  8001fe:	bfa5                	j	800176 <vprintfmt+0x34>
                ch = *fmt;
  800200:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  800204:	4725                	li	a4,9
                precision = precision * 10 + ch - '0';
  800206:	fd068d1b          	addiw	s10,a3,-48
                if (ch < '0' || ch > '9') {
  80020a:	fd07859b          	addiw	a1,a5,-48
                ch = *fmt;
  80020e:	0007869b          	sext.w	a3,a5
        switch (ch = *(unsigned char *)fmt ++) {
  800212:	8462                	mv	s0,s8
                if (ch < '0' || ch > '9') {
  800214:	02b76563          	bltu	a4,a1,80023e <vprintfmt+0xfc>
  800218:	4525                	li	a0,9
                ch = *fmt;
  80021a:	00144783          	lbu	a5,1(s0)
                precision = precision * 10 + ch - '0';
  80021e:	002d171b          	slliw	a4,s10,0x2
  800222:	01a7073b          	addw	a4,a4,s10
  800226:	0017171b          	slliw	a4,a4,0x1
  80022a:	9f35                	addw	a4,a4,a3
                if (ch < '0' || ch > '9') {
  80022c:	fd07859b          	addiw	a1,a5,-48
            for (precision = 0; ; ++ fmt) {
  800230:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  800232:	fd070d1b          	addiw	s10,a4,-48
                ch = *fmt;
  800236:	0007869b          	sext.w	a3,a5
                if (ch < '0' || ch > '9') {
  80023a:	feb570e3          	bgeu	a0,a1,80021a <vprintfmt+0xd8>
            if (width < 0)
  80023e:	f60cd0e3          	bgez	s9,80019e <vprintfmt+0x5c>
                width = precision, precision = -1;
  800242:	8cea                	mv	s9,s10
  800244:	5d7d                	li	s10,-1
  800246:	bfa1                	j	80019e <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  800248:	8db6                	mv	s11,a3
  80024a:	8462                	mv	s0,s8
  80024c:	bf89                	j	80019e <vprintfmt+0x5c>
  80024e:	8462                	mv	s0,s8
            altflag = 1;
  800250:	4b85                	li	s7,1
            goto reswitch;
  800252:	b7b1                	j	80019e <vprintfmt+0x5c>
    if (lflag >= 2) {
  800254:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800256:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  80025a:	00c7c463          	blt	a5,a2,800262 <vprintfmt+0x120>
    else if (lflag) {
  80025e:	1a060163          	beqz	a2,800400 <vprintfmt+0x2be>
        return va_arg(*ap, unsigned long);
  800262:	000a3603          	ld	a2,0(s4)
  800266:	46c1                	li	a3,16
  800268:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  80026a:	000d879b          	sext.w	a5,s11
  80026e:	8766                	mv	a4,s9
  800270:	85a6                	mv	a1,s1
  800272:	854a                	mv	a0,s2
  800274:	e61ff0ef          	jal	8000d4 <printnum>
            break;
  800278:	bdfd                	j	800176 <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  80027a:	000a2503          	lw	a0,0(s4)
  80027e:	85a6                	mv	a1,s1
  800280:	0a21                	addi	s4,s4,8
  800282:	9902                	jalr	s2
            break;
  800284:	bdcd                	j	800176 <vprintfmt+0x34>
    if (lflag >= 2) {
  800286:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800288:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  80028c:	00c7c463          	blt	a5,a2,800294 <vprintfmt+0x152>
    else if (lflag) {
  800290:	16060363          	beqz	a2,8003f6 <vprintfmt+0x2b4>
        return va_arg(*ap, unsigned long);
  800294:	000a3603          	ld	a2,0(s4)
  800298:	46a9                	li	a3,10
  80029a:	8a3a                	mv	s4,a4
  80029c:	b7f9                	j	80026a <vprintfmt+0x128>
            putch('0', putdat);
  80029e:	85a6                	mv	a1,s1
  8002a0:	03000513          	li	a0,48
  8002a4:	9902                	jalr	s2
            putch('x', putdat);
  8002a6:	85a6                	mv	a1,s1
  8002a8:	07800513          	li	a0,120
  8002ac:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002ae:	000a3603          	ld	a2,0(s4)
            goto number;
  8002b2:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002b4:	0a21                	addi	s4,s4,8
            goto number;
  8002b6:	bf55                	j	80026a <vprintfmt+0x128>
            putch(ch, putdat);
  8002b8:	85a6                	mv	a1,s1
  8002ba:	02500513          	li	a0,37
  8002be:	9902                	jalr	s2
            break;
  8002c0:	bd5d                	j	800176 <vprintfmt+0x34>
            precision = va_arg(ap, int);
  8002c2:	000a2d03          	lw	s10,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8002c6:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  8002c8:	0a21                	addi	s4,s4,8
            goto process_precision;
  8002ca:	bf95                	j	80023e <vprintfmt+0xfc>
    if (lflag >= 2) {
  8002cc:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002ce:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002d2:	00c7c463          	blt	a5,a2,8002da <vprintfmt+0x198>
    else if (lflag) {
  8002d6:	10060b63          	beqz	a2,8003ec <vprintfmt+0x2aa>
        return va_arg(*ap, unsigned long);
  8002da:	000a3603          	ld	a2,0(s4)
  8002de:	46a1                	li	a3,8
  8002e0:	8a3a                	mv	s4,a4
  8002e2:	b761                	j	80026a <vprintfmt+0x128>
            if (width < 0)
  8002e4:	fffcc793          	not	a5,s9
  8002e8:	97fd                	srai	a5,a5,0x3f
  8002ea:	00fcf7b3          	and	a5,s9,a5
  8002ee:	00078c9b          	sext.w	s9,a5
        switch (ch = *(unsigned char *)fmt ++) {
  8002f2:	8462                	mv	s0,s8
            goto reswitch;
  8002f4:	b56d                	j	80019e <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  8002f6:	000a3403          	ld	s0,0(s4)
  8002fa:	008a0793          	addi	a5,s4,8
  8002fe:	e43e                	sd	a5,8(sp)
  800300:	12040063          	beqz	s0,800420 <vprintfmt+0x2de>
            if (width > 0 && padc != '-') {
  800304:	0d905963          	blez	s9,8003d6 <vprintfmt+0x294>
  800308:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80030c:	00140a13          	addi	s4,s0,1
            if (width > 0 && padc != '-') {
  800310:	12fd9763          	bne	s11,a5,80043e <vprintfmt+0x2fc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800314:	00044783          	lbu	a5,0(s0)
  800318:	0007851b          	sext.w	a0,a5
  80031c:	cb9d                	beqz	a5,800352 <vprintfmt+0x210>
  80031e:	547d                	li	s0,-1
                if (altflag && (ch < ' ' || ch > '~')) {
  800320:	05e00d93          	li	s11,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800324:	000d4563          	bltz	s10,80032e <vprintfmt+0x1ec>
  800328:	3d7d                	addiw	s10,s10,-1
  80032a:	028d0263          	beq	s10,s0,80034e <vprintfmt+0x20c>
                    putch('?', putdat);
  80032e:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  800330:	0c0b8d63          	beqz	s7,80040a <vprintfmt+0x2c8>
  800334:	3781                	addiw	a5,a5,-32
  800336:	0cfdfa63          	bgeu	s11,a5,80040a <vprintfmt+0x2c8>
                    putch('?', putdat);
  80033a:	03f00513          	li	a0,63
  80033e:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800340:	000a4783          	lbu	a5,0(s4)
  800344:	3cfd                	addiw	s9,s9,-1
  800346:	0a05                	addi	s4,s4,1
  800348:	0007851b          	sext.w	a0,a5
  80034c:	ffe1                	bnez	a5,800324 <vprintfmt+0x1e2>
            for (; width > 0; width --) {
  80034e:	01905963          	blez	s9,800360 <vprintfmt+0x21e>
                putch(' ', putdat);
  800352:	85a6                	mv	a1,s1
  800354:	02000513          	li	a0,32
            for (; width > 0; width --) {
  800358:	3cfd                	addiw	s9,s9,-1
                putch(' ', putdat);
  80035a:	9902                	jalr	s2
            for (; width > 0; width --) {
  80035c:	fe0c9be3          	bnez	s9,800352 <vprintfmt+0x210>
            if ((p = va_arg(ap, char *)) == NULL) {
  800360:	6a22                	ld	s4,8(sp)
  800362:	bd11                	j	800176 <vprintfmt+0x34>
    if (lflag >= 2) {
  800364:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800366:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  80036a:	00c7c363          	blt	a5,a2,800370 <vprintfmt+0x22e>
    else if (lflag) {
  80036e:	ce25                	beqz	a2,8003e6 <vprintfmt+0x2a4>
        return va_arg(*ap, long);
  800370:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800374:	08044d63          	bltz	s0,80040e <vprintfmt+0x2cc>
            num = getint(&ap, lflag);
  800378:	8622                	mv	a2,s0
  80037a:	8a5e                	mv	s4,s7
  80037c:	46a9                	li	a3,10
  80037e:	b5f5                	j	80026a <vprintfmt+0x128>
            if (err < 0) {
  800380:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800384:	4661                	li	a2,24
            if (err < 0) {
  800386:	41f7d71b          	sraiw	a4,a5,0x1f
  80038a:	8fb9                	xor	a5,a5,a4
  80038c:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800390:	02d64663          	blt	a2,a3,8003bc <vprintfmt+0x27a>
  800394:	00369713          	slli	a4,a3,0x3
  800398:	00000797          	auipc	a5,0x0
  80039c:	42078793          	addi	a5,a5,1056 # 8007b8 <error_string>
  8003a0:	97ba                	add	a5,a5,a4
  8003a2:	639c                	ld	a5,0(a5)
  8003a4:	cf81                	beqz	a5,8003bc <vprintfmt+0x27a>
                printfmt(putch, putdat, "%s", p);
  8003a6:	86be                	mv	a3,a5
  8003a8:	00000617          	auipc	a2,0x0
  8003ac:	1b860613          	addi	a2,a2,440 # 800560 <main+0x88>
  8003b0:	85a6                	mv	a1,s1
  8003b2:	854a                	mv	a0,s2
  8003b4:	0e8000ef          	jal	80049c <printfmt>
            err = va_arg(ap, int);
  8003b8:	0a21                	addi	s4,s4,8
  8003ba:	bb75                	j	800176 <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  8003bc:	00000617          	auipc	a2,0x0
  8003c0:	19460613          	addi	a2,a2,404 # 800550 <main+0x78>
  8003c4:	85a6                	mv	a1,s1
  8003c6:	854a                	mv	a0,s2
  8003c8:	0d4000ef          	jal	80049c <printfmt>
            err = va_arg(ap, int);
  8003cc:	0a21                	addi	s4,s4,8
  8003ce:	b365                	j	800176 <vprintfmt+0x34>
            lflag ++;
  8003d0:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  8003d2:	8462                	mv	s0,s8
            goto reswitch;
  8003d4:	b3e9                	j	80019e <vprintfmt+0x5c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003d6:	00044783          	lbu	a5,0(s0)
  8003da:	0007851b          	sext.w	a0,a5
  8003de:	d3c9                	beqz	a5,800360 <vprintfmt+0x21e>
  8003e0:	00140a13          	addi	s4,s0,1
  8003e4:	bf2d                	j	80031e <vprintfmt+0x1dc>
        return va_arg(*ap, int);
  8003e6:	000a2403          	lw	s0,0(s4)
  8003ea:	b769                	j	800374 <vprintfmt+0x232>
        return va_arg(*ap, unsigned int);
  8003ec:	000a6603          	lwu	a2,0(s4)
  8003f0:	46a1                	li	a3,8
  8003f2:	8a3a                	mv	s4,a4
  8003f4:	bd9d                	j	80026a <vprintfmt+0x128>
  8003f6:	000a6603          	lwu	a2,0(s4)
  8003fa:	46a9                	li	a3,10
  8003fc:	8a3a                	mv	s4,a4
  8003fe:	b5b5                	j	80026a <vprintfmt+0x128>
  800400:	000a6603          	lwu	a2,0(s4)
  800404:	46c1                	li	a3,16
  800406:	8a3a                	mv	s4,a4
  800408:	b58d                	j	80026a <vprintfmt+0x128>
                    putch(ch, putdat);
  80040a:	9902                	jalr	s2
  80040c:	bf15                	j	800340 <vprintfmt+0x1fe>
                putch('-', putdat);
  80040e:	85a6                	mv	a1,s1
  800410:	02d00513          	li	a0,45
  800414:	9902                	jalr	s2
                num = -(long long)num;
  800416:	40800633          	neg	a2,s0
  80041a:	8a5e                	mv	s4,s7
  80041c:	46a9                	li	a3,10
  80041e:	b5b1                	j	80026a <vprintfmt+0x128>
            if (width > 0 && padc != '-') {
  800420:	01905663          	blez	s9,80042c <vprintfmt+0x2ea>
  800424:	02d00793          	li	a5,45
  800428:	04fd9263          	bne	s11,a5,80046c <vprintfmt+0x32a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80042c:	02800793          	li	a5,40
  800430:	00000a17          	auipc	s4,0x0
  800434:	111a0a13          	addi	s4,s4,273 # 800541 <main+0x69>
  800438:	02800513          	li	a0,40
  80043c:	b5cd                	j	80031e <vprintfmt+0x1dc>
                for (width -= strnlen(p, precision); width > 0; width --) {
  80043e:	85ea                	mv	a1,s10
  800440:	8522                	mv	a0,s0
  800442:	07a000ef          	jal	8004bc <strnlen>
  800446:	40ac8cbb          	subw	s9,s9,a0
  80044a:	01905963          	blez	s9,80045c <vprintfmt+0x31a>
                    putch(padc, putdat);
  80044e:	2d81                	sext.w	s11,s11
  800450:	85a6                	mv	a1,s1
  800452:	856e                	mv	a0,s11
                for (width -= strnlen(p, precision); width > 0; width --) {
  800454:	3cfd                	addiw	s9,s9,-1
                    putch(padc, putdat);
  800456:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  800458:	fe0c9ce3          	bnez	s9,800450 <vprintfmt+0x30e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80045c:	00044783          	lbu	a5,0(s0)
  800460:	0007851b          	sext.w	a0,a5
  800464:	ea079de3          	bnez	a5,80031e <vprintfmt+0x1dc>
            if ((p = va_arg(ap, char *)) == NULL) {
  800468:	6a22                	ld	s4,8(sp)
  80046a:	b331                	j	800176 <vprintfmt+0x34>
                for (width -= strnlen(p, precision); width > 0; width --) {
  80046c:	85ea                	mv	a1,s10
  80046e:	00000517          	auipc	a0,0x0
  800472:	0d250513          	addi	a0,a0,210 # 800540 <main+0x68>
  800476:	046000ef          	jal	8004bc <strnlen>
  80047a:	40ac8cbb          	subw	s9,s9,a0
                p = "(null)";
  80047e:	00000417          	auipc	s0,0x0
  800482:	0c240413          	addi	s0,s0,194 # 800540 <main+0x68>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800486:	00000a17          	auipc	s4,0x0
  80048a:	0bba0a13          	addi	s4,s4,187 # 800541 <main+0x69>
  80048e:	02800793          	li	a5,40
  800492:	02800513          	li	a0,40
                for (width -= strnlen(p, precision); width > 0; width --) {
  800496:	fb904ce3          	bgtz	s9,80044e <vprintfmt+0x30c>
  80049a:	b551                	j	80031e <vprintfmt+0x1dc>

000000000080049c <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80049c:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  80049e:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004a2:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004a4:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004a6:	ec06                	sd	ra,24(sp)
  8004a8:	f83a                	sd	a4,48(sp)
  8004aa:	fc3e                	sd	a5,56(sp)
  8004ac:	e0c2                	sd	a6,64(sp)
  8004ae:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  8004b0:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004b2:	c91ff0ef          	jal	800142 <vprintfmt>
}
  8004b6:	60e2                	ld	ra,24(sp)
  8004b8:	6161                	addi	sp,sp,80
  8004ba:	8082                	ret

00000000008004bc <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  8004bc:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  8004be:	e589                	bnez	a1,8004c8 <strnlen+0xc>
  8004c0:	a811                	j	8004d4 <strnlen+0x18>
        cnt ++;
  8004c2:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  8004c4:	00f58863          	beq	a1,a5,8004d4 <strnlen+0x18>
  8004c8:	00f50733          	add	a4,a0,a5
  8004cc:	00074703          	lbu	a4,0(a4)
  8004d0:	fb6d                	bnez	a4,8004c2 <strnlen+0x6>
  8004d2:	85be                	mv	a1,a5
    }
    return cnt;
}
  8004d4:	852e                	mv	a0,a1
  8004d6:	8082                	ret

00000000008004d8 <main>:
#include <stdio.h>
#include <ulib.h>

int
main(void) {
  8004d8:	1141                	addi	sp,sp,-16
    cprintf("Hello world!!.\n");
  8004da:	00000517          	auipc	a0,0x0
  8004de:	14e50513          	addi	a0,a0,334 # 800628 <main+0x150>
main(void) {
  8004e2:	e406                	sd	ra,8(sp)
    cprintf("Hello world!!.\n");
  8004e4:	b5dff0ef          	jal	800040 <cprintf>
    cprintf("I am process %d.\n", getpid());
  8004e8:	bdfff0ef          	jal	8000c6 <getpid>
  8004ec:	85aa                	mv	a1,a0
  8004ee:	00000517          	auipc	a0,0x0
  8004f2:	14a50513          	addi	a0,a0,330 # 800638 <main+0x160>
  8004f6:	b4bff0ef          	jal	800040 <cprintf>
    cprintf("hello pass.\n");
  8004fa:	00000517          	auipc	a0,0x0
  8004fe:	15650513          	addi	a0,a0,342 # 800650 <main+0x178>
  800502:	b3fff0ef          	jal	800040 <cprintf>
    return 0;
}
  800506:	60a2                	ld	ra,8(sp)
  800508:	4501                	li	a0,0
  80050a:	0141                	addi	sp,sp,16
  80050c:	8082                	ret
