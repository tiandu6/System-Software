
obj/__user_softint.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	092000ef          	jal	8000b2 <umain>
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
  80002e:	05a000ef          	jal	800088 <sys_putc>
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
  800068:	0c4000ef          	jal	80012c <vprintfmt>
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

0000000000800088 <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}

int
sys_putc(int64_t c) {
  800088:	85aa                	mv	a1,a0
    register uint64_t a2 asm("a2") = arg2;
  80008a:	4601                	li	a2,0
    register uint64_t a0 asm("a0") = num;
  80008c:	4579                	li	a0,30
    register uint64_t a3 asm("a3") = arg3;
  80008e:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  800090:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  800092:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  800094:	00000073          	ecall
    return syscall(SYS_putc, c, 0, 0, 0, 0);
}
  800098:	2501                	sext.w	a0,a0
  80009a:	8082                	ret

000000000080009c <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  80009c:	1141                	addi	sp,sp,-16
  80009e:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  8000a0:	fd5ff0ef          	jal	800074 <sys_exit>
    cprintf("BUG: exit failed.\n");
  8000a4:	00000517          	auipc	a0,0x0
  8000a8:	42c50513          	addi	a0,a0,1068 # 8004d0 <main+0xe>
  8000ac:	f95ff0ef          	jal	800040 <cprintf>
    while (1);
  8000b0:	a001                	j	8000b0 <exit+0x14>

00000000008000b2 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  8000b2:	1141                	addi	sp,sp,-16
  8000b4:	e406                	sd	ra,8(sp)
    int ret = main();
  8000b6:	40c000ef          	jal	8004c2 <main>
    exit(ret);
  8000ba:	fe3ff0ef          	jal	80009c <exit>

00000000008000be <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  8000be:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000c2:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  8000c4:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  8000c8:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  8000ca:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  8000ce:	f022                	sd	s0,32(sp)
  8000d0:	ec26                	sd	s1,24(sp)
  8000d2:	e84a                	sd	s2,16(sp)
  8000d4:	f406                	sd	ra,40(sp)
  8000d6:	84aa                	mv	s1,a0
  8000d8:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  8000da:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  8000de:	2a01                	sext.w	s4,s4
    if (num >= base) {
  8000e0:	05067063          	bgeu	a2,a6,800120 <printnum+0x62>
  8000e4:	e44e                	sd	s3,8(sp)
  8000e6:	89be                	mv	s3,a5
        while (-- width > 0)
  8000e8:	4785                	li	a5,1
  8000ea:	00e7d763          	bge	a5,a4,8000f8 <printnum+0x3a>
            putch(padc, putdat);
  8000ee:	85ca                	mv	a1,s2
  8000f0:	854e                	mv	a0,s3
        while (-- width > 0)
  8000f2:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  8000f4:	9482                	jalr	s1
        while (-- width > 0)
  8000f6:	fc65                	bnez	s0,8000ee <printnum+0x30>
  8000f8:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  8000fa:	1a02                	slli	s4,s4,0x20
  8000fc:	020a5a13          	srli	s4,s4,0x20
  800100:	00000797          	auipc	a5,0x0
  800104:	3e878793          	addi	a5,a5,1000 # 8004e8 <main+0x26>
  800108:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  80010a:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  80010c:	0007c503          	lbu	a0,0(a5)
}
  800110:	70a2                	ld	ra,40(sp)
  800112:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800114:	85ca                	mv	a1,s2
  800116:	87a6                	mv	a5,s1
}
  800118:	6942                	ld	s2,16(sp)
  80011a:	64e2                	ld	s1,24(sp)
  80011c:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  80011e:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  800120:	03065633          	divu	a2,a2,a6
  800124:	8722                	mv	a4,s0
  800126:	f99ff0ef          	jal	8000be <printnum>
  80012a:	bfc1                	j	8000fa <printnum+0x3c>

