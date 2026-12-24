
obj/__user_forktree.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	0d4000ef          	jal	8000f4 <umain>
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
  80002e:	096000ef          	jal	8000c4 <sys_putc>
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
  800068:	120000ef          	jal	800188 <vprintfmt>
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

0000000000800088 <sys_fork>:
    register uint64_t a0 asm("a0") = num;
  800088:	4509                	li	a0,2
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

int
sys_fork(void) {
    return syscall(SYS_fork, 0, 0, 0, 0, 0);
}
  800098:	2501                	sext.w	a0,a0
  80009a:	8082                	ret

000000000080009c <sys_yield>:
    register uint64_t a0 asm("a0") = num;
  80009c:	4529                	li	a0,10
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
sys_yield(void) {
    return syscall(SYS_yield, 0, 0, 0, 0, 0);
}
  8000ac:	2501                	sext.w	a0,a0
  8000ae:	8082                	ret

00000000008000b0 <sys_getpid>:
    register uint64_t a0 asm("a0") = num;
  8000b0:	4549                	li	a0,18
    register uint64_t a1 asm("a1") = arg1;
  8000b2:	4581                	li	a1,0
    register uint64_t a2 asm("a2") = arg2;
  8000b4:	4601                	li	a2,0
    register uint64_t a3 asm("a3") = arg3;
  8000b6:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  8000b8:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  8000ba:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  8000bc:	00000073          	ecall
}

int
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}
  8000c0:	2501                	sext.w	a0,a0
  8000c2:	8082                	ret

00000000008000c4 <sys_putc>:

int
sys_putc(int64_t c) {
  8000c4:	85aa                	mv	a1,a0
    register uint64_t a2 asm("a2") = arg2;
  8000c6:	4601                	li	a2,0
    register uint64_t a0 asm("a0") = num;
  8000c8:	4579                	li	a0,30
    register uint64_t a3 asm("a3") = arg3;
  8000ca:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  8000cc:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  8000ce:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  8000d0:	00000073          	ecall
    return syscall(SYS_putc, c, 0, 0, 0, 0);
}
  8000d4:	2501                	sext.w	a0,a0
  8000d6:	8082                	ret

00000000008000d8 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8000d8:	1141                	addi	sp,sp,-16
  8000da:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  8000dc:	f99ff0ef          	jal	800074 <sys_exit>
    cprintf("BUG: exit failed.\n");
  8000e0:	00000517          	auipc	a0,0x0
  8000e4:	56850513          	addi	a0,a0,1384 # 800648 <main+0x1a>
  8000e8:	f59ff0ef          	jal	800040 <cprintf>
    while (1);
  8000ec:	a001                	j	8000ec <exit+0x14>

00000000008000ee <fork>:
}

int
fork(void) {
    return sys_fork();
  8000ee:	bf69                	j	800088 <sys_fork>

00000000008000f0 <yield>:
    return sys_wait(pid, store);
}

void
yield(void) {
    sys_yield();
  8000f0:	b775                	j	80009c <sys_yield>

00000000008000f2 <getpid>:
    return sys_kill(pid);
}

int
getpid(void) {
    return sys_getpid();
  8000f2:	bf7d                	j	8000b0 <sys_getpid>

00000000008000f4 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  8000f4:	1141                	addi	sp,sp,-16
  8000f6:	e406                	sd	ra,8(sp)
    int ret = main();
  8000f8:	536000ef          	jal	80062e <main>
    exit(ret);
  8000fc:	fddff0ef          	jal	8000d8 <exit>

0000000000800100 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800100:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800104:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800106:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80010a:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80010c:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800110:	f022                	sd	s0,32(sp)
  800112:	ec26                	sd	s1,24(sp)
  800114:	e84a                	sd	s2,16(sp)
  800116:	f406                	sd	ra,40(sp)
  800118:	84aa                	mv	s1,a0
  80011a:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  80011c:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  800120:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800122:	05067063          	bgeu	a2,a6,800162 <printnum+0x62>
  800126:	e44e                	sd	s3,8(sp)
  800128:	89be                	mv	s3,a5
        while (-- width > 0)
  80012a:	4785                	li	a5,1
  80012c:	00e7d763          	bge	a5,a4,80013a <printnum+0x3a>
            putch(padc, putdat);
  800130:	85ca                	mv	a1,s2
  800132:	854e                	mv	a0,s3
        while (-- width > 0)
  800134:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  800136:	9482                	jalr	s1
        while (-- width > 0)
  800138:	fc65                	bnez	s0,800130 <printnum+0x30>
  80013a:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  80013c:	1a02                	slli	s4,s4,0x20
  80013e:	020a5a13          	srli	s4,s4,0x20
  800142:	00000797          	auipc	a5,0x0
  800146:	51e78793          	addi	a5,a5,1310 # 800660 <main+0x32>
  80014a:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  80014c:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  80014e:	0007c503          	lbu	a0,0(a5)
}
  800152:	70a2                	ld	ra,40(sp)
  800154:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800156:	85ca                	mv	a1,s2
  800158:	87a6                	mv	a5,s1
}
  80015a:	6942                	ld	s2,16(sp)
  80015c:	64e2                	ld	s1,24(sp)
  80015e:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  800160:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  800162:	03065633          	divu	a2,a2,a6
  800166:	8722                	mv	a4,s0
  800168:	f99ff0ef          	jal	800100 <printnum>
  80016c:	bfc1                	j	80013c <printnum+0x3c>

