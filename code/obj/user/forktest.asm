
obj/__user_forktest.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	124000ef          	jal	800144 <umain>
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
  800038:	5cc50513          	addi	a0,a0,1484 # 800600 <main+0xac>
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
  800058:	5cc50513          	addi	a0,a0,1484 # 800620 <main+0xcc>
  80005c:	044000ef          	jal	8000a0 <cprintf>
    va_end(ap);
    exit(-E_PANIC);
  800060:	5559                	li	a0,-10
  800062:	0c4000ef          	jal	800126 <exit>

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
  80006e:	0a4000ef          	jal	800112 <sys_putc>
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
  800094:	12a000ef          	jal	8001be <vprintfmt>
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
  8000c8:	0f6000ef          	jal	8001be <vprintfmt>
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

0000000000800112 <sys_putc>:
sys_getpid(void) {
    return syscall(SYS_getpid, 0, 0, 0, 0, 0);
}

int
sys_putc(int64_t c) {
  800112:	85aa                	mv	a1,a0
    register uint64_t a2 asm("a2") = arg2;
  800114:	4601                	li	a2,0
    register uint64_t a0 asm("a0") = num;
  800116:	4579                	li	a0,30
    register uint64_t a3 asm("a3") = arg3;
  800118:	4681                	li	a3,0
    register uint64_t a4 asm("a4") = arg4;
  80011a:	4701                	li	a4,0
    register uint64_t a5 asm("a5") = arg5;
  80011c:	4781                	li	a5,0
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a3),
  80011e:	00000073          	ecall
    return syscall(SYS_putc, c, 0, 0, 0, 0);
}
  800122:	2501                	sext.w	a0,a0
  800124:	8082                	ret

0000000000800126 <exit>:
#include <syscall.h>
#include <stdio.h>
#include <ulib.h>

void
exit(int error_code) {
  800126:	1141                	addi	sp,sp,-16
  800128:	e406                	sd	ra,8(sp)
    sys_exit(error_code);
  80012a:	fabff0ef          	jal	8000d4 <sys_exit>
    cprintf("BUG: exit failed.\n");
  80012e:	00000517          	auipc	a0,0x0
  800132:	4fa50513          	addi	a0,a0,1274 # 800628 <main+0xd4>
  800136:	f6bff0ef          	jal	8000a0 <cprintf>
    while (1);
  80013a:	a001                	j	80013a <exit+0x14>

000000000080013c <fork>:
}

int
fork(void) {
    return sys_fork();
  80013c:	b775                	j	8000e8 <sys_fork>

000000000080013e <wait>:
}

int
wait(void) {
    return sys_wait(0, NULL);
  80013e:	4581                	li	a1,0
  800140:	4501                	li	a0,0
  800142:	bf6d                	j	8000fc <sys_wait>

0000000000800144 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800144:	1141                	addi	sp,sp,-16
  800146:	e406                	sd	ra,8(sp)
    int ret = main();
  800148:	40c000ef          	jal	800554 <main>
    exit(ret);
  80014c:	fdbff0ef          	jal	800126 <exit>

0000000000800150 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800150:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800154:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800156:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80015a:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80015c:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800160:	f022                	sd	s0,32(sp)
  800162:	ec26                	sd	s1,24(sp)
  800164:	e84a                	sd	s2,16(sp)
  800166:	f406                	sd	ra,40(sp)
  800168:	84aa                	mv	s1,a0
  80016a:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  80016c:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  800170:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800172:	05067063          	bgeu	a2,a6,8001b2 <printnum+0x62>
  800176:	e44e                	sd	s3,8(sp)
  800178:	89be                	mv	s3,a5
        while (-- width > 0)
  80017a:	4785                	li	a5,1
  80017c:	00e7d763          	bge	a5,a4,80018a <printnum+0x3a>
            putch(padc, putdat);
  800180:	85ca                	mv	a1,s2
  800182:	854e                	mv	a0,s3
        while (-- width > 0)
  800184:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  800186:	9482                	jalr	s1
        while (-- width > 0)
  800188:	fc65                	bnez	s0,800180 <printnum+0x30>
  80018a:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  80018c:	1a02                	slli	s4,s4,0x20
  80018e:	020a5a13          	srli	s4,s4,0x20
  800192:	00000797          	auipc	a5,0x0
  800196:	4ae78793          	addi	a5,a5,1198 # 800640 <main+0xec>
  80019a:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  80019c:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  80019e:	0007c503          	lbu	a0,0(a5)
}
  8001a2:	70a2                	ld	ra,40(sp)
  8001a4:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001a6:	85ca                	mv	a1,s2
  8001a8:	87a6                	mv	a5,s1
}
  8001aa:	6942                	ld	s2,16(sp)
  8001ac:	64e2                	ld	s1,24(sp)
  8001ae:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8001b0:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8001b2:	03065633          	divu	a2,a2,a6
  8001b6:	8722                	mv	a4,s0
  8001b8:	f99ff0ef          	jal	800150 <printnum>
  8001bc:	bfc1                	j	80018c <printnum+0x3c>

