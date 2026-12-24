
obj/__user_testbss.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	0f2000ef          	jal	800112 <umain>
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
  800038:	59c50513          	addi	a0,a0,1436 # 8005d0 <main+0xae>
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
  800058:	59c50513          	addi	a0,a0,1436 # 8005f0 <main+0xce>
  80005c:	044000ef          	jal	8000a0 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  800060:	5559                	li	a0,-10
  800062:	09a000ef          	jal	8000fc <exit>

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
  80006e:	07a000ef          	jal	8000e8 <sys_putc>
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
  800094:	0f8000ef          	jal	80018c <vprintfmt>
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
  8000c8:	0c4000ef          	jal	80018c <vprintfmt>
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

00000000008000e8 <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}

int
sys_putc(int64_t c) {
  8000e8:	85aa                	mv	a1,a0
    register uint64_t a2 asm("a2") = arg2;
  8000ea:	4601                	li	a2,0
    register uint64_t a0 asm("a0") = num;
  8000ec:	4579                	li	a0,30
    register uint64_t a3 asm("a3") = arg3;
  8000ee:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  8000f0:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  8000f2:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  8000f4:	00000073          	ecall
    return syscall(SYS_putc, c, 0, 0, 0, 0);
}
  8000f8:	2501                	sext.w	a0,a0
  8000fa:	8082                	ret

00000000008000fc <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  8000fc:	1141                	addi	sp,sp,-16
  8000fe:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  800100:	fd5ff0ef          	jal	8000d4 <sys_exit>
    cprintf("BUG: exit failed.\n");
  800104:	00000517          	auipc	a0,0x0
  800108:	4f450513          	addi	a0,a0,1268 # 8005f8 <main+0xd6>
  80010c:	f95ff0ef          	jal	8000a0 <cprintf>
    while (1);
  800110:	a001                	j	800110 <exit+0x14>

0000000000800112 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800112:	1141                	addi	sp,sp,-16
  800114:	e406                	sd	ra,8(sp)
    int ret = main();
  800116:	40c000ef          	jal	800522 <main>
    exit(ret);
  80011a:	fe3ff0ef          	jal	8000fc <exit>

000000000080011e <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  80011e:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800122:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800124:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800128:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80012a:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  80012e:	f022                	sd	s0,32(sp)
  800130:	ec26                	sd	s1,24(sp)
  800132:	e84a                	sd	s2,16(sp)
  800134:	f406                	sd	ra,40(sp)
  800136:	84aa                	mv	s1,a0
  800138:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  80013a:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  80013e:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800140:	05067063          	bgeu	a2,a6,800180 <printnum+0x62>
  800144:	e44e                	sd	s3,8(sp)
  800146:	89be                	mv	s3,a5
        while (-- width > 0)
  800148:	4785                	li	a5,1
  80014a:	00e7d763          	bge	a5,a4,800158 <printnum+0x3a>
            putch(padc, putdat);
  80014e:	85ca                	mv	a1,s2
  800150:	854e                	mv	a0,s3
        while (-- width > 0)
  800152:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  800154:	9482                	jalr	s1
        while (-- width > 0)
  800156:	fc65                	bnez	s0,80014e <printnum+0x30>
  800158:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  80015a:	1a02                	slli	s4,s4,0x20
  80015c:	020a5a13          	srli	s4,s4,0x20
  800160:	00000797          	auipc	a5,0x0
  800164:	4b078793          	addi	a5,a5,1200 # 800610 <main+0xee>
  800168:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  80016a:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  80016c:	0007c503          	lbu	a0,0(a5)
}
  800170:	70a2                	ld	ra,40(sp)
  800172:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  800174:	85ca                	mv	a1,s2
  800176:	87a6                	mv	a5,s1
}
  800178:	6942                	ld	s2,16(sp)
  80017a:	64e2                	ld	s1,24(sp)
  80017c:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  80017e:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  800180:	03065633          	divu	a2,a2,a6
  800184:	8722                	mv	a4,s0
  800186:	f99ff0ef          	jal	80011e <printnum>
  80018a:	bfc1                	j	80015a <printnum+0x3c>