000000000080016e <sprintputch>:
 * @ch:         the character will be printed
 * @b:          the buffer to place the character @ch
 * */
static void
sprintputch(int ch, struct sprintbuf *b) {
    b->cnt ++;
  80016e:	499c                	lw	a5,16(a1)
    if (b->buf < b->ebuf) {
  800170:	6198                	ld	a4,0(a1)
  800172:	6594                	ld	a3,8(a1)
    b->cnt ++;
  800174:	2785                	addiw	a5,a5,1
  800176:	c99c                	sw	a5,16(a1)
    if (b->buf < b->ebuf) {
  800178:	00d77763          	bgeu	a4,a3,800186 <sprintputch+0x18>
        *b->buf ++ = ch;
  80017c:	00170793          	addi	a5,a4,1
  800180:	e19c                	sd	a5,0(a1)
  800182:	00a70023          	sb	a0,0(a4)
    }
}
  800186:	8082                	ret

0000000000800188 <vprintfmt>:
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  800188:	7119                	addi	sp,sp,-128
  80018a:	f4a6                	sd	s1,104(sp)
  80018c:	f0ca                	sd	s2,96(sp)
  80018e:	ecce                	sd	s3,88(sp)
  800190:	e8d2                	sd	s4,80(sp)
  800192:	e4d6                	sd	s5,72(sp)
  800194:	e0da                	sd	s6,64(sp)
  800196:	f862                	sd	s8,48(sp)
  800198:	fc86                	sd	ra,120(sp)
  80019a:	f8a2                	sd	s0,112(sp)
  80019c:	fc5e                	sd	s7,56(sp)
  80019e:	f466                	sd	s9,40(sp)
  8001a0:	f06a                	sd	s10,32(sp)
  8001a2:	ec6e                	sd	s11,24(sp)
  8001a4:	892a                	mv	s2,a0
  8001a6:	84ae                	mv	s1,a1
  8001a8:	8c32                	mv	s8,a2
  8001aa:	8a36                	mv	s4,a3
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001ac:	02500993          	li	s3,37
        switch (ch = *(unsigned char *)fmt ++) {
  8001b0:	05500b13          	li	s6,85
  8001b4:	00000a97          	auipc	s5,0x0
  8001b8:	5c4a8a93          	addi	s5,s5,1476 # 800778 <main+0x14a>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001bc:	000c4503          	lbu	a0,0(s8)
  8001c0:	001c0413          	addi	s0,s8,1
  8001c4:	01350a63          	beq	a0,s3,8001d8 <vprintfmt+0x50>
            if (ch == '\0') {
  8001c8:	cd0d                	beqz	a0,800202 <vprintfmt+0x7a>
            putch(ch, putdat);
  8001ca:	85a6                	mv	a1,s1
  8001cc:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001ce:	00044503          	lbu	a0,0(s0)
  8001d2:	0405                	addi	s0,s0,1
  8001d4:	ff351ae3          	bne	a0,s3,8001c8 <vprintfmt+0x40>
        char padc = ' ';
  8001d8:	02000d93          	li	s11,32
        lflag = altflag = 0;
  8001dc:	4b81                	li	s7,0
  8001de:	4601                	li	a2,0
        width = precision = -1;
  8001e0:	5d7d                	li	s10,-1
  8001e2:	5cfd                	li	s9,-1
        switch (ch = *(unsigned char *)fmt ++) {
  8001e4:	00044683          	lbu	a3,0(s0)
  8001e8:	00140c13          	addi	s8,s0,1
  8001ec:	fdd6859b          	addiw	a1,a3,-35
  8001f0:	0ff5f593          	zext.b	a1,a1
  8001f4:	02bb6663          	bltu	s6,a1,800220 <vprintfmt+0x98>
  8001f8:	058a                	slli	a1,a1,0x2
  8001fa:	95d6                	add	a1,a1,s5
  8001fc:	4198                	lw	a4,0(a1)
  8001fe:	9756                	add	a4,a4,s5
  800200:	8702                	jr	a4
}
  800202:	70e6                	ld	ra,120(sp)
  800204:	7446                	ld	s0,112(sp)
  800206:	74a6                	ld	s1,104(sp)
  800208:	7906                	ld	s2,96(sp)
  80020a:	69e6                	ld	s3,88(sp)
  80020c:	6a46                	ld	s4,80(sp)
  80020e:	6aa6                	ld	s5,72(sp)
  800210:	6b06                	ld	s6,64(sp)
  800212:	7be2                	ld	s7,56(sp)
  800214:	7c42                	ld	s8,48(sp)
  800216:	7ca2                	ld	s9,40(sp)
  800218:	7d02                	ld	s10,32(sp)
  80021a:	6de2                	ld	s11,24(sp)
  80021c:	6109                	addi	sp,sp,128
  80021e:	8082                	ret
            putch('%', putdat);
  800220:	85a6                	mv	a1,s1
  800222:	02500513          	li	a0,37
  800226:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  800228:	fff44703          	lbu	a4,-1(s0)
  80022c:	02500793          	li	a5,37
  800230:	8c22                	mv	s8,s0
  800232:	f8f705e3          	beq	a4,a5,8001bc <vprintfmt+0x34>
  800236:	02500713          	li	a4,37
  80023a:	ffec4783          	lbu	a5,-2(s8)
  80023e:	1c7d                	addi	s8,s8,-1
  800240:	fee79de3          	bne	a5,a4,80023a <vprintfmt+0xb2>
  800244:	bfa5                	j	8001bc <vprintfmt+0x34>
                ch = *fmt;
  800246:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  80024a:	4725                	li	a4,9
                precision = precision * 10 + ch - '0';
  80024c:	fd068d1b          	addiw	s10,a3,-48
                if (ch < '0' || ch > '9') {
  800250:	fd07859b          	addiw	a1,a5,-48
                ch = *fmt;
  800254:	0007869b          	sext.w	a3,a5
        switch (ch = *(unsigned char *)fmt ++) {
  800258:	8462                	mv	s0,s8
                if (ch < '0' || ch > '9') {
  80025a:	02b76563          	bltu	a4,a1,800284 <vprintfmt+0xfc>
  80025e:	4525                	li	a0,9
                ch = *fmt;
  800260:	00144783          	lbu	a5,1(s0)
                precision = precision * 10 + ch - '0';
  800264:	002d171b          	slliw	a4,s10,0x2
  800268:	01a7073b          	addw	a4,a4,s10
  80026c:	0017171b          	slliw	a4,a4,0x1
  800270:	9f35                	addw	a4,a4,a3
                if (ch < '0' || ch > '9') {
  800272:	fd07859b          	addiw	a1,a5,-48
            for (precision = 0; ; ++ fmt) {
  800276:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  800278:	fd070d1b          	addiw	s10,a4,-48
                ch = *fmt;
  80027c:	0007869b          	sext.w	a3,a5
                if (ch < '0' || ch > '9') {
  800280:	feb570e3          	bgeu	a0,a1,800260 <vprintfmt+0xd8>
            if (width < 0)
  800284:	f60cd0e3          	bgez	s9,8001e4 <vprintfmt+0x5c>
                width = precision, precision = -1;
  800288:	8cea                	mv	s9,s10
  80028a:	5d7d                	li	s10,-1
  80028c:	bfa1                	j	8001e4 <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  80028e:	8db6                	mv	s11,a3
  800290:	8462                	mv	s0,s8
  800292:	bf89                	j	8001e4 <vprintfmt+0x5c>
  800294:	8462                	mv	s0,s8
            altflag = 1;
  800296:	4b85                	li	s7,1
            goto reswitch;
  800298:	b7b1                	j	8001e4 <vprintfmt+0x5c>
    if (lflag >= 2) {
  80029a:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80029c:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002a0:	00c7c463          	blt	a5,a2,8002a8 <vprintfmt+0x120>
    else if (lflag) {
  8002a4:	1a060163          	beqz	a2,800446 <vprintfmt+0x2be>
        return va_arg(*ap, unsigned long);
  8002a8:	000a3603          	ld	a2,0(s4)
  8002ac:	46c1                	li	a3,16
  8002ae:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  8002b0:	000d879b          	sext.w	a5,s11
  8002b4:	8766                	mv	a4,s9
  8002b6:	85a6                	mv	a1,s1
  8002b8:	854a                	mv	a0,s2
  8002ba:	e47ff0ef          	jal	800100 <printnum>
            break;
  8002be:	bdfd                	j	8001bc <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  8002c0:	000a2503          	lw	a0,0(s4)
  8002c4:	85a6                	mv	a1,s1
  8002c6:	0a21                	addi	s4,s4,8
  8002c8:	9902                	jalr	s2
            break;
  8002ca:	bdcd                	j	8001bc <vprintfmt+0x34>
    if (lflag >= 2) {
  8002cc:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002ce:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002d2:	00c7c463          	blt	a5,a2,8002da <vprintfmt+0x152>
    else if (lflag) {
  8002d6:	16060363          	beqz	a2,80043c <vprintfmt+0x2b4>
        return va_arg(*ap, unsigned long);
  8002da:	000a3603          	ld	a2,0(s4)
  8002de:	46a9                	li	a3,10
  8002e0:	8a3a                	mv	s4,a4
  8002e2:	b7f9                	j	8002b0 <vprintfmt+0x128>
            putch('0', putdat);
  8002e4:	85a6                	mv	a1,s1
  8002e6:	03000513          	li	a0,48
  8002ea:	9902                	jalr	s2
            putch('x', putdat);
  8002ec:	85a6                	mv	a1,s1
  8002ee:	07800513          	li	a0,120
  8002f2:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002f4:	000a3603          	ld	a2,0(s4)
            goto number;
  8002f8:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002fa:	0a21                	addi	s4,s4,8
            goto number;
  8002fc:	bf55                	j	8002b0 <vprintfmt+0x128>
            putch(ch, putdat);
  8002fe:	85a6                	mv	a1,s1
  800300:	02500513          	li	a0,37
  800304:	9902                	jalr	s2
            break;
  800306:	bd5d                	j	8001bc <vprintfmt+0x34>
            precision = va_arg(ap, int);
  800308:	000a2d03          	lw	s10,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  80030c:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  80030e:	0a21                	addi	s4,s4,8
            goto process_precision;
  800310:	bf95                	j	800284 <vprintfmt+0xfc>
    if (lflag >= 2) {
  800312:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800314:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800318:	00c7c463          	blt	a5,a2,800320 <vprintfmt+0x198>
    else if (lflag) {
  80031c:	10060b63          	beqz	a2,800432 <vprintfmt+0x2aa>
        return va_arg(*ap, unsigned long);
  800320:	000a3603          	ld	a2,0(s4)
  800324:	46a1                	li	a3,8
  800326:	8a3a                	mv	s4,a4
  800328:	b761                	j	8002b0 <vprintfmt+0x128>
            if (width < 0)
  80032a:	fffcc793          	not	a5,s9
  80032e:	97fd                	srai	a5,a5,0x3f
  800330:	00fcf7b3          	and	a5,s9,a5
  800334:	00078c9b          	sext.w	s9,a5
        switch (ch = *(unsigned char *)fmt ++) {
  800338:	8462                	mv	s0,s8
            goto reswitch;
  80033a:	b56d                	j	8001e4 <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  80033c:	000a3403          	ld	s0,0(s4)
  800340:	008a0793          	addi	a5,s4,8
  800344:	e43e                	sd	a5,8(sp)
  800346:	12040063          	beqz	s0,800466 <vprintfmt+0x2de>
            if (width > 0 && padc != '-') {
  80034a:	0d905963          	blez	s9,80041c <vprintfmt+0x294>
  80034e:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800352:	00140a13          	addi	s4,s0,1
            if (width > 0 && padc != '-') {
  800356:	12fd9763          	bne	s11,a5,800484 <vprintfmt+0x2fc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80035a:	00044783          	lbu	a5,0(s0)
  80035e:	0007851b          	sext.w	a0,a5
  800362:	cb9d                	beqz	a5,800398 <vprintfmt+0x210>
  800364:	547d                	li	s0,-1
                if (altflag && (ch < ' ' || ch > '~')) {
  800366:	05e00d93          	li	s11,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80036a:	000d4563          	bltz	s10,800374 <vprintfmt+0x1ec>
  80036e:	3d7d                	addiw	s10,s10,-1
  800370:	028d0263          	beq	s10,s0,800394 <vprintfmt+0x20c>
                    putch('?', putdat);
  800374:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  800376:	0c0b8d63          	beqz	s7,800450 <vprintfmt+0x2c8>
  80037a:	3781                	addiw	a5,a5,-32
  80037c:	0cfdfa63          	bgeu	s11,a5,800450 <vprintfmt+0x2c8>
                    putch('?', putdat);
  800380:	03f00513          	li	a0,63
  800384:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800386:	000a4783          	lbu	a5,0(s4)
  80038a:	3cfd                	addiw	s9,s9,-1
  80038c:	0a05                	addi	s4,s4,1
  80038e:	0007851b          	sext.w	a0,a5
  800392:	ffe1                	bnez	a5,80036a <vprintfmt+0x1e2>
            for (; width > 0; width --) {
  800394:	01905963          	blez	s9,8003a6 <vprintfmt+0x21e>
                putch(' ', putdat);
  800398:	85a6                	mv	a1,s1
  80039a:	02000513          	li	a0,32
            for (; width > 0; width --) {
  80039e:	3cfd                	addiw	s9,s9,-1
                putch(' ', putdat);
  8003a0:	9902                	jalr	s2
            for (; width > 0; width --) {
  8003a2:	fe0c9be3          	bnez	s9,800398 <vprintfmt+0x210>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003a6:	6a22                	ld	s4,8(sp)
  8003a8:	bd11                	j	8001bc <vprintfmt+0x34>
    if (lflag >= 2) {
  8003aa:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8003ac:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  8003b0:	00c7c363          	blt	a5,a2,8003b6 <vprintfmt+0x22e>
    else if (lflag) {
  8003b4:	ce25                	beqz	a2,80042c <vprintfmt+0x2a4>
        return va_arg(*ap, long);
  8003b6:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  8003ba:	08044d63          	bltz	s0,800454 <vprintfmt+0x2cc>
            num = getint(&ap, lflag);
  8003be:	8622                	mv	a2,s0
  8003c0:	8a5e                	mv	s4,s7
  8003c2:	46a9                	li	a3,10
  8003c4:	b5f5                	j	8002b0 <vprintfmt+0x128>
            if (err < 0) {
  8003c6:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003ca:	4661                	li	a2,24
            if (err < 0) {
  8003cc:	41f7d71b          	sraiw	a4,a5,0x1f
  8003d0:	8fb9                	xor	a5,a5,a4
  8003d2:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003d6:	02d64663          	blt	a2,a3,800402 <vprintfmt+0x27a>
  8003da:	00369713          	slli	a4,a3,0x3
  8003de:	00000797          	auipc	a5,0x0
  8003e2:	4f278793          	addi	a5,a5,1266 # 8008d0 <error_string>
  8003e6:	97ba                	add	a5,a5,a4
  8003e8:	639c                	ld	a5,0(a5)
  8003ea:	cf81                	beqz	a5,800402 <vprintfmt+0x27a>
                printfmt(putch, putdat, "%s", p);
  8003ec:	86be                	mv	a3,a5
  8003ee:	00000617          	auipc	a2,0x0
  8003f2:	2a260613          	addi	a2,a2,674 # 800690 <main+0x62>
  8003f6:	85a6                	mv	a1,s1
  8003f8:	854a                	mv	a0,s2
  8003fa:	0e8000ef          	jal	8004e2 <printfmt>
            err = va_arg(ap, int);
  8003fe:	0a21                	addi	s4,s4,8
  800400:	bb75                	j	8001bc <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  800402:	00000617          	auipc	a2,0x0
  800406:	27e60613          	addi	a2,a2,638 # 800680 <main+0x52>
  80040a:	85a6                	mv	a1,s1
  80040c:	854a                	mv	a0,s2
  80040e:	0d4000ef          	jal	8004e2 <printfmt>
            err = va_arg(ap, int);
  800412:	0a21                	addi	s4,s4,8
  800414:	b365                	j	8001bc <vprintfmt+0x34>
            lflag ++;
  800416:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  800418:	8462                	mv	s0,s8
            goto reswitch;
  80041a:	b3e9                	j	8001e4 <vprintfmt+0x5c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80041c:	00044783          	lbu	a5,0(s0)
  800420:	0007851b          	sext.w	a0,a5
  800424:	d3c9                	beqz	a5,8003a6 <vprintfmt+0x21e>
  800426:	00140a13          	addi	s4,s0,1
  80042a:	bf2d                	j	800364 <vprintfmt+0x1dc>
        return va_arg(*ap, int);
  80042c:	000a2403          	lw	s0,0(s4)
  800430:	b769                	j	8003ba <vprintfmt+0x232>
        return va_arg(*ap, unsigned int);
  800432:	000a6603          	lwu	a2,0(s4)
  800436:	46a1                	li	a3,8
  800438:	8a3a                	mv	s4,a4
  80043a:	bd9d                	j	8002b0 <vprintfmt+0x128>
  80043c:	000a6603          	lwu	a2,0(s4)
  800440:	46a9                	li	a3,10
  800442:	8a3a                	mv	s4,a4
  800444:	b5b5                	j	8002b0 <vprintfmt+0x128>
  800446:	000a6603          	lwu	a2,0(s4)
  80044a:	46c1                	li	a3,16
  80044c:	8a3a                	mv	s4,a4
  80044e:	b58d                	j	8002b0 <vprintfmt+0x128>
                    putch(ch, putdat);
  800450:	9902                	jalr	s2
  800452:	bf15                	j	800386 <vprintfmt+0x1fe>
                putch('-', putdat);
  800454:	85a6                	mv	a1,s1
  800456:	02d00513          	li	a0,45
  80045a:	9902                	jalr	s2
                num = -(long long)num;
  80045c:	40800633          	neg	a2,s0
  800460:	8a5e                	mv	s4,s7
  800462:	46a9                	li	a3,10
  800464:	b5b1                	j	8002b0 <vprintfmt+0x128>
            if (width > 0 && padc != '-') {
  800466:	01905663          	blez	s9,800472 <vprintfmt+0x2ea>
  80046a:	02d00793          	li	a5,45
  80046e:	04fd9263          	bne	s11,a5,8004b2 <vprintfmt+0x32a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800472:	02800793          	li	a5,40
  800476:	00000a17          	auipc	s4,0x0
  80047a:	203a0a13          	addi	s4,s4,515 # 800679 <main+0x4b>
  80047e:	02800513          	li	a0,40
  800482:	b5cd                	j	800364 <vprintfmt+0x1dc>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800484:	85ea                	mv	a1,s10
  800486:	8522                	mv	a0,s0
  800488:	0da000ef          	jal	800562 <strnlen>
  80048c:	40ac8cbb          	subw	s9,s9,a0
  800490:	01905963          	blez	s9,8004a2 <vprintfmt+0x31a>
                    putch(padc, putdat);
  800494:	2d81                	sext.w	s11,s11
  800496:	85a6                	mv	a1,s1
  800498:	856e                	mv	a0,s11
                for (width -= strnlen(p, precision); width > 0; width --) {
  80049a:	3cfd                	addiw	s9,s9,-1
                    putch(padc, putdat);
  80049c:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  80049e:	fe0c9ce3          	bnez	s9,800496 <vprintfmt+0x30e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004a2:	00044783          	lbu	a5,0(s0)
  8004a6:	0007851b          	sext.w	a0,a5
  8004aa:	ea079de3          	bnez	a5,800364 <vprintfmt+0x1dc>
            if ((p = va_arg(ap, char *)) == NULL) {
  8004ae:	6a22                	ld	s4,8(sp)
  8004b0:	b331                	j	8001bc <vprintfmt+0x34>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004b2:	85ea                	mv	a1,s10
  8004b4:	00000517          	auipc	a0,0x0
  8004b8:	1c450513          	addi	a0,a0,452 # 800678 <main+0x4a>
  8004bc:	0a6000ef          	jal	800562 <strnlen>
  8004c0:	40ac8cbb          	subw	s9,s9,a0
                p = "(null)";
  8004c4:	00000417          	auipc	s0,0x0
  8004c8:	1b440413          	addi	s0,s0,436 # 800678 <main+0x4a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004cc:	00000a17          	auipc	s4,0x0
  8004d0:	1ada0a13          	addi	s4,s4,429 # 800679 <main+0x4b>
  8004d4:	02800793          	li	a5,40
  8004d8:	02800513          	li	a0,40
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004dc:	fb904ce3          	bgtz	s9,800494 <vprintfmt+0x30c>
  8004e0:	b551                	j	800364 <vprintfmt+0x1dc>

00000000008004e2 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004e2:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  8004e4:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004e8:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004ea:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004ec:	ec06                	sd	ra,24(sp)
  8004ee:	f83a                	sd	a4,48(sp)
  8004f0:	fc3e                	sd	a5,56(sp)
  8004f2:	e0c2                	sd	a6,64(sp)
  8004f4:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  8004f6:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004f8:	c91ff0ef          	jal	800188 <vprintfmt>
}
  8004fc:	60e2                	ld	ra,24(sp)
  8004fe:	6161                	addi	sp,sp,80
  800500:	8082                	ret

0000000000800502 <snprintf>:
 * @str:        the buffer to place the result into
 * @size:       the size of buffer, including the trailing null space
 * @fmt:        the format string to use
 * */
int
snprintf(char *str, size_t size, const char *fmt, ...) {
  800502:	711d                	addi	sp,sp,-96
 * Call this function if you are already dealing with a va_list.
 * Or you probably want snprintf() instead.
 * */
int
vsnprintf(char *str, size_t size, const char *fmt, va_list ap) {
    struct sprintbuf b = {str, str + size - 1, 0};
  800504:	15fd                	addi	a1,a1,-1
    va_start(ap, fmt);
  800506:	03810313          	addi	t1,sp,56
    struct sprintbuf b = {str, str + size - 1, 0};
  80050a:	95aa                	add	a1,a1,a0
snprintf(char *str, size_t size, const char *fmt, ...) {
  80050c:	f406                	sd	ra,40(sp)
  80050e:	fc36                	sd	a3,56(sp)
  800510:	e0ba                	sd	a4,64(sp)
  800512:	e4be                	sd	a5,72(sp)
  800514:	e8c2                	sd	a6,80(sp)
  800516:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
  800518:	e01a                	sd	t1,0(sp)
    struct sprintbuf b = {str, str + size - 1, 0};
  80051a:	e42a                	sd	a0,8(sp)
  80051c:	e82e                	sd	a1,16(sp)
  80051e:	cc02                	sw	zero,24(sp)
    if (str == NULL || b.buf > b.ebuf) {
  800520:	c115                	beqz	a0,800544 <snprintf+0x42>
  800522:	02a5e163          	bltu	a1,a0,800544 <snprintf+0x42>
        return -E_INVAL;
    }
    // print the string to the buffer
    vprintfmt((void*)sprintputch, &b, fmt, ap);
  800526:	00000517          	auipc	a0,0x0
  80052a:	c4850513          	addi	a0,a0,-952 # 80016e <sprintputch>
  80052e:	869a                	mv	a3,t1
  800530:	002c                	addi	a1,sp,8
  800532:	c57ff0ef          	jal	800188 <vprintfmt>
    // null terminate the buffer
    *b.buf = '\0';
  800536:	67a2                	ld	a5,8(sp)
  800538:	00078023          	sb	zero,0(a5)
    return b.cnt;
  80053c:	4562                	lw	a0,24(sp)
}
  80053e:	70a2                	ld	ra,40(sp)
  800540:	6125                	addi	sp,sp,96
  800542:	8082                	ret
        return -E_INVAL;
  800544:	5575                	li	a0,-3
  800546:	bfe5                	j	80053e <snprintf+0x3c>

0000000000800548 <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
  800548:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
  80054c:	872a                	mv	a4,a0
    size_t cnt = 0;
  80054e:	4501                	li	a0,0
    while (*s ++ != '\0') {
  800550:	cb81                	beqz	a5,800560 <strlen+0x18>
        cnt ++;
  800552:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
  800554:	00a707b3          	add	a5,a4,a0
  800558:	0007c783          	lbu	a5,0(a5)
  80055c:	fbfd                	bnez	a5,800552 <strlen+0xa>
  80055e:	8082                	ret
    }
    return cnt;
}
  800560:	8082                	ret

0000000000800562 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800562:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  800564:	e589                	bnez	a1,80056e <strnlen+0xc>
  800566:	a811                	j	80057a <strnlen+0x18>
        cnt ++;
  800568:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  80056a:	00f58863          	beq	a1,a5,80057a <strnlen+0x18>
  80056e:	00f50733          	add	a4,a0,a5
  800572:	00074703          	lbu	a4,0(a4)
  800576:	fb6d                	bnez	a4,800568 <strnlen+0x6>
  800578:	85be                	mv	a1,a5
    }
    return cnt;
}
  80057a:	852e                	mv	a0,a1
  80057c:	8082                	ret

000000000080057e <forktree>:
        exit(0);
    }
}

void
forktree(const char *cur) {
  80057e:	1101                	addi	sp,sp,-32
  800580:	ec06                	sd	ra,24(sp)
  800582:	e822                	sd	s0,16(sp)
  800584:	842a                	mv	s0,a0
    cprintf("%04x: I am '%s'\n", getpid(), cur);
  800586:	b6dff0ef          	jal	8000f2 <getpid>
  80058a:	85aa                	mv	a1,a0
  80058c:	8622                	mv	a2,s0
  80058e:	00000517          	auipc	a0,0x0
  800592:	1ca50513          	addi	a0,a0,458 # 800758 <main+0x12a>
  800596:	aabff0ef          	jal	800040 <cprintf>

    forkchild(cur, '0');
  80059a:	03000593          	li	a1,48
  80059e:	8522                	mv	a0,s0
  8005a0:	044000ef          	jal	8005e4 <forkchild>
    if (strlen(cur) >= DEPTH)
  8005a4:	8522                	mv	a0,s0
  8005a6:	fa3ff0ef          	jal	800548 <strlen>
  8005aa:	478d                	li	a5,3
  8005ac:	00a7f663          	bgeu	a5,a0,8005b8 <forktree+0x3a>
    forkchild(cur, '1');
}
  8005b0:	60e2                	ld	ra,24(sp)
  8005b2:	6442                	ld	s0,16(sp)
  8005b4:	6105                	addi	sp,sp,32
  8005b6:	8082                	ret
    snprintf(nxt, DEPTH + 1, "%s%c", cur, branch);
  8005b8:	03100713          	li	a4,49
  8005bc:	86a2                	mv	a3,s0
  8005be:	00000617          	auipc	a2,0x0
  8005c2:	1b260613          	addi	a2,a2,434 # 800770 <main+0x142>
  8005c6:	4595                	li	a1,5
  8005c8:	0028                	addi	a0,sp,8
  8005ca:	f39ff0ef          	jal	800502 <snprintf>
    if (fork() == 0) {
  8005ce:	b21ff0ef          	jal	8000ee <fork>
  8005d2:	fd79                	bnez	a0,8005b0 <forktree+0x32>
        forktree(nxt);
  8005d4:	0028                	addi	a0,sp,8
  8005d6:	fa9ff0ef          	jal	80057e <forktree>
        yield();
  8005da:	b17ff0ef          	jal	8000f0 <yield>
        exit(0);
  8005de:	4501                	li	a0,0
  8005e0:	af9ff0ef          	jal	8000d8 <exit>

00000000008005e4 <forkchild>:
forkchild(const char *cur, char branch) {
  8005e4:	7179                	addi	sp,sp,-48
  8005e6:	f022                	sd	s0,32(sp)
  8005e8:	ec26                	sd	s1,24(sp)
  8005ea:	f406                	sd	ra,40(sp)
  8005ec:	842a                	mv	s0,a0
  8005ee:	84ae                	mv	s1,a1
    if (strlen(cur) >= DEPTH)
  8005f0:	f59ff0ef          	jal	800548 <strlen>
  8005f4:	478d                	li	a5,3
  8005f6:	00a7f763          	bgeu	a5,a0,800604 <forkchild+0x20>
}
  8005fa:	70a2                	ld	ra,40(sp)
  8005fc:	7402                	ld	s0,32(sp)
  8005fe:	64e2                	ld	s1,24(sp)
  800600:	6145                	addi	sp,sp,48
  800602:	8082                	ret
    snprintf(nxt, DEPTH + 1, "%s%c", cur, branch);
  800604:	8726                	mv	a4,s1
  800606:	86a2                	mv	a3,s0
  800608:	00000617          	auipc	a2,0x0
  80060c:	16860613          	addi	a2,a2,360 # 800770 <main+0x142>
  800610:	4595                	li	a1,5
  800612:	0028                	addi	a0,sp,8
  800614:	eefff0ef          	jal	800502 <snprintf>
    if (fork() == 0) {
  800618:	ad7ff0ef          	jal	8000ee <fork>
  80061c:	fd79                	bnez	a0,8005fa <forkchild+0x16>
        forktree(nxt);
  80061e:	0028                	addi	a0,sp,8
  800620:	f5fff0ef          	jal	80057e <forktree>
        yield();
  800624:	acdff0ef          	jal	8000f0 <yield>
        exit(0);
  800628:	4501                	li	a0,0
  80062a:	aafff0ef          	jal	8000d8 <exit>

000000000080062e <main>:

int
main(void) {
  80062e:	1141                	addi	sp,sp,-16
    forktree("");
  800630:	00000517          	auipc	a0,0x0
  800634:	13850513          	addi	a0,a0,312 # 800768 <main+0x13a>
main(void) {
  800638:	e406                	sd	ra,8(sp)
    forktree("");
  80063a:	f45ff0ef          	jal	80057e <forktree>
    return 0;
}
  80063e:	60a2                	ld	ra,8(sp)
  800640:	4501                	li	a0,0
  800642:	0141                	addi	sp,sp,16
  800644:	8082                	ret