00000000008001be <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8001be:	7119                	addi	sp,sp,-128
  8001c0:	f4a6                	sd	s1,104(sp)
  8001c2:	f0ca                	sd	s2,96(sp)
  8001c4:	ecce                	sd	s3,88(sp)
  8001c6:	e8d2                	sd	s4,80(sp)
  8001c8:	e4d6                	sd	s5,72(sp)
  8001ca:	e0da                	sd	s6,64(sp)
  8001cc:	f862                	sd	s8,48(sp)
  8001ce:	fc86                	sd	ra,120(sp)
  8001d0:	f8a2                	sd	s0,112(sp)
  8001d2:	fc5e                	sd	s7,56(sp)
  8001d4:	f466                	sd	s9,40(sp)
  8001d6:	f06a                	sd	s10,32(sp)
  8001d8:	ec6e                	sd	s11,24(sp)
  8001da:	892a                	mv	s2,a0
  8001dc:	84ae                	mv	s1,a1
  8001de:	8c32                	mv	s8,a2
  8001e0:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001e2:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  8001e6:	05500b13          	li	s6,85
  8001ea:	00000a97          	auipc	s5,0x0
  8001ee:	5cea8a93          	addi	s5,s5,1486 # 8007b8 <main+0x264>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001f2:	000c4503          	lbu	a0,0(s8)
  8001f6:	001c0413          	addi	s0,s8,1
  8001fa:	01350a63          	beq	a0,s3,80020e <vprintfmt+0x50>
            if (ch == '\0') {
  8001fe:	cd0d                	beqz	a0,800238 <vprintfmt+0x7a>
            putch(ch, putdat);
  800200:	85a6                	mv	a1,s1
  800202:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800204:	00044503          	lbu	a0,0(s0)
  800208:	0405                	addi	s0,s0,1
  80020a:	ff351ae3          	bne	a0,s3,8001fe <vprintfmt+0x40>
        char padc = ' ';
  80020e:	02000d93          	li	s11,32
        lflag = altflag = 0;
  800212:	4b81                	li	s7,0
  800214:	4601                	li	a2,0
        width = precision = -1;
  800216:	5d7d                	li	s10,-1
  800218:	5cfd                	li	s9,-1
        switch (ch = *(unsigned char *)fmt ++) {
  80021a:	00044683          	lbu	a3,0(s0)
  80021e:	00140c13          	addi	s8,s0,1
  800222:	fdd6859b          	addiw	a1,a3,-35
  800226:	0ff5f593          	zext.b	a1,a1
  80022a:	02bb6663          	bltu	s6,a1,800256 <vprintfmt+0x98>
  80022e:	058a                	slli	a1,a1,0x2
  800230:	95d6                	add	a1,a1,s5
  800232:	4198                	lw	a4,0(a1)
  800234:	9756                	add	a4,a4,s5
  800236:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  800238:	70e6                	ld	ra,120(sp)
  80023a:	7446                	ld	s0,112(sp)
  80023c:	74a6                	ld	s1,104(sp)
  80023e:	7906                	ld	s2,96(sp)
  800240:	69e6                	ld	s3,88(sp)
  800242:	6a46                	ld	s4,80(sp)
  800244:	6aa6                	ld	s5,72(sp)
  800246:	6b06                	ld	s6,64(sp)
  800248:	7be2                	ld	s7,56(sp)
  80024a:	7c42                	ld	s8,48(sp)
  80024c:	7ca2                	ld	s9,40(sp)
  80024e:	7d02                	ld	s10,32(sp)
  800250:	6de2                	ld	s11,24(sp)
  800252:	6109                	addi	sp,sp,128
  800254:	8082                	ret
            putch('%', putdat);
  800256:	85a6                	mv	a1,s1
  800258:	02500513          	li	a0,37
  80025c:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  80025e:	fff44703          	lbu	a4,-1(s0)
  800262:	02500793          	li	a5,37
  800266:	8c22                	mv	s8,s0
  800268:	f8f705e3          	beq	a4,a5,8001f2 <vprintfmt+0x34>
  80026c:	02500713          	li	a4,37
  800270:	ffec4783          	lbu	a5,-2(s8)
  800274:	1c7d                	addi	s8,s8,-1
  800276:	fee79de3          	bne	a5,a4,800270 <vprintfmt+0xb2>
  80027a:	bfa5                	j	8001f2 <vprintfmt+0x34>
                ch = *fmt;
  80027c:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  800280:	4725                	li	a4,9
                precision = precision * 10 + ch - '0';
  800282:	fd068d1b          	addiw	s10,a3,-48
                if (ch < '0' || ch > '9') {
  800286:	fd07859b          	addiw	a1,a5,-48
                ch = *fmt;
  80028a:	0007869b          	sext.w	a3,a5
        switch (ch = *(unsigned char *)fmt ++) {
  80028e:	8462                	mv	s0,s8
                if (ch < '0' || ch > '9') {
  800290:	02b76563          	bltu	a4,a1,8002ba <vprintfmt+0xfc>
  800294:	4525                	li	a0,9
                ch = *fmt;
  800296:	00144783          	lbu	a5,1(s0)
                precision = precision * 10 + ch - '0';
  80029a:	002d171b          	slliw	a4,s10,0x2
  80029e:	01a7073b          	addw	a4,a4,s10
  8002a2:	0017171b          	slliw	a4,a4,0x1
  8002a6:	9f35                	addw	a4,a4,a3
                if (ch < '0' || ch > '9') {
  8002a8:	fd07859b          	addiw	a1,a5,-48
            for (precision = 0; ; ++ fmt) {
  8002ac:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8002ae:	fd070d1b          	addiw	s10,a4,-48
                ch = *fmt;
  8002b2:	0007869b          	sext.w	a3,a5
                if (ch < '0' || ch > '9') {
  8002b6:	feb570e3          	bgeu	a0,a1,800296 <vprintfmt+0xd8>
            if (width < 0)
  8002ba:	f60cd0e3          	bgez	s9,80021a <vprintfmt+0x5c>
                width = precision, precision = -1;
  8002be:	8cea                	mv	s9,s10
  8002c0:	5d7d                	li	s10,-1
  8002c2:	bfa1                	j	80021a <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  8002c4:	8db6                	mv	s11,a3
  8002c6:	8462                	mv	s0,s8
  8002c8:	bf89                	j	80021a <vprintfmt+0x5c>
  8002ca:	8462                	mv	s0,s8
            altflag = 1;
  8002cc:	4b85                	li	s7,1
            goto reswitch;
  8002ce:	b7b1                	j	80021a <vprintfmt+0x5c>
    if (lflag >= 2) {
  8002d0:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002d2:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002d6:	00c7c463          	blt	a5,a2,8002de <vprintfmt+0x120>
    else if (lflag) {
  8002da:	1a060163          	beqz	a2,80047c <vprintfmt+0x2be>
        return va_arg(*ap, unsigned long);
  8002de:	000a3603          	ld	a2,0(s4)
  8002e2:	46c1                	li	a3,16
  8002e4:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  8002e6:	000d879b          	sext.w	a5,s11
  8002ea:	8766                	mv	a4,s9
  8002ec:	85a6                	mv	a1,s1
  8002ee:	854a                	mv	a0,s2
  8002f0:	e61ff0ef          	jal	800150 <printnum>
            break;
  8002f4:	bdfd                	j	8001f2 <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  8002f6:	000a2503          	lw	a0,0(s4)
  8002fa:	85a6                	mv	a1,s1
  8002fc:	0a21                	addi	s4,s4,8
  8002fe:	9902                	jalr	s2
            break;
  800300:	bdcd                	j	8001f2 <vprintfmt+0x34>
    if (lflag >= 2) {
  800302:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800304:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800308:	00c7c463          	blt	a5,a2,800310 <vprintfmt+0x152>
    else if (lflag) {
  80030c:	16060363          	beqz	a2,800472 <vprintfmt+0x2b4>
        return va_arg(*ap, unsigned long);
  800310:	000a3603          	ld	a2,0(s4)
  800314:	46a9                	li	a3,10
  800316:	8a3a                	mv	s4,a4
  800318:	b7f9                	j	8002e6 <vprintfmt+0x128>
            putch('0', putdat);
  80031a:	85a6                	mv	a1,s1
  80031c:	03000513          	li	a0,48
  800320:	9902                	jalr	s2
            putch('x', putdat);
  800322:	85a6                	mv	a1,s1
  800324:	07800513          	li	a0,120
  800328:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80032a:	000a3603          	ld	a2,0(s4)
            goto number;
  80032e:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800330:	0a21                	addi	s4,s4,8
            goto number;
  800332:	bf55                	j	8002e6 <vprintfmt+0x128>
            putch(ch, putdat);
  800334:	85a6                	mv	a1,s1
  800336:	02500513          	li	a0,37
  80033a:	9902                	jalr	s2
            break;
  80033c:	bd5d                	j	8001f2 <vprintfmt+0x34>
            precision = va_arg(ap, int);
  80033e:	000a2d03          	lw	s10,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  800342:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  800344:	0a21                	addi	s4,s4,8
            goto process_precision;
  800346:	bf95                	j	8002ba <vprintfmt+0xfc>
    if (lflag >= 2) {
  800348:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80034a:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  80034e:	00c7c463          	blt	a5,a2,800356 <vprintfmt+0x198>
    else if (lflag) {
  800352:	10060b63          	beqz	a2,800468 <vprintfmt+0x2aa>
        return va_arg(*ap, unsigned long);
  800356:	000a3603          	ld	a2,0(s4)
  80035a:	46a1                	li	a3,8
  80035c:	8a3a                	mv	s4,a4
  80035e:	b761                	j	8002e6 <vprintfmt+0x128>
            if (width < 0)
  800360:	fffcc793          	not	a5,s9
  800364:	97fd                	srai	a5,a5,0x3f
  800366:	00fcf7b3          	and	a5,s9,a5
  80036a:	00078c9b          	sext.w	s9,a5
        switch (ch = *(unsigned char *)fmt ++) {
  80036e:	8462                	mv	s0,s8
            goto reswitch;
  800370:	b56d                	j	80021a <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  800372:	000a3403          	ld	s0,0(s4)
  800376:	008a0793          	addi	a5,s4,8
  80037a:	e43e                	sd	a5,8(sp)
  80037c:	12040063          	beqz	s0,80049c <vprintfmt+0x2de>
            if (width > 0 && padc != '-') {
  800380:	0d905963          	blez	s9,800452 <vprintfmt+0x294>
  800384:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800388:	00140a13          	addi	s4,s0,1
            if (width > 0 && padc != '-') {
  80038c:	12fd9763          	bne	s11,a5,8004ba <vprintfmt+0x2fc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800390:	00044783          	lbu	a5,0(s0)
  800394:	0007851b          	sext.w	a0,a5
  800398:	cb9d                	beqz	a5,8003ce <vprintfmt+0x210>
  80039a:	547d                	li	s0,-1
                if (altflag && (ch < ' ' || ch > '~')) {
  80039c:	05e00d93          	li	s11,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003a0:	000d4563          	bltz	s10,8003aa <vprintfmt+0x1ec>
  8003a4:	3d7d                	addiw	s10,s10,-1
  8003a6:	028d0263          	beq	s10,s0,8003ca <vprintfmt+0x20c>
                    putch('?', putdat);
  8003aa:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003ac:	0c0b8d63          	beqz	s7,800486 <vprintfmt+0x2c8>
  8003b0:	3781                	addiw	a5,a5,-32
  8003b2:	0cfdfa63          	bgeu	s11,a5,800486 <vprintfmt+0x2c8>
                    putch('?', putdat);
  8003b6:	03f00513          	li	a0,63
  8003ba:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003bc:	000a4783          	lbu	a5,0(s4)
  8003c0:	3cfd                	addiw	s9,s9,-1
  8003c2:	0a05                	addi	s4,s4,1
  8003c4:	0007851b          	sext.w	a0,a5
  8003c8:	ffe1                	bnez	a5,8003a0 <vprintfmt+0x1e2>
            for (; width > 0; width --) {
  8003ca:	01905963          	blez	s9,8003dc <vprintfmt+0x21e>
                putch(' ', putdat);
  8003ce:	85a6                	mv	a1,s1
  8003d0:	02000513          	li	a0,32
            for (; width > 0; width --) {
  8003d4:	3cfd                	addiw	s9,s9,-1
                putch(' ', putdat);
  8003d6:	9902                	jalr	s2
            for (; width > 0; width --) {
  8003d8:	fe0c9be3          	bnez	s9,8003ce <vprintfmt+0x210>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003dc:	6a22                	ld	s4,8(sp)
  8003de:	bd11                	j	8001f2 <vprintfmt+0x34>
    if (lflag >= 2) {
  8003e0:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8003e2:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  8003e6:	00c7c363          	blt	a5,a2,8003ec <vprintfmt+0x22e>
    else if (lflag) {
  8003ea:	ce25                	beqz	a2,800462 <vprintfmt+0x2a4>
        return va_arg(*ap, long);
  8003ec:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  8003f0:	08044d63          	bltz	s0,80048a <vprintfmt+0x2cc>
            num = getint(&ap, lflag);
  8003f4:	8622                	mv	a2,s0
  8003f6:	8a5e                	mv	s4,s7
  8003f8:	46a9                	li	a3,10
  8003fa:	b5f5                	j	8002e6 <vprintfmt+0x128>
            if (err < 0) {
  8003fc:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800400:	4661                	li	a2,24
            if (err < 0) {
  800402:	41f7d71b          	sraiw	a4,a5,0x1f
  800406:	8fb9                	xor	a5,a5,a4
  800408:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80040c:	02d64663          	blt	a2,a3,800438 <vprintfmt+0x27a>
  800410:	00369713          	slli	a4,a3,0x3
  800414:	00000797          	auipc	a5,0x0
  800418:	4fc78793          	addi	a5,a5,1276 # 800910 <error_string>
  80041c:	97ba                	add	a5,a5,a4
  80041e:	639c                	ld	a5,0(a5)
  800420:	cf81                	beqz	a5,800438 <vprintfmt+0x27a>
                printfmt(putch, putdat, "%s", p);
  800422:	86be                	mv	a3,a5
  800424:	00000617          	auipc	a2,0x0
  800428:	24c60613          	addi	a2,a2,588 # 800670 <main+0x11c>
  80042c:	85a6                	mv	a1,s1
  80042e:	854a                	mv	a0,s2
  800430:	0e8000ef          	jal	800518 <printfmt>
            err = va_arg(ap, int);
  800434:	0a21                	addi	s4,s4,8
  800436:	bb75                	j	8001f2 <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  800438:	00000617          	auipc	a2,0x0
  80043c:	22860613          	addi	a2,a2,552 # 800660 <main+0x10c>
  800440:	85a6                	mv	a1,s1
  800442:	854a                	mv	a0,s2
  800444:	0d4000ef          	jal	800518 <printfmt>
            err = va_arg(ap, int);
  800448:	0a21                	addi	s4,s4,8
  80044a:	b365                	j	8001f2 <vprintfmt+0x34>
            lflag ++;
  80044c:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  80044e:	8462                	mv	s0,s8
            goto reswitch;
  800450:	b3e9                	j	80021a <vprintfmt+0x5c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800452:	00044783          	lbu	a5,0(s0)
  800456:	0007851b          	sext.w	a0,a5
  80045a:	d3c9                	beqz	a5,8003dc <vprintfmt+0x21e>
  80045c:	00140a13          	addi	s4,s0,1
  800460:	bf2d                	j	80039a <vprintfmt+0x1dc>
        return va_arg(*ap, int);
  800462:	000a2403          	lw	s0,0(s4)
  800466:	b769                	j	8003f0 <vprintfmt+0x232>
        return va_arg(*ap, unsigned int);
  800468:	000a6603          	lwu	a2,0(s4)
  80046c:	46a1                	li	a3,8
  80046e:	8a3a                	mv	s4,a4
  800470:	bd9d                	j	8002e6 <vprintfmt+0x128>
  800472:	000a6603          	lwu	a2,0(s4)
  800476:	46a9                	li	a3,10
  800478:	8a3a                	mv	s4,a4
  80047a:	b5b5                	j	8002e6 <vprintfmt+0x128>
  80047c:	000a6603          	lwu	a2,0(s4)
  800480:	46c1                	li	a3,16
  800482:	8a3a                	mv	s4,a4
  800484:	b58d                	j	8002e6 <vprintfmt+0x128>
                    putch(ch, putdat);
  800486:	9902                	jalr	s2
  800488:	bf15                	j	8003bc <vprintfmt+0x1fe>
                putch('-', putdat);
  80048a:	85a6                	mv	a1,s1
  80048c:	02d00513          	li	a0,45
  800490:	9902                	jalr	s2
                num = -(long long)num;
  800492:	40800633          	neg	a2,s0
  800496:	8a5e                	mv	s4,s7
  800498:	46a9                	li	a3,10
  80049a:	b5b1                	j	8002e6 <vprintfmt+0x128>
            if (width > 0 && padc != '-') {
  80049c:	01905663          	blez	s9,8004a8 <vprintfmt+0x2ea>
  8004a0:	02d00793          	li	a5,45
  8004a4:	04fd9263          	bne	s11,a5,8004e8 <vprintfmt+0x32a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004a8:	02800793          	li	a5,40
  8004ac:	00000a17          	auipc	s4,0x0
  8004b0:	1ada0a13          	addi	s4,s4,429 # 800659 <main+0x105>
  8004b4:	02800513          	li	a0,40
  8004b8:	b5cd                	j	80039a <vprintfmt+0x1dc>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004ba:	85ea                	mv	a1,s10
  8004bc:	8522                	mv	a0,s0
  8004be:	07a000ef          	jal	800538 <strnlen>
  8004c2:	40ac8cbb          	subw	s9,s9,a0
  8004c6:	01905963          	blez	s9,8004d8 <vprintfmt+0x31a>
                    putch(padc, putdat);
  8004ca:	2d81                	sext.w	s11,s11
  8004cc:	85a6                	mv	a1,s1
  8004ce:	856e                	mv	a0,s11
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004d0:	3cfd                	addiw	s9,s9,-1
                    putch(padc, putdat);
  8004d2:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004d4:	fe0c9ce3          	bnez	s9,8004cc <vprintfmt+0x30e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004d8:	00044783          	lbu	a5,0(s0)
  8004dc:	0007851b          	sext.w	a0,a5
  8004e0:	ea079de3          	bnez	a5,80039a <vprintfmt+0x1dc>
            if ((p = va_arg(ap, char *)) == NULL) {
  8004e4:	6a22                	ld	s4,8(sp)
  8004e6:	b331                	j	8001f2 <vprintfmt+0x34>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004e8:	85ea                	mv	a1,s10
  8004ea:	00000517          	auipc	a0,0x0
  8004ee:	16e50513          	addi	a0,a0,366 # 800658 <main+0x104>
  8004f2:	046000ef          	jal	800538 <strnlen>
  8004f6:	40ac8cbb          	subw	s9,s9,a0
                p = "(null)";
  8004fa:	00000417          	auipc	s0,0x0
  8004fe:	15e40413          	addi	s0,s0,350 # 800658 <main+0x104>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800502:	00000a17          	auipc	s4,0x0
  800506:	157a0a13          	addi	s4,s4,343 # 800659 <main+0x105>
  80050a:	02800793          	li	a5,40
  80050e:	02800513          	li	a0,40
                for (width -= strnlen(p, precision); width > 0; width --) {
  800512:	fb904ce3          	bgtz	s9,8004ca <vprintfmt+0x30c>
  800516:	b551                	j	80039a <vprintfmt+0x1dc>

0000000000800518 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800518:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  80051a:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80051e:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800520:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800522:	ec06                	sd	ra,24(sp)
  800524:	f83a                	sd	a4,48(sp)
  800526:	fc3e                	sd	a5,56(sp)
  800528:	e0c2                	sd	a6,64(sp)
  80052a:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  80052c:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  80052e:	c91ff0ef          	jal	8001be <vprintfmt>
}
  800532:	60e2                	ld	ra,24(sp)
  800534:	6161                	addi	sp,sp,80
  800536:	8082                	ret

0000000000800538 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  800538:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  80053a:	e589                	bnez	a1,800544 <strnlen+0xc>
  80053c:	a811                	j	800550 <strnlen+0x18>
        cnt ++;
  80053e:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800540:	00f58863          	beq	a1,a5,800550 <strnlen+0x18>
  800544:	00f50733          	add	a4,a0,a5
  800548:	00074703          	lbu	a4,0(a4)
  80054c:	fb6d                	bnez	a4,80053e <strnlen+0x6>
  80054e:	85be                	mv	a1,a5
    }
    return cnt;
}
  800550:	852e                	mv	a0,a1
  800552:	8082                	ret

0000000000800554 <main>:
#include <stdio.h>

const int max_child = 32;

int
main(void) {
  800554:	1101                	addi	sp,sp,-32
  800556:	e822                	sd	s0,16(sp)
  800558:	e426                	sd	s1,8(sp)
  80055a:	ec06                	sd	ra,24(sp)
    int n, pid;
    for (n = 0; n < max_child; n ++) {
  80055c:	4401                	li	s0,0
  80055e:	02000493          	li	s1,32
        if ((pid = fork()) == 0) {
  800562:	bdbff0ef          	jal	80013c <fork>
  800566:	cd05                	beqz	a0,80059e <main+0x4a>
            cprintf("I am child %d\n", n);
            exit(0);
        }
        assert(pid > 0);
  800568:	06a05063          	blez	a0,8005c8 <main+0x74>
    for (n = 0; n < max_child; n ++) {
  80056c:	2405                	addiw	s0,s0,1
  80056e:	fe941ae3          	bne	s0,s1,800562 <main+0xe>
  800572:	02000413          	li	s0,32
    if (n > max_child) {
        panic("fork claimed to work %d times!\n", n);
    }

    for (; n > 0; n --) {
        if (wait() != 0) {
  800576:	bc9ff0ef          	jal	80013e <wait>
  80057a:	ed05                	bnez	a0,8005b2 <main+0x5e>
    for (; n > 0; n --) {
  80057c:	347d                	addiw	s0,s0,-1
  80057e:	fc65                	bnez	s0,800576 <main+0x22>
            panic("wait stopped early\n");
        }
    }

    if (wait() == 0) {
  800580:	bbfff0ef          	jal	80013e <wait>
  800584:	c12d                	beqz	a0,8005e6 <main+0x92>
        panic("wait got too many\n");
    }

    cprintf("forktest pass.\n");
  800586:	00000517          	auipc	a0,0x0
  80058a:	22250513          	addi	a0,a0,546 # 8007a8 <main+0x254>
  80058e:	b13ff0ef          	jal	8000a0 <cprintf>
    return 0;
}
  800592:	60e2                	ld	ra,24(sp)
  800594:	6442                	ld	s0,16(sp)
  800596:	64a2                	ld	s1,8(sp)
  800598:	4501                	li	a0,0
  80059a:	6105                	addi	sp,sp,32
  80059c:	8082                	ret
            cprintf("I am child %d\n", n);
  80059e:	85a2                	mv	a1,s0
  8005a0:	00000517          	auipc	a0,0x0
  8005a4:	19850513          	addi	a0,a0,408 # 800738 <main+0x1e4>
  8005a8:	af9ff0ef          	jal	8000a0 <cprintf>
            exit(0);
  8005ac:	4501                	li	a0,0
  8005ae:	b79ff0ef          	jal	800126 <exit>
            panic("wait stopped early\n");
  8005b2:	00000617          	auipc	a2,0x0
  8005b6:	1c660613          	addi	a2,a2,454 # 800778 <main+0x224>
  8005ba:	45dd                	li	a1,23
  8005bc:	00000517          	auipc	a0,0x0
  8005c0:	1ac50513          	addi	a0,a0,428 # 800768 <main+0x214>
  8005c4:	a63ff0ef          	jal	800026 <__panic>
        assert(pid > 0);
  8005c8:	00000697          	auipc	a3,0x0
  8005cc:	18068693          	addi	a3,a3,384 # 800748 <main+0x1f4>
  8005d0:	00000617          	auipc	a2,0x0
  8005d4:	18060613          	addi	a2,a2,384 # 800750 <main+0x1fc>
  8005d8:	45b9                	li	a1,14
  8005da:	00000517          	auipc	a0,0x0
  8005de:	18e50513          	addi	a0,a0,398 # 800768 <main+0x214>
  8005e2:	a45ff0ef          	jal	800026 <__panic>
        panic("wait got too many\n");
  8005e6:	00000617          	auipc	a2,0x0
  8005ea:	1aa60613          	addi	a2,a2,426 # 800790 <main+0x23c>
  8005ee:	45f1                	li	a1,28
  8005f0:	00000517          	auipc	a0,0x0
  8005f4:	17850513          	addi	a0,a0,376 # 800768 <main+0x214>
  8005f8:	a2fff0ef          	jal	800026 <__panic>