000000000080018c <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  80018c:	7119                	addi	sp,sp,-128
  80018e:	f4a6                	sd	s1,104(sp)
  800190:	f0ca                	sd	s2,96(sp)
  800192:	ecce                	sd	s3,88(sp)
  800194:	e8d2                	sd	s4,80(sp)
  800196:	e4d6                	sd	s5,72(sp)
  800198:	e0da                	sd	s6,64(sp)
  80019a:	f862                	sd	s8,48(sp)
  80019c:	fc86                	sd	ra,120(sp)
  80019e:	f8a2                	sd	s0,112(sp)
  8001a0:	fc5e                	sd	s7,56(sp)
  8001a2:	f466                	sd	s9,40(sp)
  8001a4:	f06a                	sd	s10,32(sp)
  8001a6:	ec6e                	sd	s11,24(sp)
  8001a8:	892a                	mv	s2,a0
  8001aa:	84ae                	mv	s1,a1
  8001ac:	8c32                	mv	s8,a2
  8001ae:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001b0:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  8001b4:	05500b13          	li	s6,85
  8001b8:	00000a97          	auipc	s5,0x0
  8001bc:	614a8a93          	addi	s5,s5,1556 # 8007cc <main+0x2aa>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001c0:	000c4503          	lbu	a0,0(s8)
  8001c4:	001c0413          	addi	s0,s8,1
  8001c8:	01350a63          	beq	a0,s3,8001dc <vprintfmt+0x50>
            if (ch == '\0') {
  8001cc:	cd0d                	beqz	a0,800206 <vprintfmt+0x7a>
            putch(ch, putdat);
  8001ce:	85a6                	mv	a1,s1
  8001d0:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001d2:	00044503          	lbu	a0,0(s0)
  8001d6:	0405                	addi	s0,s0,1
  8001d8:	ff351ae3          	bne	a0,s3,8001cc <vprintfmt+0x40>
        char padc = ' ';
  8001dc:	02000d93          	li	s11,32
        lflag = altflag = 0;
  8001e0:	4b81                	li	s7,0
  8001e2:	4601                	li	a2,0
        width = precision = -1;
  8001e4:	5d7d                	li	s10,-1
  8001e6:	5cfd                	li	s9,-1
        switch (ch = *(unsigned char *)fmt ++) {
  8001e8:	00044683          	lbu	a3,0(s0)
  8001ec:	00140c13          	addi	s8,s0,1
  8001f0:	fdd6859b          	addiw	a1,a3,-35
  8001f4:	0ff5f593          	zext.b	a1,a1
  8001f8:	02bb6663          	bltu	s6,a1,800224 <vprintfmt+0x98>
  8001fc:	058a                	slli	a1,a1,0x2
  8001fe:	95d6                	add	a1,a1,s5
  800200:	4198                	lw	a4,0(a1)
  800202:	9756                	add	a4,a4,s5
  800204:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  800206:	70e6                	ld	ra,120(sp)
  800208:	7446                	ld	s0,112(sp)
  80020a:	74a6                	ld	s1,104(sp)
  80020c:	7906                	ld	s2,96(sp)
  80020e:	69e6                	ld	s3,88(sp)
  800210:	6a46                	ld	s4,80(sp)
  800212:	6aa6                	ld	s5,72(sp)
  800214:	6b06                	ld	s6,64(sp)
  800216:	7be2                	ld	s7,56(sp)
  800218:	7c42                	ld	s8,48(sp)
  80021a:	7ca2                	ld	s9,40(sp)
  80021c:	7d02                	ld	s10,32(sp)
  80021e:	6de2                	ld	s11,24(sp)
  800220:	6109                	addi	sp,sp,128
  800222:	8082                	ret
            putch('%', putdat);
  800224:	85a6                	mv	a1,s1
  800226:	02500513          	li	a0,37
  80022a:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  80022c:	fff44703          	lbu	a4,-1(s0)
  800230:	02500793          	li	a5,37
  800234:	8c22                	mv	s8,s0
  800236:	f8f705e3          	beq	a4,a5,8001c0 <vprintfmt+0x34>
  80023a:	02500713          	li	a4,37
  80023e:	ffec4783          	lbu	a5,-2(s8)
  800242:	1c7d                	addi	s8,s8,-1
  800244:	fee79de3          	bne	a5,a4,80023e <vprintfmt+0xb2>
  800248:	bfa5                	j	8001c0 <vprintfmt+0x34>
                ch = *fmt;
  80024a:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  80024e:	4725                	li	a4,9
                precision = precision * 10 + ch - '0';
  800250:	fd068d1b          	addiw	s10,a3,-48
                if (ch < '0' || ch > '9') {
  800254:	fd07859b          	addiw	a1,a5,-48
                ch = *fmt;
  800258:	0007869b          	sext.w	a3,a5
        switch (ch = *(unsigned char *)fmt ++) {
  80025c:	8462                	mv	s0,s8
                if (ch < '0' || ch > '9') {
  80025e:	02b76563          	bltu	a4,a1,800288 <vprintfmt+0xfc>
  800262:	4525                	li	a0,9
                ch = *fmt;
  800264:	00144783          	lbu	a5,1(s0)
                precision = precision * 10 + ch - '0';
  800268:	002d171b          	slliw	a4,s10,0x2
  80026c:	01a7073b          	addw	a4,a4,s10
  800270:	0017171b          	slliw	a4,a4,0x1
  800274:	9f35                	addw	a4,a4,a3
                if (ch < '0' || ch > '9') {
  800276:	fd07859b          	addiw	a1,a5,-48
            for (precision = 0; ; ++ fmt) {
  80027a:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  80027c:	fd070d1b          	addiw	s10,a4,-48
                ch = *fmt;
  800280:	0007869b          	sext.w	a3,a5
                if (ch < '0' || ch > '9') {
  800284:	feb570e3          	bgeu	a0,a1,800264 <vprintfmt+0xd8>
            if (width < 0)
  800288:	f60cd0e3          	bgez	s9,8001e8 <vprintfmt+0x5c>
                width = precision, precision = -1;
  80028c:	8cea                	mv	s9,s10
  80028e:	5d7d                	li	s10,-1
  800290:	bfa1                	j	8001e8 <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  800292:	8db6                	mv	s11,a3
  800294:	8462                	mv	s0,s8
  800296:	bf89                	j	8001e8 <vprintfmt+0x5c>
  800298:	8462                	mv	s0,s8
            altflag = 1;
  80029a:	4b85                	li	s7,1
            goto reswitch;
  80029c:	b7b1                	j	8001e8 <vprintfmt+0x5c>
    if (lflag >= 2) {
  80029e:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002a0:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002a4:	00c7c463          	blt	a5,a2,8002ac <vprintfmt+0x120>
    else if (lflag) {
  8002a8:	1a060163          	beqz	a2,80044a <vprintfmt+0x2be>
        return va_arg(*ap, unsigned long);
  8002ac:	000a3603          	ld	a2,0(s4)
  8002b0:	46c1                	li	a3,16
  8002b2:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  8002b4:	000d879b          	sext.w	a5,s11
  8002b8:	8766                	mv	a4,s9
  8002ba:	85a6                	mv	a1,s1
  8002bc:	854a                	mv	a0,s2
  8002be:	e61ff0ef          	jal	80011e <printnum>
            break;
  8002c2:	bdfd                	j	8001c0 <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  8002c4:	000a2503          	lw	a0,0(s4)
  8002c8:	85a6                	mv	a1,s1
  8002ca:	0a21                	addi	s4,s4,8
  8002cc:	9902                	jalr	s2
            break;
  8002ce:	bdcd                	j	8001c0 <vprintfmt+0x34>
    if (lflag >= 2) {
  8002d0:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002d2:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002d6:	00c7c463          	blt	a5,a2,8002de <vprintfmt+0x152>
    else if (lflag) {
  8002da:	16060363          	beqz	a2,800440 <vprintfmt+0x2b4>
        return va_arg(*ap, unsigned long);
  8002de:	000a3603          	ld	a2,0(s4)
  8002e2:	46a9                	li	a3,10
  8002e4:	8a3a                	mv	s4,a4
  8002e6:	b7f9                	j	8002b4 <vprintfmt+0x128>
            putch('0', putdat);
  8002e8:	85a6                	mv	a1,s1
  8002ea:	03000513          	li	a0,48
  8002ee:	9902                	jalr	s2
            putch('x', putdat);
  8002f0:	85a6                	mv	a1,s1
  8002f2:	07800513          	li	a0,120
  8002f6:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002f8:	000a3603          	ld	a2,0(s4)
            goto number;
  8002fc:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  8002fe:	0a21                	addi	s4,s4,8
            goto number;
  800300:	bf55                	j	8002b4 <vprintfmt+0x128>
            putch(ch, putdat);
  800302:	85a6                	mv	a1,s1
  800304:	02500513          	li	a0,37
  800308:	9902                	jalr	s2
            break;
  80030a:	bd5d                	j	8001c0 <vprintfmt+0x34>
            precision = va_arg(ap, int);
  80030c:	000a2d03          	lw	s10,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  800310:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  800312:	0a21                	addi	s4,s4,8
            goto process_precision;
  800314:	bf95                	j	800288 <vprintfmt+0xfc>
    if (lflag >= 2) {
  800316:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800318:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  80031c:	00c7c463          	blt	a5,a2,800324 <vprintfmt+0x198>
    else if (lflag) {
  800320:	10060b63          	beqz	a2,800436 <vprintfmt+0x2aa>
        return va_arg(*ap, unsigned long);
  800324:	000a3603          	ld	a2,0(s4)
  800328:	46a1                	li	a3,8
  80032a:	8a3a                	mv	s4,a4
  80032c:	b761                	j	8002b4 <vprintfmt+0x128>
            if (width < 0)
  80032e:	fffcc793          	not	a5,s9
  800332:	97fd                	srai	a5,a5,0x3f
  800334:	00fcf7b3          	and	a5,s9,a5
  800338:	00078c9b          	sext.w	s9,a5
        switch (ch = *(unsigned char *)fmt ++) {
  80033c:	8462                	mv	s0,s8
            goto reswitch;
  80033e:	b56d                	j	8001e8 <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  800340:	000a3403          	ld	s0,0(s4)
  800344:	008a0793          	addi	a5,s4,8
  800348:	e43e                	sd	a5,8(sp)
  80034a:	12040063          	beqz	s0,80046a <vprintfmt+0x2de>
            if (width > 0 && padc != '-') {
  80034e:	0d905963          	blez	s9,800420 <vprintfmt+0x294>
  800352:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800356:	00140a13          	addi	s4,s0,1
            if (width > 0 && padc != '-') {
  80035a:	12fd9763          	bne	s11,a5,800488 <vprintfmt+0x2fc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80035e:	00044783          	lbu	a5,0(s0)
  800362:	0007851b          	sext.w	a0,a5
  800366:	cb9d                	beqz	a5,80039c <vprintfmt+0x210>
  800368:	547d                	li	s0,-1
                if (altflag && (ch < ' ' || ch > '~')) {
  80036a:	05e00d93          	li	s11,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80036e:	000d4563          	bltz	s10,800378 <vprintfmt+0x1ec>
  800372:	3d7d                	addiw	s10,s10,-1
  800374:	028d0263          	beq	s10,s0,800398 <vprintfmt+0x20c>
                    putch('?', putdat);
  800378:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  80037a:	0c0b8d63          	beqz	s7,800454 <vprintfmt+0x2c8>
  80037e:	3781                	addiw	a5,a5,-32
  800380:	0cfdfa63          	bgeu	s11,a5,800454 <vprintfmt+0x2c8>
                    putch('?', putdat);
  800384:	03f00513          	li	a0,63
  800388:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80038a:	000a4783          	lbu	a5,0(s4)
  80038e:	3cfd                	addiw	s9,s9,-1
  800390:	0a05                	addi	s4,s4,1
  800392:	0007851b          	sext.w	a0,a5
  800396:	ffe1                	bnez	a5,80036e <vprintfmt+0x1e2>
            for (; width > 0; width --) {
  800398:	01905963          	blez	s9,8003aa <vprintfmt+0x21e>
                putch(' ', putdat);
  80039c:	85a6                	mv	a1,s1
  80039e:	02000513          	li	a0,32
            for (; width > 0; width --) {
  8003a2:	3cfd                	addiw	s9,s9,-1
                putch(' ', putdat);
  8003a4:	9902                	jalr	s2
            for (; width > 0; width --) {
  8003a6:	fe0c9be3          	bnez	s9,80039c <vprintfmt+0x210>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003aa:	6a22                	ld	s4,8(sp)
  8003ac:	bd11                	j	8001c0 <vprintfmt+0x34>
    if (lflag >= 2) {
  8003ae:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8003b0:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  8003b4:	00c7c363          	blt	a5,a2,8003ba <vprintfmt+0x22e>
    else if (lflag) {
  8003b8:	ce25                	beqz	a2,800430 <vprintfmt+0x2a4>
        return va_arg(*ap, long);
  8003ba:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  8003be:	08044d63          	bltz	s0,800458 <vprintfmt+0x2cc>
            num = getint(&ap, lflag);
  8003c2:	8622                	mv	a2,s0
  8003c4:	8a5e                	mv	s4,s7
  8003c6:	46a9                	li	a3,10
  8003c8:	b5f5                	j	8002b4 <vprintfmt+0x128>
            if (err < 0) {
  8003ca:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003ce:	4661                	li	a2,24
            if (err < 0) {
  8003d0:	41f7d71b          	sraiw	a4,a5,0x1f
  8003d4:	8fb9                	xor	a5,a5,a4
  8003d6:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  8003da:	02d64663          	blt	a2,a3,800406 <vprintfmt+0x27a>
  8003de:	00369713          	slli	a4,a3,0x3
  8003e2:	00000797          	auipc	a5,0x0
  8003e6:	54678793          	addi	a5,a5,1350 # 800928 <error_string>
  8003ea:	97ba                	add	a5,a5,a4
  8003ec:	639c                	ld	a5,0(a5)
  8003ee:	cf81                	beqz	a5,800406 <vprintfmt+0x27a>
                printfmt(putch, putdat, "%s", p);
  8003f0:	86be                	mv	a3,a5
  8003f2:	00000617          	auipc	a2,0x0
  8003f6:	24e60613          	addi	a2,a2,590 # 800640 <main+0x11e>
  8003fa:	85a6                	mv	a1,s1
  8003fc:	854a                	mv	a0,s2
  8003fe:	0e8000ef          	jal	8004e6 <printfmt>
            err = va_arg(ap, int);
  800402:	0a21                	addi	s4,s4,8
  800404:	bb75                	j	8001c0 <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  800406:	00000617          	auipc	a2,0x0
  80040a:	22a60613          	addi	a2,a2,554 # 800630 <main+0x10e>
  80040e:	85a6                	mv	a1,s1
  800410:	854a                	mv	a0,s2
  800412:	0d4000ef          	jal	8004e6 <printfmt>
            err = va_arg(ap, int);
  800416:	0a21                	addi	s4,s4,8
  800418:	b365                	j	8001c0 <vprintfmt+0x34>
            lflag ++;
  80041a:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  80041c:	8462                	mv	s0,s8
            goto reswitch;
  80041e:	b3e9                	j	8001e8 <vprintfmt+0x5c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800420:	00044783          	lbu	a5,0(s0)
  800424:	0007851b          	sext.w	a0,a5
  800428:	d3c9                	beqz	a5,8003aa <vprintfmt+0x21e>
  80042a:	00140a13          	addi	s4,s0,1
  80042e:	bf2d                	j	800368 <vprintfmt+0x1dc>
        return va_arg(*ap, int);
  800430:	000a2403          	lw	s0,0(s4)
  800434:	b769                	j	8003be <vprintfmt+0x232>
        return va_arg(*ap, unsigned int);
  800436:	000a6603          	lwu	a2,0(s4)
  80043a:	46a1                	li	a3,8
  80043c:	8a3a                	mv	s4,a4
  80043e:	bd9d                	j	8002b4 <vprintfmt+0x128>
  800440:	000a6603          	lwu	a2,0(s4)
  800444:	46a9                	li	a3,10
  800446:	8a3a                	mv	s4,a4
  800448:	b5b5                	j	8002b4 <vprintfmt+0x128>
  80044a:	000a6603          	lwu	a2,0(s4)
  80044e:	46c1                	li	a3,16
  800450:	8a3a                	mv	s4,a4
  800452:	b58d                	j	8002b4 <vprintfmt+0x128>
                    putch(ch, putdat);
  800454:	9902                	jalr	s2
  800456:	bf15                	j	80038a <vprintfmt+0x1fe>
                putch('-', putdat);
  800458:	85a6                	mv	a1,s1
  80045a:	02d00513          	li	a0,45
  80045e:	9902                	jalr	s2
                num = -(long long)num;
  800460:	40800633          	neg	a2,s0
  800464:	8a5e                	mv	s4,s7
  800466:	46a9                	li	a3,10
  800468:	b5b1                	j	8002b4 <vprintfmt+0x128>
            if (width > 0 && padc != '-') {
  80046a:	01905663          	blez	s9,800476 <vprintfmt+0x2ea>
  80046e:	02d00793          	li	a5,45
  800472:	04fd9263          	bne	s11,a5,8004b6 <vprintfmt+0x32a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800476:	02800793          	li	a5,40
  80047a:	00000a17          	auipc	s4,0x0
  80047e:	1afa0a13          	addi	s4,s4,431 # 800629 <main+0x107>
  800482:	02800513          	li	a0,40
  800486:	b5cd                	j	800368 <vprintfmt+0x1dc>
                for (width -= strnlen(p, precision); width > 0; width --) {
  800488:	85ea                	mv	a1,s10
  80048a:	8522                	mv	a0,s0
  80048c:	07a000ef          	jal	800506 <strnlen>
  800490:	40ac8cbb          	subw	s9,s9,a0
  800494:	01905963          	blez	s9,8004a6 <vprintfmt+0x31a>
                    putch(padc, putdat);
  800498:	2d81                	sext.w	s11,s11
  80049a:	85a6                	mv	a1,s1
  80049c:	856e                	mv	a0,s11
                for (width -= strnlen(p, precision); width > 0; width --) {
  80049e:	3cfd                	addiw	s9,s9,-1
                    putch(padc, putdat);
  8004a0:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004a2:	fe0c9ce3          	bnez	s9,80049a <vprintfmt+0x30e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004a6:	00044783          	lbu	a5,0(s0)
  8004aa:	0007851b          	sext.w	a0,a5
  8004ae:	ea079de3          	bnez	a5,800368 <vprintfmt+0x1dc>
            if ((p = va_arg(ap, char *)) == NULL) {
  8004b2:	6a22                	ld	s4,8(sp)
  8004b4:	b331                	j	8001c0 <vprintfmt+0x34>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004b6:	85ea                	mv	a1,s10
  8004b8:	00000517          	auipc	a0,0x0
  8004bc:	17050513          	addi	a0,a0,368 # 800628 <main+0x106>
  8004c0:	046000ef          	jal	800506 <strnlen>
  8004c4:	40ac8cbb          	subw	s9,s9,a0
                p = "(null)";
  8004c8:	00000417          	auipc	s0,0x0
  8004cc:	16040413          	addi	s0,s0,352 # 800628 <main+0x106>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004d0:	00000a17          	auipc	s4,0x0
  8004d4:	159a0a13          	addi	s4,s4,345 # 800629 <main+0x107>
  8004d8:	02800793          	li	a5,40
  8004dc:	02800513          	li	a0,40
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004e0:	fb904ce3          	bgtz	s9,800498 <vprintfmt+0x30c>
  8004e4:	b551                	j	800368 <vprintfmt+0x1dc>

00000000008004e6 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004e6:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  8004e8:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004ec:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004ee:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  8004f0:	ec06                	sd	ra,24(sp)
  8004f2:	f83a                	sd	a4,48(sp)
  8004f4:	fc3e                	sd	a5,56(sp)
  8004f6:	e0c2                	sd	a6,64(sp)
  8004f8:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  8004fa:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  8004fc:	c91ff0ef          	jal	80018c <vprintfmt>
}
  800500:	60e2                	ld	ra,24(sp)
  800502:	6161                	addi	sp,sp,80
  800504:	8082                	ret

0000000000800506 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800506:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  800508:	e589                	bnez	a1,800512 <strnlen+0xc>
  80050a:	a811                	j	80051e <strnlen+0x18>
        cnt ++;
  80050c:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  80050e:	00f58863          	beq	a1,a5,80051e <strnlen+0x18>
  800512:	00f50733          	add	a4,a0,a5
  800516:	00074703          	lbu	a4,0(a4)
  80051a:	fb6d                	bnez	a4,80050c <strnlen+0x6>
  80051c:	85be                	mv	a1,a5
    }
    return cnt;
}
  80051e:	852e                	mv	a0,a1
  800520:	8082                	ret

0000000000800522 <main>:
#define ARRAYSIZE (1024*1024)

uint32_t bigarray[ARRAYSIZE];

int
main(void) {
  800522:	1141                	addi	sp,sp,-16
    cprintf("Making sure bss works right...\n");
  800524:	00000517          	auipc	a0,0x0
  800528:	1e450513          	addi	a0,a0,484 # 800708 <main+0x1e6>
main(void) {
  80052c:	e406                	sd	ra,8(sp)
    cprintf("Making sure bss works right...\n");
  80052e:	b73ff0ef          	jal	8000a0 <cprintf>
    int i;
    for (i = 0; i < ARRAYSIZE; i ++) {
  800532:	00001597          	auipc	a1,0x1
  800536:	ace58593          	addi	a1,a1,-1330 # 801000 <bigarray>
    cprintf("Making sure bss works right...\n");
  80053a:	87ae                	mv	a5,a1
    for (i = 0; i < ARRAYSIZE; i ++) {
  80053c:	4681                	li	a3,0
  80053e:	00100637          	lui	a2,0x100
  800542:	a029                	j	80054c <main+0x2a>
  800544:	2685                	addiw	a3,a3,1
  800546:	0791                	addi	a5,a5,4
  800548:	00c68f63          	beq	a3,a2,800566 <main+0x44>
        if (bigarray[i] != 0) {
  80054c:	4398                	lw	a4,0(a5)
  80054e:	db7d                	beqz	a4,800544 <main+0x22>
            panic("bigarray[%d] isn't cleared!\n", i);
  800550:	00000617          	auipc	a2,0x0
  800554:	1d860613          	addi	a2,a2,472 # 800728 <main+0x206>
  800558:	45b9                	li	a1,14
  80055a:	00000517          	auipc	a0,0x0
  80055e:	1ee50513          	addi	a0,a0,494 # 800748 <main+0x226>
  800562:	ac5ff0ef          	jal	800026 <__panic>
  800566:	00001717          	auipc	a4,0x1
  80056a:	a9a70713          	addi	a4,a4,-1382 # 801000 <bigarray>
        }
    }
    for (i = 0; i < ARRAYSIZE; i ++) {
  80056e:	4781                	li	a5,0
  800570:	001006b7          	lui	a3,0x100
        bigarray[i] = i;
  800574:	c31c                	sw	a5,0(a4)
    for (i = 0; i < ARRAYSIZE; i ++) {
  800576:	2785                	addiw	a5,a5,1
  800578:	0711                	addi	a4,a4,4
  80057a:	fed79de3          	bne	a5,a3,800574 <main+0x52>
    }
    for (i = 0; i < ARRAYSIZE; i ++) {
  80057e:	4681                	li	a3,0
  800580:	00100737          	lui	a4,0x100
  800584:	a029                	j	80058e <main+0x6c>
  800586:	2685                	addiw	a3,a3,1 # 100001 <_start-0x70001f>
  800588:	0591                	addi	a1,a1,4
  80058a:	02e68063          	beq	a3,a4,8005aa <main+0x88>
        if (bigarray[i] != i) {
  80058e:	419c                	lw	a5,0(a1)
  800590:	fed78be3          	beq	a5,a3,800586 <main+0x64>
            panic("bigarray[%d] didn't hold its value!\n", i);
  800594:	00000617          	auipc	a2,0x0
  800598:	1c460613          	addi	a2,a2,452 # 800758 <main+0x236>
  80059c:	45d9                	li	a1,22
  80059e:	00000517          	auipc	a0,0x0
  8005a2:	1aa50513          	addi	a0,a0,426 # 800748 <main+0x226>
  8005a6:	a81ff0ef          	jal	800026 <__panic>
        }
    }

    cprintf("Yes, good.  Now doing a wild write off the end...\n");
  8005aa:	00000517          	auipc	a0,0x0
  8005ae:	1d650513          	addi	a0,a0,470 # 800780 <main+0x25e>
  8005b2:	aefff0ef          	jal	8000a0 <cprintf>
    cprintf("testbss may pass.\n");
  8005b6:	00000517          	auipc	a0,0x0
  8005ba:	20250513          	addi	a0,a0,514 # 8007b8 <main+0x296>
  8005be:	ae3ff0ef          	jal	8000a0 <cprintf>

    bigarray[ARRAYSIZE + 1024] = 0;
    // asm volatile ("int $0x14");
    exit(0);
  8005c2:	4501                	li	a0,0
    bigarray[ARRAYSIZE + 1024] = 0;
  8005c4:	00402797          	auipc	a5,0x402
  8005c8:	a207ae23          	sw	zero,-1476(a5) # c02000 <bigarray+0x401000>
    exit(0);
  8005cc:	b31ff0ef          	jal	8000fc <exit>