000000000080012c <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  80012c:	7119                	addi	sp,sp,-128
  80012e:	f4a6                	sd	s1,104(sp)
  800130:	f0ca                	sd	s2,96(sp)
  800132:	ecce                	sd	s3,88(sp)
  800134:	e8d2                	sd	s4,80(sp)
  800136:	e4d6                	sd	s5,72(sp)
  800138:	e0da                	sd	s6,64(sp)
  80013a:	f862                	sd	s8,48(sp)
  80013c:	fc86                	sd	ra,120(sp)
  80013e:	f8a2                	sd	s0,112(sp)
  800140:	fc5e                	sd	s7,56(sp)
  800142:	f466                	sd	s9,40(sp)
  800144:	f06a                	sd	s10,32(sp)
  800146:	ec6e                	sd	s11,24(sp)
  800148:	892a                	mv	s2,a0
  80014a:	84ae                	mv	s1,a1
  80014c:	8c32                	mv	s8,a2
  80014e:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800150:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  800154:	05500b13          	li	s6,85
  800158:	00000a97          	auipc	s5,0x0
  80015c:	490a8a93          	addi	s5,s5,1168 # 8005e8 <main+0x126>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800160:	000c4503          	lbu	a0,0(s8)
  800164:	001c0413          	addi	s0,s8,1
  800168:	01350a63          	beq	a0,s3,80017c <vprintfmt+0x50>
            if (ch == '\0') {
  80016c:	cd0d                	beqz	a0,8001a6 <vprintfmt+0x7a>
            putch(ch, putdat);
  80016e:	85a6                	mv	a1,s1
  800170:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800172:	00044503          	lbu	a0,0(s0)
  800176:	0405                	addi	s0,s0,1
  800178:	ff351ae3          	bne	a0,s3,80016c <vprintfmt+0x40>
        char padc = ' ';
  80017c:	02000d93          	li	s11,32
        lflag = altflag = 0;
  800180:	4b81                	li	s7,0
  800182:	4601                	li	a2,0
        width = precision = -1;
  800184:	5d7d                	li	s10,-1
  800186:	5cfd                	li	s9,-1
        switch (ch = *(unsigned char *)fmt ++) {
  800188:	00044683          	lbu	a3,0(s0)
  80018c:	00140c13          	addi	s8,s0,1
  800190:	fdd6859b          	addiw	a1,a3,-35
  800194:	0ff5f593          	zext.b	a1,a1
  800198:	02bb6663          	bltu	s6,a1,8001c4 <vprintfmt+0x98>
  80019c:	058a                	slli	a1,a1,0x2
  80019e:	95d6                	add	a1,a1,s5
  8001a0:	4198                	lw	a4,0(a1)
  8001a2:	9756                	add	a4,a4,s5
  8001a4:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  8001a6:	70e6                	ld	ra,120(sp)
  8001a8:	7446                	ld	s0,112(sp)
  8001aa:	74a6                	ld	s1,104(sp)
  8001ac:	7906                	ld	s2,96(sp)
  8001ae:	69e6                	ld	s3,88(sp)
  8001b0:	6a46                	ld	s4,80(sp)
  8001b2:	6aa6                	ld	s5,72(sp)
  8001b4:	6b06                	ld	s6,64(sp)
  8001b6:	7be2                	ld	s7,56(sp)
  8001b8:	7c42                	ld	s8,48(sp)
  8001ba:	7ca2                	ld	s9,40(sp)
  8001bc:	7d02                	ld	s10,32(sp)
  8001be:	6de2                	ld	s11,24(sp)
  8001c0:	6109                	addi	sp,sp,128
  8001c2:	8082                	ret
            putch('%', putdat);
  8001c4:	85a6                	mv	a1,s1
  8001c6:	02500513          	li	a0,37
  8001ca:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  8001cc:	fff44703          	lbu	a4,-1(s0)
  8001d0:	02500793          	li	a5,37
  8001d4:	8c22                	mv	s8,s0
  8001d6:	f8f705e3          	beq	a4,a5,800160 <vprintfmt+0x34>
  8001da:	02500713          	li	a4,37
  8001de:	ffec4783          	lbu	a5,-2(s8)
  8001e2:	1c7d                	addi	s8,s8,-1
  8001e4:	fee79de3          	bne	a5,a4,8001de <vprintfmt+0xb2>
  8001e8:	bfa5                	j	800160 <vprintfmt+0x34>
                ch = *fmt;
  8001ea:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  8001ee:	4725                	li	a4,9
                precision = precision * 10 + ch - '0';
  8001f0:	fd068d1b          	addiw	s10,a3,-48
                if (ch < '0' || ch > '9') {
  8001f4:	fd07859b          	addiw	a1,a5,-48
                ch = *fmt;
  8001f8:	0007869b          	sext.w	a3,a5
        switch (ch = *(unsigned char *)fmt ++) {
  8001fc:	8462                	mv	s0,s8
                if (ch < '0' || ch > '9') {
  8001fe:	02b76563          	bltu	a4,a1,800228 <vprintfmt+0xfc>
  800202:	4525                	li	a0,9
                ch = *fmt;
  800204:	00144783          	lbu	a5,1(s0)
                precision = precision * 10 + ch - '0';
  800208:	002d171b          	slliw	a4,s10,0x2
  80020c:	01a7073b          	addw	a4,a4,s10
  800210:	0017171b          	slliw	a4,a4,0x1
  800214:	9f35                	addw	a4,a4,a3
                if (ch < '0' || ch > '9') {
  800216:	fd07859b          	addiw	a1,a5,-48
            for (precision = 0; ; ++ fmt) {
  80021a:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  80021c:	fd070d1b          	addiw	s10,a4,-48
                ch = *fmt;
  800220:	0007869b          	sext.w	a3,a5
                if (ch < '0' || ch > '9') {
  800224:	feb570e3          	bgeu	a0,a1,800204 <vprintfmt+0xd8>
            if (width < 0)
  800228:	f60cd0e3          	bgez	s9,800188 <vprintfmt+0x5c>
                width = precision, precision = -1;
  80022c:	8cea                	mv	s9,s10
  80022e:	5d7d                	li	s10,-1
  800230:	bfa1                	j	800188 <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  800232:	8db6                	mv	s11,a3
  800234:	8462                	mv	s0,s8
  800236:	bf89                	j	800188 <vprintfmt+0x5c>
  800238:	8462                	mv	s0,s8
            altflag = 1;
  80023a:	4b85                	li	s7,1
            goto reswitch;
  80023c:	b7b1                	j	800188 <vprintfmt+0x5c>
    if (lflag >= 2) {
  80023e:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800240:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800244:	00c7c463          	blt	a5,a2,80024c <vprintfmt+0x120>
    else if (lflag) {
  800248:	1a060163          	beqz	a2,8003ea <vprintfmt+0x2be>
        return va_arg(*ap, unsigned long);
  80024c:	000a3603          	ld	a2,0(s4)
  800250:	46c1                	li	a3,16
  800252:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  800254:	000d879b          	sext.w	a5,s11
  800258:	8766                	mv	a4,s9
  80025a:	85a6                	mv	a1,s1
  80025c:	854a                	mv	a0,s2
  80025e:	e61ff0ef          	jal	8000be <printnum>
            break;
  800262:	bdfd                	j	800160 <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  800264:	000a2503          	lw	a0,0(s4)
  800268:	85a6                	mv	a1,s1
  80026a:	0a21                	addi	s4,s4,8
  80026c:	9902                	jalr	s2
            break;
  80026e:	bdcd                	j	800160 <vprintfmt+0x34>
    if (lflag >= 2) {
  800270:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800272:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800276:	00c7c463          	blt	a5,a2,80027e <vprintfmt+0x152>
    else if (lflag) {
  80027a:	16060363          	beqz	a2,8003e0 <vprintfmt+0x2b4>
        return va_arg(*ap, unsigned long);
  80027e:	000a3603          	ld	a2,0(s4)
  800282:	46a9                	li	a3,10
  800284:	8a3a                	mv	s4,a4
  800286:	b7f9                	j	800254 <vprintfmt+0x128>
            putch('0', putdat);
  800288:	85a6                	mv	a1,s1
  80028a:	03000513          	li	a0,48
  80028e:	9902                	jalr	s2
            putch('x', putdat);
  800290:	85a6                	mv	a1,s1
  800292:	07800513          	li	a0,120
  800296:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800298:	000a3603          	ld	a2,0(s4)
            goto number;
  80029c:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80029e:	0a21                	addi	s4,s4,8
            goto number;
  8002a0:	bf55                	j	800254 <vprintfmt+0x128>
            putch(ch, putdat);
  8002a2:	85a6                	mv	a1,s1
  8002a4:	02500513          	li	a0,37
  8002a8:	9902                	jalr	s2
            break;
  8002aa:	bd5d                	j	800160 <vprintfmt+0x34>
            precision = va_arg(ap, int);
  8002ac:	000a2d03          	lw	s10,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  8002b0:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  8002b2:	0a21                	addi	s4,s4,8
            goto process_precision;
  8002b4:	bf95                	j	800228 <vprintfmt+0xfc>
    if (lflag >= 2) {
  8002b6:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002b8:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002bc:	00c7c463          	blt	a5,a2,8002c4 <vprintfmt+0x198>
    else if (lflag) {
  8002c0:	10060b63          	beqz	a2,8003d6 <vprintfmt+0x2aa>
        return va_arg(*ap, unsigned long);
  8002c4:	000a3603          	ld	a2,0(s4)
  8002c8:	46a1                	li	a3,8
  8002ca:	8a3a                	mv	s4,a4
  8002cc:	b761                	j	800254 <vprintfmt+0x128>
            if (width < 0)
  8002ce:	fffcc793          	not	a5,s9
  8002d2:	97fd                	srai	a5,a5,0x3f
  8002d4:	00fcf7b3          	and	a5,s9,a5
  8002d8:	00078c9b          	sext.w	s9,a5
        switch (ch = *(unsigned char *)fmt ++) {
  8002dc:	8462                	mv	s0,s8
            goto reswitch;
  8002de:	b56d                	j	800188 <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  8002e0:	000a3403          	ld	s0,0(s4)
  8002e4:	008a0793          	addi	a5,s4,8
  8002e8:	e43e                	sd	a5,8(sp)
  8002ea:	12040063          	beqz	s0,80040a <vprintfmt+0x2de>
            if (width > 0 && padc != '-') {
  8002ee:	0d905963          	blez	s9,8003c0 <vprintfmt+0x294>
  8002f2:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8002f6:	00140a13          	addi	s4,s0,1
            if (width > 0 && padc != '-') {
  8002fa:	12fd9763          	bne	s11,a5,800428 <vprintfmt+0x2fc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8002fe:	00044783          	lbu	a5,0(s0)
  800302:	0007851b          	sext.w	a0,a5
  800306:	cb9d                	beqz	a5,80033c <vprintfmt+0x210>
  800308:	547d                	li	s0,-1
                if (altflag && (ch < ' ' || ch > '~')) {
  80030a:	05e00d93          	li	s11,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80030e:	000d4563          	bltz	s10,800318 <vprintfmt+0x1ec>
  800312:	3d7d                	addiw	s10,s10,-1
  800314:	028d0263          	beq	s10,s0,800338 <vprintfmt+0x20c>
                    putch('?', putdat);
  800318:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  80031a:	0c0b8d63          	beqz	s7,8003f4 <vprintfmt+0x2c8>
  80031e:	3781                	addiw	a5,a5,-32
  800320:	0cfdfa63          	bgeu	s11,a5,8003f4 <vprintfmt+0x2c8>
                    putch('?', putdat);
  800324:	03f00513          	li	a0,63
  800328:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80032a:	000a4783          	lbu	a5,0(s4)
  80032e:	3cfd                	addiw	s9,s9,-1
  800330:	0a05                	addi	s4,s4,1
  800332:	0007851b          	sext.w	a0,a5
  800336:	ffe1                	bnez	a5,80030e <vprintfmt+0x1e2>
            for (; width > 0; width --) {
  800338:	01905963          	blez	s9,80034a <vprintfmt+0x21e>
                putch(' ', putdat);
  80033c:	85a6                	mv	a1,s1
  80033e:	02000513          	li	a0,32
            for (; width > 0; width --) {
  800342:	3cfd                	addiw	s9,s9,-1
                putch(' ', putdat);
  800344:	9902                	jalr	s2
            for (; width > 0; width --) {
  800346:	fe0c9be3          	bnez	s9,80033c <vprintfmt+0x210>
            if ((p = va_arg(ap, char *)) == NULL) {
  80034a:	6a22                	ld	s4,8(sp)
  80034c:	bd11                	j	800160 <vprintfmt+0x34>
    if (lflag >= 2) {
  80034e:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800350:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  800354:	00c7c363          	blt	a5,a2,80035a <vprintfmt+0x22e>
    else if (lflag) {
  800358:	ce25                	beqz	a2,8003d0 <vprintfmt+0x2a4>
        return va_arg(*ap, long);
  80035a:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  80035e:	08044d63          	bltz	s0,8003f8 <vprintfmt+0x2cc>
            num = getint(&ap, lflag);
  800362:	8622                	mv	a2,s0
  800364:	8a5e                	mv	s4,s7
  800366:	46a9                	li	a3,10
  800368:	b5f5                	j	800254 <vprintfmt+0x128>
            if (err < 0) {
  80036a:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80036e:	4661                	li	a2,24
            if (err < 0) {
  800370:	41f7d71b          	sraiw	a4,a5,0x1f
  800374:	8fb9                	xor	a5,a5,a4
  800376:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80037a:	02d64663          	blt	a2,a3,8003a6 <vprintfmt+0x27a>
  80037e:	00369713          	slli	a4,a3,0x3
  800382:	00000797          	auipc	a5,0x0
  800386:	3be78793          	addi	a5,a5,958 # 800740 <error_string>
  80038a:	97ba                	add	a5,a5,a4
  80038c:	639c                	ld	a5,0(a5)
  80038e:	cf81                	beqz	a5,8003a6 <vprintfmt+0x27a>
                printfmt(putch, putdat, "%s", p);
  800390:	86be                	mv	a3,a5
  800392:	00000617          	auipc	a2,0x0
  800396:	18e60613          	addi	a2,a2,398 # 800520 <main+0x5e>
  80039a:	85a6                	mv	a1,s1
  80039c:	854a                	mv	a0,s2
  80039e:	0e8000ef          	jal	800486 <printfmt>
            err = va_arg(ap, int);
  8003a2:	0a21                	addi	s4,s4,8
  8003a4:	bb75                	j	800160 <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  8003a6:	00000617          	auipc	a2,0x0
  8003aa:	16a60613          	addi	a2,a2,362 # 800510 <main+0x4e>
  8003ae:	85a6                	mv	a1,s1
  8003b0:	854a                	mv	a0,s2
  8003b2:	0d4000ef          	jal	800486 <printfmt>
            err = va_arg(ap, int);
  8003b6:	0a21                	addi	s4,s4,8
  8003b8:	b365                	j	800160 <vprintfmt+0x34>
            lflag ++;
  8003ba:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  8003bc:	8462                	mv	s0,s8
            goto reswitch;
  8003be:	b3e9                	j	800188 <vprintfmt+0x5c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003c0:	00044783          	lbu	a5,0(s0)
  8003c4:	0007851b          	sext.w	a0,a5
  8003c8:	d3c9                	beqz	a5,80034a <vprintfmt+0x21e>
  8003ca:	00140a13          	addi	s4,s0,1
  8003ce:	bf2d                	j	800308 <vprintfmt+0x1dc>
        return va_arg(*ap, int);
  8003d0:	000a2403          	lw	s0,0(s4)
  8003d4:	b769                	j	80035e <vprintfmt+0x232>
        return va_arg(*ap, unsigned int);
  8003d6:	000a6603          	lwu	a2,0(s4)
  8003da:	46a1                	li	a3,8
  8003dc:	8a3a                	mv	s4,a4
  8003de:	bd9d                	j	800254 <vprintfmt+0x128>
  8003e0:	000a6603          	lwu	a2,0(s4)
  8003e4:	46a9                	li	a3,10
  8003e6:	8a3a                	mv	s4,a4
  8003e8:	b5b5                	j	800254 <vprintfmt+0x128>
  8003ea:	000a6603          	lwu	a2,0(s4)
  8003ee:	46c1                	li	a3,16
  8003f0:	8a3a                	mv	s4,a4
  8003f2:	b58d                	j	800254 <vprintfmt+0x128>
                    putch(ch, putdat);
  8003f4:	9902                	jalr	s2
  8003f6:	bf15                	j	80032a <vprintfmt+0x1fe>
                putch('-', putdat);
  8003f8:	85a6                	mv	a1,s1
  8003fa:	02d00513          	li	a0,45
  8003fe:	9902                	jalr	s2
                num = -(long long)num;
  800400:	40800633          	neg	a2,s0
  800404:	8a5e                	mv	s4,s7
  800406:	46a9                	li	a3,10
  800408:	b5b1                	j	800254 <vprintfmt+0x128>
            if (width > 0 && padc != '-') {
  80040a:	01905663          	blez	s9,800416 <vprintfmt+0x2ea>
  80040e:	02d00793          	li	a5,45
  800412:	04fd9263          	bne	s11,a5,800456 <vprintfmt+0x32a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800416:	02800793          	li	a5,40
  80041a:	00000a17          	auipc	s4,0x0
  80041e:	0e7a0a13          	addi	s4,s4,231 # 800501 <main+0x3f>
  800422:	02800513          	li	a0,40
  800426:	b5cd                	j	800308 <vprintfmt+0x1dc>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800428:	85ea                	mv	a1,s10
  80042a:	8522                	mv	a0,s0
  80042c:	07a000ef          	jal	8004a6 <strnlen>
  800430:	40ac8cbb          	subw	s9,s9,a0
  800434:	01905963          	blez	s9,800446 <vprintfmt+0x31a>
                    putch(padc, putdat);
  800438:	2d81                	sext.w	s11,s11
  80043a:	85a6                	mv	a1,s1
  80043c:	856e                	mv	a0,s11
                for (width -= strnlen(p, precision); width > 0; width --) {
  80043e:	3cfd                	addiw	s9,s9,-1
                    putch(padc, putdat);
  800440:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  800442:	fe0c9ce3          	bnez	s9,80043a <vprintfmt+0x30e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800446:	00044783          	lbu	a5,0(s0)
  80044a:	0007851b          	sext.w	a0,a5
  80044e:	ea079de3          	bnez	a5,800308 <vprintfmt+0x1dc>
            if ((p = va_arg(ap, char *)) == NULL) {
  800452:	6a22                	ld	s4,8(sp)
  800454:	b331                	j	800160 <vprintfmt+0x34>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800456:	85ea                	mv	a1,s10
  800458:	00000517          	auipc	a0,0x0
  80045c:	0a850513          	addi	a0,a0,168 # 800500 <main+0x3e>
  800460:	046000ef          	jal	8004a6 <strnlen>
  800464:	40ac8cbb          	subw	s9,s9,a0
                p = "(null)";
  800468:	00000417          	auipc	s0,0x0
  80046c:	09840413          	addi	s0,s0,152 # 800500 <main+0x3e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800470:	00000a17          	auipc	s4,0x0
  800474:	091a0a13          	addi	s4,s4,145 # 800501 <main+0x3f>
  800478:	02800793          	li	a5,40
  80047c:	02800513          	li	a0,40
                for (width -= strnlen(p, precision); width > 0; width --) {
  800480:	fb904ce3          	bgtz	s9,800438 <vprintfmt+0x30c>
  800484:	b551                	j	800308 <vprintfmt+0x1dc>

0000000000800486 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800486:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  800488:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80048c:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80048e:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800490:	ec06                	sd	ra,24(sp)
  800492:	f83a                	sd	a4,48(sp)
  800494:	fc3e                	sd	a5,56(sp)
  800496:	e0c2                	sd	a6,64(sp)
  800498:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  80049a:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80049c:	c91ff0ef          	jal	80012c <vprintfmt>
}
  8004a0:	60e2                	ld	ra,24(sp)
  8004a2:	6161                	addi	sp,sp,80
  8004a4:	8082                	ret

00000000008004a6 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  8004a6:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  8004a8:	e589                	bnez	a1,8004b2 <strnlen+0xc>
  8004aa:	a811                	j	8004be <strnlen+0x18>
        cnt ++;
  8004ac:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  8004ae:	00f58863          	beq	a1,a5,8004be <strnlen+0x18>
  8004b2:	00f50733          	add	a4,a0,a5
  8004b6:	00074703          	lbu	a4,0(a4)
  8004ba:	fb6d                	bnez	a4,8004ac <strnlen+0x6>
  8004bc:	85be                	mv	a1,a5
    }
    return cnt;
}
  8004be:	852e                	mv	a0,a1
  8004c0:	8082                	ret

00000000008004c2 <main>:
#include <stdio.h>
#include <ulib.h>

int
main(void) {
  8004c2:	1141                	addi	sp,sp,-16
	// Never mind
    // asm volatile("int $14");
    exit(0);
  8004c4:	4501                	li	a0,0
main(void) {
  8004c6:	e406                	sd	ra,8(sp)
    exit(0);
  8004c8:	bd5ff0ef          	jal	80009c <exit>
