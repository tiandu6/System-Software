
obj/__user_badarg.out:     file format elf64-littleriscv


Disassembly of section .text:

0000000000800020 <_start>:
.text
.globl _start
_start:
    # call user-program function
    call umain
  800020:	136000ef          	jal	800156 <umain>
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
  800038:	62450513          	addi	a0,a0,1572 # 800658 <main+0xf2>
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
  800058:	62450513          	addi	a0,a0,1572 # 800678 <main+0x112>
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
  800094:	13c000ef          	jal	8001d0 <vprintfmt>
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
  8000c8:	108000ef          	jal	8001d0 <vprintfmt>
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
  800146:	53e50513          	addi	a0,a0,1342 # 800680 <main+0x11a>
  80014a:	f57ff0ef          	jal	8000a0 <cprintf>
    while (1);
  80014e:	a001                	j	80014e <exit+0x14>

0000000000800150 <fork>:
}

int
fork(void) {
    return sys_fork();
  800150:	bf61                	j	8000e8 <sys_fork>

0000000000800152 <waitpid>:
    return sys_wait(0, NULL);
}

int
waitpid(int pid, int *store) {
    return sys_wait(pid, store);
  800152:	b76d                	j	8000fc <sys_wait>

0000000000800154 <yield>:
}

void
yield(void) {
    sys_yield();
  800154:	bf7d                	j	800112 <sys_yield>

0000000000800156 <umain>:
#include <ulib.h>

int main(void);

void
umain(void) {
  800156:	1141                	addi	sp,sp,-16
  800158:	e406                	sd	ra,8(sp)
    int ret = main();
  80015a:	40c000ef          	jal	800566 <main>
    exit(ret);
  80015e:	fddff0ef          	jal	80013a <exit>

0000000000800162 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
  800162:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  800166:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
  800168:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
  80016c:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
  80016e:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
  800172:	f022                	sd	s0,32(sp)
  800174:	ec26                	sd	s1,24(sp)
  800176:	e84a                	sd	s2,16(sp)
  800178:	f406                	sd	ra,40(sp)
  80017a:	84aa                	mv	s1,a0
  80017c:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
  80017e:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
  800182:	2a01                	sext.w	s4,s4
    if (num >= base) {
  800184:	05067063          	bgeu	a2,a6,8001c4 <printnum+0x62>
  800188:	e44e                	sd	s3,8(sp)
  80018a:	89be                	mv	s3,a5
        while (-- width > 0)
  80018c:	4785                	li	a5,1
  80018e:	00e7d763          	bge	a5,a4,80019c <printnum+0x3a>
            putch(padc, putdat);
  800192:	85ca                	mv	a1,s2
  800194:	854e                	mv	a0,s3
        while (-- width > 0)
  800196:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
  800198:	9482                	jalr	s1
        while (-- width > 0)
  80019a:	fc65                	bnez	s0,800192 <printnum+0x30>
  80019c:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
  80019e:	1a02                	slli	s4,s4,0x20
  8001a0:	020a5a13          	srli	s4,s4,0x20
  8001a4:	00000797          	auipc	a5,0x0
  8001a8:	4f478793          	addi	a5,a5,1268 # 800698 <main+0x132>
  8001ac:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
  8001ae:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001b0:	0007c503          	lbu	a0,0(a5)
}
  8001b4:	70a2                	ld	ra,40(sp)
  8001b6:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
  8001b8:	85ca                	mv	a1,s2
  8001ba:	87a6                	mv	a5,s1
}
  8001bc:	6942                	ld	s2,16(sp)
  8001be:	64e2                	ld	s1,24(sp)
  8001c0:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
  8001c2:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
  8001c4:	03065633          	divu	a2,a2,a6
  8001c8:	8722                	mv	a4,s0
  8001ca:	f99ff0ef          	jal	800162 <printnum>
  8001ce:	bfc1                	j	80019e <printnum+0x3c>

00000000008001d0 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
  8001d0:	7119                	addi	sp,sp,-128
  8001d2:	f4a6                	sd	s1,104(sp)
  8001d4:	f0ca                	sd	s2,96(sp)
  8001d6:	ecce                	sd	s3,88(sp)
  8001d8:	e8d2                	sd	s4,80(sp)
  8001da:	e4d6                	sd	s5,72(sp)
  8001dc:	e0da                	sd	s6,64(sp)
  8001de:	f862                	sd	s8,48(sp)
  8001e0:	fc86                	sd	ra,120(sp)
  8001e2:	f8a2                	sd	s0,112(sp)
  8001e4:	fc5e                	sd	s7,56(sp)
  8001e6:	f466                	sd	s9,40(sp)
  8001e8:	f06a                	sd	s10,32(sp)
  8001ea:	ec6e                	sd	s11,24(sp)
  8001ec:	892a                	mv	s2,a0
  8001ee:	84ae                	mv	s1,a1
  8001f0:	8c32                	mv	s8,a2
  8001f2:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  8001f4:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
  8001f8:	05500b13          	li	s6,85
  8001fc:	00000a97          	auipc	s5,0x0
  800200:	65ca8a93          	addi	s5,s5,1628 # 800858 <main+0x2f2>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800204:	000c4503          	lbu	a0,0(s8)
  800208:	001c0413          	addi	s0,s8,1
  80020c:	01350a63          	beq	a0,s3,800220 <vprintfmt+0x50>
            if (ch == '\0') {
  800210:	cd0d                	beqz	a0,80024a <vprintfmt+0x7a>
            putch(ch, putdat);
  800212:	85a6                	mv	a1,s1
  800214:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
  800216:	00044503          	lbu	a0,0(s0)
  80021a:	0405                	addi	s0,s0,1
  80021c:	ff351ae3          	bne	a0,s3,800210 <vprintfmt+0x40>
        char padc = ' ';
  800220:	02000d93          	li	s11,32
        lflag = altflag = 0;
  800224:	4b81                	li	s7,0
  800226:	4601                	li	a2,0
        width = precision = -1;
  800228:	5d7d                	li	s10,-1
  80022a:	5cfd                	li	s9,-1
        switch (ch = *(unsigned char *)fmt ++) {
  80022c:	00044683          	lbu	a3,0(s0)
  800230:	00140c13          	addi	s8,s0,1
  800234:	fdd6859b          	addiw	a1,a3,-35
  800238:	0ff5f593          	zext.b	a1,a1
  80023c:	02bb6663          	bltu	s6,a1,800268 <vprintfmt+0x98>
  800240:	058a                	slli	a1,a1,0x2
  800242:	95d6                	add	a1,a1,s5
  800244:	4198                	lw	a4,0(a1)
  800246:	9756                	add	a4,a4,s5
  800248:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
  80024a:	70e6                	ld	ra,120(sp)
  80024c:	7446                	ld	s0,112(sp)
  80024e:	74a6                	ld	s1,104(sp)
  800250:	7906                	ld	s2,96(sp)
  800252:	69e6                	ld	s3,88(sp)
  800254:	6a46                	ld	s4,80(sp)
  800256:	6aa6                	ld	s5,72(sp)
  800258:	6b06                	ld	s6,64(sp)
  80025a:	7be2                	ld	s7,56(sp)
  80025c:	7c42                	ld	s8,48(sp)
  80025e:	7ca2                	ld	s9,40(sp)
  800260:	7d02                	ld	s10,32(sp)
  800262:	6de2                	ld	s11,24(sp)
  800264:	6109                	addi	sp,sp,128
  800266:	8082                	ret
            putch('%', putdat);
  800268:	85a6                	mv	a1,s1
  80026a:	02500513          	li	a0,37
  80026e:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
  800270:	fff44703          	lbu	a4,-1(s0)
  800274:	02500793          	li	a5,37
  800278:	8c22                	mv	s8,s0
  80027a:	f8f705e3          	beq	a4,a5,800204 <vprintfmt+0x34>
  80027e:	02500713          	li	a4,37
  800282:	ffec4783          	lbu	a5,-2(s8)
  800286:	1c7d                	addi	s8,s8,-1
  800288:	fee79de3          	bne	a5,a4,800282 <vprintfmt+0xb2>
  80028c:	bfa5                	j	800204 <vprintfmt+0x34>
                ch = *fmt;
  80028e:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
  800292:	4725                	li	a4,9
                precision = precision * 10 + ch - '0';
  800294:	fd068d1b          	addiw	s10,a3,-48
                if (ch < '0' || ch > '9') {
  800298:	fd07859b          	addiw	a1,a5,-48
                ch = *fmt;
  80029c:	0007869b          	sext.w	a3,a5
        switch (ch = *(unsigned char *)fmt ++) {
  8002a0:	8462                	mv	s0,s8
                if (ch < '0' || ch > '9') {
  8002a2:	02b76563          	bltu	a4,a1,8002cc <vprintfmt+0xfc>
  8002a6:	4525                	li	a0,9
                ch = *fmt;
  8002a8:	00144783          	lbu	a5,1(s0)
                precision = precision * 10 + ch - '0';
  8002ac:	002d171b          	slliw	a4,s10,0x2
  8002b0:	01a7073b          	addw	a4,a4,s10
  8002b4:	0017171b          	slliw	a4,a4,0x1
  8002b8:	9f35                	addw	a4,a4,a3
                if (ch < '0' || ch > '9') {
  8002ba:	fd07859b          	addiw	a1,a5,-48
            for (precision = 0; ; ++ fmt) {
  8002be:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
  8002c0:	fd070d1b          	addiw	s10,a4,-48
                ch = *fmt;
  8002c4:	0007869b          	sext.w	a3,a5
                if (ch < '0' || ch > '9') {
  8002c8:	feb570e3          	bgeu	a0,a1,8002a8 <vprintfmt+0xd8>
            if (width < 0)
  8002cc:	f60cd0e3          	bgez	s9,80022c <vprintfmt+0x5c>
                width = precision, precision = -1;
  8002d0:	8cea                	mv	s9,s10
  8002d2:	5d7d                	li	s10,-1
  8002d4:	bfa1                	j	80022c <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
  8002d6:	8db6                	mv	s11,a3
  8002d8:	8462                	mv	s0,s8
  8002da:	bf89                	j	80022c <vprintfmt+0x5c>
  8002dc:	8462                	mv	s0,s8
            altflag = 1;
  8002de:	4b85                	li	s7,1
            goto reswitch;
  8002e0:	b7b1                	j	80022c <vprintfmt+0x5c>
    if (lflag >= 2) {
  8002e2:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8002e4:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  8002e8:	00c7c463          	blt	a5,a2,8002f0 <vprintfmt+0x120>
    else if (lflag) {
  8002ec:	1a060163          	beqz	a2,80048e <vprintfmt+0x2be>
        return va_arg(*ap, unsigned long);
  8002f0:	000a3603          	ld	a2,0(s4)
  8002f4:	46c1                	li	a3,16
  8002f6:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
  8002f8:	000d879b          	sext.w	a5,s11
  8002fc:	8766                	mv	a4,s9
  8002fe:	85a6                	mv	a1,s1
  800300:	854a                	mv	a0,s2
  800302:	e61ff0ef          	jal	800162 <printnum>
            break;
  800306:	bdfd                	j	800204 <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
  800308:	000a2503          	lw	a0,0(s4)
  80030c:	85a6                	mv	a1,s1
  80030e:	0a21                	addi	s4,s4,8
  800310:	9902                	jalr	s2
            break;
  800312:	bdcd                	j	800204 <vprintfmt+0x34>
    if (lflag >= 2) {
  800314:	4785                	li	a5,1
            precision = va_arg(ap, int);
  800316:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  80031a:	00c7c463          	blt	a5,a2,800322 <vprintfmt+0x152>
    else if (lflag) {
  80031e:	16060363          	beqz	a2,800484 <vprintfmt+0x2b4>
        return va_arg(*ap, unsigned long);
  800322:	000a3603          	ld	a2,0(s4)
  800326:	46a9                	li	a3,10
  800328:	8a3a                	mv	s4,a4
  80032a:	b7f9                	j	8002f8 <vprintfmt+0x128>
            putch('0', putdat);
  80032c:	85a6                	mv	a1,s1
  80032e:	03000513          	li	a0,48
  800332:	9902                	jalr	s2
            putch('x', putdat);
  800334:	85a6                	mv	a1,s1
  800336:	07800513          	li	a0,120
  80033a:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  80033c:	000a3603          	ld	a2,0(s4)
            goto number;
  800340:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
  800342:	0a21                	addi	s4,s4,8
            goto number;
  800344:	bf55                	j	8002f8 <vprintfmt+0x128>
            putch(ch, putdat);
  800346:	85a6                	mv	a1,s1
  800348:	02500513          	li	a0,37
  80034c:	9902                	jalr	s2
            break;
  80034e:	bd5d                	j	800204 <vprintfmt+0x34>
            precision = va_arg(ap, int);
  800350:	000a2d03          	lw	s10,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
  800354:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
  800356:	0a21                	addi	s4,s4,8
            goto process_precision;
  800358:	bf95                	j	8002cc <vprintfmt+0xfc>
    if (lflag >= 2) {
  80035a:	4785                	li	a5,1
            precision = va_arg(ap, int);
  80035c:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
  800360:	00c7c463          	blt	a5,a2,800368 <vprintfmt+0x198>
    else if (lflag) {
  800364:	10060b63          	beqz	a2,80047a <vprintfmt+0x2aa>
        return va_arg(*ap, unsigned long);
  800368:	000a3603          	ld	a2,0(s4)
  80036c:	46a1                	li	a3,8
  80036e:	8a3a                	mv	s4,a4
  800370:	b761                	j	8002f8 <vprintfmt+0x128>
            if (width < 0)
  800372:	fffcc793          	not	a5,s9
  800376:	97fd                	srai	a5,a5,0x3f
  800378:	00fcf7b3          	and	a5,s9,a5
  80037c:	00078c9b          	sext.w	s9,a5
        switch (ch = *(unsigned char *)fmt ++) {
  800380:	8462                	mv	s0,s8
            goto reswitch;
  800382:	b56d                	j	80022c <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
  800384:	000a3403          	ld	s0,0(s4)
  800388:	008a0793          	addi	a5,s4,8
  80038c:	e43e                	sd	a5,8(sp)
  80038e:	12040063          	beqz	s0,8004ae <vprintfmt+0x2de>
            if (width > 0 && padc != '-') {
  800392:	0d905963          	blez	s9,800464 <vprintfmt+0x294>
  800396:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  80039a:	00140a13          	addi	s4,s0,1
            if (width > 0 && padc != '-') {
  80039e:	12fd9763          	bne	s11,a5,8004cc <vprintfmt+0x2fc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003a2:	00044783          	lbu	a5,0(s0)
  8003a6:	0007851b          	sext.w	a0,a5
  8003aa:	cb9d                	beqz	a5,8003e0 <vprintfmt+0x210>
  8003ac:	547d                	li	s0,-1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003ae:	05e00d93          	li	s11,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003b2:	000d4563          	bltz	s10,8003bc <vprintfmt+0x1ec>
  8003b6:	3d7d                	addiw	s10,s10,-1
  8003b8:	028d0263          	beq	s10,s0,8003dc <vprintfmt+0x20c>
                    putch('?', putdat);
  8003bc:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
  8003be:	0c0b8d63          	beqz	s7,800498 <vprintfmt+0x2c8>
  8003c2:	3781                	addiw	a5,a5,-32
  8003c4:	0cfdfa63          	bgeu	s11,a5,800498 <vprintfmt+0x2c8>
                    putch('?', putdat);
  8003c8:	03f00513          	li	a0,63
  8003cc:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8003ce:	000a4783          	lbu	a5,0(s4)
  8003d2:	3cfd                	addiw	s9,s9,-1
  8003d4:	0a05                	addi	s4,s4,1
  8003d6:	0007851b          	sext.w	a0,a5
  8003da:	ffe1                	bnez	a5,8003b2 <vprintfmt+0x1e2>
            for (; width > 0; width --) {
  8003dc:	01905963          	blez	s9,8003ee <vprintfmt+0x21e>
                putch(' ', putdat);
  8003e0:	85a6                	mv	a1,s1
  8003e2:	02000513          	li	a0,32
            for (; width > 0; width --) {
  8003e6:	3cfd                	addiw	s9,s9,-1
                putch(' ', putdat);
  8003e8:	9902                	jalr	s2
            for (; width > 0; width --) {
  8003ea:	fe0c9be3          	bnez	s9,8003e0 <vprintfmt+0x210>
            if ((p = va_arg(ap, char *)) == NULL) {
  8003ee:	6a22                	ld	s4,8(sp)
  8003f0:	bd11                	j	800204 <vprintfmt+0x34>
    if (lflag >= 2) {
  8003f2:	4785                	li	a5,1
            precision = va_arg(ap, int);
  8003f4:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
  8003f8:	00c7c363          	blt	a5,a2,8003fe <vprintfmt+0x22e>
    else if (lflag) {
  8003fc:	ce25                	beqz	a2,800474 <vprintfmt+0x2a4>
        return va_arg(*ap, long);
  8003fe:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
  800402:	08044d63          	bltz	s0,80049c <vprintfmt+0x2cc>
            num = getint(&ap, lflag);
  800406:	8622                	mv	a2,s0
  800408:	8a5e                	mv	s4,s7
  80040a:	46a9                	li	a3,10
  80040c:	b5f5                	j	8002f8 <vprintfmt+0x128>
            if (err < 0) {
  80040e:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  800412:	4661                	li	a2,24
            if (err < 0) {
  800414:	41f7d71b          	sraiw	a4,a5,0x1f
  800418:	8fb9                	xor	a5,a5,a4
  80041a:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
  80041e:	02d64663          	blt	a2,a3,80044a <vprintfmt+0x27a>
  800422:	00369713          	slli	a4,a3,0x3
  800426:	00000797          	auipc	a5,0x0
  80042a:	58a78793          	addi	a5,a5,1418 # 8009b0 <error_string>
  80042e:	97ba                	add	a5,a5,a4
  800430:	639c                	ld	a5,0(a5)
  800432:	cf81                	beqz	a5,80044a <vprintfmt+0x27a>
                printfmt(putch, putdat, "%s", p);
  800434:	86be                	mv	a3,a5
  800436:	00000617          	auipc	a2,0x0
  80043a:	29260613          	addi	a2,a2,658 # 8006c8 <main+0x162>
  80043e:	85a6                	mv	a1,s1
  800440:	854a                	mv	a0,s2
  800442:	0e8000ef          	jal	80052a <printfmt>
            err = va_arg(ap, int);
  800446:	0a21                	addi	s4,s4,8
  800448:	bb75                	j	800204 <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
  80044a:	00000617          	auipc	a2,0x0
  80044e:	26e60613          	addi	a2,a2,622 # 8006b8 <main+0x152>
  800452:	85a6                	mv	a1,s1
  800454:	854a                	mv	a0,s2
  800456:	0d4000ef          	jal	80052a <printfmt>
            err = va_arg(ap, int);
  80045a:	0a21                	addi	s4,s4,8
  80045c:	b365                	j	800204 <vprintfmt+0x34>
            lflag ++;
  80045e:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
  800460:	8462                	mv	s0,s8
            goto reswitch;
  800462:	b3e9                	j	80022c <vprintfmt+0x5c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800464:	00044783          	lbu	a5,0(s0)
  800468:	0007851b          	sext.w	a0,a5
  80046c:	d3c9                	beqz	a5,8003ee <vprintfmt+0x21e>
  80046e:	00140a13          	addi	s4,s0,1
  800472:	bf2d                	j	8003ac <vprintfmt+0x1dc>
        return va_arg(*ap, int);
  800474:	000a2403          	lw	s0,0(s4)
  800478:	b769                	j	800402 <vprintfmt+0x232>
        return va_arg(*ap, unsigned int);
  80047a:	000a6603          	lwu	a2,0(s4)
  80047e:	46a1                	li	a3,8
  800480:	8a3a                	mv	s4,a4
  800482:	bd9d                	j	8002f8 <vprintfmt+0x128>
  800484:	000a6603          	lwu	a2,0(s4)
  800488:	46a9                	li	a3,10
  80048a:	8a3a                	mv	s4,a4
  80048c:	b5b5                	j	8002f8 <vprintfmt+0x128>
  80048e:	000a6603          	lwu	a2,0(s4)
  800492:	46c1                	li	a3,16
  800494:	8a3a                	mv	s4,a4
  800496:	b58d                	j	8002f8 <vprintfmt+0x128>
                    putch(ch, putdat);
  800498:	9902                	jalr	s2
  80049a:	bf15                	j	8003ce <vprintfmt+0x1fe>
                putch('-', putdat);
  80049c:	85a6                	mv	a1,s1
  80049e:	02d00513          	li	a0,45
  8004a2:	9902                	jalr	s2
                num = -(long long)num;
  8004a4:	40800633          	neg	a2,s0
  8004a8:	8a5e                	mv	s4,s7
  8004aa:	46a9                	li	a3,10
  8004ac:	b5b1                	j	8002f8 <vprintfmt+0x128>
            if (width > 0 && padc != '-') {
  8004ae:	01905663          	blez	s9,8004ba <vprintfmt+0x2ea>
  8004b2:	02d00793          	li	a5,45
  8004b6:	04fd9263          	bne	s11,a5,8004fa <vprintfmt+0x32a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004ba:	02800793          	li	a5,40
  8004be:	00000a17          	auipc	s4,0x0
  8004c2:	1f3a0a13          	addi	s4,s4,499 # 8006b1 <main+0x14b>
  8004c6:	02800513          	li	a0,40
  8004ca:	b5cd                	j	8003ac <vprintfmt+0x1dc>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004cc:	85ea                	mv	a1,s10
  8004ce:	8522                	mv	a0,s0
  8004d0:	07a000ef          	jal	80054a <strnlen>
  8004d4:	40ac8cbb          	subw	s9,s9,a0
  8004d8:	01905963          	blez	s9,8004ea <vprintfmt+0x31a>
                    putch(padc, putdat);
  8004dc:	2d81                	sext.w	s11,s11
  8004de:	85a6                	mv	a1,s1
  8004e0:	856e                	mv	a0,s11
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004e2:	3cfd                	addiw	s9,s9,-1
                    putch(padc, putdat);
  8004e4:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004e6:	fe0c9ce3          	bnez	s9,8004de <vprintfmt+0x30e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  8004ea:	00044783          	lbu	a5,0(s0)
  8004ee:	0007851b          	sext.w	a0,a5
  8004f2:	ea079de3          	bnez	a5,8003ac <vprintfmt+0x1dc>
            if ((p = va_arg(ap, char *)) == NULL) {
  8004f6:	6a22                	ld	s4,8(sp)
  8004f8:	b331                	j	800204 <vprintfmt+0x34>
                for (width -= strnlen(p, precision); width > 0; width --) {
  8004fa:	85ea                	mv	a1,s10
  8004fc:	00000517          	auipc	a0,0x0
  800500:	1b450513          	addi	a0,a0,436 # 8006b0 <main+0x14a>
  800504:	046000ef          	jal	80054a <strnlen>
  800508:	40ac8cbb          	subw	s9,s9,a0
                p = "(null)";
  80050c:	00000417          	auipc	s0,0x0
  800510:	1a440413          	addi	s0,s0,420 # 8006b0 <main+0x14a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
  800514:	00000a17          	auipc	s4,0x0
  800518:	19da0a13          	addi	s4,s4,413 # 8006b1 <main+0x14b>
  80051c:	02800793          	li	a5,40
  800520:	02800513          	li	a0,40
                for (width -= strnlen(p, precision); width > 0; width --) {
  800524:	fb904ce3          	bgtz	s9,8004dc <vprintfmt+0x30c>
  800528:	b551                	j	8003ac <vprintfmt+0x1dc>

000000000080052a <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  80052a:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
  80052c:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800530:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800532:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
  800534:	ec06                	sd	ra,24(sp)
  800536:	f83a                	sd	a4,48(sp)
  800538:	fc3e                	sd	a5,56(sp)
  80053a:	e0c2                	sd	a6,64(sp)
  80053c:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
  80053e:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
  800540:	c91ff0ef          	jal	8001d0 <vprintfmt>
}
  800544:	60e2                	ld	ra,24(sp)
  800546:	6161                	addi	sp,sp,80
  800548:	8082                	ret

000000000080054a <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
  80054a:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
  80054c:	e589                	bnez	a1,800556 <strnlen+0xc>
  80054e:	a811                	j	800562 <strnlen+0x18>
        cnt ++;
  800550:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
  800552:	00f58863          	beq	a1,a5,800562 <strnlen+0x18>
  800556:	00f50733          	add	a4,a0,a5
  80055a:	00074703          	lbu	a4,0(a4)
  80055e:	fb6d                	bnez	a4,800550 <strnlen+0x6>
  800560:	85be                	mv	a1,a5
    }
    return cnt;
}
  800562:	852e                	mv	a0,a1
  800564:	8082                	ret

0000000000800566 <main>:
#include <stdio.h>
#include <ulib.h>

int
main(void) {
  800566:	1101                	addi	sp,sp,-32
  800568:	ec06                	sd	ra,24(sp)
  80056a:	e822                	sd	s0,16(sp)
    int pid, exit_code;
    if ((pid = fork()) == 0) {
  80056c:	be5ff0ef          	jal	800150 <fork>
  800570:	c169                	beqz	a0,800632 <main+0xcc>
  800572:	842a                	mv	s0,a0
        for (i = 0; i < 10; i ++) {
            yield();
        }
        exit(0xbeaf);
    }
    assert(pid > 0);
  800574:	0aa05063          	blez	a0,800614 <main+0xae>
    assert(waitpid(-1, NULL) != 0);
  800578:	4581                	li	a1,0
  80057a:	557d                	li	a0,-1
  80057c:	bd7ff0ef          	jal	800152 <waitpid>
  800580:	c93d                	beqz	a0,8005f6 <main+0x90>
    assert(waitpid(pid, (void *)0xC0000000) != 0);
  800582:	458d                	li	a1,3
  800584:	05fa                	slli	a1,a1,0x1e
  800586:	8522                	mv	a0,s0
  800588:	bcbff0ef          	jal	800152 <waitpid>
  80058c:	c531                	beqz	a0,8005d8 <main+0x72>
    assert(waitpid(pid, &exit_code) == 0 && exit_code == 0xbeaf);
  80058e:	006c                	addi	a1,sp,12
  800590:	8522                	mv	a0,s0
  800592:	bc1ff0ef          	jal	800152 <waitpid>
  800596:	e115                	bnez	a0,8005ba <main+0x54>
  800598:	4732                	lw	a4,12(sp)
  80059a:	67b1                	lui	a5,0xc
  80059c:	eaf78793          	addi	a5,a5,-337 # beaf <_start-0x7f4171>
  8005a0:	00f71d63          	bne	a4,a5,8005ba <main+0x54>
    cprintf("badarg pass.\n");
  8005a4:	00000517          	auipc	a0,0x0
  8005a8:	2a450513          	addi	a0,a0,676 # 800848 <main+0x2e2>
  8005ac:	af5ff0ef          	jal	8000a0 <cprintf>
    return 0;
}
  8005b0:	60e2                	ld	ra,24(sp)
  8005b2:	6442                	ld	s0,16(sp)
  8005b4:	4501                	li	a0,0
  8005b6:	6105                	addi	sp,sp,32
  8005b8:	8082                	ret
    assert(waitpid(pid, &exit_code) == 0 && exit_code == 0xbeaf);
  8005ba:	00000697          	auipc	a3,0x0
  8005be:	25668693          	addi	a3,a3,598 # 800810 <main+0x2aa>
  8005c2:	00000617          	auipc	a2,0x0
  8005c6:	1e660613          	addi	a2,a2,486 # 8007a8 <main+0x242>
  8005ca:	45c9                	li	a1,18
  8005cc:	00000517          	auipc	a0,0x0
  8005d0:	1f450513          	addi	a0,a0,500 # 8007c0 <main+0x25a>
  8005d4:	a53ff0ef          	jal	800026 <__panic>
    assert(waitpid(pid, (void *)0xC0000000) != 0);
  8005d8:	00000697          	auipc	a3,0x0
  8005dc:	21068693          	addi	a3,a3,528 # 8007e8 <main+0x282>
  8005e0:	00000617          	auipc	a2,0x0
  8005e4:	1c860613          	addi	a2,a2,456 # 8007a8 <main+0x242>
  8005e8:	45c5                	li	a1,17
  8005ea:	00000517          	auipc	a0,0x0
  8005ee:	1d650513          	addi	a0,a0,470 # 8007c0 <main+0x25a>
  8005f2:	a35ff0ef          	jal	800026 <__panic>
    assert(waitpid(-1, NULL) != 0);
  8005f6:	00000697          	auipc	a3,0x0
  8005fa:	1da68693          	addi	a3,a3,474 # 8007d0 <main+0x26a>
  8005fe:	00000617          	auipc	a2,0x0
  800602:	1aa60613          	addi	a2,a2,426 # 8007a8 <main+0x242>
  800606:	45c1                	li	a1,16
  800608:	00000517          	auipc	a0,0x0
  80060c:	1b850513          	addi	a0,a0,440 # 8007c0 <main+0x25a>
  800610:	a17ff0ef          	jal	800026 <__panic>
    assert(pid > 0);
  800614:	00000697          	auipc	a3,0x0
  800618:	18c68693          	addi	a3,a3,396 # 8007a0 <main+0x23a>
  80061c:	00000617          	auipc	a2,0x0
  800620:	18c60613          	addi	a2,a2,396 # 8007a8 <main+0x242>
  800624:	45bd                	li	a1,15
  800626:	00000517          	auipc	a0,0x0
  80062a:	19a50513          	addi	a0,a0,410 # 8007c0 <main+0x25a>
  80062e:	9f9ff0ef          	jal	800026 <__panic>
        cprintf("fork ok.\n");
  800632:	00000517          	auipc	a0,0x0
  800636:	15e50513          	addi	a0,a0,350 # 800790 <main+0x22a>
  80063a:	a67ff0ef          	jal	8000a0 <cprintf>
  80063e:	4429                	li	s0,10
        for (i = 0; i < 10; i ++) {
  800640:	347d                	addiw	s0,s0,-1
            yield();
  800642:	b13ff0ef          	jal	800154 <yield>
        for (i = 0; i < 10; i ++) {
  800646:	fc6d                	bnez	s0,800640 <main+0xda>
        exit(0xbeaf);
  800648:	6531                	lui	a0,0xc
  80064a:	eaf50513          	addi	a0,a0,-337 # beaf <_start-0x7f4171>
  80064e:	aedff0ef          	jal	80013a <exit>
