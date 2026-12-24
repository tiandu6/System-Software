
bin/kernel:     file format elf64-littleriscv


Disassembly of section .text:

ffffffffc0200000 <kern_entry>:
    .globl kern_entry
kern_entry:
    # a0: hartid
    # a1: dtb physical address
    # save hartid and dtb address
    la t0, boot_hartid
ffffffffc0200000:	0000b297          	auipc	t0,0xb
ffffffffc0200004:	00028293          	mv	t0,t0
    sd a0, 0(t0)
ffffffffc0200008:	00a2b023          	sd	a0,0(t0) # ffffffffc020b000 <boot_hartid>
    la t0, boot_dtb
ffffffffc020000c:	0000b297          	auipc	t0,0xb
ffffffffc0200010:	ffc28293          	addi	t0,t0,-4 # ffffffffc020b008 <boot_dtb>
    sd a1, 0(t0)
ffffffffc0200014:	00b2b023          	sd	a1,0(t0)
    # t0 := 三级页表的虚拟地址
    lui     t0, %hi(boot_page_table_sv39)
ffffffffc0200018:	c020a2b7          	lui	t0,0xc020a
    # t1 := 0xffffffff40000000 即虚实映射偏移量
    li      t1, 0xffffffffc0000000 - 0x80000000
ffffffffc020001c:	ffd0031b          	addiw	t1,zero,-3
ffffffffc0200020:	037a                	slli	t1,t1,0x1e
    # t0 减去虚实映射偏移量 0xffffffff40000000，变为三级页表的物理地址
    sub     t0, t0, t1
ffffffffc0200022:	406282b3          	sub	t0,t0,t1
    # t0 >>= 12，变为三级页表的物理页号
    srli    t0, t0, 12
ffffffffc0200026:	00c2d293          	srli	t0,t0,0xc

    # t1 := 8 << 60，设置 satp 的 MODE 字段为 Sv39
    li      t1, 8 << 60
ffffffffc020002a:	fff0031b          	addiw	t1,zero,-1
ffffffffc020002e:	137e                	slli	t1,t1,0x3f
    # 将刚才计算出的预设三级页表物理页号附加到 satp 中
    or      t0, t0, t1
ffffffffc0200030:	0062e2b3          	or	t0,t0,t1
    # 将算出的 t0(即新的MODE|页表基址物理页号) 覆盖到 satp 中
    csrw    satp, t0
ffffffffc0200034:	18029073          	csrw	satp,t0
    # 使用 sfence.vma 指令刷新 TLB
    sfence.vma
ffffffffc0200038:	12000073          	sfence.vma
    # 从此，我们给内核搭建出了一个完美的虚拟内存空间！
    #nop # 可能映射的位置有些bug。。插入一个nop
    
    # 我们在虚拟内存空间中：随意将 sp 设置为虚拟地址！
    lui sp, %hi(bootstacktop)
ffffffffc020003c:	c020a137          	lui	sp,0xc020a

    # 我们在虚拟内存空间中：随意跳转到虚拟地址！
    # 跳转到 kern_init
    lui t0, %hi(kern_init)
ffffffffc0200040:	c02002b7          	lui	t0,0xc0200
    addi t0, t0, %lo(kern_init)
ffffffffc0200044:	04a28293          	addi	t0,t0,74 # ffffffffc020004a <kern_init>
    jr t0
ffffffffc0200048:	8282                	jr	t0

ffffffffc020004a <kern_init>:
void grade_backtrace(void);

int kern_init(void)
{
    extern char edata[], end[];
    memset(edata, 0, end - edata);
ffffffffc020004a:	00097517          	auipc	a0,0x97
ffffffffc020004e:	e2650513          	addi	a0,a0,-474 # ffffffffc0296e70 <buf>
ffffffffc0200052:	0009b617          	auipc	a2,0x9b
ffffffffc0200056:	2c660613          	addi	a2,a2,710 # ffffffffc029b318 <end>
{
ffffffffc020005a:	1141                	addi	sp,sp,-16 # ffffffffc0209ff0 <bootstack+0x1ff0>
    memset(edata, 0, end - edata);
ffffffffc020005c:	8e09                	sub	a2,a2,a0
ffffffffc020005e:	4581                	li	a1,0
{
ffffffffc0200060:	e406                	sd	ra,8(sp)
    memset(edata, 0, end - edata);
ffffffffc0200062:	1a5050ef          	jal	ffffffffc0205a06 <memset>
    dtb_init();
ffffffffc0200066:	544000ef          	jal	ffffffffc02005aa <dtb_init>
    cons_init(); // init the console
ffffffffc020006a:	4ce000ef          	jal	ffffffffc0200538 <cons_init>

    const char *message = "(THU.CST) os is loading ...";
    cprintf("%s\n\n", message);
ffffffffc020006e:	00006597          	auipc	a1,0x6
ffffffffc0200072:	9c258593          	addi	a1,a1,-1598 # ffffffffc0205a30 <etext>
ffffffffc0200076:	00006517          	auipc	a0,0x6
ffffffffc020007a:	9da50513          	addi	a0,a0,-1574 # ffffffffc0205a50 <etext+0x20>
ffffffffc020007e:	116000ef          	jal	ffffffffc0200194 <cprintf>

    print_kerninfo();
ffffffffc0200082:	158000ef          	jal	ffffffffc02001da <print_kerninfo>

    // grade_backtrace();

    pmm_init(); // init physical memory management
ffffffffc0200086:	107020ef          	jal	ffffffffc020298c <pmm_init>

    pic_init(); // init interrupt controller
ffffffffc020008a:	0a9000ef          	jal	ffffffffc0200932 <pic_init>
    idt_init(); // init interrupt descriptor table
ffffffffc020008e:	0a7000ef          	jal	ffffffffc0200934 <idt_init>

    vmm_init();  // init virtual memory management
ffffffffc0200092:	309030ef          	jal	ffffffffc0203b9a <vmm_init>
    proc_init(); // init process table
ffffffffc0200096:	7bf040ef          	jal	ffffffffc0205054 <proc_init>

    clock_init();  // init clock interrupt
ffffffffc020009a:	44c000ef          	jal	ffffffffc02004e6 <clock_init>
    intr_enable(); // enable irq interrupt
ffffffffc020009e:	089000ef          	jal	ffffffffc0200926 <intr_enable>

    cpu_idle(); // run idle process
ffffffffc02000a2:	14e050ef          	jal	ffffffffc02051f0 <cpu_idle>

ffffffffc02000a6 <readline>:
 * The readline() function returns the text of the line read. If some errors
 * are happened, NULL is returned. The return value is a global variable,
 * thus it should be copied before it is used.
 * */
char *
readline(const char *prompt) {
ffffffffc02000a6:	715d                	addi	sp,sp,-80
ffffffffc02000a8:	e486                	sd	ra,72(sp)
ffffffffc02000aa:	e0a2                	sd	s0,64(sp)
ffffffffc02000ac:	fc26                	sd	s1,56(sp)
ffffffffc02000ae:	f84a                	sd	s2,48(sp)
ffffffffc02000b0:	f44e                	sd	s3,40(sp)
ffffffffc02000b2:	f052                	sd	s4,32(sp)
ffffffffc02000b4:	ec56                	sd	s5,24(sp)
ffffffffc02000b6:	e85a                	sd	s6,16(sp)
    if (prompt != NULL) {
ffffffffc02000b8:	c901                	beqz	a0,ffffffffc02000c8 <readline+0x22>
ffffffffc02000ba:	85aa                	mv	a1,a0
        cprintf("%s", prompt);
ffffffffc02000bc:	00006517          	auipc	a0,0x6
ffffffffc02000c0:	99c50513          	addi	a0,a0,-1636 # ffffffffc0205a58 <etext+0x28>
ffffffffc02000c4:	0d0000ef          	jal	ffffffffc0200194 <cprintf>
        if (c < 0) {
            return NULL;
        }
        else if (c >= ' ' && i < BUFSIZE - 1) {
            cputchar(c);
            buf[i ++] = c;
ffffffffc02000c8:	4401                	li	s0,0
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000ca:	44fd                	li	s1,31
        }
        else if (c == '\b' && i > 0) {
ffffffffc02000cc:	4921                	li	s2,8
            cputchar(c);
            i --;
        }
        else if (c == '\n' || c == '\r') {
ffffffffc02000ce:	4a29                	li	s4,10
ffffffffc02000d0:	4ab5                	li	s5,13
            buf[i ++] = c;
ffffffffc02000d2:	00097b17          	auipc	s6,0x97
ffffffffc02000d6:	d9eb0b13          	addi	s6,s6,-610 # ffffffffc0296e70 <buf>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000da:	3fe00993          	li	s3,1022
        c = getchar();
ffffffffc02000de:	0ec000ef          	jal	ffffffffc02001ca <getchar>
        if (c < 0) {
ffffffffc02000e2:	00054a63          	bltz	a0,ffffffffc02000f6 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000e6:	00a4da63          	bge	s1,a0,ffffffffc02000fa <readline+0x54>
ffffffffc02000ea:	0289d263          	bge	s3,s0,ffffffffc020010e <readline+0x68>
        c = getchar();
ffffffffc02000ee:	0dc000ef          	jal	ffffffffc02001ca <getchar>
        if (c < 0) {
ffffffffc02000f2:	fe055ae3          	bgez	a0,ffffffffc02000e6 <readline+0x40>
            return NULL;
ffffffffc02000f6:	4501                	li	a0,0
ffffffffc02000f8:	a091                	j	ffffffffc020013c <readline+0x96>
        else if (c == '\b' && i > 0) {
ffffffffc02000fa:	03251463          	bne	a0,s2,ffffffffc0200122 <readline+0x7c>
ffffffffc02000fe:	04804963          	bgtz	s0,ffffffffc0200150 <readline+0xaa>
        c = getchar();
ffffffffc0200102:	0c8000ef          	jal	ffffffffc02001ca <getchar>
        if (c < 0) {
ffffffffc0200106:	fe0548e3          	bltz	a0,ffffffffc02000f6 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc020010a:	fea4d8e3          	bge	s1,a0,ffffffffc02000fa <readline+0x54>
            cputchar(c);
ffffffffc020010e:	e42a                	sd	a0,8(sp)
ffffffffc0200110:	0b8000ef          	jal	ffffffffc02001c8 <cputchar>
            buf[i ++] = c;
ffffffffc0200114:	6522                	ld	a0,8(sp)
ffffffffc0200116:	008b07b3          	add	a5,s6,s0
ffffffffc020011a:	2405                	addiw	s0,s0,1
ffffffffc020011c:	00a78023          	sb	a0,0(a5)
ffffffffc0200120:	bf7d                	j	ffffffffc02000de <readline+0x38>
        else if (c == '\n' || c == '\r') {
ffffffffc0200122:	01450463          	beq	a0,s4,ffffffffc020012a <readline+0x84>
ffffffffc0200126:	fb551ce3          	bne	a0,s5,ffffffffc02000de <readline+0x38>
            cputchar(c);
ffffffffc020012a:	09e000ef          	jal	ffffffffc02001c8 <cputchar>
            buf[i] = '\0';
ffffffffc020012e:	00097517          	auipc	a0,0x97
ffffffffc0200132:	d4250513          	addi	a0,a0,-702 # ffffffffc0296e70 <buf>
ffffffffc0200136:	942a                	add	s0,s0,a0
ffffffffc0200138:	00040023          	sb	zero,0(s0)
            return buf;
        }
    }
}
ffffffffc020013c:	60a6                	ld	ra,72(sp)
ffffffffc020013e:	6406                	ld	s0,64(sp)
ffffffffc0200140:	74e2                	ld	s1,56(sp)
ffffffffc0200142:	7942                	ld	s2,48(sp)
ffffffffc0200144:	79a2                	ld	s3,40(sp)
ffffffffc0200146:	7a02                	ld	s4,32(sp)
ffffffffc0200148:	6ae2                	ld	s5,24(sp)
ffffffffc020014a:	6b42                	ld	s6,16(sp)
ffffffffc020014c:	6161                	addi	sp,sp,80
ffffffffc020014e:	8082                	ret
            cputchar(c);
ffffffffc0200150:	4521                	li	a0,8
ffffffffc0200152:	076000ef          	jal	ffffffffc02001c8 <cputchar>
            i --;
ffffffffc0200156:	347d                	addiw	s0,s0,-1
ffffffffc0200158:	b759                	j	ffffffffc02000de <readline+0x38>

ffffffffc020015a <cputch>:
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt)
{
ffffffffc020015a:	1141                	addi	sp,sp,-16
ffffffffc020015c:	e022                	sd	s0,0(sp)
ffffffffc020015e:	e406                	sd	ra,8(sp)
ffffffffc0200160:	842e                	mv	s0,a1
    cons_putc(c);
ffffffffc0200162:	3d8000ef          	jal	ffffffffc020053a <cons_putc>
    (*cnt)++;
ffffffffc0200166:	401c                	lw	a5,0(s0)
}
ffffffffc0200168:	60a2                	ld	ra,8(sp)
    (*cnt)++;
ffffffffc020016a:	2785                	addiw	a5,a5,1
ffffffffc020016c:	c01c                	sw	a5,0(s0)
}
ffffffffc020016e:	6402                	ld	s0,0(sp)
ffffffffc0200170:	0141                	addi	sp,sp,16
ffffffffc0200172:	8082                	ret

ffffffffc0200174 <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int vcprintf(const char *fmt, va_list ap)
{
ffffffffc0200174:	1101                	addi	sp,sp,-32
ffffffffc0200176:	862a                	mv	a2,a0
ffffffffc0200178:	86ae                	mv	a3,a1
    int cnt = 0;
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc020017a:	00000517          	auipc	a0,0x0
ffffffffc020017e:	fe050513          	addi	a0,a0,-32 # ffffffffc020015a <cputch>
ffffffffc0200182:	006c                	addi	a1,sp,12
{
ffffffffc0200184:	ec06                	sd	ra,24(sp)
    int cnt = 0;
ffffffffc0200186:	c602                	sw	zero,12(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc0200188:	446050ef          	jal	ffffffffc02055ce <vprintfmt>
    return cnt;
}
ffffffffc020018c:	60e2                	ld	ra,24(sp)
ffffffffc020018e:	4532                	lw	a0,12(sp)
ffffffffc0200190:	6105                	addi	sp,sp,32
ffffffffc0200192:	8082                	ret

ffffffffc0200194 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int cprintf(const char *fmt, ...)
{
ffffffffc0200194:	711d                	addi	sp,sp,-96
    va_list ap;
    int cnt;
    va_start(ap, fmt);
ffffffffc0200196:	02810313          	addi	t1,sp,40
{
ffffffffc020019a:	f42e                	sd	a1,40(sp)
ffffffffc020019c:	f832                	sd	a2,48(sp)
ffffffffc020019e:	fc36                	sd	a3,56(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001a0:	862a                	mv	a2,a0
ffffffffc02001a2:	004c                	addi	a1,sp,4
ffffffffc02001a4:	00000517          	auipc	a0,0x0
ffffffffc02001a8:	fb650513          	addi	a0,a0,-74 # ffffffffc020015a <cputch>
ffffffffc02001ac:	869a                	mv	a3,t1
{
ffffffffc02001ae:	ec06                	sd	ra,24(sp)
ffffffffc02001b0:	e0ba                	sd	a4,64(sp)
ffffffffc02001b2:	e4be                	sd	a5,72(sp)
ffffffffc02001b4:	e8c2                	sd	a6,80(sp)
ffffffffc02001b6:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
ffffffffc02001b8:	e41a                	sd	t1,8(sp)
    int cnt = 0;
ffffffffc02001ba:	c202                	sw	zero,4(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001bc:	412050ef          	jal	ffffffffc02055ce <vprintfmt>
    cnt = vcprintf(fmt, ap);
    va_end(ap);
    return cnt;
}
ffffffffc02001c0:	60e2                	ld	ra,24(sp)
ffffffffc02001c2:	4512                	lw	a0,4(sp)
ffffffffc02001c4:	6125                	addi	sp,sp,96
ffffffffc02001c6:	8082                	ret

ffffffffc02001c8 <cputchar>:

/* cputchar - writes a single character to stdout */
void cputchar(int c)
{
    cons_putc(c);
ffffffffc02001c8:	ae8d                	j	ffffffffc020053a <cons_putc>

ffffffffc02001ca <getchar>:
    return cnt;
}

/* getchar - reads a single non-zero character from stdin */
int getchar(void)
{
ffffffffc02001ca:	1141                	addi	sp,sp,-16
ffffffffc02001cc:	e406                	sd	ra,8(sp)
    int c;
    while ((c = cons_getc()) == 0)
ffffffffc02001ce:	3a0000ef          	jal	ffffffffc020056e <cons_getc>
ffffffffc02001d2:	dd75                	beqz	a0,ffffffffc02001ce <getchar+0x4>
        /* do nothing */;
    return c;
}
ffffffffc02001d4:	60a2                	ld	ra,8(sp)
ffffffffc02001d6:	0141                	addi	sp,sp,16
ffffffffc02001d8:	8082                	ret

ffffffffc02001da <print_kerninfo>:
 * print_kerninfo - print the information about kernel, including the location
 * of kernel entry, the start addresses of data and text segements, the start
 * address of free memory and how many memory that kernel has used.
 * */
void print_kerninfo(void)
{
ffffffffc02001da:	1141                	addi	sp,sp,-16
    extern char etext[], edata[], end[], kern_init[];
    cprintf("Special kernel symbols:\n");
ffffffffc02001dc:	00006517          	auipc	a0,0x6
ffffffffc02001e0:	88450513          	addi	a0,a0,-1916 # ffffffffc0205a60 <etext+0x30>
{
ffffffffc02001e4:	e406                	sd	ra,8(sp)
    cprintf("Special kernel symbols:\n");
ffffffffc02001e6:	fafff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  entry  0x%08x (virtual)\n", kern_init);
ffffffffc02001ea:	00000597          	auipc	a1,0x0
ffffffffc02001ee:	e6058593          	addi	a1,a1,-416 # ffffffffc020004a <kern_init>
ffffffffc02001f2:	00006517          	auipc	a0,0x6
ffffffffc02001f6:	88e50513          	addi	a0,a0,-1906 # ffffffffc0205a80 <etext+0x50>
ffffffffc02001fa:	f9bff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  etext  0x%08x (virtual)\n", etext);
ffffffffc02001fe:	00006597          	auipc	a1,0x6
ffffffffc0200202:	83258593          	addi	a1,a1,-1998 # ffffffffc0205a30 <etext>
ffffffffc0200206:	00006517          	auipc	a0,0x6
ffffffffc020020a:	89a50513          	addi	a0,a0,-1894 # ffffffffc0205aa0 <etext+0x70>
ffffffffc020020e:	f87ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  edata  0x%08x (virtual)\n", edata);
ffffffffc0200212:	00097597          	auipc	a1,0x97
ffffffffc0200216:	c5e58593          	addi	a1,a1,-930 # ffffffffc0296e70 <buf>
ffffffffc020021a:	00006517          	auipc	a0,0x6
ffffffffc020021e:	8a650513          	addi	a0,a0,-1882 # ffffffffc0205ac0 <etext+0x90>
ffffffffc0200222:	f73ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  end    0x%08x (virtual)\n", end);
ffffffffc0200226:	0009b597          	auipc	a1,0x9b
ffffffffc020022a:	0f258593          	addi	a1,a1,242 # ffffffffc029b318 <end>
ffffffffc020022e:	00006517          	auipc	a0,0x6
ffffffffc0200232:	8b250513          	addi	a0,a0,-1870 # ffffffffc0205ae0 <etext+0xb0>
ffffffffc0200236:	f5fff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("Kernel executable memory footprint: %dKB\n",
            (end - kern_init + 1023) / 1024);
ffffffffc020023a:	0009b797          	auipc	a5,0x9b
ffffffffc020023e:	4dd78793          	addi	a5,a5,1245 # ffffffffc029b717 <end+0x3ff>
ffffffffc0200242:	00000717          	auipc	a4,0x0
ffffffffc0200246:	e0870713          	addi	a4,a4,-504 # ffffffffc020004a <kern_init>
ffffffffc020024a:	8f99                	sub	a5,a5,a4
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc020024c:	43f7d593          	srai	a1,a5,0x3f
}
ffffffffc0200250:	60a2                	ld	ra,8(sp)
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200252:	3ff5f593          	andi	a1,a1,1023
ffffffffc0200256:	95be                	add	a1,a1,a5
ffffffffc0200258:	85a9                	srai	a1,a1,0xa
ffffffffc020025a:	00006517          	auipc	a0,0x6
ffffffffc020025e:	8a650513          	addi	a0,a0,-1882 # ffffffffc0205b00 <etext+0xd0>
}
ffffffffc0200262:	0141                	addi	sp,sp,16
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200264:	bf05                	j	ffffffffc0200194 <cprintf>

ffffffffc0200266 <print_stackframe>:
 * jumping
 * to the kernel entry, the value of ebp has been set to zero, that's the
 * boundary.
 * */
void print_stackframe(void)
{
ffffffffc0200266:	1141                	addi	sp,sp,-16
    panic("Not Implemented!");
ffffffffc0200268:	00006617          	auipc	a2,0x6
ffffffffc020026c:	8c860613          	addi	a2,a2,-1848 # ffffffffc0205b30 <etext+0x100>
ffffffffc0200270:	04f00593          	li	a1,79
ffffffffc0200274:	00006517          	auipc	a0,0x6
ffffffffc0200278:	8d450513          	addi	a0,a0,-1836 # ffffffffc0205b48 <etext+0x118>
{
ffffffffc020027c:	e406                	sd	ra,8(sp)
    panic("Not Implemented!");
ffffffffc020027e:	1bc000ef          	jal	ffffffffc020043a <__panic>

ffffffffc0200282 <mon_help>:
    }
}

/* mon_help - print the information about mon_* functions */
int mon_help(int argc, char **argv, struct trapframe *tf)
{
ffffffffc0200282:	1141                	addi	sp,sp,-16
    int i;
    for (i = 0; i < NCOMMANDS; i++)
    {
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc0200284:	00006617          	auipc	a2,0x6
ffffffffc0200288:	8dc60613          	addi	a2,a2,-1828 # ffffffffc0205b60 <etext+0x130>
ffffffffc020028c:	00006597          	auipc	a1,0x6
ffffffffc0200290:	8f458593          	addi	a1,a1,-1804 # ffffffffc0205b80 <etext+0x150>
ffffffffc0200294:	00006517          	auipc	a0,0x6
ffffffffc0200298:	8f450513          	addi	a0,a0,-1804 # ffffffffc0205b88 <etext+0x158>
{
ffffffffc020029c:	e406                	sd	ra,8(sp)
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc020029e:	ef7ff0ef          	jal	ffffffffc0200194 <cprintf>
ffffffffc02002a2:	00006617          	auipc	a2,0x6
ffffffffc02002a6:	8f660613          	addi	a2,a2,-1802 # ffffffffc0205b98 <etext+0x168>
ffffffffc02002aa:	00006597          	auipc	a1,0x6
ffffffffc02002ae:	91658593          	addi	a1,a1,-1770 # ffffffffc0205bc0 <etext+0x190>
ffffffffc02002b2:	00006517          	auipc	a0,0x6
ffffffffc02002b6:	8d650513          	addi	a0,a0,-1834 # ffffffffc0205b88 <etext+0x158>
ffffffffc02002ba:	edbff0ef          	jal	ffffffffc0200194 <cprintf>
ffffffffc02002be:	00006617          	auipc	a2,0x6
ffffffffc02002c2:	91260613          	addi	a2,a2,-1774 # ffffffffc0205bd0 <etext+0x1a0>
ffffffffc02002c6:	00006597          	auipc	a1,0x6
ffffffffc02002ca:	92a58593          	addi	a1,a1,-1750 # ffffffffc0205bf0 <etext+0x1c0>
ffffffffc02002ce:	00006517          	auipc	a0,0x6
ffffffffc02002d2:	8ba50513          	addi	a0,a0,-1862 # ffffffffc0205b88 <etext+0x158>
ffffffffc02002d6:	ebfff0ef          	jal	ffffffffc0200194 <cprintf>
    }
    return 0;
}
ffffffffc02002da:	60a2                	ld	ra,8(sp)
ffffffffc02002dc:	4501                	li	a0,0
ffffffffc02002de:	0141                	addi	sp,sp,16
ffffffffc02002e0:	8082                	ret

ffffffffc02002e2 <mon_kerninfo>:
/* *
 * mon_kerninfo - call print_kerninfo in kern/debug/kdebug.c to
 * print the memory occupancy in kernel.
 * */
int mon_kerninfo(int argc, char **argv, struct trapframe *tf)
{
ffffffffc02002e2:	1141                	addi	sp,sp,-16
ffffffffc02002e4:	e406                	sd	ra,8(sp)
    print_kerninfo();
ffffffffc02002e6:	ef5ff0ef          	jal	ffffffffc02001da <print_kerninfo>
    return 0;
}
ffffffffc02002ea:	60a2                	ld	ra,8(sp)
ffffffffc02002ec:	4501                	li	a0,0
ffffffffc02002ee:	0141                	addi	sp,sp,16
ffffffffc02002f0:	8082                	ret

ffffffffc02002f2 <mon_backtrace>:
/* *
 * mon_backtrace - call print_stackframe in kern/debug/kdebug.c to
 * print a backtrace of the stack.
 * */
int mon_backtrace(int argc, char **argv, struct trapframe *tf)
{
ffffffffc02002f2:	1141                	addi	sp,sp,-16
ffffffffc02002f4:	e406                	sd	ra,8(sp)
    print_stackframe();
ffffffffc02002f6:	f71ff0ef          	jal	ffffffffc0200266 <print_stackframe>
    return 0;
}
ffffffffc02002fa:	60a2                	ld	ra,8(sp)
ffffffffc02002fc:	4501                	li	a0,0
ffffffffc02002fe:	0141                	addi	sp,sp,16
ffffffffc0200300:	8082                	ret

ffffffffc0200302 <kmonitor>:
{
ffffffffc0200302:	7115                	addi	sp,sp,-224
ffffffffc0200304:	f15a                	sd	s6,160(sp)
ffffffffc0200306:	8b2a                	mv	s6,a0
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc0200308:	00006517          	auipc	a0,0x6
ffffffffc020030c:	8f850513          	addi	a0,a0,-1800 # ffffffffc0205c00 <etext+0x1d0>
{
ffffffffc0200310:	ed86                	sd	ra,216(sp)
ffffffffc0200312:	e9a2                	sd	s0,208(sp)
ffffffffc0200314:	e5a6                	sd	s1,200(sp)
ffffffffc0200316:	e1ca                	sd	s2,192(sp)
ffffffffc0200318:	fd4e                	sd	s3,184(sp)
ffffffffc020031a:	f952                	sd	s4,176(sp)
ffffffffc020031c:	f556                	sd	s5,168(sp)
ffffffffc020031e:	ed5e                	sd	s7,152(sp)
ffffffffc0200320:	e962                	sd	s8,144(sp)
ffffffffc0200322:	e566                	sd	s9,136(sp)
ffffffffc0200324:	e16a                	sd	s10,128(sp)
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc0200326:	e6fff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("Type 'help' for a list of commands.\n");
ffffffffc020032a:	00006517          	auipc	a0,0x6
ffffffffc020032e:	8fe50513          	addi	a0,a0,-1794 # ffffffffc0205c28 <etext+0x1f8>
ffffffffc0200332:	e63ff0ef          	jal	ffffffffc0200194 <cprintf>
    if (tf != NULL)
ffffffffc0200336:	000b0563          	beqz	s6,ffffffffc0200340 <kmonitor+0x3e>
        print_trapframe(tf);
ffffffffc020033a:	855a                	mv	a0,s6
ffffffffc020033c:	7e0000ef          	jal	ffffffffc0200b1c <print_trapframe>
ffffffffc0200340:	00007c17          	auipc	s8,0x7
ffffffffc0200344:	3d8c0c13          	addi	s8,s8,984 # ffffffffc0207718 <commands>
        if ((buf = readline("K> ")) != NULL)
ffffffffc0200348:	00006917          	auipc	s2,0x6
ffffffffc020034c:	90890913          	addi	s2,s2,-1784 # ffffffffc0205c50 <etext+0x220>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc0200350:	00006497          	auipc	s1,0x6
ffffffffc0200354:	90848493          	addi	s1,s1,-1784 # ffffffffc0205c58 <etext+0x228>
        if (argc == MAXARGS - 1)
ffffffffc0200358:	49bd                	li	s3,15
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc020035a:	00006a97          	auipc	s5,0x6
ffffffffc020035e:	906a8a93          	addi	s5,s5,-1786 # ffffffffc0205c60 <etext+0x230>
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc0200362:	4a0d                	li	s4,3
    cprintf("Unknown command '%s'\n", argv[0]);
ffffffffc0200364:	00006b97          	auipc	s7,0x6
ffffffffc0200368:	91cb8b93          	addi	s7,s7,-1764 # ffffffffc0205c80 <etext+0x250>
        if ((buf = readline("K> ")) != NULL)
ffffffffc020036c:	854a                	mv	a0,s2
ffffffffc020036e:	d39ff0ef          	jal	ffffffffc02000a6 <readline>
ffffffffc0200372:	842a                	mv	s0,a0
ffffffffc0200374:	dd65                	beqz	a0,ffffffffc020036c <kmonitor+0x6a>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc0200376:	00054583          	lbu	a1,0(a0)
    int argc = 0;
ffffffffc020037a:	4c81                	li	s9,0
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc020037c:	e59d                	bnez	a1,ffffffffc02003aa <kmonitor+0xa8>
    if (argc == 0)
ffffffffc020037e:	fe0c87e3          	beqz	s9,ffffffffc020036c <kmonitor+0x6a>
ffffffffc0200382:	00007d17          	auipc	s10,0x7
ffffffffc0200386:	396d0d13          	addi	s10,s10,918 # ffffffffc0207718 <commands>
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc020038a:	4401                	li	s0,0
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc020038c:	6582                	ld	a1,0(sp)
ffffffffc020038e:	000d3503          	ld	a0,0(s10)
ffffffffc0200392:	5fe050ef          	jal	ffffffffc0205990 <strcmp>
ffffffffc0200396:	c53d                	beqz	a0,ffffffffc0200404 <kmonitor+0x102>
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc0200398:	2405                	addiw	s0,s0,1
ffffffffc020039a:	0d61                	addi	s10,s10,24
ffffffffc020039c:	ff4418e3          	bne	s0,s4,ffffffffc020038c <kmonitor+0x8a>
    cprintf("Unknown command '%s'\n", argv[0]);
ffffffffc02003a0:	6582                	ld	a1,0(sp)
ffffffffc02003a2:	855e                	mv	a0,s7
ffffffffc02003a4:	df1ff0ef          	jal	ffffffffc0200194 <cprintf>
    return 0;
ffffffffc02003a8:	b7d1                	j	ffffffffc020036c <kmonitor+0x6a>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc02003aa:	8526                	mv	a0,s1
ffffffffc02003ac:	644050ef          	jal	ffffffffc02059f0 <strchr>
ffffffffc02003b0:	c901                	beqz	a0,ffffffffc02003c0 <kmonitor+0xbe>
ffffffffc02003b2:	00144583          	lbu	a1,1(s0)
            *buf++ = '\0';
ffffffffc02003b6:	00040023          	sb	zero,0(s0)
ffffffffc02003ba:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc02003bc:	d1e9                	beqz	a1,ffffffffc020037e <kmonitor+0x7c>
ffffffffc02003be:	b7f5                	j	ffffffffc02003aa <kmonitor+0xa8>
        if (*buf == '\0')
ffffffffc02003c0:	00044783          	lbu	a5,0(s0)
ffffffffc02003c4:	dfcd                	beqz	a5,ffffffffc020037e <kmonitor+0x7c>
        if (argc == MAXARGS - 1)
ffffffffc02003c6:	033c8a63          	beq	s9,s3,ffffffffc02003fa <kmonitor+0xf8>
        argv[argc++] = buf;
ffffffffc02003ca:	003c9793          	slli	a5,s9,0x3
ffffffffc02003ce:	08078793          	addi	a5,a5,128
ffffffffc02003d2:	978a                	add	a5,a5,sp
ffffffffc02003d4:	f887b023          	sd	s0,-128(a5)
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc02003d8:	00044583          	lbu	a1,0(s0)
        argv[argc++] = buf;
ffffffffc02003dc:	2c85                	addiw	s9,s9,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc02003de:	e591                	bnez	a1,ffffffffc02003ea <kmonitor+0xe8>
ffffffffc02003e0:	bf79                	j	ffffffffc020037e <kmonitor+0x7c>
ffffffffc02003e2:	00144583          	lbu	a1,1(s0)
            buf++;
ffffffffc02003e6:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc02003e8:	d9d9                	beqz	a1,ffffffffc020037e <kmonitor+0x7c>
ffffffffc02003ea:	8526                	mv	a0,s1
ffffffffc02003ec:	604050ef          	jal	ffffffffc02059f0 <strchr>
ffffffffc02003f0:	d96d                	beqz	a0,ffffffffc02003e2 <kmonitor+0xe0>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc02003f2:	00044583          	lbu	a1,0(s0)
ffffffffc02003f6:	d5c1                	beqz	a1,ffffffffc020037e <kmonitor+0x7c>
ffffffffc02003f8:	bf4d                	j	ffffffffc02003aa <kmonitor+0xa8>
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc02003fa:	45c1                	li	a1,16
ffffffffc02003fc:	8556                	mv	a0,s5
ffffffffc02003fe:	d97ff0ef          	jal	ffffffffc0200194 <cprintf>
ffffffffc0200402:	b7e1                	j	ffffffffc02003ca <kmonitor+0xc8>
            return commands[i].func(argc - 1, argv + 1, tf);
ffffffffc0200404:	00141793          	slli	a5,s0,0x1
ffffffffc0200408:	97a2                	add	a5,a5,s0
ffffffffc020040a:	078e                	slli	a5,a5,0x3
ffffffffc020040c:	97e2                	add	a5,a5,s8
ffffffffc020040e:	6b9c                	ld	a5,16(a5)
ffffffffc0200410:	865a                	mv	a2,s6
ffffffffc0200412:	002c                	addi	a1,sp,8
ffffffffc0200414:	fffc851b          	addiw	a0,s9,-1
ffffffffc0200418:	9782                	jalr	a5
            if (runcmd(buf, tf) < 0)
ffffffffc020041a:	f40559e3          	bgez	a0,ffffffffc020036c <kmonitor+0x6a>
}
ffffffffc020041e:	60ee                	ld	ra,216(sp)
ffffffffc0200420:	644e                	ld	s0,208(sp)
ffffffffc0200422:	64ae                	ld	s1,200(sp)
ffffffffc0200424:	690e                	ld	s2,192(sp)
ffffffffc0200426:	79ea                	ld	s3,184(sp)
ffffffffc0200428:	7a4a                	ld	s4,176(sp)
ffffffffc020042a:	7aaa                	ld	s5,168(sp)
ffffffffc020042c:	7b0a                	ld	s6,160(sp)
ffffffffc020042e:	6bea                	ld	s7,152(sp)
ffffffffc0200430:	6c4a                	ld	s8,144(sp)
ffffffffc0200432:	6caa                	ld	s9,136(sp)
ffffffffc0200434:	6d0a                	ld	s10,128(sp)
ffffffffc0200436:	612d                	addi	sp,sp,224
ffffffffc0200438:	8082                	ret

ffffffffc020043a <__panic>:
 * __panic - __panic is called on unresolvable fatal errors. it prints
 * "panic: 'message'", and then enters the kernel monitor.
 * */
void __panic(const char *file, int line, const char *fmt, ...)
{
    if (is_panic)
ffffffffc020043a:	0009b317          	auipc	t1,0x9b
ffffffffc020043e:	e5e30313          	addi	t1,t1,-418 # ffffffffc029b298 <is_panic>
ffffffffc0200442:	00033e03          	ld	t3,0(t1)
{
ffffffffc0200446:	715d                	addi	sp,sp,-80
ffffffffc0200448:	ec06                	sd	ra,24(sp)
ffffffffc020044a:	f436                	sd	a3,40(sp)
ffffffffc020044c:	f83a                	sd	a4,48(sp)
ffffffffc020044e:	fc3e                	sd	a5,56(sp)
ffffffffc0200450:	e0c2                	sd	a6,64(sp)
ffffffffc0200452:	e4c6                	sd	a7,72(sp)
    if (is_panic)
ffffffffc0200454:	020e1c63          	bnez	t3,ffffffffc020048c <__panic+0x52>
    {
        goto panic_dead;
    }
    is_panic = 1;
ffffffffc0200458:	4785                	li	a5,1
ffffffffc020045a:	00f33023          	sd	a5,0(t1)

    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
ffffffffc020045e:	e822                	sd	s0,16(sp)
ffffffffc0200460:	103c                	addi	a5,sp,40
ffffffffc0200462:	8432                	mv	s0,a2
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200464:	862e                	mv	a2,a1
ffffffffc0200466:	85aa                	mv	a1,a0
ffffffffc0200468:	00006517          	auipc	a0,0x6
ffffffffc020046c:	83050513          	addi	a0,a0,-2000 # ffffffffc0205c98 <etext+0x268>
    va_start(ap, fmt);
ffffffffc0200470:	e43e                	sd	a5,8(sp)
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200472:	d23ff0ef          	jal	ffffffffc0200194 <cprintf>
    vcprintf(fmt, ap);
ffffffffc0200476:	65a2                	ld	a1,8(sp)
ffffffffc0200478:	8522                	mv	a0,s0
ffffffffc020047a:	cfbff0ef          	jal	ffffffffc0200174 <vcprintf>
    cprintf("\n");
ffffffffc020047e:	00006517          	auipc	a0,0x6
ffffffffc0200482:	83a50513          	addi	a0,a0,-1990 # ffffffffc0205cb8 <etext+0x288>
ffffffffc0200486:	d0fff0ef          	jal	ffffffffc0200194 <cprintf>
ffffffffc020048a:	6442                	ld	s0,16(sp)
#endif
}

static inline void sbi_shutdown(void)
{
	SBI_CALL_0(SBI_SHUTDOWN);
ffffffffc020048c:	4501                	li	a0,0
ffffffffc020048e:	4581                	li	a1,0
ffffffffc0200490:	4601                	li	a2,0
ffffffffc0200492:	48a1                	li	a7,8
ffffffffc0200494:	00000073          	ecall
    va_end(ap);

panic_dead:
    // No debug monitor here
    sbi_shutdown();
    intr_disable();
ffffffffc0200498:	494000ef          	jal	ffffffffc020092c <intr_disable>
    while (1)
    {
        kmonitor(NULL);
ffffffffc020049c:	4501                	li	a0,0
ffffffffc020049e:	e65ff0ef          	jal	ffffffffc0200302 <kmonitor>
    while (1)
ffffffffc02004a2:	bfed                	j	ffffffffc020049c <__panic+0x62>

ffffffffc02004a4 <__warn>:
    }
}

/* __warn - like panic, but don't */
void __warn(const char *file, int line, const char *fmt, ...)
{
ffffffffc02004a4:	715d                	addi	sp,sp,-80
ffffffffc02004a6:	e822                	sd	s0,16(sp)
ffffffffc02004a8:	fc3e                	sd	a5,56(sp)
ffffffffc02004aa:	8432                	mv	s0,a2
    va_list ap;
    va_start(ap, fmt);
ffffffffc02004ac:	103c                	addi	a5,sp,40
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004ae:	862e                	mv	a2,a1
ffffffffc02004b0:	85aa                	mv	a1,a0
ffffffffc02004b2:	00006517          	auipc	a0,0x6
ffffffffc02004b6:	80e50513          	addi	a0,a0,-2034 # ffffffffc0205cc0 <etext+0x290>
{
ffffffffc02004ba:	ec06                	sd	ra,24(sp)
ffffffffc02004bc:	f436                	sd	a3,40(sp)
ffffffffc02004be:	f83a                	sd	a4,48(sp)
ffffffffc02004c0:	e0c2                	sd	a6,64(sp)
ffffffffc02004c2:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc02004c4:	e43e                	sd	a5,8(sp)
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004c6:	ccfff0ef          	jal	ffffffffc0200194 <cprintf>
    vcprintf(fmt, ap);
ffffffffc02004ca:	65a2                	ld	a1,8(sp)
ffffffffc02004cc:	8522                	mv	a0,s0
ffffffffc02004ce:	ca7ff0ef          	jal	ffffffffc0200174 <vcprintf>
    cprintf("\n");
ffffffffc02004d2:	00005517          	auipc	a0,0x5
ffffffffc02004d6:	7e650513          	addi	a0,a0,2022 # ffffffffc0205cb8 <etext+0x288>
ffffffffc02004da:	cbbff0ef          	jal	ffffffffc0200194 <cprintf>
    va_end(ap);
}
ffffffffc02004de:	60e2                	ld	ra,24(sp)
ffffffffc02004e0:	6442                	ld	s0,16(sp)
ffffffffc02004e2:	6161                	addi	sp,sp,80
ffffffffc02004e4:	8082                	ret

ffffffffc02004e6 <clock_init>:
 * and then enable IRQ_TIMER.
 * */
void clock_init(void) {
    // divided by 500 when using Spike(2MHz)
    // divided by 100 when using QEMU(10MHz)
    timebase = 1e7 / 100;
ffffffffc02004e6:	67e1                	lui	a5,0x18
ffffffffc02004e8:	6a078793          	addi	a5,a5,1696 # 186a0 <_binary_obj___user_exit_out_size+0xe568>
ffffffffc02004ec:	0009b717          	auipc	a4,0x9b
ffffffffc02004f0:	daf73a23          	sd	a5,-588(a4) # ffffffffc029b2a0 <timebase>
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc02004f4:	c0102573          	rdtime	a0
	SBI_CALL_1(SBI_SET_TIMER, stime_value);
ffffffffc02004f8:	4581                	li	a1,0
    ticks = 0;

    cprintf("++ setup timer interrupts\n");
}

void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc02004fa:	953e                	add	a0,a0,a5
ffffffffc02004fc:	4601                	li	a2,0
ffffffffc02004fe:	4881                	li	a7,0
ffffffffc0200500:	00000073          	ecall
    set_csr(sie, MIP_STIP);
ffffffffc0200504:	02000793          	li	a5,32
ffffffffc0200508:	1047a7f3          	csrrs	a5,sie,a5
    cprintf("++ setup timer interrupts\n");
ffffffffc020050c:	00005517          	auipc	a0,0x5
ffffffffc0200510:	7d450513          	addi	a0,a0,2004 # ffffffffc0205ce0 <etext+0x2b0>
    ticks = 0;
ffffffffc0200514:	0009b797          	auipc	a5,0x9b
ffffffffc0200518:	d807ba23          	sd	zero,-620(a5) # ffffffffc029b2a8 <ticks>
    cprintf("++ setup timer interrupts\n");
ffffffffc020051c:	b9a5                	j	ffffffffc0200194 <cprintf>

ffffffffc020051e <clock_set_next_event>:
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc020051e:	c0102573          	rdtime	a0
void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc0200522:	0009b797          	auipc	a5,0x9b
ffffffffc0200526:	d7e7b783          	ld	a5,-642(a5) # ffffffffc029b2a0 <timebase>
ffffffffc020052a:	953e                	add	a0,a0,a5
ffffffffc020052c:	4581                	li	a1,0
ffffffffc020052e:	4601                	li	a2,0
ffffffffc0200530:	4881                	li	a7,0
ffffffffc0200532:	00000073          	ecall
ffffffffc0200536:	8082                	ret

ffffffffc0200538 <cons_init>:

/* serial_intr - try to feed input characters from serial port */
void serial_intr(void) {}

/* cons_init - initializes the console devices */
void cons_init(void) {}
ffffffffc0200538:	8082                	ret

ffffffffc020053a <cons_putc>:
#include <riscv.h>
#include <assert.h>

static inline bool __intr_save(void)
{
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020053a:	100027f3          	csrr	a5,sstatus
ffffffffc020053e:	8b89                	andi	a5,a5,2
	SBI_CALL_1(SBI_CONSOLE_PUTCHAR, ch);
ffffffffc0200540:	0ff57513          	zext.b	a0,a0
ffffffffc0200544:	e799                	bnez	a5,ffffffffc0200552 <cons_putc+0x18>
ffffffffc0200546:	4581                	li	a1,0
ffffffffc0200548:	4601                	li	a2,0
ffffffffc020054a:	4885                	li	a7,1
ffffffffc020054c:	00000073          	ecall
    return 0;
}

static inline void __intr_restore(bool flag)
{
    if (flag)
ffffffffc0200550:	8082                	ret

/* cons_putc - print a single character @c to console devices */
void cons_putc(int c) {
ffffffffc0200552:	1101                	addi	sp,sp,-32
ffffffffc0200554:	ec06                	sd	ra,24(sp)
ffffffffc0200556:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0200558:	3d4000ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc020055c:	6522                	ld	a0,8(sp)
ffffffffc020055e:	4581                	li	a1,0
ffffffffc0200560:	4601                	li	a2,0
ffffffffc0200562:	4885                	li	a7,1
ffffffffc0200564:	00000073          	ecall
    local_intr_save(intr_flag);
    {
        sbi_console_putchar((unsigned char)c);
    }
    local_intr_restore(intr_flag);
}
ffffffffc0200568:	60e2                	ld	ra,24(sp)
ffffffffc020056a:	6105                	addi	sp,sp,32
    {
        intr_enable();
ffffffffc020056c:	ae6d                	j	ffffffffc0200926 <intr_enable>

ffffffffc020056e <cons_getc>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020056e:	100027f3          	csrr	a5,sstatus
ffffffffc0200572:	8b89                	andi	a5,a5,2
ffffffffc0200574:	eb89                	bnez	a5,ffffffffc0200586 <cons_getc+0x18>
	return SBI_CALL_0(SBI_CONSOLE_GETCHAR);
ffffffffc0200576:	4501                	li	a0,0
ffffffffc0200578:	4581                	li	a1,0
ffffffffc020057a:	4601                	li	a2,0
ffffffffc020057c:	4889                	li	a7,2
ffffffffc020057e:	00000073          	ecall
ffffffffc0200582:	2501                	sext.w	a0,a0
    {
        c = sbi_console_getchar();
    }
    local_intr_restore(intr_flag);
    return c;
}
ffffffffc0200584:	8082                	ret
int cons_getc(void) {
ffffffffc0200586:	1101                	addi	sp,sp,-32
ffffffffc0200588:	ec06                	sd	ra,24(sp)
        intr_disable();
ffffffffc020058a:	3a2000ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc020058e:	4501                	li	a0,0
ffffffffc0200590:	4581                	li	a1,0
ffffffffc0200592:	4601                	li	a2,0
ffffffffc0200594:	4889                	li	a7,2
ffffffffc0200596:	00000073          	ecall
ffffffffc020059a:	2501                	sext.w	a0,a0
ffffffffc020059c:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc020059e:	388000ef          	jal	ffffffffc0200926 <intr_enable>
}
ffffffffc02005a2:	60e2                	ld	ra,24(sp)
ffffffffc02005a4:	6522                	ld	a0,8(sp)
ffffffffc02005a6:	6105                	addi	sp,sp,32
ffffffffc02005a8:	8082                	ret

ffffffffc02005aa <dtb_init>:

// 保存解析出的系统物理内存信息
static uint64_t memory_base = 0;
static uint64_t memory_size = 0;

void dtb_init(void) {
ffffffffc02005aa:	711d                	addi	sp,sp,-96
    cprintf("DTB Init\n");
ffffffffc02005ac:	00005517          	auipc	a0,0x5
ffffffffc02005b0:	75450513          	addi	a0,a0,1876 # ffffffffc0205d00 <etext+0x2d0>
void dtb_init(void) {
ffffffffc02005b4:	ec86                	sd	ra,88(sp)
ffffffffc02005b6:	e8a2                	sd	s0,80(sp)
    cprintf("DTB Init\n");
ffffffffc02005b8:	bddff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("HartID: %ld\n", boot_hartid);
ffffffffc02005bc:	0000b597          	auipc	a1,0xb
ffffffffc02005c0:	a445b583          	ld	a1,-1468(a1) # ffffffffc020b000 <boot_hartid>
ffffffffc02005c4:	00005517          	auipc	a0,0x5
ffffffffc02005c8:	74c50513          	addi	a0,a0,1868 # ffffffffc0205d10 <etext+0x2e0>
ffffffffc02005cc:	bc9ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("DTB Address: 0x%lx\n", boot_dtb);
ffffffffc02005d0:	0000b417          	auipc	s0,0xb
ffffffffc02005d4:	a3840413          	addi	s0,s0,-1480 # ffffffffc020b008 <boot_dtb>
ffffffffc02005d8:	600c                	ld	a1,0(s0)
ffffffffc02005da:	00005517          	auipc	a0,0x5
ffffffffc02005de:	74650513          	addi	a0,a0,1862 # ffffffffc0205d20 <etext+0x2f0>
ffffffffc02005e2:	bb3ff0ef          	jal	ffffffffc0200194 <cprintf>
    
    if (boot_dtb == 0) {
ffffffffc02005e6:	6018                	ld	a4,0(s0)
        cprintf("Error: DTB address is null\n");
ffffffffc02005e8:	00005517          	auipc	a0,0x5
ffffffffc02005ec:	75050513          	addi	a0,a0,1872 # ffffffffc0205d38 <etext+0x308>
    if (boot_dtb == 0) {
ffffffffc02005f0:	12070d63          	beqz	a4,ffffffffc020072a <dtb_init+0x180>
        return;
    }
    
    // 转换为虚拟地址
    uintptr_t dtb_vaddr = boot_dtb + PHYSICAL_MEMORY_OFFSET;
ffffffffc02005f4:	57f5                	li	a5,-3
ffffffffc02005f6:	07fa                	slli	a5,a5,0x1e
ffffffffc02005f8:	973e                	add	a4,a4,a5
    const struct fdt_header *header = (const struct fdt_header *)dtb_vaddr;
    
    // 验证DTB
    uint32_t magic = fdt32_to_cpu(header->magic);
ffffffffc02005fa:	431c                	lw	a5,0(a4)
ffffffffc02005fc:	f456                	sd	s5,40(sp)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02005fe:	00ff0637          	lui	a2,0xff0
ffffffffc0200602:	0087d59b          	srliw	a1,a5,0x8
ffffffffc0200606:	0187969b          	slliw	a3,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020060a:	0187d51b          	srliw	a0,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020060e:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200612:	0107d79b          	srliw	a5,a5,0x10
ffffffffc0200616:	6ac1                	lui	s5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200618:	8df1                	and	a1,a1,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020061a:	8ec9                	or	a3,a3,a0
ffffffffc020061c:	0087979b          	slliw	a5,a5,0x8
ffffffffc0200620:	1afd                	addi	s5,s5,-1 # ffff <_binary_obj___user_exit_out_size+0x5ec7>
ffffffffc0200622:	0157f7b3          	and	a5,a5,s5
ffffffffc0200626:	8dd5                	or	a1,a1,a3
ffffffffc0200628:	8ddd                	or	a1,a1,a5
    if (magic != 0xd00dfeed) {
ffffffffc020062a:	d00e07b7          	lui	a5,0xd00e0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020062e:	2581                	sext.w	a1,a1
    if (magic != 0xd00dfeed) {
ffffffffc0200630:	eed78793          	addi	a5,a5,-275 # ffffffffd00dfeed <end+0xfe44bd5>
ffffffffc0200634:	0ef59f63          	bne	a1,a5,ffffffffc0200732 <dtb_init+0x188>
ffffffffc0200638:	471c                	lw	a5,8(a4)
ffffffffc020063a:	4754                	lw	a3,12(a4)
ffffffffc020063c:	fc4e                	sd	s3,56(sp)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020063e:	0087d99b          	srliw	s3,a5,0x8
ffffffffc0200642:	0086d41b          	srliw	s0,a3,0x8
ffffffffc0200646:	0186951b          	slliw	a0,a3,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020064a:	0186d89b          	srliw	a7,a3,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020064e:	0187959b          	slliw	a1,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200652:	0187d81b          	srliw	a6,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200656:	0104141b          	slliw	s0,s0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020065a:	0106d69b          	srliw	a3,a3,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020065e:	0109999b          	slliw	s3,s3,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200662:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200666:	8c71                	and	s0,s0,a2
ffffffffc0200668:	00c9f9b3          	and	s3,s3,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020066c:	01156533          	or	a0,a0,a7
ffffffffc0200670:	0086969b          	slliw	a3,a3,0x8
ffffffffc0200674:	0105e633          	or	a2,a1,a6
ffffffffc0200678:	0087979b          	slliw	a5,a5,0x8
ffffffffc020067c:	8c49                	or	s0,s0,a0
ffffffffc020067e:	0156f6b3          	and	a3,a3,s5
ffffffffc0200682:	00c9e9b3          	or	s3,s3,a2
ffffffffc0200686:	0157f7b3          	and	a5,a5,s5
ffffffffc020068a:	8c55                	or	s0,s0,a3
ffffffffc020068c:	00f9e9b3          	or	s3,s3,a5
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc0200690:	1402                	slli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc0200692:	1982                	slli	s3,s3,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc0200694:	9001                	srli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc0200696:	0209d993          	srli	s3,s3,0x20
ffffffffc020069a:	e4a6                	sd	s1,72(sp)
ffffffffc020069c:	e0ca                	sd	s2,64(sp)
ffffffffc020069e:	ec5e                	sd	s7,24(sp)
ffffffffc02006a0:	e862                	sd	s8,16(sp)
ffffffffc02006a2:	e466                	sd	s9,8(sp)
ffffffffc02006a4:	e06a                	sd	s10,0(sp)
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006a6:	f852                	sd	s4,48(sp)
    int in_memory_node = 0;
ffffffffc02006a8:	4b81                	li	s7,0
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006aa:	943a                	add	s0,s0,a4
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006ac:	99ba                	add	s3,s3,a4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006ae:	00ff0cb7          	lui	s9,0xff0
        switch (token) {
ffffffffc02006b2:	4c0d                	li	s8,3
ffffffffc02006b4:	4911                	li	s2,4
ffffffffc02006b6:	4d05                	li	s10,1
ffffffffc02006b8:	4489                	li	s1,2
        uint32_t token = fdt32_to_cpu(*struct_ptr++);
ffffffffc02006ba:	0009a703          	lw	a4,0(s3)
ffffffffc02006be:	00498a13          	addi	s4,s3,4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006c2:	0087569b          	srliw	a3,a4,0x8
ffffffffc02006c6:	0187179b          	slliw	a5,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006ca:	0187561b          	srliw	a2,a4,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006ce:	0106969b          	slliw	a3,a3,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006d2:	0107571b          	srliw	a4,a4,0x10
ffffffffc02006d6:	8fd1                	or	a5,a5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006d8:	0196f6b3          	and	a3,a3,s9
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006dc:	0087171b          	slliw	a4,a4,0x8
ffffffffc02006e0:	8fd5                	or	a5,a5,a3
ffffffffc02006e2:	00eaf733          	and	a4,s5,a4
ffffffffc02006e6:	8fd9                	or	a5,a5,a4
ffffffffc02006e8:	2781                	sext.w	a5,a5
        switch (token) {
ffffffffc02006ea:	09878263          	beq	a5,s8,ffffffffc020076e <dtb_init+0x1c4>
ffffffffc02006ee:	00fc6963          	bltu	s8,a5,ffffffffc0200700 <dtb_init+0x156>
ffffffffc02006f2:	05a78963          	beq	a5,s10,ffffffffc0200744 <dtb_init+0x19a>
ffffffffc02006f6:	00979763          	bne	a5,s1,ffffffffc0200704 <dtb_init+0x15a>
ffffffffc02006fa:	4b81                	li	s7,0
ffffffffc02006fc:	89d2                	mv	s3,s4
ffffffffc02006fe:	bf75                	j	ffffffffc02006ba <dtb_init+0x110>
ffffffffc0200700:	ff278ee3          	beq	a5,s2,ffffffffc02006fc <dtb_init+0x152>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
        // 保存到全局变量，供 PMM 查询
        memory_base = mem_base;
        memory_size = mem_size;
    } else {
        cprintf("Warning: Could not extract memory info from DTB\n");
ffffffffc0200704:	00005517          	auipc	a0,0x5
ffffffffc0200708:	6fc50513          	addi	a0,a0,1788 # ffffffffc0205e00 <etext+0x3d0>
ffffffffc020070c:	a89ff0ef          	jal	ffffffffc0200194 <cprintf>
    }
    cprintf("DTB init completed\n");
ffffffffc0200710:	64a6                	ld	s1,72(sp)
ffffffffc0200712:	6906                	ld	s2,64(sp)
ffffffffc0200714:	79e2                	ld	s3,56(sp)
ffffffffc0200716:	7a42                	ld	s4,48(sp)
ffffffffc0200718:	7aa2                	ld	s5,40(sp)
ffffffffc020071a:	6be2                	ld	s7,24(sp)
ffffffffc020071c:	6c42                	ld	s8,16(sp)
ffffffffc020071e:	6ca2                	ld	s9,8(sp)
ffffffffc0200720:	6d02                	ld	s10,0(sp)
ffffffffc0200722:	00005517          	auipc	a0,0x5
ffffffffc0200726:	71650513          	addi	a0,a0,1814 # ffffffffc0205e38 <etext+0x408>
}
ffffffffc020072a:	6446                	ld	s0,80(sp)
ffffffffc020072c:	60e6                	ld	ra,88(sp)
ffffffffc020072e:	6125                	addi	sp,sp,96
    cprintf("DTB init completed\n");
ffffffffc0200730:	b495                	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200732:	6446                	ld	s0,80(sp)
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200734:	7aa2                	ld	s5,40(sp)
}
ffffffffc0200736:	60e6                	ld	ra,88(sp)
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200738:	00005517          	auipc	a0,0x5
ffffffffc020073c:	62050513          	addi	a0,a0,1568 # ffffffffc0205d58 <etext+0x328>
}
ffffffffc0200740:	6125                	addi	sp,sp,96
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200742:	bc89                	j	ffffffffc0200194 <cprintf>
                int name_len = strlen(name);
ffffffffc0200744:	8552                	mv	a0,s4
ffffffffc0200746:	202050ef          	jal	ffffffffc0205948 <strlen>
ffffffffc020074a:	89aa                	mv	s3,a0
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc020074c:	4619                	li	a2,6
ffffffffc020074e:	00005597          	auipc	a1,0x5
ffffffffc0200752:	63258593          	addi	a1,a1,1586 # ffffffffc0205d80 <etext+0x350>
ffffffffc0200756:	8552                	mv	a0,s4
                int name_len = strlen(name);
ffffffffc0200758:	2981                	sext.w	s3,s3
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc020075a:	26e050ef          	jal	ffffffffc02059c8 <strncmp>
ffffffffc020075e:	e111                	bnez	a0,ffffffffc0200762 <dtb_init+0x1b8>
                    in_memory_node = 1;
ffffffffc0200760:	4b85                	li	s7,1
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + name_len + 4) & ~3);
ffffffffc0200762:	0a11                	addi	s4,s4,4
ffffffffc0200764:	9a4e                	add	s4,s4,s3
ffffffffc0200766:	ffca7a13          	andi	s4,s4,-4
        switch (token) {
ffffffffc020076a:	89d2                	mv	s3,s4
ffffffffc020076c:	b7b9                	j	ffffffffc02006ba <dtb_init+0x110>
                uint32_t prop_len = fdt32_to_cpu(*struct_ptr++);
ffffffffc020076e:	0049a783          	lw	a5,4(s3)
ffffffffc0200772:	f05a                	sd	s6,32(sp)
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc0200774:	0089a683          	lw	a3,8(s3)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200778:	0087d71b          	srliw	a4,a5,0x8
ffffffffc020077c:	01879b1b          	slliw	s6,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200780:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200784:	0107171b          	slliw	a4,a4,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200788:	0107d79b          	srliw	a5,a5,0x10
ffffffffc020078c:	00cb6b33          	or	s6,s6,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200790:	01977733          	and	a4,a4,s9
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200794:	0087979b          	slliw	a5,a5,0x8
ffffffffc0200798:	00eb6b33          	or	s6,s6,a4
ffffffffc020079c:	00faf7b3          	and	a5,s5,a5
ffffffffc02007a0:	00fb6b33          	or	s6,s6,a5
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007a4:	00c98a13          	addi	s4,s3,12
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007a8:	2b01                	sext.w	s6,s6
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007aa:	000b9c63          	bnez	s7,ffffffffc02007c2 <dtb_init+0x218>
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + prop_len + 3) & ~3);
ffffffffc02007ae:	1b02                	slli	s6,s6,0x20
ffffffffc02007b0:	020b5b13          	srli	s6,s6,0x20
ffffffffc02007b4:	0a0d                	addi	s4,s4,3
ffffffffc02007b6:	9a5a                	add	s4,s4,s6
ffffffffc02007b8:	ffca7a13          	andi	s4,s4,-4
                break;
ffffffffc02007bc:	7b02                	ld	s6,32(sp)
        switch (token) {
ffffffffc02007be:	89d2                	mv	s3,s4
ffffffffc02007c0:	bded                	j	ffffffffc02006ba <dtb_init+0x110>
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007c2:	0086d51b          	srliw	a0,a3,0x8
ffffffffc02007c6:	0186979b          	slliw	a5,a3,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007ca:	0186d71b          	srliw	a4,a3,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007ce:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007d2:	0106d69b          	srliw	a3,a3,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007d6:	01957533          	and	a0,a0,s9
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007da:	8fd9                	or	a5,a5,a4
ffffffffc02007dc:	0086969b          	slliw	a3,a3,0x8
ffffffffc02007e0:	8d5d                	or	a0,a0,a5
ffffffffc02007e2:	00daf6b3          	and	a3,s5,a3
ffffffffc02007e6:	8d55                	or	a0,a0,a3
                const char *prop_name = strings_base + prop_nameoff;
ffffffffc02007e8:	1502                	slli	a0,a0,0x20
ffffffffc02007ea:	9101                	srli	a0,a0,0x20
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007ec:	00005597          	auipc	a1,0x5
ffffffffc02007f0:	59c58593          	addi	a1,a1,1436 # ffffffffc0205d88 <etext+0x358>
ffffffffc02007f4:	9522                	add	a0,a0,s0
ffffffffc02007f6:	19a050ef          	jal	ffffffffc0205990 <strcmp>
ffffffffc02007fa:	f955                	bnez	a0,ffffffffc02007ae <dtb_init+0x204>
ffffffffc02007fc:	47bd                	li	a5,15
ffffffffc02007fe:	fb67f8e3          	bgeu	a5,s6,ffffffffc02007ae <dtb_init+0x204>
                    *mem_base = fdt64_to_cpu(reg_data[0]);
ffffffffc0200802:	00c9b783          	ld	a5,12(s3)
                    *mem_size = fdt64_to_cpu(reg_data[1]);
ffffffffc0200806:	0149b703          	ld	a4,20(s3)
        cprintf("Physical Memory from DTB:\n");
ffffffffc020080a:	00005517          	auipc	a0,0x5
ffffffffc020080e:	58650513          	addi	a0,a0,1414 # ffffffffc0205d90 <etext+0x360>
           fdt32_to_cpu(x >> 32);
ffffffffc0200812:	4207d693          	srai	a3,a5,0x20
ffffffffc0200816:	42075813          	srai	a6,a4,0x20
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020081a:	0187d39b          	srliw	t2,a5,0x18
ffffffffc020081e:	0186d29b          	srliw	t0,a3,0x18
ffffffffc0200822:	01875f9b          	srliw	t6,a4,0x18
ffffffffc0200826:	01885f1b          	srliw	t5,a6,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020082a:	0087d49b          	srliw	s1,a5,0x8
ffffffffc020082e:	0087541b          	srliw	s0,a4,0x8
ffffffffc0200832:	01879e9b          	slliw	t4,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200836:	0107d59b          	srliw	a1,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020083a:	01869e1b          	slliw	t3,a3,0x18
ffffffffc020083e:	0187131b          	slliw	t1,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200842:	0107561b          	srliw	a2,a4,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200846:	0188189b          	slliw	a7,a6,0x18
ffffffffc020084a:	83e1                	srli	a5,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020084c:	0106d69b          	srliw	a3,a3,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200850:	8361                	srli	a4,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200852:	0108581b          	srliw	a6,a6,0x10
ffffffffc0200856:	005e6e33          	or	t3,t3,t0
ffffffffc020085a:	01e8e8b3          	or	a7,a7,t5
ffffffffc020085e:	0088181b          	slliw	a6,a6,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200862:	0104949b          	slliw	s1,s1,0x10
ffffffffc0200866:	0104141b          	slliw	s0,s0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020086a:	0085959b          	slliw	a1,a1,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020086e:	0197f7b3          	and	a5,a5,s9
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200872:	0086969b          	slliw	a3,a3,0x8
ffffffffc0200876:	0086161b          	slliw	a2,a2,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020087a:	01977733          	and	a4,a4,s9
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020087e:	00daf6b3          	and	a3,s5,a3
ffffffffc0200882:	007eeeb3          	or	t4,t4,t2
ffffffffc0200886:	01f36333          	or	t1,t1,t6
ffffffffc020088a:	01c7e7b3          	or	a5,a5,t3
ffffffffc020088e:	00caf633          	and	a2,s5,a2
ffffffffc0200892:	01176733          	or	a4,a4,a7
ffffffffc0200896:	00baf5b3          	and	a1,s5,a1
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020089a:	0194f4b3          	and	s1,s1,s9
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020089e:	010afab3          	and	s5,s5,a6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008a2:	01947433          	and	s0,s0,s9
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008a6:	01d4e4b3          	or	s1,s1,t4
ffffffffc02008aa:	00646433          	or	s0,s0,t1
ffffffffc02008ae:	8fd5                	or	a5,a5,a3
ffffffffc02008b0:	01576733          	or	a4,a4,s5
ffffffffc02008b4:	8c51                	or	s0,s0,a2
ffffffffc02008b6:	8ccd                	or	s1,s1,a1
           fdt32_to_cpu(x >> 32);
ffffffffc02008b8:	1782                	slli	a5,a5,0x20
ffffffffc02008ba:	1702                	slli	a4,a4,0x20
ffffffffc02008bc:	9381                	srli	a5,a5,0x20
ffffffffc02008be:	9301                	srli	a4,a4,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02008c0:	1482                	slli	s1,s1,0x20
ffffffffc02008c2:	1402                	slli	s0,s0,0x20
ffffffffc02008c4:	8cdd                	or	s1,s1,a5
ffffffffc02008c6:	8c59                	or	s0,s0,a4
        cprintf("Physical Memory from DTB:\n");
ffffffffc02008c8:	8cdff0ef          	jal	ffffffffc0200194 <cprintf>
        cprintf("  Base: 0x%016lx\n", mem_base);
ffffffffc02008cc:	85a6                	mv	a1,s1
ffffffffc02008ce:	00005517          	auipc	a0,0x5
ffffffffc02008d2:	4e250513          	addi	a0,a0,1250 # ffffffffc0205db0 <etext+0x380>
ffffffffc02008d6:	8bfff0ef          	jal	ffffffffc0200194 <cprintf>
        cprintf("  Size: 0x%016lx (%ld MB)\n", mem_size, mem_size / (1024 * 1024));
ffffffffc02008da:	01445613          	srli	a2,s0,0x14
ffffffffc02008de:	85a2                	mv	a1,s0
ffffffffc02008e0:	00005517          	auipc	a0,0x5
ffffffffc02008e4:	4e850513          	addi	a0,a0,1256 # ffffffffc0205dc8 <etext+0x398>
ffffffffc02008e8:	8adff0ef          	jal	ffffffffc0200194 <cprintf>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
ffffffffc02008ec:	009405b3          	add	a1,s0,s1
ffffffffc02008f0:	15fd                	addi	a1,a1,-1
ffffffffc02008f2:	00005517          	auipc	a0,0x5
ffffffffc02008f6:	4f650513          	addi	a0,a0,1270 # ffffffffc0205de8 <etext+0x3b8>
ffffffffc02008fa:	89bff0ef          	jal	ffffffffc0200194 <cprintf>
        memory_base = mem_base;
ffffffffc02008fe:	7b02                	ld	s6,32(sp)
ffffffffc0200900:	0009b797          	auipc	a5,0x9b
ffffffffc0200904:	9a97bc23          	sd	s1,-1608(a5) # ffffffffc029b2b8 <memory_base>
        memory_size = mem_size;
ffffffffc0200908:	0009b797          	auipc	a5,0x9b
ffffffffc020090c:	9a87b423          	sd	s0,-1624(a5) # ffffffffc029b2b0 <memory_size>
ffffffffc0200910:	b501                	j	ffffffffc0200710 <dtb_init+0x166>

ffffffffc0200912 <get_memory_base>:

uint64_t get_memory_base(void) {
    return memory_base;
}
ffffffffc0200912:	0009b517          	auipc	a0,0x9b
ffffffffc0200916:	9a653503          	ld	a0,-1626(a0) # ffffffffc029b2b8 <memory_base>
ffffffffc020091a:	8082                	ret

ffffffffc020091c <get_memory_size>:

uint64_t get_memory_size(void) {
    return memory_size;
}
ffffffffc020091c:	0009b517          	auipc	a0,0x9b
ffffffffc0200920:	99453503          	ld	a0,-1644(a0) # ffffffffc029b2b0 <memory_size>
ffffffffc0200924:	8082                	ret

ffffffffc0200926 <intr_enable>:
#include <intr.h>
#include <riscv.h>

/* intr_enable - enable irq interrupt */
void intr_enable(void) { set_csr(sstatus, SSTATUS_SIE); }
ffffffffc0200926:	100167f3          	csrrsi	a5,sstatus,2
ffffffffc020092a:	8082                	ret

ffffffffc020092c <intr_disable>:

/* intr_disable - disable irq interrupt */
void intr_disable(void) { clear_csr(sstatus, SSTATUS_SIE); }
ffffffffc020092c:	100177f3          	csrrci	a5,sstatus,2
ffffffffc0200930:	8082                	ret

ffffffffc0200932 <pic_init>:
#include <picirq.h>

void pic_enable(unsigned int irq) {}

/* pic_init - initialize the 8259A interrupt controllers */
void pic_init(void) {}
ffffffffc0200932:	8082                	ret

ffffffffc0200934 <idt_init>:
void idt_init(void)
{
    extern void __alltraps(void);
    /* Set sscratch register to 0, indicating to exception vector that we are
     * presently executing in the kernel */
    write_csr(sscratch, 0);
ffffffffc0200934:	14005073          	csrwi	sscratch,0
    /* Set the exception vector address */
    write_csr(stvec, &__alltraps);
ffffffffc0200938:	00000797          	auipc	a5,0x0
ffffffffc020093c:	4d878793          	addi	a5,a5,1240 # ffffffffc0200e10 <__alltraps>
ffffffffc0200940:	10579073          	csrw	stvec,a5
    /* Allow kernel to access user memory */
    set_csr(sstatus, SSTATUS_SUM);
ffffffffc0200944:	000407b7          	lui	a5,0x40
ffffffffc0200948:	1007a7f3          	csrrs	a5,sstatus,a5
}
ffffffffc020094c:	8082                	ret

ffffffffc020094e <print_regs>:
    cprintf("  cause    0x%08x\n", tf->cause);
}

void print_regs(struct pushregs *gpr)
{
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc020094e:	610c                	ld	a1,0(a0)
{
ffffffffc0200950:	1141                	addi	sp,sp,-16
ffffffffc0200952:	e022                	sd	s0,0(sp)
ffffffffc0200954:	842a                	mv	s0,a0
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc0200956:	00005517          	auipc	a0,0x5
ffffffffc020095a:	4fa50513          	addi	a0,a0,1274 # ffffffffc0205e50 <etext+0x420>
{
ffffffffc020095e:	e406                	sd	ra,8(sp)
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc0200960:	835ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  ra       0x%08x\n", gpr->ra);
ffffffffc0200964:	640c                	ld	a1,8(s0)
ffffffffc0200966:	00005517          	auipc	a0,0x5
ffffffffc020096a:	50250513          	addi	a0,a0,1282 # ffffffffc0205e68 <etext+0x438>
ffffffffc020096e:	827ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  sp       0x%08x\n", gpr->sp);
ffffffffc0200972:	680c                	ld	a1,16(s0)
ffffffffc0200974:	00005517          	auipc	a0,0x5
ffffffffc0200978:	50c50513          	addi	a0,a0,1292 # ffffffffc0205e80 <etext+0x450>
ffffffffc020097c:	819ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  gp       0x%08x\n", gpr->gp);
ffffffffc0200980:	6c0c                	ld	a1,24(s0)
ffffffffc0200982:	00005517          	auipc	a0,0x5
ffffffffc0200986:	51650513          	addi	a0,a0,1302 # ffffffffc0205e98 <etext+0x468>
ffffffffc020098a:	80bff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  tp       0x%08x\n", gpr->tp);
ffffffffc020098e:	700c                	ld	a1,32(s0)
ffffffffc0200990:	00005517          	auipc	a0,0x5
ffffffffc0200994:	52050513          	addi	a0,a0,1312 # ffffffffc0205eb0 <etext+0x480>
ffffffffc0200998:	ffcff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  t0       0x%08x\n", gpr->t0);
ffffffffc020099c:	740c                	ld	a1,40(s0)
ffffffffc020099e:	00005517          	auipc	a0,0x5
ffffffffc02009a2:	52a50513          	addi	a0,a0,1322 # ffffffffc0205ec8 <etext+0x498>
ffffffffc02009a6:	feeff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  t1       0x%08x\n", gpr->t1);
ffffffffc02009aa:	780c                	ld	a1,48(s0)
ffffffffc02009ac:	00005517          	auipc	a0,0x5
ffffffffc02009b0:	53450513          	addi	a0,a0,1332 # ffffffffc0205ee0 <etext+0x4b0>
ffffffffc02009b4:	fe0ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  t2       0x%08x\n", gpr->t2);
ffffffffc02009b8:	7c0c                	ld	a1,56(s0)
ffffffffc02009ba:	00005517          	auipc	a0,0x5
ffffffffc02009be:	53e50513          	addi	a0,a0,1342 # ffffffffc0205ef8 <etext+0x4c8>
ffffffffc02009c2:	fd2ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  s0       0x%08x\n", gpr->s0);
ffffffffc02009c6:	602c                	ld	a1,64(s0)
ffffffffc02009c8:	00005517          	auipc	a0,0x5
ffffffffc02009cc:	54850513          	addi	a0,a0,1352 # ffffffffc0205f10 <etext+0x4e0>
ffffffffc02009d0:	fc4ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  s1       0x%08x\n", gpr->s1);
ffffffffc02009d4:	642c                	ld	a1,72(s0)
ffffffffc02009d6:	00005517          	auipc	a0,0x5
ffffffffc02009da:	55250513          	addi	a0,a0,1362 # ffffffffc0205f28 <etext+0x4f8>
ffffffffc02009de:	fb6ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  a0       0x%08x\n", gpr->a0);
ffffffffc02009e2:	682c                	ld	a1,80(s0)
ffffffffc02009e4:	00005517          	auipc	a0,0x5
ffffffffc02009e8:	55c50513          	addi	a0,a0,1372 # ffffffffc0205f40 <etext+0x510>
ffffffffc02009ec:	fa8ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  a1       0x%08x\n", gpr->a1);
ffffffffc02009f0:	6c2c                	ld	a1,88(s0)
ffffffffc02009f2:	00005517          	auipc	a0,0x5
ffffffffc02009f6:	56650513          	addi	a0,a0,1382 # ffffffffc0205f58 <etext+0x528>
ffffffffc02009fa:	f9aff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  a2       0x%08x\n", gpr->a2);
ffffffffc02009fe:	702c                	ld	a1,96(s0)
ffffffffc0200a00:	00005517          	auipc	a0,0x5
ffffffffc0200a04:	57050513          	addi	a0,a0,1392 # ffffffffc0205f70 <etext+0x540>
ffffffffc0200a08:	f8cff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  a3       0x%08x\n", gpr->a3);
ffffffffc0200a0c:	742c                	ld	a1,104(s0)
ffffffffc0200a0e:	00005517          	auipc	a0,0x5
ffffffffc0200a12:	57a50513          	addi	a0,a0,1402 # ffffffffc0205f88 <etext+0x558>
ffffffffc0200a16:	f7eff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  a4       0x%08x\n", gpr->a4);
ffffffffc0200a1a:	782c                	ld	a1,112(s0)
ffffffffc0200a1c:	00005517          	auipc	a0,0x5
ffffffffc0200a20:	58450513          	addi	a0,a0,1412 # ffffffffc0205fa0 <etext+0x570>
ffffffffc0200a24:	f70ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  a5       0x%08x\n", gpr->a5);
ffffffffc0200a28:	7c2c                	ld	a1,120(s0)
ffffffffc0200a2a:	00005517          	auipc	a0,0x5
ffffffffc0200a2e:	58e50513          	addi	a0,a0,1422 # ffffffffc0205fb8 <etext+0x588>
ffffffffc0200a32:	f62ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  a6       0x%08x\n", gpr->a6);
ffffffffc0200a36:	604c                	ld	a1,128(s0)
ffffffffc0200a38:	00005517          	auipc	a0,0x5
ffffffffc0200a3c:	59850513          	addi	a0,a0,1432 # ffffffffc0205fd0 <etext+0x5a0>
ffffffffc0200a40:	f54ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  a7       0x%08x\n", gpr->a7);
ffffffffc0200a44:	644c                	ld	a1,136(s0)
ffffffffc0200a46:	00005517          	auipc	a0,0x5
ffffffffc0200a4a:	5a250513          	addi	a0,a0,1442 # ffffffffc0205fe8 <etext+0x5b8>
ffffffffc0200a4e:	f46ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  s2       0x%08x\n", gpr->s2);
ffffffffc0200a52:	684c                	ld	a1,144(s0)
ffffffffc0200a54:	00005517          	auipc	a0,0x5
ffffffffc0200a58:	5ac50513          	addi	a0,a0,1452 # ffffffffc0206000 <etext+0x5d0>
ffffffffc0200a5c:	f38ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  s3       0x%08x\n", gpr->s3);
ffffffffc0200a60:	6c4c                	ld	a1,152(s0)
ffffffffc0200a62:	00005517          	auipc	a0,0x5
ffffffffc0200a66:	5b650513          	addi	a0,a0,1462 # ffffffffc0206018 <etext+0x5e8>
ffffffffc0200a6a:	f2aff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  s4       0x%08x\n", gpr->s4);
ffffffffc0200a6e:	704c                	ld	a1,160(s0)
ffffffffc0200a70:	00005517          	auipc	a0,0x5
ffffffffc0200a74:	5c050513          	addi	a0,a0,1472 # ffffffffc0206030 <etext+0x600>
ffffffffc0200a78:	f1cff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  s5       0x%08x\n", gpr->s5);
ffffffffc0200a7c:	744c                	ld	a1,168(s0)
ffffffffc0200a7e:	00005517          	auipc	a0,0x5
ffffffffc0200a82:	5ca50513          	addi	a0,a0,1482 # ffffffffc0206048 <etext+0x618>
ffffffffc0200a86:	f0eff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  s6       0x%08x\n", gpr->s6);
ffffffffc0200a8a:	784c                	ld	a1,176(s0)
ffffffffc0200a8c:	00005517          	auipc	a0,0x5
ffffffffc0200a90:	5d450513          	addi	a0,a0,1492 # ffffffffc0206060 <etext+0x630>
ffffffffc0200a94:	f00ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  s7       0x%08x\n", gpr->s7);
ffffffffc0200a98:	7c4c                	ld	a1,184(s0)
ffffffffc0200a9a:	00005517          	auipc	a0,0x5
ffffffffc0200a9e:	5de50513          	addi	a0,a0,1502 # ffffffffc0206078 <etext+0x648>
ffffffffc0200aa2:	ef2ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  s8       0x%08x\n", gpr->s8);
ffffffffc0200aa6:	606c                	ld	a1,192(s0)
ffffffffc0200aa8:	00005517          	auipc	a0,0x5
ffffffffc0200aac:	5e850513          	addi	a0,a0,1512 # ffffffffc0206090 <etext+0x660>
ffffffffc0200ab0:	ee4ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  s9       0x%08x\n", gpr->s9);
ffffffffc0200ab4:	646c                	ld	a1,200(s0)
ffffffffc0200ab6:	00005517          	auipc	a0,0x5
ffffffffc0200aba:	5f250513          	addi	a0,a0,1522 # ffffffffc02060a8 <etext+0x678>
ffffffffc0200abe:	ed6ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  s10      0x%08x\n", gpr->s10);
ffffffffc0200ac2:	686c                	ld	a1,208(s0)
ffffffffc0200ac4:	00005517          	auipc	a0,0x5
ffffffffc0200ac8:	5fc50513          	addi	a0,a0,1532 # ffffffffc02060c0 <etext+0x690>
ffffffffc0200acc:	ec8ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  s11      0x%08x\n", gpr->s11);
ffffffffc0200ad0:	6c6c                	ld	a1,216(s0)
ffffffffc0200ad2:	00005517          	auipc	a0,0x5
ffffffffc0200ad6:	60650513          	addi	a0,a0,1542 # ffffffffc02060d8 <etext+0x6a8>
ffffffffc0200ada:	ebaff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  t3       0x%08x\n", gpr->t3);
ffffffffc0200ade:	706c                	ld	a1,224(s0)
ffffffffc0200ae0:	00005517          	auipc	a0,0x5
ffffffffc0200ae4:	61050513          	addi	a0,a0,1552 # ffffffffc02060f0 <etext+0x6c0>
ffffffffc0200ae8:	eacff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  t4       0x%08x\n", gpr->t4);
ffffffffc0200aec:	746c                	ld	a1,232(s0)
ffffffffc0200aee:	00005517          	auipc	a0,0x5
ffffffffc0200af2:	61a50513          	addi	a0,a0,1562 # ffffffffc0206108 <etext+0x6d8>
ffffffffc0200af6:	e9eff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  t5       0x%08x\n", gpr->t5);
ffffffffc0200afa:	786c                	ld	a1,240(s0)
ffffffffc0200afc:	00005517          	auipc	a0,0x5
ffffffffc0200b00:	62450513          	addi	a0,a0,1572 # ffffffffc0206120 <etext+0x6f0>
ffffffffc0200b04:	e90ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b08:	7c6c                	ld	a1,248(s0)
}
ffffffffc0200b0a:	6402                	ld	s0,0(sp)
ffffffffc0200b0c:	60a2                	ld	ra,8(sp)
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b0e:	00005517          	auipc	a0,0x5
ffffffffc0200b12:	62a50513          	addi	a0,a0,1578 # ffffffffc0206138 <etext+0x708>
}
ffffffffc0200b16:	0141                	addi	sp,sp,16
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b18:	e7cff06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0200b1c <print_trapframe>:
{
ffffffffc0200b1c:	1141                	addi	sp,sp,-16
ffffffffc0200b1e:	e022                	sd	s0,0(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b20:	85aa                	mv	a1,a0
{
ffffffffc0200b22:	842a                	mv	s0,a0
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b24:	00005517          	auipc	a0,0x5
ffffffffc0200b28:	62c50513          	addi	a0,a0,1580 # ffffffffc0206150 <etext+0x720>
{
ffffffffc0200b2c:	e406                	sd	ra,8(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b2e:	e66ff0ef          	jal	ffffffffc0200194 <cprintf>
    print_regs(&tf->gpr);
ffffffffc0200b32:	8522                	mv	a0,s0
ffffffffc0200b34:	e1bff0ef          	jal	ffffffffc020094e <print_regs>
    cprintf("  status   0x%08x\n", tf->status);
ffffffffc0200b38:	10043583          	ld	a1,256(s0)
ffffffffc0200b3c:	00005517          	auipc	a0,0x5
ffffffffc0200b40:	62c50513          	addi	a0,a0,1580 # ffffffffc0206168 <etext+0x738>
ffffffffc0200b44:	e50ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  epc      0x%08x\n", tf->epc);
ffffffffc0200b48:	10843583          	ld	a1,264(s0)
ffffffffc0200b4c:	00005517          	auipc	a0,0x5
ffffffffc0200b50:	63450513          	addi	a0,a0,1588 # ffffffffc0206180 <etext+0x750>
ffffffffc0200b54:	e40ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  tval 0x%08x\n", tf->tval);
ffffffffc0200b58:	11043583          	ld	a1,272(s0)
ffffffffc0200b5c:	00005517          	auipc	a0,0x5
ffffffffc0200b60:	63c50513          	addi	a0,a0,1596 # ffffffffc0206198 <etext+0x768>
ffffffffc0200b64:	e30ff0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200b68:	11843583          	ld	a1,280(s0)
}
ffffffffc0200b6c:	6402                	ld	s0,0(sp)
ffffffffc0200b6e:	60a2                	ld	ra,8(sp)
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200b70:	00005517          	auipc	a0,0x5
ffffffffc0200b74:	63850513          	addi	a0,a0,1592 # ffffffffc02061a8 <etext+0x778>
}
ffffffffc0200b78:	0141                	addi	sp,sp,16
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200b7a:	e1aff06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0200b7e <interrupt_handler>:
extern struct mm_struct *check_mm_struct;

//lab3 请补充你在lab3中的代码
//lab3 function2 2511592 2513411
void interrupt_handler(struct trapframe *tf) {
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(uintptr_t) * 8 - 1));
ffffffffc0200b7e:	11853583          	ld	a1,280(a0)
void interrupt_handler(struct trapframe *tf) {
ffffffffc0200b82:	1141                	addi	sp,sp,-16
ffffffffc0200b84:	e406                	sd	ra,8(sp)
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(uintptr_t) * 8 - 1));
ffffffffc0200b86:	0586                	slli	a1,a1,0x1

    switch (cause) {
ffffffffc0200b88:	47b5                	li	a5,13
    uintptr_t cause = tf->cause & ~((uintptr_t)1 << (sizeof(uintptr_t) * 8 - 1));
ffffffffc0200b8a:	8185                	srli	a1,a1,0x1
    switch (cause) {
ffffffffc0200b8c:	10b7ec63          	bltu	a5,a1,ffffffffc0200ca4 <interrupt_handler+0x126>
ffffffffc0200b90:	00007717          	auipc	a4,0x7
ffffffffc0200b94:	bd070713          	addi	a4,a4,-1072 # ffffffffc0207760 <commands+0x48>
ffffffffc0200b98:	058a                	slli	a1,a1,0x2
ffffffffc0200b9a:	95ba                	add	a1,a1,a4
ffffffffc0200b9c:	419c                	lw	a5,0(a1)
ffffffffc0200b9e:	97ba                	add	a5,a5,a4
ffffffffc0200ba0:	8782                	jr	a5
    default:
        cprintf("Unknown interrupt: cause %lu\n", (unsigned long)cause);
        print_trapframe(tf);
        break;
    }
}
ffffffffc0200ba2:	60a2                	ld	ra,8(sp)
        cprintf("Coprocessor interrupt\n");
ffffffffc0200ba4:	00005517          	auipc	a0,0x5
ffffffffc0200ba8:	78450513          	addi	a0,a0,1924 # ffffffffc0206328 <etext+0x8f8>
}
ffffffffc0200bac:	0141                	addi	sp,sp,16
        cprintf("Coprocessor interrupt\n");
ffffffffc0200bae:	de6ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200bb2:	60a2                	ld	ra,8(sp)
        cprintf("Host interrupt\n");
ffffffffc0200bb4:	00005517          	auipc	a0,0x5
ffffffffc0200bb8:	78c50513          	addi	a0,a0,1932 # ffffffffc0206340 <etext+0x910>
}
ffffffffc0200bbc:	0141                	addi	sp,sp,16
        cprintf("Host interrupt\n");
ffffffffc0200bbe:	dd6ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200bc2:	60a2                	ld	ra,8(sp)
        cprintf("User software interrupt\n");
ffffffffc0200bc4:	00005517          	auipc	a0,0x5
ffffffffc0200bc8:	60c50513          	addi	a0,a0,1548 # ffffffffc02061d0 <etext+0x7a0>
}
ffffffffc0200bcc:	0141                	addi	sp,sp,16
        cprintf("User software interrupt\n");
ffffffffc0200bce:	dc6ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200bd2:	60a2                	ld	ra,8(sp)
        cprintf("Supervisor software interrupt\n");
ffffffffc0200bd4:	00005517          	auipc	a0,0x5
ffffffffc0200bd8:	61c50513          	addi	a0,a0,1564 # ffffffffc02061f0 <etext+0x7c0>
}
ffffffffc0200bdc:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200bde:	db6ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200be2:	60a2                	ld	ra,8(sp)
        cprintf("Hypervisor software interrupt\n");
ffffffffc0200be4:	00005517          	auipc	a0,0x5
ffffffffc0200be8:	62c50513          	addi	a0,a0,1580 # ffffffffc0206210 <etext+0x7e0>
}
ffffffffc0200bec:	0141                	addi	sp,sp,16
        cprintf("Hypervisor software interrupt\n");
ffffffffc0200bee:	da6ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200bf2:	60a2                	ld	ra,8(sp)
        cprintf("Machine software interrupt\n");
ffffffffc0200bf4:	00005517          	auipc	a0,0x5
ffffffffc0200bf8:	63c50513          	addi	a0,a0,1596 # ffffffffc0206230 <etext+0x800>
}
ffffffffc0200bfc:	0141                	addi	sp,sp,16
        cprintf("Machine software interrupt\n");
ffffffffc0200bfe:	d96ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c02:	60a2                	ld	ra,8(sp)
        cprintf("User timer interrupt\n");
ffffffffc0200c04:	00005517          	auipc	a0,0x5
ffffffffc0200c08:	64c50513          	addi	a0,a0,1612 # ffffffffc0206250 <etext+0x820>
}
ffffffffc0200c0c:	0141                	addi	sp,sp,16
        cprintf("User timer interrupt\n");
ffffffffc0200c0e:	d86ff06f          	j	ffffffffc0200194 <cprintf>
        clock_set_next_event();
ffffffffc0200c12:	90dff0ef          	jal	ffffffffc020051e <clock_set_next_event>
        ticks++;
ffffffffc0200c16:	0009a797          	auipc	a5,0x9a
ffffffffc0200c1a:	69278793          	addi	a5,a5,1682 # ffffffffc029b2a8 <ticks>
ffffffffc0200c1e:	6398                	ld	a4,0(a5)
        if (current != NULL)
ffffffffc0200c20:	0009a697          	auipc	a3,0x9a
ffffffffc0200c24:	6e06b683          	ld	a3,1760(a3) # ffffffffc029b300 <current>
        ticks++;
ffffffffc0200c28:	0705                	addi	a4,a4,1
ffffffffc0200c2a:	e398                	sd	a4,0(a5)
        if (current != NULL)
ffffffffc0200c2c:	c299                	beqz	a3,ffffffffc0200c32 <interrupt_handler+0xb4>
            current->need_resched = 1;
ffffffffc0200c2e:	4705                	li	a4,1
ffffffffc0200c30:	ee98                	sd	a4,24(a3)
        if (ticks % TICK_NUM == 0) {
ffffffffc0200c32:	639c                	ld	a5,0(a5)
ffffffffc0200c34:	06400713          	li	a4,100
ffffffffc0200c38:	02e7f7b3          	remu	a5,a5,a4
ffffffffc0200c3c:	c3c9                	beqz	a5,ffffffffc0200cbe <interrupt_handler+0x140>
}
ffffffffc0200c3e:	60a2                	ld	ra,8(sp)
ffffffffc0200c40:	0141                	addi	sp,sp,16
ffffffffc0200c42:	8082                	ret
ffffffffc0200c44:	60a2                	ld	ra,8(sp)
        cprintf("Hypervisor timer interrupt\n");
ffffffffc0200c46:	00005517          	auipc	a0,0x5
ffffffffc0200c4a:	62250513          	addi	a0,a0,1570 # ffffffffc0206268 <etext+0x838>
}
ffffffffc0200c4e:	0141                	addi	sp,sp,16
        cprintf("Hypervisor timer interrupt\n");
ffffffffc0200c50:	d44ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c54:	60a2                	ld	ra,8(sp)
        cprintf("Machine timer interrupt\n");
ffffffffc0200c56:	00005517          	auipc	a0,0x5
ffffffffc0200c5a:	63250513          	addi	a0,a0,1586 # ffffffffc0206288 <etext+0x858>
}
ffffffffc0200c5e:	0141                	addi	sp,sp,16
        cprintf("Machine timer interrupt\n");
ffffffffc0200c60:	d34ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c64:	60a2                	ld	ra,8(sp)
        cprintf("User external interrupt\n");
ffffffffc0200c66:	00005517          	auipc	a0,0x5
ffffffffc0200c6a:	64250513          	addi	a0,a0,1602 # ffffffffc02062a8 <etext+0x878>
}
ffffffffc0200c6e:	0141                	addi	sp,sp,16
        cprintf("User external interrupt\n");
ffffffffc0200c70:	d24ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c74:	60a2                	ld	ra,8(sp)
        cprintf("Supervisor external interrupt\n");
ffffffffc0200c76:	00005517          	auipc	a0,0x5
ffffffffc0200c7a:	65250513          	addi	a0,a0,1618 # ffffffffc02062c8 <etext+0x898>
}
ffffffffc0200c7e:	0141                	addi	sp,sp,16
        cprintf("Supervisor external interrupt\n");
ffffffffc0200c80:	d14ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c84:	60a2                	ld	ra,8(sp)
        cprintf("Hypervisor external interrupt\n");
ffffffffc0200c86:	00005517          	auipc	a0,0x5
ffffffffc0200c8a:	66250513          	addi	a0,a0,1634 # ffffffffc02062e8 <etext+0x8b8>
}
ffffffffc0200c8e:	0141                	addi	sp,sp,16
        cprintf("Hypervisor external interrupt\n");
ffffffffc0200c90:	d04ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c94:	60a2                	ld	ra,8(sp)
        cprintf("Machine external interrupt\n");
ffffffffc0200c96:	00005517          	auipc	a0,0x5
ffffffffc0200c9a:	67250513          	addi	a0,a0,1650 # ffffffffc0206308 <etext+0x8d8>
}
ffffffffc0200c9e:	0141                	addi	sp,sp,16
        cprintf("Machine external interrupt\n");
ffffffffc0200ca0:	cf4ff06f          	j	ffffffffc0200194 <cprintf>
ffffffffc0200ca4:	e022                	sd	s0,0(sp)
ffffffffc0200ca6:	842a                	mv	s0,a0
        cprintf("Unknown interrupt: cause %lu\n", (unsigned long)cause);
ffffffffc0200ca8:	00005517          	auipc	a0,0x5
ffffffffc0200cac:	6a850513          	addi	a0,a0,1704 # ffffffffc0206350 <etext+0x920>
ffffffffc0200cb0:	ce4ff0ef          	jal	ffffffffc0200194 <cprintf>
        print_trapframe(tf);
ffffffffc0200cb4:	8522                	mv	a0,s0
ffffffffc0200cb6:	6402                	ld	s0,0(sp)
}
ffffffffc0200cb8:	60a2                	ld	ra,8(sp)
ffffffffc0200cba:	0141                	addi	sp,sp,16
        print_trapframe(tf);
ffffffffc0200cbc:	b585                	j	ffffffffc0200b1c <print_trapframe>
}
ffffffffc0200cbe:	60a2                	ld	ra,8(sp)
    cprintf("%d ticks\n", TICK_NUM);
ffffffffc0200cc0:	06400593          	li	a1,100
ffffffffc0200cc4:	00005517          	auipc	a0,0x5
ffffffffc0200cc8:	4fc50513          	addi	a0,a0,1276 # ffffffffc02061c0 <etext+0x790>
}
ffffffffc0200ccc:	0141                	addi	sp,sp,16
    cprintf("%d ticks\n", TICK_NUM);
ffffffffc0200cce:	cc6ff06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0200cd2 <exception_handler>:


//lab5 function1 2511107 update exception_handler
void exception_handler(struct trapframe *tf)
{
    switch (tf->cause)
ffffffffc0200cd2:	11853783          	ld	a5,280(a0)
{
ffffffffc0200cd6:	1141                	addi	sp,sp,-16
ffffffffc0200cd8:	e022                	sd	s0,0(sp)
ffffffffc0200cda:	e406                	sd	ra,8(sp)
    switch (tf->cause)
ffffffffc0200cdc:	470d                	li	a4,3
{
ffffffffc0200cde:	842a                	mv	s0,a0
    switch (tf->cause)
ffffffffc0200ce0:	04f76d63          	bltu	a4,a5,ffffffffc0200d3a <exception_handler+0x68>
ffffffffc0200ce4:	4685                	li	a3,1
ffffffffc0200ce6:	06f6f763          	bgeu	a3,a5,ffffffffc0200d54 <exception_handler+0x82>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200cea:	10053683          	ld	a3,256(a0)
ffffffffc0200cee:	1006f693          	andi	a3,a3,256
        tf->epc += 4;
        syscall();
        return;
    case CAUSE_ILLEGAL_INSTRUCTION:
    case CAUSE_BREAKPOINT:
        if (trap_in_kernel(tf))
ffffffffc0200cf2:	c2ad                	beqz	a3,ffffffffc0200d54 <exception_handler+0x82>
        {
            const char *kind = tf->cause == CAUSE_BREAKPOINT
                ? "Breakpoint" : "Illegal instruction";
ffffffffc0200cf4:	00005597          	auipc	a1,0x5
ffffffffc0200cf8:	68c58593          	addi	a1,a1,1676 # ffffffffc0206380 <etext+0x950>
ffffffffc0200cfc:	00e79663          	bne	a5,a4,ffffffffc0200d08 <exception_handler+0x36>
ffffffffc0200d00:	00005597          	auipc	a1,0x5
ffffffffc0200d04:	67058593          	addi	a1,a1,1648 # ffffffffc0206370 <etext+0x940>
            cprintf("%s at %p\n", kind, (void *)tf->epc);
ffffffffc0200d08:	10843603          	ld	a2,264(s0)
ffffffffc0200d0c:	00005517          	auipc	a0,0x5
ffffffffc0200d10:	68c50513          	addi	a0,a0,1676 # ffffffffc0206398 <etext+0x968>
ffffffffc0200d14:	c80ff0ef          	jal	ffffffffc0200194 <cprintf>
            uint16_t instruction = *(const uint16_t *)tf->epc;
ffffffffc0200d18:	10843783          	ld	a5,264(s0)
            //先检查最低两位，知道当前指令占多少字节，再让返回地址加上对应长度。
            tf->epc += (instruction & 3) == 3 ? 4 : 2;
ffffffffc0200d1c:	460d                	li	a2,3
ffffffffc0200d1e:	4689                	li	a3,2
ffffffffc0200d20:	0007d703          	lhu	a4,0(a5)
ffffffffc0200d24:	8b0d                	andi	a4,a4,3
ffffffffc0200d26:	00c71363          	bne	a4,a2,ffffffffc0200d2c <exception_handler+0x5a>
ffffffffc0200d2a:	4691                	li	a3,4
ffffffffc0200d2c:	97b6                	add	a5,a5,a3
    if (!trap_in_kernel(tf) && current != NULL)
    {
        do_exit(-E_KILLED);
    }
    panic("unhandled trap");
}
ffffffffc0200d2e:	60a2                	ld	ra,8(sp)
            tf->epc += (instruction & 3) == 3 ? 4 : 2;
ffffffffc0200d30:	10f43423          	sd	a5,264(s0)
}
ffffffffc0200d34:	6402                	ld	s0,0(sp)
ffffffffc0200d36:	0141                	addi	sp,sp,16
ffffffffc0200d38:	8082                	ret
    switch (tf->cause)
ffffffffc0200d3a:	4721                	li	a4,8
ffffffffc0200d3c:	00e79c63          	bne	a5,a4,ffffffffc0200d54 <exception_handler+0x82>
        tf->epc += 4;
ffffffffc0200d40:	10853783          	ld	a5,264(a0)
}
ffffffffc0200d44:	6402                	ld	s0,0(sp)
ffffffffc0200d46:	60a2                	ld	ra,8(sp)
        tf->epc += 4;
ffffffffc0200d48:	0791                	addi	a5,a5,4
ffffffffc0200d4a:	10f53423          	sd	a5,264(a0)
}
ffffffffc0200d4e:	0141                	addi	sp,sp,16
        syscall();
ffffffffc0200d50:	7ae0406f          	j	ffffffffc02054fe <syscall>
    print_trapframe(tf);
ffffffffc0200d54:	8522                	mv	a0,s0
ffffffffc0200d56:	dc7ff0ef          	jal	ffffffffc0200b1c <print_trapframe>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200d5a:	10043783          	ld	a5,256(s0)
ffffffffc0200d5e:	1007f793          	andi	a5,a5,256
    if (!trap_in_kernel(tf) && current != NULL)
ffffffffc0200d62:	eb89                	bnez	a5,ffffffffc0200d74 <exception_handler+0xa2>
ffffffffc0200d64:	0009a797          	auipc	a5,0x9a
ffffffffc0200d68:	59c7b783          	ld	a5,1436(a5) # ffffffffc029b300 <current>
ffffffffc0200d6c:	c781                	beqz	a5,ffffffffc0200d74 <exception_handler+0xa2>
        do_exit(-E_KILLED);
ffffffffc0200d6e:	555d                	li	a0,-9
ffffffffc0200d70:	75e030ef          	jal	ffffffffc02044ce <do_exit>
    panic("unhandled trap");
ffffffffc0200d74:	00005617          	auipc	a2,0x5
ffffffffc0200d78:	63460613          	addi	a2,a2,1588 # ffffffffc02063a8 <etext+0x978>
ffffffffc0200d7c:	0c100593          	li	a1,193
ffffffffc0200d80:	00005517          	auipc	a0,0x5
ffffffffc0200d84:	63850513          	addi	a0,a0,1592 # ffffffffc02063b8 <etext+0x988>
ffffffffc0200d88:	eb2ff0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0200d8c <trap>:
 * trap - handles or dispatches an exception/interrupt. if and when trap() returns,
 * the code in kern/trap/trapentry.S restores the old CPU state saved in the
 * trapframe and then uses the iret instruction to return from the exception.
 * */
void trap(struct trapframe *tf)
{
ffffffffc0200d8c:	1101                	addi	sp,sp,-32
ffffffffc0200d8e:	e822                	sd	s0,16(sp)
    // dispatch based on what type of trap occurred
    //    cputs("some trap");
    if (current == NULL)
ffffffffc0200d90:	0009a417          	auipc	s0,0x9a
ffffffffc0200d94:	57040413          	addi	s0,s0,1392 # ffffffffc029b300 <current>
ffffffffc0200d98:	6018                	ld	a4,0(s0)
{
ffffffffc0200d9a:	ec06                	sd	ra,24(sp)
    if ((intptr_t)tf->cause < 0)
ffffffffc0200d9c:	11853683          	ld	a3,280(a0)
    if (current == NULL)
ffffffffc0200da0:	c329                	beqz	a4,ffffffffc0200de2 <trap+0x56>
ffffffffc0200da2:	e426                	sd	s1,8(sp)
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200da4:	10053483          	ld	s1,256(a0)
ffffffffc0200da8:	e04a                	sd	s2,0(sp)
    {
        trap_dispatch(tf);
    }
    else
    {
        struct trapframe *otf = current->tf;
ffffffffc0200daa:	0a073903          	ld	s2,160(a4)
        current->tf = tf;
ffffffffc0200dae:	f348                	sd	a0,160(a4)
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200db0:	1004f493          	andi	s1,s1,256
    if ((intptr_t)tf->cause < 0)
ffffffffc0200db4:	0206c463          	bltz	a3,ffffffffc0200ddc <trap+0x50>
        exception_handler(tf);
ffffffffc0200db8:	f1bff0ef          	jal	ffffffffc0200cd2 <exception_handler>

        bool in_kernel = trap_in_kernel(tf);

        trap_dispatch(tf);

        current->tf = otf;
ffffffffc0200dbc:	601c                	ld	a5,0(s0)
ffffffffc0200dbe:	0b27b023          	sd	s2,160(a5)
        if (!in_kernel)
ffffffffc0200dc2:	e499                	bnez	s1,ffffffffc0200dd0 <trap+0x44>
        {
            if (current->flags & PF_EXITING)
ffffffffc0200dc4:	0b07a703          	lw	a4,176(a5)
ffffffffc0200dc8:	8b05                	andi	a4,a4,1
ffffffffc0200dca:	ef0d                	bnez	a4,ffffffffc0200e04 <trap+0x78>
            {
                do_exit(-E_KILLED);
            }
            if (current->need_resched)
ffffffffc0200dcc:	6f9c                	ld	a5,24(a5)
ffffffffc0200dce:	e785                	bnez	a5,ffffffffc0200df6 <trap+0x6a>
            {
                schedule();
            }
        }
    }
}
ffffffffc0200dd0:	60e2                	ld	ra,24(sp)
ffffffffc0200dd2:	6442                	ld	s0,16(sp)
ffffffffc0200dd4:	64a2                	ld	s1,8(sp)
ffffffffc0200dd6:	6902                	ld	s2,0(sp)
ffffffffc0200dd8:	6105                	addi	sp,sp,32
ffffffffc0200dda:	8082                	ret
        interrupt_handler(tf);
ffffffffc0200ddc:	da3ff0ef          	jal	ffffffffc0200b7e <interrupt_handler>
ffffffffc0200de0:	bff1                	j	ffffffffc0200dbc <trap+0x30>
    if ((intptr_t)tf->cause < 0)
ffffffffc0200de2:	0006c663          	bltz	a3,ffffffffc0200dee <trap+0x62>
}
ffffffffc0200de6:	6442                	ld	s0,16(sp)
ffffffffc0200de8:	60e2                	ld	ra,24(sp)
ffffffffc0200dea:	6105                	addi	sp,sp,32
        exception_handler(tf);
ffffffffc0200dec:	b5dd                	j	ffffffffc0200cd2 <exception_handler>
}
ffffffffc0200dee:	6442                	ld	s0,16(sp)
ffffffffc0200df0:	60e2                	ld	ra,24(sp)
ffffffffc0200df2:	6105                	addi	sp,sp,32
        interrupt_handler(tf);
ffffffffc0200df4:	b369                	j	ffffffffc0200b7e <interrupt_handler>
}
ffffffffc0200df6:	6442                	ld	s0,16(sp)
                schedule();
ffffffffc0200df8:	64a2                	ld	s1,8(sp)
ffffffffc0200dfa:	6902                	ld	s2,0(sp)
}
ffffffffc0200dfc:	60e2                	ld	ra,24(sp)
ffffffffc0200dfe:	6105                	addi	sp,sp,32
                schedule();
ffffffffc0200e00:	5760406f          	j	ffffffffc0205376 <schedule>
                do_exit(-E_KILLED);
ffffffffc0200e04:	555d                	li	a0,-9
ffffffffc0200e06:	6c8030ef          	jal	ffffffffc02044ce <do_exit>
            if (current->need_resched)
ffffffffc0200e0a:	601c                	ld	a5,0(s0)
ffffffffc0200e0c:	b7c1                	j	ffffffffc0200dcc <trap+0x40>
	...

ffffffffc0200e10 <__alltraps>:
    LOAD x2, 2*REGBYTES(sp)
    .endm

    .globl __alltraps
__alltraps:
    SAVE_ALL
ffffffffc0200e10:	14011173          	csrrw	sp,sscratch,sp
ffffffffc0200e14:	00011463          	bnez	sp,ffffffffc0200e1c <__alltraps+0xc>
ffffffffc0200e18:	14002173          	csrr	sp,sscratch
ffffffffc0200e1c:	712d                	addi	sp,sp,-288
ffffffffc0200e1e:	e002                	sd	zero,0(sp)
ffffffffc0200e20:	e406                	sd	ra,8(sp)
ffffffffc0200e22:	ec0e                	sd	gp,24(sp)
ffffffffc0200e24:	f012                	sd	tp,32(sp)
ffffffffc0200e26:	f416                	sd	t0,40(sp)
ffffffffc0200e28:	f81a                	sd	t1,48(sp)
ffffffffc0200e2a:	fc1e                	sd	t2,56(sp)
ffffffffc0200e2c:	e0a2                	sd	s0,64(sp)
ffffffffc0200e2e:	e4a6                	sd	s1,72(sp)
ffffffffc0200e30:	e8aa                	sd	a0,80(sp)
ffffffffc0200e32:	ecae                	sd	a1,88(sp)
ffffffffc0200e34:	f0b2                	sd	a2,96(sp)
ffffffffc0200e36:	f4b6                	sd	a3,104(sp)
ffffffffc0200e38:	f8ba                	sd	a4,112(sp)
ffffffffc0200e3a:	fcbe                	sd	a5,120(sp)
ffffffffc0200e3c:	e142                	sd	a6,128(sp)
ffffffffc0200e3e:	e546                	sd	a7,136(sp)
ffffffffc0200e40:	e94a                	sd	s2,144(sp)
ffffffffc0200e42:	ed4e                	sd	s3,152(sp)
ffffffffc0200e44:	f152                	sd	s4,160(sp)
ffffffffc0200e46:	f556                	sd	s5,168(sp)
ffffffffc0200e48:	f95a                	sd	s6,176(sp)
ffffffffc0200e4a:	fd5e                	sd	s7,184(sp)
ffffffffc0200e4c:	e1e2                	sd	s8,192(sp)
ffffffffc0200e4e:	e5e6                	sd	s9,200(sp)
ffffffffc0200e50:	e9ea                	sd	s10,208(sp)
ffffffffc0200e52:	edee                	sd	s11,216(sp)
ffffffffc0200e54:	f1f2                	sd	t3,224(sp)
ffffffffc0200e56:	f5f6                	sd	t4,232(sp)
ffffffffc0200e58:	f9fa                	sd	t5,240(sp)
ffffffffc0200e5a:	fdfe                	sd	t6,248(sp)
ffffffffc0200e5c:	14001473          	csrrw	s0,sscratch,zero
ffffffffc0200e60:	100024f3          	csrr	s1,sstatus
ffffffffc0200e64:	14102973          	csrr	s2,sepc
ffffffffc0200e68:	143029f3          	csrr	s3,stval
ffffffffc0200e6c:	14202a73          	csrr	s4,scause
ffffffffc0200e70:	e822                	sd	s0,16(sp)
ffffffffc0200e72:	e226                	sd	s1,256(sp)
ffffffffc0200e74:	e64a                	sd	s2,264(sp)
ffffffffc0200e76:	ea4e                	sd	s3,272(sp)
ffffffffc0200e78:	ee52                	sd	s4,280(sp)

    #lab3:填写你在lab3中实现的代码
    mv a0, sp
ffffffffc0200e7a:	850a                	mv	a0,sp
    call trap
ffffffffc0200e7c:	f11ff0ef          	jal	ffffffffc0200d8c <trap>

ffffffffc0200e80 <__trapret>:
    # sp should be the same as before "jal trap"

    .globl __trapret
__trapret:
    RESTORE_ALL
ffffffffc0200e80:	6412                	ld	s0,256(sp)
ffffffffc0200e82:	64b2                	ld	s1,264(sp)
ffffffffc0200e84:	9875                	andi	s0,s0,-3
ffffffffc0200e86:	10041073          	csrw	sstatus,s0
ffffffffc0200e8a:	14149073          	csrw	sepc,s1
ffffffffc0200e8e:	14001073          	csrw	sscratch,zero
ffffffffc0200e92:	10047413          	andi	s0,s0,256
ffffffffc0200e96:	e401                	bnez	s0,ffffffffc0200e9e <__trapret+0x1e>
ffffffffc0200e98:	1200                	addi	s0,sp,288
ffffffffc0200e9a:	14041073          	csrw	sscratch,s0
ffffffffc0200e9e:	60a2                	ld	ra,8(sp)
ffffffffc0200ea0:	61e2                	ld	gp,24(sp)
ffffffffc0200ea2:	7202                	ld	tp,32(sp)
ffffffffc0200ea4:	72a2                	ld	t0,40(sp)
ffffffffc0200ea6:	7342                	ld	t1,48(sp)
ffffffffc0200ea8:	73e2                	ld	t2,56(sp)
ffffffffc0200eaa:	6406                	ld	s0,64(sp)
ffffffffc0200eac:	64a6                	ld	s1,72(sp)
ffffffffc0200eae:	6546                	ld	a0,80(sp)
ffffffffc0200eb0:	65e6                	ld	a1,88(sp)
ffffffffc0200eb2:	7606                	ld	a2,96(sp)
ffffffffc0200eb4:	76a6                	ld	a3,104(sp)
ffffffffc0200eb6:	7746                	ld	a4,112(sp)
ffffffffc0200eb8:	77e6                	ld	a5,120(sp)
ffffffffc0200eba:	680a                	ld	a6,128(sp)
ffffffffc0200ebc:	68aa                	ld	a7,136(sp)
ffffffffc0200ebe:	694a                	ld	s2,144(sp)
ffffffffc0200ec0:	69ea                	ld	s3,152(sp)
ffffffffc0200ec2:	7a0a                	ld	s4,160(sp)
ffffffffc0200ec4:	7aaa                	ld	s5,168(sp)
ffffffffc0200ec6:	7b4a                	ld	s6,176(sp)
ffffffffc0200ec8:	7bea                	ld	s7,184(sp)
ffffffffc0200eca:	6c0e                	ld	s8,192(sp)
ffffffffc0200ecc:	6cae                	ld	s9,200(sp)
ffffffffc0200ece:	6d4e                	ld	s10,208(sp)
ffffffffc0200ed0:	6dee                	ld	s11,216(sp)
ffffffffc0200ed2:	7e0e                	ld	t3,224(sp)
ffffffffc0200ed4:	7eae                	ld	t4,232(sp)
ffffffffc0200ed6:	7f4e                	ld	t5,240(sp)
ffffffffc0200ed8:	7fee                	ld	t6,248(sp)
ffffffffc0200eda:	6142                	ld	sp,16(sp)
    # return from supervisor call
    sret
ffffffffc0200edc:	10200073          	sret

ffffffffc0200ee0 <forkrets>:
 
    .globl forkrets
forkrets:
    # set stack to this new process's trapframe
    move sp, a0
ffffffffc0200ee0:	812a                	mv	sp,a0
    j __trapret
ffffffffc0200ee2:	bf79                	j	ffffffffc0200e80 <__trapret>
	...

ffffffffc0200ee6 <default_init>:
 * list_init - initialize a new entry
 * @elm:        new entry to be initialized
 * */
static inline void
list_init(list_entry_t *elm) {
    elm->prev = elm->next = elm;
ffffffffc0200ee6:	00096797          	auipc	a5,0x96
ffffffffc0200eea:	38a78793          	addi	a5,a5,906 # ffffffffc0297270 <free_area>
ffffffffc0200eee:	e79c                	sd	a5,8(a5)
ffffffffc0200ef0:	e39c                	sd	a5,0(a5)
#define nr_free (free_area.nr_free)

static void
default_init(void) {
    list_init(&free_list);
    nr_free = 0;
ffffffffc0200ef2:	0007a823          	sw	zero,16(a5)
}
ffffffffc0200ef6:	8082                	ret

ffffffffc0200ef8 <default_nr_free_pages>:
}

static size_t
default_nr_free_pages(void) {
    return nr_free;
}
ffffffffc0200ef8:	00096517          	auipc	a0,0x96
ffffffffc0200efc:	38856503          	lwu	a0,904(a0) # ffffffffc0297280 <free_area+0x10>
ffffffffc0200f00:	8082                	ret

ffffffffc0200f02 <default_check>:

// below code is used to check the first fit allocation algorithm (your EXERCISE 1)
// NOTICE: You SHOULD NOT CHANGE basic_check, default_check functions!
static void
default_check(void)
{
ffffffffc0200f02:	715d                	addi	sp,sp,-80
ffffffffc0200f04:	e0a2                	sd	s0,64(sp)
 * list_next - get the next entry
 * @listelm:    the list head
 **/
static inline list_entry_t *
list_next(list_entry_t *listelm) {
    return listelm->next;
ffffffffc0200f06:	00096417          	auipc	s0,0x96
ffffffffc0200f0a:	36a40413          	addi	s0,s0,874 # ffffffffc0297270 <free_area>
ffffffffc0200f0e:	641c                	ld	a5,8(s0)
ffffffffc0200f10:	e486                	sd	ra,72(sp)
ffffffffc0200f12:	fc26                	sd	s1,56(sp)
ffffffffc0200f14:	f84a                	sd	s2,48(sp)
ffffffffc0200f16:	f44e                	sd	s3,40(sp)
ffffffffc0200f18:	f052                	sd	s4,32(sp)
ffffffffc0200f1a:	ec56                	sd	s5,24(sp)
ffffffffc0200f1c:	e85a                	sd	s6,16(sp)
ffffffffc0200f1e:	e45e                	sd	s7,8(sp)
ffffffffc0200f20:	e062                	sd	s8,0(sp)
    int count = 0, total = 0;
    list_entry_t *le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc0200f22:	2a878963          	beq	a5,s0,ffffffffc02011d4 <default_check+0x2d2>
    int count = 0, total = 0;
ffffffffc0200f26:	4481                	li	s1,0
ffffffffc0200f28:	4901                	li	s2,0
 * test_bit - Determine whether a bit is set
 * @nr:     the bit to test
 * @addr:   the address to count from
 * */
static inline bool test_bit(int nr, volatile void *addr) {
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0200f2a:	ff07b703          	ld	a4,-16(a5)
    {
        struct Page *p = le2page(le, page_link);
        assert(PageProperty(p));
ffffffffc0200f2e:	8b09                	andi	a4,a4,2
ffffffffc0200f30:	2a070663          	beqz	a4,ffffffffc02011dc <default_check+0x2da>
        count++, total += p->property;
ffffffffc0200f34:	ff87a703          	lw	a4,-8(a5)
ffffffffc0200f38:	679c                	ld	a5,8(a5)
ffffffffc0200f3a:	2905                	addiw	s2,s2,1
ffffffffc0200f3c:	9cb9                	addw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc0200f3e:	fe8796e3          	bne	a5,s0,ffffffffc0200f2a <default_check+0x28>
    }
    assert(total == nr_free_pages());
ffffffffc0200f42:	89a6                	mv	s3,s1
ffffffffc0200f44:	7cf000ef          	jal	ffffffffc0201f12 <nr_free_pages>
ffffffffc0200f48:	6f351a63          	bne	a0,s3,ffffffffc020163c <default_check+0x73a>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0200f4c:	4505                	li	a0,1
ffffffffc0200f4e:	747000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc0200f52:	8aaa                	mv	s5,a0
ffffffffc0200f54:	42050463          	beqz	a0,ffffffffc020137c <default_check+0x47a>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0200f58:	4505                	li	a0,1
ffffffffc0200f5a:	73b000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc0200f5e:	89aa                	mv	s3,a0
ffffffffc0200f60:	6e050e63          	beqz	a0,ffffffffc020165c <default_check+0x75a>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0200f64:	4505                	li	a0,1
ffffffffc0200f66:	72f000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc0200f6a:	8a2a                	mv	s4,a0
ffffffffc0200f6c:	48050863          	beqz	a0,ffffffffc02013fc <default_check+0x4fa>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0200f70:	293a8663          	beq	s5,s3,ffffffffc02011fc <default_check+0x2fa>
ffffffffc0200f74:	28aa8463          	beq	s5,a0,ffffffffc02011fc <default_check+0x2fa>
ffffffffc0200f78:	28a98263          	beq	s3,a0,ffffffffc02011fc <default_check+0x2fa>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0200f7c:	000aa783          	lw	a5,0(s5)
ffffffffc0200f80:	28079e63          	bnez	a5,ffffffffc020121c <default_check+0x31a>
ffffffffc0200f84:	0009a783          	lw	a5,0(s3)
ffffffffc0200f88:	28079a63          	bnez	a5,ffffffffc020121c <default_check+0x31a>
ffffffffc0200f8c:	411c                	lw	a5,0(a0)
ffffffffc0200f8e:	28079763          	bnez	a5,ffffffffc020121c <default_check+0x31a>
extern uint_t va_pa_offset;

static inline ppn_t
page2ppn(struct Page *page)
{
    return page - pages + nbase;
ffffffffc0200f92:	0009a797          	auipc	a5,0x9a
ffffffffc0200f96:	35e7b783          	ld	a5,862(a5) # ffffffffc029b2f0 <pages>
ffffffffc0200f9a:	40fa8733          	sub	a4,s5,a5
ffffffffc0200f9e:	00007617          	auipc	a2,0x7
ffffffffc0200fa2:	b7263603          	ld	a2,-1166(a2) # ffffffffc0207b10 <nbase>
ffffffffc0200fa6:	8719                	srai	a4,a4,0x6
ffffffffc0200fa8:	9732                	add	a4,a4,a2
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc0200faa:	0009a697          	auipc	a3,0x9a
ffffffffc0200fae:	33e6b683          	ld	a3,830(a3) # ffffffffc029b2e8 <npage>
ffffffffc0200fb2:	06b2                	slli	a3,a3,0xc
}

static inline uintptr_t
page2pa(struct Page *page)
{
    return page2ppn(page) << PGSHIFT;
ffffffffc0200fb4:	0732                	slli	a4,a4,0xc
ffffffffc0200fb6:	28d77363          	bgeu	a4,a3,ffffffffc020123c <default_check+0x33a>
    return page - pages + nbase;
ffffffffc0200fba:	40f98733          	sub	a4,s3,a5
ffffffffc0200fbe:	8719                	srai	a4,a4,0x6
ffffffffc0200fc0:	9732                	add	a4,a4,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0200fc2:	0732                	slli	a4,a4,0xc
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc0200fc4:	4ad77c63          	bgeu	a4,a3,ffffffffc020147c <default_check+0x57a>
    return page - pages + nbase;
ffffffffc0200fc8:	40f507b3          	sub	a5,a0,a5
ffffffffc0200fcc:	8799                	srai	a5,a5,0x6
ffffffffc0200fce:	97b2                	add	a5,a5,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0200fd0:	07b2                	slli	a5,a5,0xc
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0200fd2:	30d7f563          	bgeu	a5,a3,ffffffffc02012dc <default_check+0x3da>
    assert(alloc_page() == NULL);
ffffffffc0200fd6:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0200fd8:	00043c03          	ld	s8,0(s0)
ffffffffc0200fdc:	00843b83          	ld	s7,8(s0)
    unsigned int nr_free_store = nr_free;
ffffffffc0200fe0:	01042b03          	lw	s6,16(s0)
    elm->prev = elm->next = elm;
ffffffffc0200fe4:	e400                	sd	s0,8(s0)
ffffffffc0200fe6:	e000                	sd	s0,0(s0)
    nr_free = 0;
ffffffffc0200fe8:	00096797          	auipc	a5,0x96
ffffffffc0200fec:	2807ac23          	sw	zero,664(a5) # ffffffffc0297280 <free_area+0x10>
    assert(alloc_page() == NULL);
ffffffffc0200ff0:	6a5000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc0200ff4:	2c051463          	bnez	a0,ffffffffc02012bc <default_check+0x3ba>
    free_page(p0);
ffffffffc0200ff8:	4585                	li	a1,1
ffffffffc0200ffa:	8556                	mv	a0,s5
ffffffffc0200ffc:	6d7000ef          	jal	ffffffffc0201ed2 <free_pages>
    free_page(p1);
ffffffffc0201000:	4585                	li	a1,1
ffffffffc0201002:	854e                	mv	a0,s3
ffffffffc0201004:	6cf000ef          	jal	ffffffffc0201ed2 <free_pages>
    free_page(p2);
ffffffffc0201008:	4585                	li	a1,1
ffffffffc020100a:	8552                	mv	a0,s4
ffffffffc020100c:	6c7000ef          	jal	ffffffffc0201ed2 <free_pages>
    assert(nr_free == 3);
ffffffffc0201010:	4818                	lw	a4,16(s0)
ffffffffc0201012:	478d                	li	a5,3
ffffffffc0201014:	28f71463          	bne	a4,a5,ffffffffc020129c <default_check+0x39a>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0201018:	4505                	li	a0,1
ffffffffc020101a:	67b000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc020101e:	89aa                	mv	s3,a0
ffffffffc0201020:	24050e63          	beqz	a0,ffffffffc020127c <default_check+0x37a>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201024:	4505                	li	a0,1
ffffffffc0201026:	66f000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc020102a:	8aaa                	mv	s5,a0
ffffffffc020102c:	3a050863          	beqz	a0,ffffffffc02013dc <default_check+0x4da>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201030:	4505                	li	a0,1
ffffffffc0201032:	663000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc0201036:	8a2a                	mv	s4,a0
ffffffffc0201038:	38050263          	beqz	a0,ffffffffc02013bc <default_check+0x4ba>
    assert(alloc_page() == NULL);
ffffffffc020103c:	4505                	li	a0,1
ffffffffc020103e:	657000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc0201042:	34051d63          	bnez	a0,ffffffffc020139c <default_check+0x49a>
    free_page(p0);
ffffffffc0201046:	4585                	li	a1,1
ffffffffc0201048:	854e                	mv	a0,s3
ffffffffc020104a:	689000ef          	jal	ffffffffc0201ed2 <free_pages>
    assert(!list_empty(&free_list));
ffffffffc020104e:	641c                	ld	a5,8(s0)
ffffffffc0201050:	20878663          	beq	a5,s0,ffffffffc020125c <default_check+0x35a>
    assert((p = alloc_page()) == p0);
ffffffffc0201054:	4505                	li	a0,1
ffffffffc0201056:	63f000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc020105a:	30a99163          	bne	s3,a0,ffffffffc020135c <default_check+0x45a>
    assert(alloc_page() == NULL);
ffffffffc020105e:	4505                	li	a0,1
ffffffffc0201060:	635000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc0201064:	2c051c63          	bnez	a0,ffffffffc020133c <default_check+0x43a>
    assert(nr_free == 0);
ffffffffc0201068:	481c                	lw	a5,16(s0)
ffffffffc020106a:	2a079963          	bnez	a5,ffffffffc020131c <default_check+0x41a>
    free_page(p);
ffffffffc020106e:	854e                	mv	a0,s3
ffffffffc0201070:	4585                	li	a1,1
    free_list = free_list_store;
ffffffffc0201072:	01843023          	sd	s8,0(s0)
ffffffffc0201076:	01743423          	sd	s7,8(s0)
    nr_free = nr_free_store;
ffffffffc020107a:	01642823          	sw	s6,16(s0)
    free_page(p);
ffffffffc020107e:	655000ef          	jal	ffffffffc0201ed2 <free_pages>
    free_page(p1);
ffffffffc0201082:	4585                	li	a1,1
ffffffffc0201084:	8556                	mv	a0,s5
ffffffffc0201086:	64d000ef          	jal	ffffffffc0201ed2 <free_pages>
    free_page(p2);
ffffffffc020108a:	4585                	li	a1,1
ffffffffc020108c:	8552                	mv	a0,s4
ffffffffc020108e:	645000ef          	jal	ffffffffc0201ed2 <free_pages>

    basic_check();

    struct Page *p0 = alloc_pages(5), *p1, *p2;
ffffffffc0201092:	4515                	li	a0,5
ffffffffc0201094:	601000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc0201098:	89aa                	mv	s3,a0
    assert(p0 != NULL);
ffffffffc020109a:	26050163          	beqz	a0,ffffffffc02012fc <default_check+0x3fa>
ffffffffc020109e:	651c                	ld	a5,8(a0)
    assert(!PageProperty(p0));
ffffffffc02010a0:	8b89                	andi	a5,a5,2
ffffffffc02010a2:	52079d63          	bnez	a5,ffffffffc02015dc <default_check+0x6da>

    list_entry_t free_list_store = free_list;
    list_init(&free_list);
    assert(list_empty(&free_list));
    assert(alloc_page() == NULL);
ffffffffc02010a6:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc02010a8:	00043b83          	ld	s7,0(s0)
ffffffffc02010ac:	00843b03          	ld	s6,8(s0)
ffffffffc02010b0:	e000                	sd	s0,0(s0)
ffffffffc02010b2:	e400                	sd	s0,8(s0)
    assert(alloc_page() == NULL);
ffffffffc02010b4:	5e1000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc02010b8:	50051263          	bnez	a0,ffffffffc02015bc <default_check+0x6ba>

    unsigned int nr_free_store = nr_free;
    nr_free = 0;

    free_pages(p0 + 2, 3);
ffffffffc02010bc:	08098a13          	addi	s4,s3,128
ffffffffc02010c0:	8552                	mv	a0,s4
ffffffffc02010c2:	458d                	li	a1,3
    unsigned int nr_free_store = nr_free;
ffffffffc02010c4:	01042c03          	lw	s8,16(s0)
    nr_free = 0;
ffffffffc02010c8:	00096797          	auipc	a5,0x96
ffffffffc02010cc:	1a07ac23          	sw	zero,440(a5) # ffffffffc0297280 <free_area+0x10>
    free_pages(p0 + 2, 3);
ffffffffc02010d0:	603000ef          	jal	ffffffffc0201ed2 <free_pages>
    assert(alloc_pages(4) == NULL);
ffffffffc02010d4:	4511                	li	a0,4
ffffffffc02010d6:	5bf000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc02010da:	4c051163          	bnez	a0,ffffffffc020159c <default_check+0x69a>
ffffffffc02010de:	0889b783          	ld	a5,136(s3)
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc02010e2:	8b89                	andi	a5,a5,2
ffffffffc02010e4:	48078c63          	beqz	a5,ffffffffc020157c <default_check+0x67a>
ffffffffc02010e8:	0909a703          	lw	a4,144(s3)
ffffffffc02010ec:	478d                	li	a5,3
ffffffffc02010ee:	48f71763          	bne	a4,a5,ffffffffc020157c <default_check+0x67a>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc02010f2:	450d                	li	a0,3
ffffffffc02010f4:	5a1000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc02010f8:	8aaa                	mv	s5,a0
ffffffffc02010fa:	46050163          	beqz	a0,ffffffffc020155c <default_check+0x65a>
    assert(alloc_page() == NULL);
ffffffffc02010fe:	4505                	li	a0,1
ffffffffc0201100:	595000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc0201104:	42051c63          	bnez	a0,ffffffffc020153c <default_check+0x63a>
    assert(p0 + 2 == p1);
ffffffffc0201108:	415a1a63          	bne	s4,s5,ffffffffc020151c <default_check+0x61a>

    p2 = p0 + 1;
    free_page(p0);
ffffffffc020110c:	4585                	li	a1,1
ffffffffc020110e:	854e                	mv	a0,s3
ffffffffc0201110:	5c3000ef          	jal	ffffffffc0201ed2 <free_pages>
    free_pages(p1, 3);
ffffffffc0201114:	458d                	li	a1,3
ffffffffc0201116:	8552                	mv	a0,s4
ffffffffc0201118:	5bb000ef          	jal	ffffffffc0201ed2 <free_pages>
ffffffffc020111c:	0089b783          	ld	a5,8(s3)
    p2 = p0 + 1;
ffffffffc0201120:	04098a93          	addi	s5,s3,64
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc0201124:	8b89                	andi	a5,a5,2
ffffffffc0201126:	3c078b63          	beqz	a5,ffffffffc02014fc <default_check+0x5fa>
ffffffffc020112a:	0109a703          	lw	a4,16(s3)
ffffffffc020112e:	4785                	li	a5,1
ffffffffc0201130:	3cf71663          	bne	a4,a5,ffffffffc02014fc <default_check+0x5fa>
ffffffffc0201134:	008a3783          	ld	a5,8(s4)
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc0201138:	8b89                	andi	a5,a5,2
ffffffffc020113a:	3a078163          	beqz	a5,ffffffffc02014dc <default_check+0x5da>
ffffffffc020113e:	010a2703          	lw	a4,16(s4)
ffffffffc0201142:	478d                	li	a5,3
ffffffffc0201144:	38f71c63          	bne	a4,a5,ffffffffc02014dc <default_check+0x5da>

    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc0201148:	4505                	li	a0,1
ffffffffc020114a:	54b000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc020114e:	36a99763          	bne	s3,a0,ffffffffc02014bc <default_check+0x5ba>
    free_page(p0);
ffffffffc0201152:	4585                	li	a1,1
ffffffffc0201154:	57f000ef          	jal	ffffffffc0201ed2 <free_pages>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc0201158:	4509                	li	a0,2
ffffffffc020115a:	53b000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc020115e:	32aa1f63          	bne	s4,a0,ffffffffc020149c <default_check+0x59a>

    free_pages(p0, 2);
ffffffffc0201162:	4589                	li	a1,2
ffffffffc0201164:	56f000ef          	jal	ffffffffc0201ed2 <free_pages>
    free_page(p2);
ffffffffc0201168:	4585                	li	a1,1
ffffffffc020116a:	8556                	mv	a0,s5
ffffffffc020116c:	567000ef          	jal	ffffffffc0201ed2 <free_pages>

    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc0201170:	4515                	li	a0,5
ffffffffc0201172:	523000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc0201176:	89aa                	mv	s3,a0
ffffffffc0201178:	48050263          	beqz	a0,ffffffffc02015fc <default_check+0x6fa>
    assert(alloc_page() == NULL);
ffffffffc020117c:	4505                	li	a0,1
ffffffffc020117e:	517000ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc0201182:	2c051d63          	bnez	a0,ffffffffc020145c <default_check+0x55a>

    assert(nr_free == 0);
ffffffffc0201186:	481c                	lw	a5,16(s0)
ffffffffc0201188:	2a079a63          	bnez	a5,ffffffffc020143c <default_check+0x53a>
    nr_free = nr_free_store;

    free_list = free_list_store;
    free_pages(p0, 5);
ffffffffc020118c:	4595                	li	a1,5
ffffffffc020118e:	854e                	mv	a0,s3
    nr_free = nr_free_store;
ffffffffc0201190:	01842823          	sw	s8,16(s0)
    free_list = free_list_store;
ffffffffc0201194:	01743023          	sd	s7,0(s0)
ffffffffc0201198:	01643423          	sd	s6,8(s0)
    free_pages(p0, 5);
ffffffffc020119c:	537000ef          	jal	ffffffffc0201ed2 <free_pages>
    return listelm->next;
ffffffffc02011a0:	641c                	ld	a5,8(s0)

    le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc02011a2:	00878963          	beq	a5,s0,ffffffffc02011b4 <default_check+0x2b2>
    {
        struct Page *p = le2page(le, page_link);
        count--, total -= p->property;
ffffffffc02011a6:	ff87a703          	lw	a4,-8(a5)
ffffffffc02011aa:	679c                	ld	a5,8(a5)
ffffffffc02011ac:	397d                	addiw	s2,s2,-1
ffffffffc02011ae:	9c99                	subw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc02011b0:	fe879be3          	bne	a5,s0,ffffffffc02011a6 <default_check+0x2a4>
    }
    assert(count == 0);
ffffffffc02011b4:	26091463          	bnez	s2,ffffffffc020141c <default_check+0x51a>
    assert(total == 0);
ffffffffc02011b8:	46049263          	bnez	s1,ffffffffc020161c <default_check+0x71a>
}
ffffffffc02011bc:	60a6                	ld	ra,72(sp)
ffffffffc02011be:	6406                	ld	s0,64(sp)
ffffffffc02011c0:	74e2                	ld	s1,56(sp)
ffffffffc02011c2:	7942                	ld	s2,48(sp)
ffffffffc02011c4:	79a2                	ld	s3,40(sp)
ffffffffc02011c6:	7a02                	ld	s4,32(sp)
ffffffffc02011c8:	6ae2                	ld	s5,24(sp)
ffffffffc02011ca:	6b42                	ld	s6,16(sp)
ffffffffc02011cc:	6ba2                	ld	s7,8(sp)
ffffffffc02011ce:	6c02                	ld	s8,0(sp)
ffffffffc02011d0:	6161                	addi	sp,sp,80
ffffffffc02011d2:	8082                	ret
    while ((le = list_next(le)) != &free_list)
ffffffffc02011d4:	4981                	li	s3,0
    int count = 0, total = 0;
ffffffffc02011d6:	4481                	li	s1,0
ffffffffc02011d8:	4901                	li	s2,0
ffffffffc02011da:	b3ad                	j	ffffffffc0200f44 <default_check+0x42>
        assert(PageProperty(p));
ffffffffc02011dc:	00005697          	auipc	a3,0x5
ffffffffc02011e0:	1f468693          	addi	a3,a3,500 # ffffffffc02063d0 <etext+0x9a0>
ffffffffc02011e4:	00005617          	auipc	a2,0x5
ffffffffc02011e8:	1fc60613          	addi	a2,a2,508 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02011ec:	0c200593          	li	a1,194
ffffffffc02011f0:	00005517          	auipc	a0,0x5
ffffffffc02011f4:	20850513          	addi	a0,a0,520 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02011f8:	a42ff0ef          	jal	ffffffffc020043a <__panic>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc02011fc:	00005697          	auipc	a3,0x5
ffffffffc0201200:	29468693          	addi	a3,a3,660 # ffffffffc0206490 <etext+0xa60>
ffffffffc0201204:	00005617          	auipc	a2,0x5
ffffffffc0201208:	1dc60613          	addi	a2,a2,476 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020120c:	08d00593          	li	a1,141
ffffffffc0201210:	00005517          	auipc	a0,0x5
ffffffffc0201214:	1e850513          	addi	a0,a0,488 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201218:	a22ff0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc020121c:	00005697          	auipc	a3,0x5
ffffffffc0201220:	29c68693          	addi	a3,a3,668 # ffffffffc02064b8 <etext+0xa88>
ffffffffc0201224:	00005617          	auipc	a2,0x5
ffffffffc0201228:	1bc60613          	addi	a2,a2,444 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020122c:	08e00593          	li	a1,142
ffffffffc0201230:	00005517          	auipc	a0,0x5
ffffffffc0201234:	1c850513          	addi	a0,a0,456 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201238:	a02ff0ef          	jal	ffffffffc020043a <__panic>
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc020123c:	00005697          	auipc	a3,0x5
ffffffffc0201240:	2bc68693          	addi	a3,a3,700 # ffffffffc02064f8 <etext+0xac8>
ffffffffc0201244:	00005617          	auipc	a2,0x5
ffffffffc0201248:	19c60613          	addi	a2,a2,412 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020124c:	09000593          	li	a1,144
ffffffffc0201250:	00005517          	auipc	a0,0x5
ffffffffc0201254:	1a850513          	addi	a0,a0,424 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201258:	9e2ff0ef          	jal	ffffffffc020043a <__panic>
    assert(!list_empty(&free_list));
ffffffffc020125c:	00005697          	auipc	a3,0x5
ffffffffc0201260:	32468693          	addi	a3,a3,804 # ffffffffc0206580 <etext+0xb50>
ffffffffc0201264:	00005617          	auipc	a2,0x5
ffffffffc0201268:	17c60613          	addi	a2,a2,380 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020126c:	0a900593          	li	a1,169
ffffffffc0201270:	00005517          	auipc	a0,0x5
ffffffffc0201274:	18850513          	addi	a0,a0,392 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201278:	9c2ff0ef          	jal	ffffffffc020043a <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc020127c:	00005697          	auipc	a3,0x5
ffffffffc0201280:	1b468693          	addi	a3,a3,436 # ffffffffc0206430 <etext+0xa00>
ffffffffc0201284:	00005617          	auipc	a2,0x5
ffffffffc0201288:	15c60613          	addi	a2,a2,348 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020128c:	0a200593          	li	a1,162
ffffffffc0201290:	00005517          	auipc	a0,0x5
ffffffffc0201294:	16850513          	addi	a0,a0,360 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201298:	9a2ff0ef          	jal	ffffffffc020043a <__panic>
    assert(nr_free == 3);
ffffffffc020129c:	00005697          	auipc	a3,0x5
ffffffffc02012a0:	2d468693          	addi	a3,a3,724 # ffffffffc0206570 <etext+0xb40>
ffffffffc02012a4:	00005617          	auipc	a2,0x5
ffffffffc02012a8:	13c60613          	addi	a2,a2,316 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02012ac:	0a000593          	li	a1,160
ffffffffc02012b0:	00005517          	auipc	a0,0x5
ffffffffc02012b4:	14850513          	addi	a0,a0,328 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02012b8:	982ff0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_page() == NULL);
ffffffffc02012bc:	00005697          	auipc	a3,0x5
ffffffffc02012c0:	29c68693          	addi	a3,a3,668 # ffffffffc0206558 <etext+0xb28>
ffffffffc02012c4:	00005617          	auipc	a2,0x5
ffffffffc02012c8:	11c60613          	addi	a2,a2,284 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02012cc:	09b00593          	li	a1,155
ffffffffc02012d0:	00005517          	auipc	a0,0x5
ffffffffc02012d4:	12850513          	addi	a0,a0,296 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02012d8:	962ff0ef          	jal	ffffffffc020043a <__panic>
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc02012dc:	00005697          	auipc	a3,0x5
ffffffffc02012e0:	25c68693          	addi	a3,a3,604 # ffffffffc0206538 <etext+0xb08>
ffffffffc02012e4:	00005617          	auipc	a2,0x5
ffffffffc02012e8:	0fc60613          	addi	a2,a2,252 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02012ec:	09200593          	li	a1,146
ffffffffc02012f0:	00005517          	auipc	a0,0x5
ffffffffc02012f4:	10850513          	addi	a0,a0,264 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02012f8:	942ff0ef          	jal	ffffffffc020043a <__panic>
    assert(p0 != NULL);
ffffffffc02012fc:	00005697          	auipc	a3,0x5
ffffffffc0201300:	2cc68693          	addi	a3,a3,716 # ffffffffc02065c8 <etext+0xb98>
ffffffffc0201304:	00005617          	auipc	a2,0x5
ffffffffc0201308:	0dc60613          	addi	a2,a2,220 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020130c:	0ca00593          	li	a1,202
ffffffffc0201310:	00005517          	auipc	a0,0x5
ffffffffc0201314:	0e850513          	addi	a0,a0,232 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201318:	922ff0ef          	jal	ffffffffc020043a <__panic>
    assert(nr_free == 0);
ffffffffc020131c:	00005697          	auipc	a3,0x5
ffffffffc0201320:	29c68693          	addi	a3,a3,668 # ffffffffc02065b8 <etext+0xb88>
ffffffffc0201324:	00005617          	auipc	a2,0x5
ffffffffc0201328:	0bc60613          	addi	a2,a2,188 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020132c:	0af00593          	li	a1,175
ffffffffc0201330:	00005517          	auipc	a0,0x5
ffffffffc0201334:	0c850513          	addi	a0,a0,200 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201338:	902ff0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_page() == NULL);
ffffffffc020133c:	00005697          	auipc	a3,0x5
ffffffffc0201340:	21c68693          	addi	a3,a3,540 # ffffffffc0206558 <etext+0xb28>
ffffffffc0201344:	00005617          	auipc	a2,0x5
ffffffffc0201348:	09c60613          	addi	a2,a2,156 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020134c:	0ad00593          	li	a1,173
ffffffffc0201350:	00005517          	auipc	a0,0x5
ffffffffc0201354:	0a850513          	addi	a0,a0,168 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201358:	8e2ff0ef          	jal	ffffffffc020043a <__panic>
    assert((p = alloc_page()) == p0);
ffffffffc020135c:	00005697          	auipc	a3,0x5
ffffffffc0201360:	23c68693          	addi	a3,a3,572 # ffffffffc0206598 <etext+0xb68>
ffffffffc0201364:	00005617          	auipc	a2,0x5
ffffffffc0201368:	07c60613          	addi	a2,a2,124 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020136c:	0ac00593          	li	a1,172
ffffffffc0201370:	00005517          	auipc	a0,0x5
ffffffffc0201374:	08850513          	addi	a0,a0,136 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201378:	8c2ff0ef          	jal	ffffffffc020043a <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc020137c:	00005697          	auipc	a3,0x5
ffffffffc0201380:	0b468693          	addi	a3,a3,180 # ffffffffc0206430 <etext+0xa00>
ffffffffc0201384:	00005617          	auipc	a2,0x5
ffffffffc0201388:	05c60613          	addi	a2,a2,92 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020138c:	08900593          	li	a1,137
ffffffffc0201390:	00005517          	auipc	a0,0x5
ffffffffc0201394:	06850513          	addi	a0,a0,104 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201398:	8a2ff0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_page() == NULL);
ffffffffc020139c:	00005697          	auipc	a3,0x5
ffffffffc02013a0:	1bc68693          	addi	a3,a3,444 # ffffffffc0206558 <etext+0xb28>
ffffffffc02013a4:	00005617          	auipc	a2,0x5
ffffffffc02013a8:	03c60613          	addi	a2,a2,60 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02013ac:	0a600593          	li	a1,166
ffffffffc02013b0:	00005517          	auipc	a0,0x5
ffffffffc02013b4:	04850513          	addi	a0,a0,72 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02013b8:	882ff0ef          	jal	ffffffffc020043a <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc02013bc:	00005697          	auipc	a3,0x5
ffffffffc02013c0:	0b468693          	addi	a3,a3,180 # ffffffffc0206470 <etext+0xa40>
ffffffffc02013c4:	00005617          	auipc	a2,0x5
ffffffffc02013c8:	01c60613          	addi	a2,a2,28 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02013cc:	0a400593          	li	a1,164
ffffffffc02013d0:	00005517          	auipc	a0,0x5
ffffffffc02013d4:	02850513          	addi	a0,a0,40 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02013d8:	862ff0ef          	jal	ffffffffc020043a <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc02013dc:	00005697          	auipc	a3,0x5
ffffffffc02013e0:	07468693          	addi	a3,a3,116 # ffffffffc0206450 <etext+0xa20>
ffffffffc02013e4:	00005617          	auipc	a2,0x5
ffffffffc02013e8:	ffc60613          	addi	a2,a2,-4 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02013ec:	0a300593          	li	a1,163
ffffffffc02013f0:	00005517          	auipc	a0,0x5
ffffffffc02013f4:	00850513          	addi	a0,a0,8 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02013f8:	842ff0ef          	jal	ffffffffc020043a <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc02013fc:	00005697          	auipc	a3,0x5
ffffffffc0201400:	07468693          	addi	a3,a3,116 # ffffffffc0206470 <etext+0xa40>
ffffffffc0201404:	00005617          	auipc	a2,0x5
ffffffffc0201408:	fdc60613          	addi	a2,a2,-36 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020140c:	08b00593          	li	a1,139
ffffffffc0201410:	00005517          	auipc	a0,0x5
ffffffffc0201414:	fe850513          	addi	a0,a0,-24 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201418:	822ff0ef          	jal	ffffffffc020043a <__panic>
    assert(count == 0);
ffffffffc020141c:	00005697          	auipc	a3,0x5
ffffffffc0201420:	2fc68693          	addi	a3,a3,764 # ffffffffc0206718 <etext+0xce8>
ffffffffc0201424:	00005617          	auipc	a2,0x5
ffffffffc0201428:	fbc60613          	addi	a2,a2,-68 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020142c:	0f800593          	li	a1,248
ffffffffc0201430:	00005517          	auipc	a0,0x5
ffffffffc0201434:	fc850513          	addi	a0,a0,-56 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201438:	802ff0ef          	jal	ffffffffc020043a <__panic>
    assert(nr_free == 0);
ffffffffc020143c:	00005697          	auipc	a3,0x5
ffffffffc0201440:	17c68693          	addi	a3,a3,380 # ffffffffc02065b8 <etext+0xb88>
ffffffffc0201444:	00005617          	auipc	a2,0x5
ffffffffc0201448:	f9c60613          	addi	a2,a2,-100 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020144c:	0ec00593          	li	a1,236
ffffffffc0201450:	00005517          	auipc	a0,0x5
ffffffffc0201454:	fa850513          	addi	a0,a0,-88 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201458:	fe3fe0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_page() == NULL);
ffffffffc020145c:	00005697          	auipc	a3,0x5
ffffffffc0201460:	0fc68693          	addi	a3,a3,252 # ffffffffc0206558 <etext+0xb28>
ffffffffc0201464:	00005617          	auipc	a2,0x5
ffffffffc0201468:	f7c60613          	addi	a2,a2,-132 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020146c:	0ea00593          	li	a1,234
ffffffffc0201470:	00005517          	auipc	a0,0x5
ffffffffc0201474:	f8850513          	addi	a0,a0,-120 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201478:	fc3fe0ef          	jal	ffffffffc020043a <__panic>
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc020147c:	00005697          	auipc	a3,0x5
ffffffffc0201480:	09c68693          	addi	a3,a3,156 # ffffffffc0206518 <etext+0xae8>
ffffffffc0201484:	00005617          	auipc	a2,0x5
ffffffffc0201488:	f5c60613          	addi	a2,a2,-164 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020148c:	09100593          	li	a1,145
ffffffffc0201490:	00005517          	auipc	a0,0x5
ffffffffc0201494:	f6850513          	addi	a0,a0,-152 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201498:	fa3fe0ef          	jal	ffffffffc020043a <__panic>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc020149c:	00005697          	auipc	a3,0x5
ffffffffc02014a0:	23c68693          	addi	a3,a3,572 # ffffffffc02066d8 <etext+0xca8>
ffffffffc02014a4:	00005617          	auipc	a2,0x5
ffffffffc02014a8:	f3c60613          	addi	a2,a2,-196 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02014ac:	0e400593          	li	a1,228
ffffffffc02014b0:	00005517          	auipc	a0,0x5
ffffffffc02014b4:	f4850513          	addi	a0,a0,-184 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02014b8:	f83fe0ef          	jal	ffffffffc020043a <__panic>
    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc02014bc:	00005697          	auipc	a3,0x5
ffffffffc02014c0:	1fc68693          	addi	a3,a3,508 # ffffffffc02066b8 <etext+0xc88>
ffffffffc02014c4:	00005617          	auipc	a2,0x5
ffffffffc02014c8:	f1c60613          	addi	a2,a2,-228 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02014cc:	0e200593          	li	a1,226
ffffffffc02014d0:	00005517          	auipc	a0,0x5
ffffffffc02014d4:	f2850513          	addi	a0,a0,-216 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02014d8:	f63fe0ef          	jal	ffffffffc020043a <__panic>
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc02014dc:	00005697          	auipc	a3,0x5
ffffffffc02014e0:	1b468693          	addi	a3,a3,436 # ffffffffc0206690 <etext+0xc60>
ffffffffc02014e4:	00005617          	auipc	a2,0x5
ffffffffc02014e8:	efc60613          	addi	a2,a2,-260 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02014ec:	0e000593          	li	a1,224
ffffffffc02014f0:	00005517          	auipc	a0,0x5
ffffffffc02014f4:	f0850513          	addi	a0,a0,-248 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02014f8:	f43fe0ef          	jal	ffffffffc020043a <__panic>
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc02014fc:	00005697          	auipc	a3,0x5
ffffffffc0201500:	16c68693          	addi	a3,a3,364 # ffffffffc0206668 <etext+0xc38>
ffffffffc0201504:	00005617          	auipc	a2,0x5
ffffffffc0201508:	edc60613          	addi	a2,a2,-292 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020150c:	0df00593          	li	a1,223
ffffffffc0201510:	00005517          	auipc	a0,0x5
ffffffffc0201514:	ee850513          	addi	a0,a0,-280 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201518:	f23fe0ef          	jal	ffffffffc020043a <__panic>
    assert(p0 + 2 == p1);
ffffffffc020151c:	00005697          	auipc	a3,0x5
ffffffffc0201520:	13c68693          	addi	a3,a3,316 # ffffffffc0206658 <etext+0xc28>
ffffffffc0201524:	00005617          	auipc	a2,0x5
ffffffffc0201528:	ebc60613          	addi	a2,a2,-324 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020152c:	0da00593          	li	a1,218
ffffffffc0201530:	00005517          	auipc	a0,0x5
ffffffffc0201534:	ec850513          	addi	a0,a0,-312 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201538:	f03fe0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_page() == NULL);
ffffffffc020153c:	00005697          	auipc	a3,0x5
ffffffffc0201540:	01c68693          	addi	a3,a3,28 # ffffffffc0206558 <etext+0xb28>
ffffffffc0201544:	00005617          	auipc	a2,0x5
ffffffffc0201548:	e9c60613          	addi	a2,a2,-356 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020154c:	0d900593          	li	a1,217
ffffffffc0201550:	00005517          	auipc	a0,0x5
ffffffffc0201554:	ea850513          	addi	a0,a0,-344 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201558:	ee3fe0ef          	jal	ffffffffc020043a <__panic>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc020155c:	00005697          	auipc	a3,0x5
ffffffffc0201560:	0dc68693          	addi	a3,a3,220 # ffffffffc0206638 <etext+0xc08>
ffffffffc0201564:	00005617          	auipc	a2,0x5
ffffffffc0201568:	e7c60613          	addi	a2,a2,-388 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020156c:	0d800593          	li	a1,216
ffffffffc0201570:	00005517          	auipc	a0,0x5
ffffffffc0201574:	e8850513          	addi	a0,a0,-376 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201578:	ec3fe0ef          	jal	ffffffffc020043a <__panic>
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc020157c:	00005697          	auipc	a3,0x5
ffffffffc0201580:	08c68693          	addi	a3,a3,140 # ffffffffc0206608 <etext+0xbd8>
ffffffffc0201584:	00005617          	auipc	a2,0x5
ffffffffc0201588:	e5c60613          	addi	a2,a2,-420 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020158c:	0d700593          	li	a1,215
ffffffffc0201590:	00005517          	auipc	a0,0x5
ffffffffc0201594:	e6850513          	addi	a0,a0,-408 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201598:	ea3fe0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_pages(4) == NULL);
ffffffffc020159c:	00005697          	auipc	a3,0x5
ffffffffc02015a0:	05468693          	addi	a3,a3,84 # ffffffffc02065f0 <etext+0xbc0>
ffffffffc02015a4:	00005617          	auipc	a2,0x5
ffffffffc02015a8:	e3c60613          	addi	a2,a2,-452 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02015ac:	0d600593          	li	a1,214
ffffffffc02015b0:	00005517          	auipc	a0,0x5
ffffffffc02015b4:	e4850513          	addi	a0,a0,-440 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02015b8:	e83fe0ef          	jal	ffffffffc020043a <__panic>
    assert(alloc_page() == NULL);
ffffffffc02015bc:	00005697          	auipc	a3,0x5
ffffffffc02015c0:	f9c68693          	addi	a3,a3,-100 # ffffffffc0206558 <etext+0xb28>
ffffffffc02015c4:	00005617          	auipc	a2,0x5
ffffffffc02015c8:	e1c60613          	addi	a2,a2,-484 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02015cc:	0d000593          	li	a1,208
ffffffffc02015d0:	00005517          	auipc	a0,0x5
ffffffffc02015d4:	e2850513          	addi	a0,a0,-472 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02015d8:	e63fe0ef          	jal	ffffffffc020043a <__panic>
    assert(!PageProperty(p0));
ffffffffc02015dc:	00005697          	auipc	a3,0x5
ffffffffc02015e0:	ffc68693          	addi	a3,a3,-4 # ffffffffc02065d8 <etext+0xba8>
ffffffffc02015e4:	00005617          	auipc	a2,0x5
ffffffffc02015e8:	dfc60613          	addi	a2,a2,-516 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02015ec:	0cb00593          	li	a1,203
ffffffffc02015f0:	00005517          	auipc	a0,0x5
ffffffffc02015f4:	e0850513          	addi	a0,a0,-504 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02015f8:	e43fe0ef          	jal	ffffffffc020043a <__panic>
    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc02015fc:	00005697          	auipc	a3,0x5
ffffffffc0201600:	0fc68693          	addi	a3,a3,252 # ffffffffc02066f8 <etext+0xcc8>
ffffffffc0201604:	00005617          	auipc	a2,0x5
ffffffffc0201608:	ddc60613          	addi	a2,a2,-548 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020160c:	0e900593          	li	a1,233
ffffffffc0201610:	00005517          	auipc	a0,0x5
ffffffffc0201614:	de850513          	addi	a0,a0,-536 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201618:	e23fe0ef          	jal	ffffffffc020043a <__panic>
    assert(total == 0);
ffffffffc020161c:	00005697          	auipc	a3,0x5
ffffffffc0201620:	10c68693          	addi	a3,a3,268 # ffffffffc0206728 <etext+0xcf8>
ffffffffc0201624:	00005617          	auipc	a2,0x5
ffffffffc0201628:	dbc60613          	addi	a2,a2,-580 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020162c:	0f900593          	li	a1,249
ffffffffc0201630:	00005517          	auipc	a0,0x5
ffffffffc0201634:	dc850513          	addi	a0,a0,-568 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201638:	e03fe0ef          	jal	ffffffffc020043a <__panic>
    assert(total == nr_free_pages());
ffffffffc020163c:	00005697          	auipc	a3,0x5
ffffffffc0201640:	dd468693          	addi	a3,a3,-556 # ffffffffc0206410 <etext+0x9e0>
ffffffffc0201644:	00005617          	auipc	a2,0x5
ffffffffc0201648:	d9c60613          	addi	a2,a2,-612 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020164c:	0c500593          	li	a1,197
ffffffffc0201650:	00005517          	auipc	a0,0x5
ffffffffc0201654:	da850513          	addi	a0,a0,-600 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201658:	de3fe0ef          	jal	ffffffffc020043a <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc020165c:	00005697          	auipc	a3,0x5
ffffffffc0201660:	df468693          	addi	a3,a3,-524 # ffffffffc0206450 <etext+0xa20>
ffffffffc0201664:	00005617          	auipc	a2,0x5
ffffffffc0201668:	d7c60613          	addi	a2,a2,-644 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020166c:	08a00593          	li	a1,138
ffffffffc0201670:	00005517          	auipc	a0,0x5
ffffffffc0201674:	d8850513          	addi	a0,a0,-632 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201678:	dc3fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc020167c <default_free_pages>:
default_free_pages(struct Page *base, size_t n) {
ffffffffc020167c:	1141                	addi	sp,sp,-16
ffffffffc020167e:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201680:	14058463          	beqz	a1,ffffffffc02017c8 <default_free_pages+0x14c>
    for (; p != base + n; p ++) {
ffffffffc0201684:	00659713          	slli	a4,a1,0x6
ffffffffc0201688:	00e506b3          	add	a3,a0,a4
    struct Page *p = base;
ffffffffc020168c:	87aa                	mv	a5,a0
    for (; p != base + n; p ++) {
ffffffffc020168e:	c30d                	beqz	a4,ffffffffc02016b0 <default_free_pages+0x34>
ffffffffc0201690:	6798                	ld	a4,8(a5)
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc0201692:	8b05                	andi	a4,a4,1
ffffffffc0201694:	10071a63          	bnez	a4,ffffffffc02017a8 <default_free_pages+0x12c>
ffffffffc0201698:	6798                	ld	a4,8(a5)
ffffffffc020169a:	8b09                	andi	a4,a4,2
ffffffffc020169c:	10071663          	bnez	a4,ffffffffc02017a8 <default_free_pages+0x12c>
        p->flags = 0;
ffffffffc02016a0:	0007b423          	sd	zero,8(a5)
}

static inline void
set_page_ref(struct Page *page, int val)
{
    page->ref = val;
ffffffffc02016a4:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc02016a8:	04078793          	addi	a5,a5,64
ffffffffc02016ac:	fed792e3          	bne	a5,a3,ffffffffc0201690 <default_free_pages+0x14>
    base->property = n;
ffffffffc02016b0:	2581                	sext.w	a1,a1
ffffffffc02016b2:	c90c                	sw	a1,16(a0)
    SetPageProperty(base);
ffffffffc02016b4:	00850893          	addi	a7,a0,8
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc02016b8:	4789                	li	a5,2
ffffffffc02016ba:	40f8b02f          	amoor.d	zero,a5,(a7)
    nr_free += n;
ffffffffc02016be:	00096697          	auipc	a3,0x96
ffffffffc02016c2:	bb268693          	addi	a3,a3,-1102 # ffffffffc0297270 <free_area>
ffffffffc02016c6:	4a98                	lw	a4,16(a3)
    return list->next == list;
ffffffffc02016c8:	669c                	ld	a5,8(a3)
ffffffffc02016ca:	9f2d                	addw	a4,a4,a1
ffffffffc02016cc:	ca98                	sw	a4,16(a3)
    if (list_empty(&free_list)) {
ffffffffc02016ce:	0ad78163          	beq	a5,a3,ffffffffc0201770 <default_free_pages+0xf4>
            struct Page* page = le2page(le, page_link);
ffffffffc02016d2:	fe878713          	addi	a4,a5,-24
ffffffffc02016d6:	4581                	li	a1,0
ffffffffc02016d8:	01850613          	addi	a2,a0,24
            if (base < page) {
ffffffffc02016dc:	00e56a63          	bltu	a0,a4,ffffffffc02016f0 <default_free_pages+0x74>
    return listelm->next;
ffffffffc02016e0:	6798                	ld	a4,8(a5)
            } else if (list_next(le) == &free_list) {
ffffffffc02016e2:	04d70c63          	beq	a4,a3,ffffffffc020173a <default_free_pages+0xbe>
    struct Page *p = base;
ffffffffc02016e6:	87ba                	mv	a5,a4
            struct Page* page = le2page(le, page_link);
ffffffffc02016e8:	fe878713          	addi	a4,a5,-24
            if (base < page) {
ffffffffc02016ec:	fee57ae3          	bgeu	a0,a4,ffffffffc02016e0 <default_free_pages+0x64>
ffffffffc02016f0:	c199                	beqz	a1,ffffffffc02016f6 <default_free_pages+0x7a>
ffffffffc02016f2:	0106b023          	sd	a6,0(a3)
    __list_add(elm, listelm->prev, listelm);
ffffffffc02016f6:	6398                	ld	a4,0(a5)
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_add(list_entry_t *elm, list_entry_t *prev, list_entry_t *next) {
    prev->next = next->prev = elm;
ffffffffc02016f8:	e390                	sd	a2,0(a5)
ffffffffc02016fa:	e710                	sd	a2,8(a4)
    elm->next = next;
ffffffffc02016fc:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02016fe:	ed18                	sd	a4,24(a0)
    if (le != &free_list) {
ffffffffc0201700:	00d70d63          	beq	a4,a3,ffffffffc020171a <default_free_pages+0x9e>
        if (p + p->property == base) {
ffffffffc0201704:	ff872583          	lw	a1,-8(a4)
        p = le2page(le, page_link);
ffffffffc0201708:	fe870613          	addi	a2,a4,-24
        if (p + p->property == base) {
ffffffffc020170c:	02059813          	slli	a6,a1,0x20
ffffffffc0201710:	01a85793          	srli	a5,a6,0x1a
ffffffffc0201714:	97b2                	add	a5,a5,a2
ffffffffc0201716:	02f50c63          	beq	a0,a5,ffffffffc020174e <default_free_pages+0xd2>
    return listelm->next;
ffffffffc020171a:	711c                	ld	a5,32(a0)
    if (le != &free_list) {
ffffffffc020171c:	00d78c63          	beq	a5,a3,ffffffffc0201734 <default_free_pages+0xb8>
        if (base + base->property == p) {
ffffffffc0201720:	4910                	lw	a2,16(a0)
        p = le2page(le, page_link);
ffffffffc0201722:	fe878693          	addi	a3,a5,-24
        if (base + base->property == p) {
ffffffffc0201726:	02061593          	slli	a1,a2,0x20
ffffffffc020172a:	01a5d713          	srli	a4,a1,0x1a
ffffffffc020172e:	972a                	add	a4,a4,a0
ffffffffc0201730:	04e68c63          	beq	a3,a4,ffffffffc0201788 <default_free_pages+0x10c>
}
ffffffffc0201734:	60a2                	ld	ra,8(sp)
ffffffffc0201736:	0141                	addi	sp,sp,16
ffffffffc0201738:	8082                	ret
    prev->next = next->prev = elm;
ffffffffc020173a:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc020173c:	f114                	sd	a3,32(a0)
    return listelm->next;
ffffffffc020173e:	6798                	ld	a4,8(a5)
    elm->prev = prev;
ffffffffc0201740:	ed1c                	sd	a5,24(a0)
                list_add(le, &(base->page_link));
ffffffffc0201742:	8832                	mv	a6,a2
        while ((le = list_next(le)) != &free_list) {
ffffffffc0201744:	02d70f63          	beq	a4,a3,ffffffffc0201782 <default_free_pages+0x106>
ffffffffc0201748:	4585                	li	a1,1
    struct Page *p = base;
ffffffffc020174a:	87ba                	mv	a5,a4
ffffffffc020174c:	bf71                	j	ffffffffc02016e8 <default_free_pages+0x6c>
            p->property += base->property;
ffffffffc020174e:	491c                	lw	a5,16(a0)
ffffffffc0201750:	9fad                	addw	a5,a5,a1
ffffffffc0201752:	fef72c23          	sw	a5,-8(a4)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0201756:	57f5                	li	a5,-3
ffffffffc0201758:	60f8b02f          	amoand.d	zero,a5,(a7)
    __list_del(listelm->prev, listelm->next);
ffffffffc020175c:	01853803          	ld	a6,24(a0)
ffffffffc0201760:	710c                	ld	a1,32(a0)
            base = p;
ffffffffc0201762:	8532                	mv	a0,a2
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_del(list_entry_t *prev, list_entry_t *next) {
    prev->next = next;
ffffffffc0201764:	00b83423          	sd	a1,8(a6)
    return listelm->next;
ffffffffc0201768:	671c                	ld	a5,8(a4)
    next->prev = prev;
ffffffffc020176a:	0105b023          	sd	a6,0(a1)
ffffffffc020176e:	b77d                	j	ffffffffc020171c <default_free_pages+0xa0>
}
ffffffffc0201770:	60a2                	ld	ra,8(sp)
        list_add(&free_list, &(base->page_link));
ffffffffc0201772:	01850713          	addi	a4,a0,24
    prev->next = next->prev = elm;
ffffffffc0201776:	e398                	sd	a4,0(a5)
ffffffffc0201778:	e798                	sd	a4,8(a5)
    elm->next = next;
ffffffffc020177a:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc020177c:	ed1c                	sd	a5,24(a0)
}
ffffffffc020177e:	0141                	addi	sp,sp,16
ffffffffc0201780:	8082                	ret
ffffffffc0201782:	e290                	sd	a2,0(a3)
    return listelm->prev;
ffffffffc0201784:	873e                	mv	a4,a5
ffffffffc0201786:	bfad                	j	ffffffffc0201700 <default_free_pages+0x84>
            base->property += p->property;
ffffffffc0201788:	ff87a703          	lw	a4,-8(a5)
ffffffffc020178c:	ff078693          	addi	a3,a5,-16
ffffffffc0201790:	9f31                	addw	a4,a4,a2
ffffffffc0201792:	c918                	sw	a4,16(a0)
ffffffffc0201794:	5775                	li	a4,-3
ffffffffc0201796:	60e6b02f          	amoand.d	zero,a4,(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc020179a:	6398                	ld	a4,0(a5)
ffffffffc020179c:	679c                	ld	a5,8(a5)
}
ffffffffc020179e:	60a2                	ld	ra,8(sp)
    prev->next = next;
ffffffffc02017a0:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc02017a2:	e398                	sd	a4,0(a5)
ffffffffc02017a4:	0141                	addi	sp,sp,16
ffffffffc02017a6:	8082                	ret
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc02017a8:	00005697          	auipc	a3,0x5
ffffffffc02017ac:	f9868693          	addi	a3,a3,-104 # ffffffffc0206740 <etext+0xd10>
ffffffffc02017b0:	00005617          	auipc	a2,0x5
ffffffffc02017b4:	c3060613          	addi	a2,a2,-976 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02017b8:	05200593          	li	a1,82
ffffffffc02017bc:	00005517          	auipc	a0,0x5
ffffffffc02017c0:	c3c50513          	addi	a0,a0,-964 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02017c4:	c77fe0ef          	jal	ffffffffc020043a <__panic>
    assert(n > 0);
ffffffffc02017c8:	00005697          	auipc	a3,0x5
ffffffffc02017cc:	f7068693          	addi	a3,a3,-144 # ffffffffc0206738 <etext+0xd08>
ffffffffc02017d0:	00005617          	auipc	a2,0x5
ffffffffc02017d4:	c1060613          	addi	a2,a2,-1008 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02017d8:	04f00593          	li	a1,79
ffffffffc02017dc:	00005517          	auipc	a0,0x5
ffffffffc02017e0:	c1c50513          	addi	a0,a0,-996 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc02017e4:	c57fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc02017e8 <default_alloc_pages>:
    assert(n > 0);
ffffffffc02017e8:	c949                	beqz	a0,ffffffffc020187a <default_alloc_pages+0x92>
    if (n > nr_free) {
ffffffffc02017ea:	00096617          	auipc	a2,0x96
ffffffffc02017ee:	a8660613          	addi	a2,a2,-1402 # ffffffffc0297270 <free_area>
ffffffffc02017f2:	4a0c                	lw	a1,16(a2)
ffffffffc02017f4:	872a                	mv	a4,a0
ffffffffc02017f6:	02059793          	slli	a5,a1,0x20
ffffffffc02017fa:	9381                	srli	a5,a5,0x20
ffffffffc02017fc:	00a7eb63          	bltu	a5,a0,ffffffffc0201812 <default_alloc_pages+0x2a>
    list_entry_t *le = &free_list;
ffffffffc0201800:	87b2                	mv	a5,a2
ffffffffc0201802:	a029                	j	ffffffffc020180c <default_alloc_pages+0x24>
        if (p->property >= n) {
ffffffffc0201804:	ff87e683          	lwu	a3,-8(a5)
ffffffffc0201808:	00e6f763          	bgeu	a3,a4,ffffffffc0201816 <default_alloc_pages+0x2e>
    return listelm->next;
ffffffffc020180c:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &free_list) {
ffffffffc020180e:	fec79be3          	bne	a5,a2,ffffffffc0201804 <default_alloc_pages+0x1c>
        return NULL;
ffffffffc0201812:	4501                	li	a0,0
}
ffffffffc0201814:	8082                	ret
    __list_del(listelm->prev, listelm->next);
ffffffffc0201816:	0087b883          	ld	a7,8(a5)
        if (page->property > n) {
ffffffffc020181a:	ff87a803          	lw	a6,-8(a5)
    return listelm->prev;
ffffffffc020181e:	6394                	ld	a3,0(a5)
        struct Page *p = le2page(le, page_link);
ffffffffc0201820:	fe878513          	addi	a0,a5,-24
        if (page->property > n) {
ffffffffc0201824:	02081313          	slli	t1,a6,0x20
    prev->next = next;
ffffffffc0201828:	0116b423          	sd	a7,8(a3)
    next->prev = prev;
ffffffffc020182c:	00d8b023          	sd	a3,0(a7)
ffffffffc0201830:	02035313          	srli	t1,t1,0x20
            p->property = page->property - n;
ffffffffc0201834:	0007089b          	sext.w	a7,a4
        if (page->property > n) {
ffffffffc0201838:	02677963          	bgeu	a4,t1,ffffffffc020186a <default_alloc_pages+0x82>
            struct Page *p = page + n;
ffffffffc020183c:	071a                	slli	a4,a4,0x6
ffffffffc020183e:	972a                	add	a4,a4,a0
            p->property = page->property - n;
ffffffffc0201840:	4118083b          	subw	a6,a6,a7
ffffffffc0201844:	01072823          	sw	a6,16(a4)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201848:	4589                	li	a1,2
ffffffffc020184a:	00870813          	addi	a6,a4,8
ffffffffc020184e:	40b8302f          	amoor.d	zero,a1,(a6)
    __list_add(elm, listelm, listelm->next);
ffffffffc0201852:	0086b803          	ld	a6,8(a3)
            list_add(prev, &(p->page_link));
ffffffffc0201856:	01870313          	addi	t1,a4,24
        nr_free -= n;
ffffffffc020185a:	4a0c                	lw	a1,16(a2)
    prev->next = next->prev = elm;
ffffffffc020185c:	00683023          	sd	t1,0(a6)
ffffffffc0201860:	0066b423          	sd	t1,8(a3)
    elm->next = next;
ffffffffc0201864:	03073023          	sd	a6,32(a4)
    elm->prev = prev;
ffffffffc0201868:	ef14                	sd	a3,24(a4)
ffffffffc020186a:	411585bb          	subw	a1,a1,a7
ffffffffc020186e:	ca0c                	sw	a1,16(a2)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0201870:	5775                	li	a4,-3
ffffffffc0201872:	17c1                	addi	a5,a5,-16
ffffffffc0201874:	60e7b02f          	amoand.d	zero,a4,(a5)
}
ffffffffc0201878:	8082                	ret
default_alloc_pages(size_t n) {
ffffffffc020187a:	1141                	addi	sp,sp,-16
    assert(n > 0);
ffffffffc020187c:	00005697          	auipc	a3,0x5
ffffffffc0201880:	ebc68693          	addi	a3,a3,-324 # ffffffffc0206738 <etext+0xd08>
ffffffffc0201884:	00005617          	auipc	a2,0x5
ffffffffc0201888:	b5c60613          	addi	a2,a2,-1188 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020188c:	03100593          	li	a1,49
ffffffffc0201890:	00005517          	auipc	a0,0x5
ffffffffc0201894:	b6850513          	addi	a0,a0,-1176 # ffffffffc02063f8 <etext+0x9c8>
default_alloc_pages(size_t n) {
ffffffffc0201898:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc020189a:	ba1fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc020189e <default_init_memmap>:
default_init_memmap(struct Page *base, size_t n) {
ffffffffc020189e:	1141                	addi	sp,sp,-16
ffffffffc02018a0:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc02018a2:	c5e9                	beqz	a1,ffffffffc020196c <default_init_memmap+0xce>
    for (; p != base + n; p ++) {
ffffffffc02018a4:	00659713          	slli	a4,a1,0x6
ffffffffc02018a8:	00e506b3          	add	a3,a0,a4
    struct Page *p = base;
ffffffffc02018ac:	87aa                	mv	a5,a0
    for (; p != base + n; p ++) {
ffffffffc02018ae:	cf11                	beqz	a4,ffffffffc02018ca <default_init_memmap+0x2c>
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc02018b0:	6798                	ld	a4,8(a5)
        assert(PageReserved(p));
ffffffffc02018b2:	8b05                	andi	a4,a4,1
ffffffffc02018b4:	cf49                	beqz	a4,ffffffffc020194e <default_init_memmap+0xb0>
        p->flags = p->property = 0;
ffffffffc02018b6:	0007a823          	sw	zero,16(a5)
ffffffffc02018ba:	0007b423          	sd	zero,8(a5)
ffffffffc02018be:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc02018c2:	04078793          	addi	a5,a5,64
ffffffffc02018c6:	fed795e3          	bne	a5,a3,ffffffffc02018b0 <default_init_memmap+0x12>
    base->property = n;
ffffffffc02018ca:	2581                	sext.w	a1,a1
ffffffffc02018cc:	c90c                	sw	a1,16(a0)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc02018ce:	4789                	li	a5,2
ffffffffc02018d0:	00850713          	addi	a4,a0,8
ffffffffc02018d4:	40f7302f          	amoor.d	zero,a5,(a4)
    nr_free += n;
ffffffffc02018d8:	00096697          	auipc	a3,0x96
ffffffffc02018dc:	99868693          	addi	a3,a3,-1640 # ffffffffc0297270 <free_area>
ffffffffc02018e0:	4a98                	lw	a4,16(a3)
    return list->next == list;
ffffffffc02018e2:	669c                	ld	a5,8(a3)
ffffffffc02018e4:	9f2d                	addw	a4,a4,a1
ffffffffc02018e6:	ca98                	sw	a4,16(a3)
    if (list_empty(&free_list)) {
ffffffffc02018e8:	04d78663          	beq	a5,a3,ffffffffc0201934 <default_init_memmap+0x96>
            struct Page* page = le2page(le, page_link);
ffffffffc02018ec:	fe878713          	addi	a4,a5,-24
ffffffffc02018f0:	4581                	li	a1,0
ffffffffc02018f2:	01850613          	addi	a2,a0,24
            if (base < page) {
ffffffffc02018f6:	00e56a63          	bltu	a0,a4,ffffffffc020190a <default_init_memmap+0x6c>
    return listelm->next;
ffffffffc02018fa:	6798                	ld	a4,8(a5)
            } else if (list_next(le) == &free_list) {
ffffffffc02018fc:	02d70263          	beq	a4,a3,ffffffffc0201920 <default_init_memmap+0x82>
    struct Page *p = base;
ffffffffc0201900:	87ba                	mv	a5,a4
            struct Page* page = le2page(le, page_link);
ffffffffc0201902:	fe878713          	addi	a4,a5,-24
            if (base < page) {
ffffffffc0201906:	fee57ae3          	bgeu	a0,a4,ffffffffc02018fa <default_init_memmap+0x5c>
ffffffffc020190a:	c199                	beqz	a1,ffffffffc0201910 <default_init_memmap+0x72>
ffffffffc020190c:	0106b023          	sd	a6,0(a3)
    __list_add(elm, listelm->prev, listelm);
ffffffffc0201910:	6398                	ld	a4,0(a5)
}
ffffffffc0201912:	60a2                	ld	ra,8(sp)
    prev->next = next->prev = elm;
ffffffffc0201914:	e390                	sd	a2,0(a5)
ffffffffc0201916:	e710                	sd	a2,8(a4)
    elm->next = next;
ffffffffc0201918:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc020191a:	ed18                	sd	a4,24(a0)
ffffffffc020191c:	0141                	addi	sp,sp,16
ffffffffc020191e:	8082                	ret
    prev->next = next->prev = elm;
ffffffffc0201920:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc0201922:	f114                	sd	a3,32(a0)
    return listelm->next;
ffffffffc0201924:	6798                	ld	a4,8(a5)
    elm->prev = prev;
ffffffffc0201926:	ed1c                	sd	a5,24(a0)
                list_add(le, &(base->page_link));
ffffffffc0201928:	8832                	mv	a6,a2
        while ((le = list_next(le)) != &free_list) {
ffffffffc020192a:	00d70e63          	beq	a4,a3,ffffffffc0201946 <default_init_memmap+0xa8>
ffffffffc020192e:	4585                	li	a1,1
    struct Page *p = base;
ffffffffc0201930:	87ba                	mv	a5,a4
ffffffffc0201932:	bfc1                	j	ffffffffc0201902 <default_init_memmap+0x64>
}
ffffffffc0201934:	60a2                	ld	ra,8(sp)
        list_add(&free_list, &(base->page_link));
ffffffffc0201936:	01850713          	addi	a4,a0,24
    prev->next = next->prev = elm;
ffffffffc020193a:	e398                	sd	a4,0(a5)
ffffffffc020193c:	e798                	sd	a4,8(a5)
    elm->next = next;
ffffffffc020193e:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201940:	ed1c                	sd	a5,24(a0)
}
ffffffffc0201942:	0141                	addi	sp,sp,16
ffffffffc0201944:	8082                	ret
ffffffffc0201946:	60a2                	ld	ra,8(sp)
ffffffffc0201948:	e290                	sd	a2,0(a3)
ffffffffc020194a:	0141                	addi	sp,sp,16
ffffffffc020194c:	8082                	ret
        assert(PageReserved(p));
ffffffffc020194e:	00005697          	auipc	a3,0x5
ffffffffc0201952:	e1a68693          	addi	a3,a3,-486 # ffffffffc0206768 <etext+0xd38>
ffffffffc0201956:	00005617          	auipc	a2,0x5
ffffffffc020195a:	a8a60613          	addi	a2,a2,-1398 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020195e:	45e1                	li	a1,24
ffffffffc0201960:	00005517          	auipc	a0,0x5
ffffffffc0201964:	a9850513          	addi	a0,a0,-1384 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201968:	ad3fe0ef          	jal	ffffffffc020043a <__panic>
    assert(n > 0);
ffffffffc020196c:	00005697          	auipc	a3,0x5
ffffffffc0201970:	dcc68693          	addi	a3,a3,-564 # ffffffffc0206738 <etext+0xd08>
ffffffffc0201974:	00005617          	auipc	a2,0x5
ffffffffc0201978:	a6c60613          	addi	a2,a2,-1428 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020197c:	45d5                	li	a1,21
ffffffffc020197e:	00005517          	auipc	a0,0x5
ffffffffc0201982:	a7a50513          	addi	a0,a0,-1414 # ffffffffc02063f8 <etext+0x9c8>
ffffffffc0201986:	ab5fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc020198a <slob_free>:
static void slob_free(void *block, int size)
{
	slob_t *cur, *b = (slob_t *)block;
	unsigned long flags;

	if (!block)
ffffffffc020198a:	cd49                	beqz	a0,ffffffffc0201a24 <slob_free+0x9a>
{
ffffffffc020198c:	1141                	addi	sp,sp,-16
ffffffffc020198e:	e022                	sd	s0,0(sp)
ffffffffc0201990:	e406                	sd	ra,8(sp)
ffffffffc0201992:	842a                	mv	s0,a0
		return;

	if (size)
ffffffffc0201994:	eda1                	bnez	a1,ffffffffc02019ec <slob_free+0x62>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201996:	100027f3          	csrr	a5,sstatus
ffffffffc020199a:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc020199c:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020199e:	efb9                	bnez	a5,ffffffffc02019fc <slob_free+0x72>
		b->units = SLOB_UNITS(size);

	/* Find reinsertion point */
	spin_lock_irqsave(&slob_lock, flags);
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc02019a0:	00095617          	auipc	a2,0x95
ffffffffc02019a4:	4c060613          	addi	a2,a2,1216 # ffffffffc0296e60 <slobfree>
ffffffffc02019a8:	621c                	ld	a5,0(a2)
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc02019aa:	6798                	ld	a4,8(a5)
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc02019ac:	0287fa63          	bgeu	a5,s0,ffffffffc02019e0 <slob_free+0x56>
ffffffffc02019b0:	00e46463          	bltu	s0,a4,ffffffffc02019b8 <slob_free+0x2e>
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc02019b4:	02e7ea63          	bltu	a5,a4,ffffffffc02019e8 <slob_free+0x5e>
			break;

	if (b + b->units == cur->next)
ffffffffc02019b8:	400c                	lw	a1,0(s0)
ffffffffc02019ba:	00459693          	slli	a3,a1,0x4
ffffffffc02019be:	96a2                	add	a3,a3,s0
ffffffffc02019c0:	04d70d63          	beq	a4,a3,ffffffffc0201a1a <slob_free+0x90>
		b->next = cur->next->next;
	}
	else
		b->next = cur->next;

	if (cur + cur->units == b)
ffffffffc02019c4:	438c                	lw	a1,0(a5)
ffffffffc02019c6:	e418                	sd	a4,8(s0)
ffffffffc02019c8:	00459693          	slli	a3,a1,0x4
ffffffffc02019cc:	96be                	add	a3,a3,a5
ffffffffc02019ce:	04d40063          	beq	s0,a3,ffffffffc0201a0e <slob_free+0x84>
ffffffffc02019d2:	e780                	sd	s0,8(a5)
		cur->next = b->next;
	}
	else
		cur->next = b;

	slobfree = cur;
ffffffffc02019d4:	e21c                	sd	a5,0(a2)
    if (flag)
ffffffffc02019d6:	e51d                	bnez	a0,ffffffffc0201a04 <slob_free+0x7a>

	spin_unlock_irqrestore(&slob_lock, flags);
}
ffffffffc02019d8:	60a2                	ld	ra,8(sp)
ffffffffc02019da:	6402                	ld	s0,0(sp)
ffffffffc02019dc:	0141                	addi	sp,sp,16
ffffffffc02019de:	8082                	ret
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc02019e0:	00e7e463          	bltu	a5,a4,ffffffffc02019e8 <slob_free+0x5e>
ffffffffc02019e4:	fce46ae3          	bltu	s0,a4,ffffffffc02019b8 <slob_free+0x2e>
        return 1;
ffffffffc02019e8:	87ba                	mv	a5,a4
ffffffffc02019ea:	b7c1                	j	ffffffffc02019aa <slob_free+0x20>
		b->units = SLOB_UNITS(size);
ffffffffc02019ec:	25bd                	addiw	a1,a1,15
ffffffffc02019ee:	8191                	srli	a1,a1,0x4
ffffffffc02019f0:	c10c                	sw	a1,0(a0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02019f2:	100027f3          	csrr	a5,sstatus
ffffffffc02019f6:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02019f8:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02019fa:	d3dd                	beqz	a5,ffffffffc02019a0 <slob_free+0x16>
        intr_disable();
ffffffffc02019fc:	f31fe0ef          	jal	ffffffffc020092c <intr_disable>
        return 1;
ffffffffc0201a00:	4505                	li	a0,1
ffffffffc0201a02:	bf79                	j	ffffffffc02019a0 <slob_free+0x16>
}
ffffffffc0201a04:	6402                	ld	s0,0(sp)
ffffffffc0201a06:	60a2                	ld	ra,8(sp)
ffffffffc0201a08:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc0201a0a:	f1dfe06f          	j	ffffffffc0200926 <intr_enable>
		cur->units += b->units;
ffffffffc0201a0e:	4014                	lw	a3,0(s0)
		cur->next = b->next;
ffffffffc0201a10:	843a                	mv	s0,a4
		cur->units += b->units;
ffffffffc0201a12:	00b6873b          	addw	a4,a3,a1
ffffffffc0201a16:	c398                	sw	a4,0(a5)
		cur->next = b->next;
ffffffffc0201a18:	bf6d                	j	ffffffffc02019d2 <slob_free+0x48>
		b->units += cur->next->units;
ffffffffc0201a1a:	4314                	lw	a3,0(a4)
		b->next = cur->next->next;
ffffffffc0201a1c:	6718                	ld	a4,8(a4)
		b->units += cur->next->units;
ffffffffc0201a1e:	9ead                	addw	a3,a3,a1
ffffffffc0201a20:	c014                	sw	a3,0(s0)
		b->next = cur->next->next;
ffffffffc0201a22:	b74d                	j	ffffffffc02019c4 <slob_free+0x3a>
ffffffffc0201a24:	8082                	ret

ffffffffc0201a26 <__slob_get_free_pages.constprop.0>:
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201a26:	4785                	li	a5,1
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc0201a28:	1141                	addi	sp,sp,-16
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201a2a:	00a7953b          	sllw	a0,a5,a0
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc0201a2e:	e406                	sd	ra,8(sp)
	struct Page *page = alloc_pages(1 << order);
ffffffffc0201a30:	464000ef          	jal	ffffffffc0201e94 <alloc_pages>
	if (!page)
ffffffffc0201a34:	c91d                	beqz	a0,ffffffffc0201a6a <__slob_get_free_pages.constprop.0+0x44>
    return page - pages + nbase;
ffffffffc0201a36:	0009a797          	auipc	a5,0x9a
ffffffffc0201a3a:	8ba7b783          	ld	a5,-1862(a5) # ffffffffc029b2f0 <pages>
ffffffffc0201a3e:	8d1d                	sub	a0,a0,a5
ffffffffc0201a40:	8519                	srai	a0,a0,0x6
ffffffffc0201a42:	00006797          	auipc	a5,0x6
ffffffffc0201a46:	0ce7b783          	ld	a5,206(a5) # ffffffffc0207b10 <nbase>
ffffffffc0201a4a:	953e                	add	a0,a0,a5
    return KADDR(page2pa(page));
ffffffffc0201a4c:	00c51793          	slli	a5,a0,0xc
ffffffffc0201a50:	83b1                	srli	a5,a5,0xc
ffffffffc0201a52:	0009a717          	auipc	a4,0x9a
ffffffffc0201a56:	89673703          	ld	a4,-1898(a4) # ffffffffc029b2e8 <npage>
    return page2ppn(page) << PGSHIFT;
ffffffffc0201a5a:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0201a5c:	00e7fa63          	bgeu	a5,a4,ffffffffc0201a70 <__slob_get_free_pages.constprop.0+0x4a>
ffffffffc0201a60:	0009a797          	auipc	a5,0x9a
ffffffffc0201a64:	8807b783          	ld	a5,-1920(a5) # ffffffffc029b2e0 <va_pa_offset>
ffffffffc0201a68:	953e                	add	a0,a0,a5
}
ffffffffc0201a6a:	60a2                	ld	ra,8(sp)
ffffffffc0201a6c:	0141                	addi	sp,sp,16
ffffffffc0201a6e:	8082                	ret
ffffffffc0201a70:	86aa                	mv	a3,a0
ffffffffc0201a72:	00005617          	auipc	a2,0x5
ffffffffc0201a76:	d1e60613          	addi	a2,a2,-738 # ffffffffc0206790 <etext+0xd60>
ffffffffc0201a7a:	07100593          	li	a1,113
ffffffffc0201a7e:	00005517          	auipc	a0,0x5
ffffffffc0201a82:	d3a50513          	addi	a0,a0,-710 # ffffffffc02067b8 <etext+0xd88>
ffffffffc0201a86:	9b5fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0201a8a <slob_alloc.constprop.0>:
static void *slob_alloc(size_t size, gfp_t gfp, int align)
ffffffffc0201a8a:	1101                	addi	sp,sp,-32
ffffffffc0201a8c:	ec06                	sd	ra,24(sp)
ffffffffc0201a8e:	e822                	sd	s0,16(sp)
ffffffffc0201a90:	e426                	sd	s1,8(sp)
ffffffffc0201a92:	e04a                	sd	s2,0(sp)
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201a94:	01050713          	addi	a4,a0,16
ffffffffc0201a98:	6785                	lui	a5,0x1
ffffffffc0201a9a:	0cf77363          	bgeu	a4,a5,ffffffffc0201b60 <slob_alloc.constprop.0+0xd6>
	int delta = 0, units = SLOB_UNITS(size);
ffffffffc0201a9e:	00f50493          	addi	s1,a0,15
ffffffffc0201aa2:	8091                	srli	s1,s1,0x4
ffffffffc0201aa4:	2481                	sext.w	s1,s1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201aa6:	10002673          	csrr	a2,sstatus
ffffffffc0201aaa:	8a09                	andi	a2,a2,2
ffffffffc0201aac:	e25d                	bnez	a2,ffffffffc0201b52 <slob_alloc.constprop.0+0xc8>
	prev = slobfree;
ffffffffc0201aae:	00095917          	auipc	s2,0x95
ffffffffc0201ab2:	3b290913          	addi	s2,s2,946 # ffffffffc0296e60 <slobfree>
ffffffffc0201ab6:	00093683          	ld	a3,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201aba:	669c                	ld	a5,8(a3)
		if (cur->units >= units + delta)
ffffffffc0201abc:	4398                	lw	a4,0(a5)
ffffffffc0201abe:	08975e63          	bge	a4,s1,ffffffffc0201b5a <slob_alloc.constprop.0+0xd0>
		if (cur == slobfree)
ffffffffc0201ac2:	00f68b63          	beq	a3,a5,ffffffffc0201ad8 <slob_alloc.constprop.0+0x4e>
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201ac6:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201ac8:	4018                	lw	a4,0(s0)
ffffffffc0201aca:	02975a63          	bge	a4,s1,ffffffffc0201afe <slob_alloc.constprop.0+0x74>
		if (cur == slobfree)
ffffffffc0201ace:	00093683          	ld	a3,0(s2)
ffffffffc0201ad2:	87a2                	mv	a5,s0
ffffffffc0201ad4:	fef699e3          	bne	a3,a5,ffffffffc0201ac6 <slob_alloc.constprop.0+0x3c>
    if (flag)
ffffffffc0201ad8:	ee31                	bnez	a2,ffffffffc0201b34 <slob_alloc.constprop.0+0xaa>
			cur = (slob_t *)__slob_get_free_page(gfp);
ffffffffc0201ada:	4501                	li	a0,0
ffffffffc0201adc:	f4bff0ef          	jal	ffffffffc0201a26 <__slob_get_free_pages.constprop.0>
ffffffffc0201ae0:	842a                	mv	s0,a0
			if (!cur)
ffffffffc0201ae2:	cd05                	beqz	a0,ffffffffc0201b1a <slob_alloc.constprop.0+0x90>
			slob_free(cur, PAGE_SIZE);
ffffffffc0201ae4:	6585                	lui	a1,0x1
ffffffffc0201ae6:	ea5ff0ef          	jal	ffffffffc020198a <slob_free>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201aea:	10002673          	csrr	a2,sstatus
ffffffffc0201aee:	8a09                	andi	a2,a2,2
ffffffffc0201af0:	ee05                	bnez	a2,ffffffffc0201b28 <slob_alloc.constprop.0+0x9e>
			cur = slobfree;
ffffffffc0201af2:	00093783          	ld	a5,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201af6:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201af8:	4018                	lw	a4,0(s0)
ffffffffc0201afa:	fc974ae3          	blt	a4,s1,ffffffffc0201ace <slob_alloc.constprop.0+0x44>
			if (cur->units == units)	/* exact fit? */
ffffffffc0201afe:	04e48763          	beq	s1,a4,ffffffffc0201b4c <slob_alloc.constprop.0+0xc2>
				prev->next = cur + units;
ffffffffc0201b02:	00449693          	slli	a3,s1,0x4
ffffffffc0201b06:	96a2                	add	a3,a3,s0
ffffffffc0201b08:	e794                	sd	a3,8(a5)
				prev->next->next = cur->next;
ffffffffc0201b0a:	640c                	ld	a1,8(s0)
				prev->next->units = cur->units - units;
ffffffffc0201b0c:	9f05                	subw	a4,a4,s1
ffffffffc0201b0e:	c298                	sw	a4,0(a3)
				prev->next->next = cur->next;
ffffffffc0201b10:	e68c                	sd	a1,8(a3)
				cur->units = units;
ffffffffc0201b12:	c004                	sw	s1,0(s0)
			slobfree = prev;
ffffffffc0201b14:	00f93023          	sd	a5,0(s2)
    if (flag)
ffffffffc0201b18:	e20d                	bnez	a2,ffffffffc0201b3a <slob_alloc.constprop.0+0xb0>
}
ffffffffc0201b1a:	60e2                	ld	ra,24(sp)
ffffffffc0201b1c:	8522                	mv	a0,s0
ffffffffc0201b1e:	6442                	ld	s0,16(sp)
ffffffffc0201b20:	64a2                	ld	s1,8(sp)
ffffffffc0201b22:	6902                	ld	s2,0(sp)
ffffffffc0201b24:	6105                	addi	sp,sp,32
ffffffffc0201b26:	8082                	ret
        intr_disable();
ffffffffc0201b28:	e05fe0ef          	jal	ffffffffc020092c <intr_disable>
			cur = slobfree;
ffffffffc0201b2c:	00093783          	ld	a5,0(s2)
        return 1;
ffffffffc0201b30:	4605                	li	a2,1
ffffffffc0201b32:	b7d1                	j	ffffffffc0201af6 <slob_alloc.constprop.0+0x6c>
        intr_enable();
ffffffffc0201b34:	df3fe0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc0201b38:	b74d                	j	ffffffffc0201ada <slob_alloc.constprop.0+0x50>
ffffffffc0201b3a:	dedfe0ef          	jal	ffffffffc0200926 <intr_enable>
}
ffffffffc0201b3e:	60e2                	ld	ra,24(sp)
ffffffffc0201b40:	8522                	mv	a0,s0
ffffffffc0201b42:	6442                	ld	s0,16(sp)
ffffffffc0201b44:	64a2                	ld	s1,8(sp)
ffffffffc0201b46:	6902                	ld	s2,0(sp)
ffffffffc0201b48:	6105                	addi	sp,sp,32
ffffffffc0201b4a:	8082                	ret
				prev->next = cur->next; /* unlink */
ffffffffc0201b4c:	6418                	ld	a4,8(s0)
ffffffffc0201b4e:	e798                	sd	a4,8(a5)
ffffffffc0201b50:	b7d1                	j	ffffffffc0201b14 <slob_alloc.constprop.0+0x8a>
        intr_disable();
ffffffffc0201b52:	ddbfe0ef          	jal	ffffffffc020092c <intr_disable>
        return 1;
ffffffffc0201b56:	4605                	li	a2,1
ffffffffc0201b58:	bf99                	j	ffffffffc0201aae <slob_alloc.constprop.0+0x24>
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201b5a:	843e                	mv	s0,a5
	prev = slobfree;
ffffffffc0201b5c:	87b6                	mv	a5,a3
ffffffffc0201b5e:	b745                	j	ffffffffc0201afe <slob_alloc.constprop.0+0x74>
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201b60:	00005697          	auipc	a3,0x5
ffffffffc0201b64:	c6868693          	addi	a3,a3,-920 # ffffffffc02067c8 <etext+0xd98>
ffffffffc0201b68:	00005617          	auipc	a2,0x5
ffffffffc0201b6c:	87860613          	addi	a2,a2,-1928 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0201b70:	06300593          	li	a1,99
ffffffffc0201b74:	00005517          	auipc	a0,0x5
ffffffffc0201b78:	c7450513          	addi	a0,a0,-908 # ffffffffc02067e8 <etext+0xdb8>
ffffffffc0201b7c:	8bffe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0201b80 <kmalloc_init>:
	cprintf("use SLOB allocator\n");
}

inline void
kmalloc_init(void)
{
ffffffffc0201b80:	1141                	addi	sp,sp,-16
	cprintf("use SLOB allocator\n");
ffffffffc0201b82:	00005517          	auipc	a0,0x5
ffffffffc0201b86:	c7e50513          	addi	a0,a0,-898 # ffffffffc0206800 <etext+0xdd0>
{
ffffffffc0201b8a:	e406                	sd	ra,8(sp)
	cprintf("use SLOB allocator\n");
ffffffffc0201b8c:	e08fe0ef          	jal	ffffffffc0200194 <cprintf>
	slob_init();
	cprintf("kmalloc_init() succeeded!\n");
}
ffffffffc0201b90:	60a2                	ld	ra,8(sp)
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201b92:	00005517          	auipc	a0,0x5
ffffffffc0201b96:	c8650513          	addi	a0,a0,-890 # ffffffffc0206818 <etext+0xde8>
}
ffffffffc0201b9a:	0141                	addi	sp,sp,16
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201b9c:	df8fe06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0201ba0 <kallocated>:

size_t
kallocated(void)
{
	return slob_allocated();
}
ffffffffc0201ba0:	4501                	li	a0,0
ffffffffc0201ba2:	8082                	ret

ffffffffc0201ba4 <kmalloc>:
	return 0;
}

void *
kmalloc(size_t size)
{
ffffffffc0201ba4:	1101                	addi	sp,sp,-32
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201ba6:	6785                	lui	a5,0x1
{
ffffffffc0201ba8:	e822                	sd	s0,16(sp)
ffffffffc0201baa:	ec06                	sd	ra,24(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201bac:	17bd                	addi	a5,a5,-17 # fef <_binary_obj___user_softint_out_size-0x7bd1>
{
ffffffffc0201bae:	842a                	mv	s0,a0
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201bb0:	04a7fa63          	bgeu	a5,a0,ffffffffc0201c04 <kmalloc+0x60>
	bb = slob_alloc(sizeof(bigblock_t), gfp, 0);
ffffffffc0201bb4:	4561                	li	a0,24
ffffffffc0201bb6:	e426                	sd	s1,8(sp)
ffffffffc0201bb8:	ed3ff0ef          	jal	ffffffffc0201a8a <slob_alloc.constprop.0>
ffffffffc0201bbc:	84aa                	mv	s1,a0
	if (!bb)
ffffffffc0201bbe:	c549                	beqz	a0,ffffffffc0201c48 <kmalloc+0xa4>
ffffffffc0201bc0:	e04a                	sd	s2,0(sp)
	bb->order = find_order(size);
ffffffffc0201bc2:	0004079b          	sext.w	a5,s0
ffffffffc0201bc6:	6905                	lui	s2,0x1
	int order = 0;
ffffffffc0201bc8:	4501                	li	a0,0
	for (; size > 4096; size >>= 1)
ffffffffc0201bca:	00f95763          	bge	s2,a5,ffffffffc0201bd8 <kmalloc+0x34>
ffffffffc0201bce:	6705                	lui	a4,0x1
ffffffffc0201bd0:	8785                	srai	a5,a5,0x1
		order++;
ffffffffc0201bd2:	2505                	addiw	a0,a0,1
	for (; size > 4096; size >>= 1)
ffffffffc0201bd4:	fef74ee3          	blt	a4,a5,ffffffffc0201bd0 <kmalloc+0x2c>
	bb->order = find_order(size);
ffffffffc0201bd8:	c088                	sw	a0,0(s1)
	bb->pages = (void *)__slob_get_free_pages(gfp, bb->order);
ffffffffc0201bda:	e4dff0ef          	jal	ffffffffc0201a26 <__slob_get_free_pages.constprop.0>
ffffffffc0201bde:	e488                	sd	a0,8(s1)
	if (bb->pages)
ffffffffc0201be0:	cd21                	beqz	a0,ffffffffc0201c38 <kmalloc+0x94>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201be2:	100027f3          	csrr	a5,sstatus
ffffffffc0201be6:	8b89                	andi	a5,a5,2
ffffffffc0201be8:	e795                	bnez	a5,ffffffffc0201c14 <kmalloc+0x70>
		bb->next = bigblocks;
ffffffffc0201bea:	00099797          	auipc	a5,0x99
ffffffffc0201bee:	6d678793          	addi	a5,a5,1750 # ffffffffc029b2c0 <bigblocks>
ffffffffc0201bf2:	6398                	ld	a4,0(a5)
ffffffffc0201bf4:	6902                	ld	s2,0(sp)
		bigblocks = bb;
ffffffffc0201bf6:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201bf8:	e898                	sd	a4,16(s1)
    if (flag)
ffffffffc0201bfa:	64a2                	ld	s1,8(sp)
	return __kmalloc(size, 0);
}
ffffffffc0201bfc:	60e2                	ld	ra,24(sp)
ffffffffc0201bfe:	6442                	ld	s0,16(sp)
ffffffffc0201c00:	6105                	addi	sp,sp,32
ffffffffc0201c02:	8082                	ret
		m = slob_alloc(size + SLOB_UNIT, gfp, 0);
ffffffffc0201c04:	0541                	addi	a0,a0,16
ffffffffc0201c06:	e85ff0ef          	jal	ffffffffc0201a8a <slob_alloc.constprop.0>
ffffffffc0201c0a:	87aa                	mv	a5,a0
		return m ? (void *)(m + 1) : 0;
ffffffffc0201c0c:	0541                	addi	a0,a0,16
ffffffffc0201c0e:	f7fd                	bnez	a5,ffffffffc0201bfc <kmalloc+0x58>
		return 0;
ffffffffc0201c10:	4501                	li	a0,0
	return __kmalloc(size, 0);
ffffffffc0201c12:	b7ed                	j	ffffffffc0201bfc <kmalloc+0x58>
        intr_disable();
ffffffffc0201c14:	d19fe0ef          	jal	ffffffffc020092c <intr_disable>
		bb->next = bigblocks;
ffffffffc0201c18:	00099797          	auipc	a5,0x99
ffffffffc0201c1c:	6a878793          	addi	a5,a5,1704 # ffffffffc029b2c0 <bigblocks>
ffffffffc0201c20:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201c22:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201c24:	e898                	sd	a4,16(s1)
        intr_enable();
ffffffffc0201c26:	d01fe0ef          	jal	ffffffffc0200926 <intr_enable>
}
ffffffffc0201c2a:	60e2                	ld	ra,24(sp)
ffffffffc0201c2c:	6442                	ld	s0,16(sp)
		return bb->pages;
ffffffffc0201c2e:	6488                	ld	a0,8(s1)
ffffffffc0201c30:	6902                	ld	s2,0(sp)
ffffffffc0201c32:	64a2                	ld	s1,8(sp)
}
ffffffffc0201c34:	6105                	addi	sp,sp,32
ffffffffc0201c36:	8082                	ret
	slob_free(bb, sizeof(bigblock_t));
ffffffffc0201c38:	8526                	mv	a0,s1
ffffffffc0201c3a:	45e1                	li	a1,24
ffffffffc0201c3c:	d4fff0ef          	jal	ffffffffc020198a <slob_free>
		return 0;
ffffffffc0201c40:	4501                	li	a0,0
	slob_free(bb, sizeof(bigblock_t));
ffffffffc0201c42:	64a2                	ld	s1,8(sp)
ffffffffc0201c44:	6902                	ld	s2,0(sp)
ffffffffc0201c46:	bf5d                	j	ffffffffc0201bfc <kmalloc+0x58>
ffffffffc0201c48:	64a2                	ld	s1,8(sp)
		return 0;
ffffffffc0201c4a:	4501                	li	a0,0
ffffffffc0201c4c:	bf45                	j	ffffffffc0201bfc <kmalloc+0x58>

ffffffffc0201c4e <kfree>:
void kfree(void *block)
{
	bigblock_t *bb, **last = &bigblocks;
	unsigned long flags;

	if (!block)
ffffffffc0201c4e:	c169                	beqz	a0,ffffffffc0201d10 <kfree+0xc2>
{
ffffffffc0201c50:	1101                	addi	sp,sp,-32
ffffffffc0201c52:	e822                	sd	s0,16(sp)
ffffffffc0201c54:	ec06                	sd	ra,24(sp)
		return;

	if (!((unsigned long)block & (PAGE_SIZE - 1)))
ffffffffc0201c56:	03451793          	slli	a5,a0,0x34
ffffffffc0201c5a:	842a                	mv	s0,a0
ffffffffc0201c5c:	e7c9                	bnez	a5,ffffffffc0201ce6 <kfree+0x98>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201c5e:	100027f3          	csrr	a5,sstatus
ffffffffc0201c62:	8b89                	andi	a5,a5,2
ffffffffc0201c64:	ebc1                	bnez	a5,ffffffffc0201cf4 <kfree+0xa6>
	{
		/* might be on the big block list */
		spin_lock_irqsave(&block_lock, flags);
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201c66:	00099797          	auipc	a5,0x99
ffffffffc0201c6a:	65a7b783          	ld	a5,1626(a5) # ffffffffc029b2c0 <bigblocks>
    return 0;
ffffffffc0201c6e:	4601                	li	a2,0
ffffffffc0201c70:	cbbd                	beqz	a5,ffffffffc0201ce6 <kfree+0x98>
ffffffffc0201c72:	e426                	sd	s1,8(sp)
	bigblock_t *bb, **last = &bigblocks;
ffffffffc0201c74:	00099697          	auipc	a3,0x99
ffffffffc0201c78:	64c68693          	addi	a3,a3,1612 # ffffffffc029b2c0 <bigblocks>
ffffffffc0201c7c:	a021                	j	ffffffffc0201c84 <kfree+0x36>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201c7e:	01048693          	addi	a3,s1,16
ffffffffc0201c82:	c3a5                	beqz	a5,ffffffffc0201ce2 <kfree+0x94>
		{
			if (bb->pages == block)
ffffffffc0201c84:	6798                	ld	a4,8(a5)
ffffffffc0201c86:	84be                	mv	s1,a5
			{
				*last = bb->next;
ffffffffc0201c88:	6b9c                	ld	a5,16(a5)
			if (bb->pages == block)
ffffffffc0201c8a:	fe871ae3          	bne	a4,s0,ffffffffc0201c7e <kfree+0x30>
				*last = bb->next;
ffffffffc0201c8e:	e29c                	sd	a5,0(a3)
    if (flag)
ffffffffc0201c90:	ee2d                	bnez	a2,ffffffffc0201d0a <kfree+0xbc>
    return pa2page(PADDR(kva));
ffffffffc0201c92:	c02007b7          	lui	a5,0xc0200
				spin_unlock_irqrestore(&block_lock, flags);
				__slob_free_pages((unsigned long)block, bb->order);
ffffffffc0201c96:	4098                	lw	a4,0(s1)
ffffffffc0201c98:	08f46963          	bltu	s0,a5,ffffffffc0201d2a <kfree+0xdc>
ffffffffc0201c9c:	00099797          	auipc	a5,0x99
ffffffffc0201ca0:	6447b783          	ld	a5,1604(a5) # ffffffffc029b2e0 <va_pa_offset>
ffffffffc0201ca4:	8c1d                	sub	s0,s0,a5
    if (PPN(pa) >= npage)
ffffffffc0201ca6:	8031                	srli	s0,s0,0xc
ffffffffc0201ca8:	00099797          	auipc	a5,0x99
ffffffffc0201cac:	6407b783          	ld	a5,1600(a5) # ffffffffc029b2e8 <npage>
ffffffffc0201cb0:	06f47163          	bgeu	s0,a5,ffffffffc0201d12 <kfree+0xc4>
    return &pages[PPN(pa) - nbase];
ffffffffc0201cb4:	00006797          	auipc	a5,0x6
ffffffffc0201cb8:	e5c7b783          	ld	a5,-420(a5) # ffffffffc0207b10 <nbase>
ffffffffc0201cbc:	8c1d                	sub	s0,s0,a5
ffffffffc0201cbe:	041a                	slli	s0,s0,0x6
	free_pages(kva2page(kva), 1 << order);
ffffffffc0201cc0:	00099517          	auipc	a0,0x99
ffffffffc0201cc4:	63053503          	ld	a0,1584(a0) # ffffffffc029b2f0 <pages>
ffffffffc0201cc8:	4585                	li	a1,1
ffffffffc0201cca:	9522                	add	a0,a0,s0
ffffffffc0201ccc:	00e595bb          	sllw	a1,a1,a4
ffffffffc0201cd0:	202000ef          	jal	ffffffffc0201ed2 <free_pages>
		spin_unlock_irqrestore(&block_lock, flags);
	}

	slob_free((slob_t *)block - 1, 0);
	return;
}
ffffffffc0201cd4:	6442                	ld	s0,16(sp)
ffffffffc0201cd6:	60e2                	ld	ra,24(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201cd8:	8526                	mv	a0,s1
ffffffffc0201cda:	64a2                	ld	s1,8(sp)
ffffffffc0201cdc:	45e1                	li	a1,24
}
ffffffffc0201cde:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201ce0:	b16d                	j	ffffffffc020198a <slob_free>
ffffffffc0201ce2:	64a2                	ld	s1,8(sp)
ffffffffc0201ce4:	e205                	bnez	a2,ffffffffc0201d04 <kfree+0xb6>
ffffffffc0201ce6:	ff040513          	addi	a0,s0,-16
}
ffffffffc0201cea:	6442                	ld	s0,16(sp)
ffffffffc0201cec:	60e2                	ld	ra,24(sp)
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201cee:	4581                	li	a1,0
}
ffffffffc0201cf0:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201cf2:	b961                	j	ffffffffc020198a <slob_free>
        intr_disable();
ffffffffc0201cf4:	c39fe0ef          	jal	ffffffffc020092c <intr_disable>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201cf8:	00099797          	auipc	a5,0x99
ffffffffc0201cfc:	5c87b783          	ld	a5,1480(a5) # ffffffffc029b2c0 <bigblocks>
        return 1;
ffffffffc0201d00:	4605                	li	a2,1
ffffffffc0201d02:	fba5                	bnez	a5,ffffffffc0201c72 <kfree+0x24>
        intr_enable();
ffffffffc0201d04:	c23fe0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc0201d08:	bff9                	j	ffffffffc0201ce6 <kfree+0x98>
ffffffffc0201d0a:	c1dfe0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc0201d0e:	b751                	j	ffffffffc0201c92 <kfree+0x44>
ffffffffc0201d10:	8082                	ret
        panic("pa2page called with invalid pa");
ffffffffc0201d12:	00005617          	auipc	a2,0x5
ffffffffc0201d16:	b4e60613          	addi	a2,a2,-1202 # ffffffffc0206860 <etext+0xe30>
ffffffffc0201d1a:	06900593          	li	a1,105
ffffffffc0201d1e:	00005517          	auipc	a0,0x5
ffffffffc0201d22:	a9a50513          	addi	a0,a0,-1382 # ffffffffc02067b8 <etext+0xd88>
ffffffffc0201d26:	f14fe0ef          	jal	ffffffffc020043a <__panic>
    return pa2page(PADDR(kva));
ffffffffc0201d2a:	86a2                	mv	a3,s0
ffffffffc0201d2c:	00005617          	auipc	a2,0x5
ffffffffc0201d30:	b0c60613          	addi	a2,a2,-1268 # ffffffffc0206838 <etext+0xe08>
ffffffffc0201d34:	07700593          	li	a1,119
ffffffffc0201d38:	00005517          	auipc	a0,0x5
ffffffffc0201d3c:	a8050513          	addi	a0,a0,-1408 # ffffffffc02067b8 <etext+0xd88>
ffffffffc0201d40:	efafe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0201d44 <print_user_mappings>:
    }
    return 0;
}

static void print_user_mappings(pte_t *table, uintptr_t base, unsigned int shift)
{
ffffffffc0201d44:	711d                	addi	sp,sp,-96
ffffffffc0201d46:	f05a                	sd	s6,32(sp)
    uintptr_t span = (uintptr_t)1 << shift;
    for (size_t i = 0; i < NPTEENTRY && base < USERTOP; i++, base += span)
ffffffffc0201d48:	80000b37          	lui	s6,0x80000
{
ffffffffc0201d4c:	fc4e                	sd	s3,56(sp)
ffffffffc0201d4e:	ec86                	sd	ra,88(sp)
    uintptr_t span = (uintptr_t)1 << shift;
ffffffffc0201d50:	4985                	li	s3,1
    for (size_t i = 0; i < NPTEENTRY && base < USERTOP; i++, base += span)
ffffffffc0201d52:	fffb4b13          	not	s6,s6
    uintptr_t span = (uintptr_t)1 << shift;
ffffffffc0201d56:	00c999b3          	sll	s3,s3,a2
    for (size_t i = 0; i < NPTEENTRY && base < USERTOP; i++, base += span)
ffffffffc0201d5a:	0cbb6f63          	bltu	s6,a1,ffffffffc0201e38 <print_user_mappings+0xf4>
ffffffffc0201d5e:	ec5e                	sd	s7,24(sp)
ffffffffc0201d60:	6b85                	lui	s7,0x1
ffffffffc0201d62:	1be1                	addi	s7,s7,-8 # ff8 <_binary_obj___user_softint_out_size-0x7bc8>
ffffffffc0201d64:	e8a2                	sd	s0,80(sp)
ffffffffc0201d66:	e4a6                	sd	s1,72(sp)
ffffffffc0201d68:	e0ca                	sd	s2,64(sp)
ffffffffc0201d6a:	f852                	sd	s4,48(sp)
ffffffffc0201d6c:	f456                	sd	s5,40(sp)
ffffffffc0201d6e:	e862                	sd	s8,16(sp)
ffffffffc0201d70:	e466                	sd	s9,8(sp)
ffffffffc0201d72:	8c32                	mv	s8,a2
ffffffffc0201d74:	892e                	mv	s2,a1
ffffffffc0201d76:	842a                	mv	s0,a0
ffffffffc0201d78:	00b984b3          	add	s1,s3,a1
ffffffffc0201d7c:	9baa                	add	s7,s7,a0
        }

        if (entry & PTE_U)
        {
            cprintf("  [%p, %p) -> %p %c%c%c\n", (void *)base,
                    (void *)(base + span), (void *)PTE_ADDR(entry),
ffffffffc0201d7e:	7a7d                	lui	s4,0xfffff
            cprintf("  [%p, %p) -> %p %c%c%c\n", (void *)base,
ffffffffc0201d80:	00005a97          	auipc	s5,0x5
ffffffffc0201d84:	b10a8a93          	addi	s5,s5,-1264 # ffffffffc0206890 <etext+0xe60>
                print_user_mappings(KADDR(PTE_ADDR(entry)), base, shift - 9);
ffffffffc0201d88:	00099c97          	auipc	s9,0x99
ffffffffc0201d8c:	560c8c93          	addi	s9,s9,1376 # ffffffffc029b2e8 <npage>
        pte_t entry = table[i];
ffffffffc0201d90:	00043803          	ld	a6,0(s0)
        if (!(entry & PTE_V))
ffffffffc0201d94:	00187793          	andi	a5,a6,1
ffffffffc0201d98:	cb95                	beqz	a5,ffffffffc0201dcc <print_user_mappings+0x88>
        if (!(entry & (PTE_R | PTE_W | PTE_X)))
ffffffffc0201d9a:	00e87793          	andi	a5,a6,14
ffffffffc0201d9e:	e3a9                	bnez	a5,ffffffffc0201de0 <print_user_mappings+0x9c>
            if (shift > PGSHIFT)
ffffffffc0201da0:	47b1                	li	a5,12
ffffffffc0201da2:	0387f563          	bgeu	a5,s8,ffffffffc0201dcc <print_user_mappings+0x88>
                print_user_mappings(KADDR(PTE_ADDR(entry)), base, shift - 9);
ffffffffc0201da6:	080a                	slli	a6,a6,0x2
ffffffffc0201da8:	000cb703          	ld	a4,0(s9)
ffffffffc0201dac:	01487833          	and	a6,a6,s4
ffffffffc0201db0:	00c85793          	srli	a5,a6,0xc
ffffffffc0201db4:	08e7f763          	bgeu	a5,a4,ffffffffc0201e42 <print_user_mappings+0xfe>
ffffffffc0201db8:	00099517          	auipc	a0,0x99
ffffffffc0201dbc:	52853503          	ld	a0,1320(a0) # ffffffffc029b2e0 <va_pa_offset>
ffffffffc0201dc0:	ff7c061b          	addiw	a2,s8,-9
ffffffffc0201dc4:	85ca                	mv	a1,s2
ffffffffc0201dc6:	9542                	add	a0,a0,a6
ffffffffc0201dc8:	f7dff0ef          	jal	ffffffffc0201d44 <print_user_mappings>
    for (size_t i = 0; i < NPTEENTRY && base < USERTOP; i++, base += span)
ffffffffc0201dcc:	05740e63          	beq	s0,s7,ffffffffc0201e28 <print_user_mappings+0xe4>
ffffffffc0201dd0:	0421                	addi	s0,s0,8
ffffffffc0201dd2:	009987b3          	add	a5,s3,s1
ffffffffc0201dd6:	994e                	add	s2,s2,s3
ffffffffc0201dd8:	049b6863          	bltu	s6,s1,ffffffffc0201e28 <print_user_mappings+0xe4>
ffffffffc0201ddc:	84be                	mv	s1,a5
ffffffffc0201dde:	bf4d                	j	ffffffffc0201d90 <print_user_mappings+0x4c>
        if (entry & PTE_U)
ffffffffc0201de0:	01087793          	andi	a5,a6,16
ffffffffc0201de4:	d7e5                	beqz	a5,ffffffffc0201dcc <print_user_mappings+0x88>
                    (void *)(base + span), (void *)PTE_ADDR(entry),
ffffffffc0201de6:	00281693          	slli	a3,a6,0x2
                    (entry & PTE_R) ? 'r' : '-',
ffffffffc0201dea:	00287793          	andi	a5,a6,2
                    (void *)(base + span), (void *)PTE_ADDR(entry),
ffffffffc0201dee:	0146f6b3          	and	a3,a3,s4
            cprintf("  [%p, %p) -> %p %c%c%c\n", (void *)base,
ffffffffc0201df2:	02d00713          	li	a4,45
ffffffffc0201df6:	c399                	beqz	a5,ffffffffc0201dfc <print_user_mappings+0xb8>
ffffffffc0201df8:	07200713          	li	a4,114
                    (entry & PTE_W) ? 'w' : '-',
ffffffffc0201dfc:	00487613          	andi	a2,a6,4
            cprintf("  [%p, %p) -> %p %c%c%c\n", (void *)base,
ffffffffc0201e00:	02d00793          	li	a5,45
ffffffffc0201e04:	c219                	beqz	a2,ffffffffc0201e0a <print_user_mappings+0xc6>
ffffffffc0201e06:	07700793          	li	a5,119
                    (entry & PTE_X) ? 'x' : '-');
ffffffffc0201e0a:	00887893          	andi	a7,a6,8
            cprintf("  [%p, %p) -> %p %c%c%c\n", (void *)base,
ffffffffc0201e0e:	02d00813          	li	a6,45
ffffffffc0201e12:	00088463          	beqz	a7,ffffffffc0201e1a <print_user_mappings+0xd6>
ffffffffc0201e16:	07800813          	li	a6,120
ffffffffc0201e1a:	8626                	mv	a2,s1
ffffffffc0201e1c:	85ca                	mv	a1,s2
ffffffffc0201e1e:	8556                	mv	a0,s5
ffffffffc0201e20:	b74fe0ef          	jal	ffffffffc0200194 <cprintf>
    for (size_t i = 0; i < NPTEENTRY && base < USERTOP; i++, base += span)
ffffffffc0201e24:	fb7416e3          	bne	s0,s7,ffffffffc0201dd0 <print_user_mappings+0x8c>
ffffffffc0201e28:	6446                	ld	s0,80(sp)
ffffffffc0201e2a:	64a6                	ld	s1,72(sp)
ffffffffc0201e2c:	6906                	ld	s2,64(sp)
ffffffffc0201e2e:	7a42                	ld	s4,48(sp)
ffffffffc0201e30:	7aa2                	ld	s5,40(sp)
ffffffffc0201e32:	6be2                	ld	s7,24(sp)
ffffffffc0201e34:	6c42                	ld	s8,16(sp)
ffffffffc0201e36:	6ca2                	ld	s9,8(sp)
        }
    }
}
ffffffffc0201e38:	60e6                	ld	ra,88(sp)
ffffffffc0201e3a:	79e2                	ld	s3,56(sp)
ffffffffc0201e3c:	7b02                	ld	s6,32(sp)
ffffffffc0201e3e:	6125                	addi	sp,sp,96
ffffffffc0201e40:	8082                	ret
                print_user_mappings(KADDR(PTE_ADDR(entry)), base, shift - 9);
ffffffffc0201e42:	86c2                	mv	a3,a6
ffffffffc0201e44:	00005617          	auipc	a2,0x5
ffffffffc0201e48:	94c60613          	addi	a2,a2,-1716 # ffffffffc0206790 <etext+0xd60>
ffffffffc0201e4c:	2c600593          	li	a1,710
ffffffffc0201e50:	00005517          	auipc	a0,0x5
ffffffffc0201e54:	a3050513          	addi	a0,a0,-1488 # ffffffffc0206880 <etext+0xe50>
ffffffffc0201e58:	de2fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0201e5c <pa2page.part.0>:
pa2page(uintptr_t pa)
ffffffffc0201e5c:	1141                	addi	sp,sp,-16
        panic("pa2page called with invalid pa");
ffffffffc0201e5e:	00005617          	auipc	a2,0x5
ffffffffc0201e62:	a0260613          	addi	a2,a2,-1534 # ffffffffc0206860 <etext+0xe30>
ffffffffc0201e66:	06900593          	li	a1,105
ffffffffc0201e6a:	00005517          	auipc	a0,0x5
ffffffffc0201e6e:	94e50513          	addi	a0,a0,-1714 # ffffffffc02067b8 <etext+0xd88>
pa2page(uintptr_t pa)
ffffffffc0201e72:	e406                	sd	ra,8(sp)
        panic("pa2page called with invalid pa");
ffffffffc0201e74:	dc6fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0201e78 <pte2page.part.0>:
pte2page(pte_t pte)
ffffffffc0201e78:	1141                	addi	sp,sp,-16
        panic("pte2page called with invalid pte");
ffffffffc0201e7a:	00005617          	auipc	a2,0x5
ffffffffc0201e7e:	a3660613          	addi	a2,a2,-1482 # ffffffffc02068b0 <etext+0xe80>
ffffffffc0201e82:	07f00593          	li	a1,127
ffffffffc0201e86:	00005517          	auipc	a0,0x5
ffffffffc0201e8a:	93250513          	addi	a0,a0,-1742 # ffffffffc02067b8 <etext+0xd88>
pte2page(pte_t pte)
ffffffffc0201e8e:	e406                	sd	ra,8(sp)
        panic("pte2page called with invalid pte");
ffffffffc0201e90:	daafe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0201e94 <alloc_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201e94:	100027f3          	csrr	a5,sstatus
ffffffffc0201e98:	8b89                	andi	a5,a5,2
ffffffffc0201e9a:	e799                	bnez	a5,ffffffffc0201ea8 <alloc_pages+0x14>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201e9c:	00099797          	auipc	a5,0x99
ffffffffc0201ea0:	42c7b783          	ld	a5,1068(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0201ea4:	6f9c                	ld	a5,24(a5)
ffffffffc0201ea6:	8782                	jr	a5
{
ffffffffc0201ea8:	1141                	addi	sp,sp,-16
ffffffffc0201eaa:	e406                	sd	ra,8(sp)
ffffffffc0201eac:	e022                	sd	s0,0(sp)
ffffffffc0201eae:	842a                	mv	s0,a0
        intr_disable();
ffffffffc0201eb0:	a7dfe0ef          	jal	ffffffffc020092c <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201eb4:	00099797          	auipc	a5,0x99
ffffffffc0201eb8:	4147b783          	ld	a5,1044(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0201ebc:	6f9c                	ld	a5,24(a5)
ffffffffc0201ebe:	8522                	mv	a0,s0
ffffffffc0201ec0:	9782                	jalr	a5
ffffffffc0201ec2:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201ec4:	a63fe0ef          	jal	ffffffffc0200926 <intr_enable>
}
ffffffffc0201ec8:	60a2                	ld	ra,8(sp)
ffffffffc0201eca:	8522                	mv	a0,s0
ffffffffc0201ecc:	6402                	ld	s0,0(sp)
ffffffffc0201ece:	0141                	addi	sp,sp,16
ffffffffc0201ed0:	8082                	ret

ffffffffc0201ed2 <free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201ed2:	100027f3          	csrr	a5,sstatus
ffffffffc0201ed6:	8b89                	andi	a5,a5,2
ffffffffc0201ed8:	e799                	bnez	a5,ffffffffc0201ee6 <free_pages+0x14>
        pmm_manager->free_pages(base, n);
ffffffffc0201eda:	00099797          	auipc	a5,0x99
ffffffffc0201ede:	3ee7b783          	ld	a5,1006(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0201ee2:	739c                	ld	a5,32(a5)
ffffffffc0201ee4:	8782                	jr	a5
{
ffffffffc0201ee6:	1101                	addi	sp,sp,-32
ffffffffc0201ee8:	ec06                	sd	ra,24(sp)
ffffffffc0201eea:	e822                	sd	s0,16(sp)
ffffffffc0201eec:	e426                	sd	s1,8(sp)
ffffffffc0201eee:	842a                	mv	s0,a0
ffffffffc0201ef0:	84ae                	mv	s1,a1
        intr_disable();
ffffffffc0201ef2:	a3bfe0ef          	jal	ffffffffc020092c <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0201ef6:	00099797          	auipc	a5,0x99
ffffffffc0201efa:	3d27b783          	ld	a5,978(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0201efe:	739c                	ld	a5,32(a5)
ffffffffc0201f00:	85a6                	mv	a1,s1
ffffffffc0201f02:	8522                	mv	a0,s0
ffffffffc0201f04:	9782                	jalr	a5
}
ffffffffc0201f06:	6442                	ld	s0,16(sp)
ffffffffc0201f08:	60e2                	ld	ra,24(sp)
ffffffffc0201f0a:	64a2                	ld	s1,8(sp)
ffffffffc0201f0c:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0201f0e:	a19fe06f          	j	ffffffffc0200926 <intr_enable>

ffffffffc0201f12 <nr_free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201f12:	100027f3          	csrr	a5,sstatus
ffffffffc0201f16:	8b89                	andi	a5,a5,2
ffffffffc0201f18:	e799                	bnez	a5,ffffffffc0201f26 <nr_free_pages+0x14>
        ret = pmm_manager->nr_free_pages();
ffffffffc0201f1a:	00099797          	auipc	a5,0x99
ffffffffc0201f1e:	3ae7b783          	ld	a5,942(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0201f22:	779c                	ld	a5,40(a5)
ffffffffc0201f24:	8782                	jr	a5
{
ffffffffc0201f26:	1141                	addi	sp,sp,-16
ffffffffc0201f28:	e406                	sd	ra,8(sp)
ffffffffc0201f2a:	e022                	sd	s0,0(sp)
        intr_disable();
ffffffffc0201f2c:	a01fe0ef          	jal	ffffffffc020092c <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0201f30:	00099797          	auipc	a5,0x99
ffffffffc0201f34:	3987b783          	ld	a5,920(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0201f38:	779c                	ld	a5,40(a5)
ffffffffc0201f3a:	9782                	jalr	a5
ffffffffc0201f3c:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201f3e:	9e9fe0ef          	jal	ffffffffc0200926 <intr_enable>
}
ffffffffc0201f42:	60a2                	ld	ra,8(sp)
ffffffffc0201f44:	8522                	mv	a0,s0
ffffffffc0201f46:	6402                	ld	s0,0(sp)
ffffffffc0201f48:	0141                	addi	sp,sp,16
ffffffffc0201f4a:	8082                	ret

ffffffffc0201f4c <get_pte>:
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201f4c:	01e5d793          	srli	a5,a1,0x1e
ffffffffc0201f50:	1ff7f793          	andi	a5,a5,511
{
ffffffffc0201f54:	7139                	addi	sp,sp,-64
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201f56:	078e                	slli	a5,a5,0x3
{
ffffffffc0201f58:	f426                	sd	s1,40(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201f5a:	00f504b3          	add	s1,a0,a5
    if (!(*pdep1 & PTE_V))
ffffffffc0201f5e:	6094                	ld	a3,0(s1)
{
ffffffffc0201f60:	f04a                	sd	s2,32(sp)
ffffffffc0201f62:	ec4e                	sd	s3,24(sp)
ffffffffc0201f64:	e852                	sd	s4,16(sp)
ffffffffc0201f66:	fc06                	sd	ra,56(sp)
ffffffffc0201f68:	f822                	sd	s0,48(sp)
ffffffffc0201f6a:	e456                	sd	s5,8(sp)
    if (!(*pdep1 & PTE_V))
ffffffffc0201f6c:	0016f793          	andi	a5,a3,1
{
ffffffffc0201f70:	892e                	mv	s2,a1
ffffffffc0201f72:	8a32                	mv	s4,a2
ffffffffc0201f74:	00099997          	auipc	s3,0x99
ffffffffc0201f78:	37498993          	addi	s3,s3,884 # ffffffffc029b2e8 <npage>
    if (!(*pdep1 & PTE_V))
ffffffffc0201f7c:	e3c9                	bnez	a5,ffffffffc0201ffe <get_pte+0xb2>
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201f7e:	14060f63          	beqz	a2,ffffffffc02020dc <get_pte+0x190>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201f82:	100027f3          	csrr	a5,sstatus
ffffffffc0201f86:	8b89                	andi	a5,a5,2
ffffffffc0201f88:	14079c63          	bnez	a5,ffffffffc02020e0 <get_pte+0x194>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201f8c:	00099797          	auipc	a5,0x99
ffffffffc0201f90:	33c7b783          	ld	a5,828(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0201f94:	6f9c                	ld	a5,24(a5)
ffffffffc0201f96:	4505                	li	a0,1
ffffffffc0201f98:	9782                	jalr	a5
ffffffffc0201f9a:	842a                	mv	s0,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201f9c:	14040063          	beqz	s0,ffffffffc02020dc <get_pte+0x190>
    page->ref = val;
ffffffffc0201fa0:	e05a                	sd	s6,0(sp)
    return page - pages + nbase;
ffffffffc0201fa2:	00099b17          	auipc	s6,0x99
ffffffffc0201fa6:	34eb0b13          	addi	s6,s6,846 # ffffffffc029b2f0 <pages>
ffffffffc0201faa:	000b3503          	ld	a0,0(s6)
ffffffffc0201fae:	00080ab7          	lui	s5,0x80
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201fb2:	00099997          	auipc	s3,0x99
ffffffffc0201fb6:	33698993          	addi	s3,s3,822 # ffffffffc029b2e8 <npage>
ffffffffc0201fba:	40a40533          	sub	a0,s0,a0
ffffffffc0201fbe:	8519                	srai	a0,a0,0x6
ffffffffc0201fc0:	9556                	add	a0,a0,s5
ffffffffc0201fc2:	0009b703          	ld	a4,0(s3)
ffffffffc0201fc6:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc0201fca:	4685                	li	a3,1
ffffffffc0201fcc:	c014                	sw	a3,0(s0)
ffffffffc0201fce:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0201fd0:	0532                	slli	a0,a0,0xc
ffffffffc0201fd2:	16e7fb63          	bgeu	a5,a4,ffffffffc0202148 <get_pte+0x1fc>
ffffffffc0201fd6:	00099797          	auipc	a5,0x99
ffffffffc0201fda:	30a7b783          	ld	a5,778(a5) # ffffffffc029b2e0 <va_pa_offset>
ffffffffc0201fde:	953e                	add	a0,a0,a5
ffffffffc0201fe0:	6605                	lui	a2,0x1
ffffffffc0201fe2:	4581                	li	a1,0
ffffffffc0201fe4:	223030ef          	jal	ffffffffc0205a06 <memset>
    return page - pages + nbase;
ffffffffc0201fe8:	000b3783          	ld	a5,0(s6)
        *pdep1 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc0201fec:	6b02                	ld	s6,0(sp)
ffffffffc0201fee:	40f406b3          	sub	a3,s0,a5
ffffffffc0201ff2:	8699                	srai	a3,a3,0x6
ffffffffc0201ff4:	96d6                	add	a3,a3,s5
}

// construct PTE from a page and permission bits
static inline pte_t pte_create(uintptr_t ppn, int type)
{
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0201ff6:	06aa                	slli	a3,a3,0xa
ffffffffc0201ff8:	0116e693          	ori	a3,a3,17
ffffffffc0201ffc:	e094                	sd	a3,0(s1)
    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc0201ffe:	77fd                	lui	a5,0xfffff
ffffffffc0202000:	068a                	slli	a3,a3,0x2
ffffffffc0202002:	0009b703          	ld	a4,0(s3)
ffffffffc0202006:	8efd                	and	a3,a3,a5
ffffffffc0202008:	00c6d793          	srli	a5,a3,0xc
ffffffffc020200c:	12e7f163          	bgeu	a5,a4,ffffffffc020212e <get_pte+0x1e2>
ffffffffc0202010:	00099a97          	auipc	s5,0x99
ffffffffc0202014:	2d0a8a93          	addi	s5,s5,720 # ffffffffc029b2e0 <va_pa_offset>
ffffffffc0202018:	000ab603          	ld	a2,0(s5)
ffffffffc020201c:	01595793          	srli	a5,s2,0x15
ffffffffc0202020:	1ff7f793          	andi	a5,a5,511
ffffffffc0202024:	96b2                	add	a3,a3,a2
ffffffffc0202026:	078e                	slli	a5,a5,0x3
ffffffffc0202028:	00f68433          	add	s0,a3,a5
    if (!(*pdep0 & PTE_V))
ffffffffc020202c:	6014                	ld	a3,0(s0)
ffffffffc020202e:	0016f793          	andi	a5,a3,1
ffffffffc0202032:	ebbd                	bnez	a5,ffffffffc02020a8 <get_pte+0x15c>
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0202034:	0a0a0463          	beqz	s4,ffffffffc02020dc <get_pte+0x190>
ffffffffc0202038:	100027f3          	csrr	a5,sstatus
ffffffffc020203c:	8b89                	andi	a5,a5,2
ffffffffc020203e:	efd5                	bnez	a5,ffffffffc02020fa <get_pte+0x1ae>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202040:	00099797          	auipc	a5,0x99
ffffffffc0202044:	2887b783          	ld	a5,648(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0202048:	6f9c                	ld	a5,24(a5)
ffffffffc020204a:	4505                	li	a0,1
ffffffffc020204c:	9782                	jalr	a5
ffffffffc020204e:	84aa                	mv	s1,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0202050:	c4d1                	beqz	s1,ffffffffc02020dc <get_pte+0x190>
    page->ref = val;
ffffffffc0202052:	e05a                	sd	s6,0(sp)
    return page - pages + nbase;
ffffffffc0202054:	00099b17          	auipc	s6,0x99
ffffffffc0202058:	29cb0b13          	addi	s6,s6,668 # ffffffffc029b2f0 <pages>
ffffffffc020205c:	000b3683          	ld	a3,0(s6)
ffffffffc0202060:	00080a37          	lui	s4,0x80
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202064:	0009b703          	ld	a4,0(s3)
ffffffffc0202068:	40d486b3          	sub	a3,s1,a3
ffffffffc020206c:	8699                	srai	a3,a3,0x6
ffffffffc020206e:	96d2                	add	a3,a3,s4
ffffffffc0202070:	00c69793          	slli	a5,a3,0xc
    page->ref = val;
ffffffffc0202074:	4605                	li	a2,1
ffffffffc0202076:	c090                	sw	a2,0(s1)
ffffffffc0202078:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc020207a:	06b2                	slli	a3,a3,0xc
ffffffffc020207c:	0ee7f363          	bgeu	a5,a4,ffffffffc0202162 <get_pte+0x216>
ffffffffc0202080:	000ab503          	ld	a0,0(s5)
ffffffffc0202084:	6605                	lui	a2,0x1
ffffffffc0202086:	4581                	li	a1,0
ffffffffc0202088:	9536                	add	a0,a0,a3
ffffffffc020208a:	17d030ef          	jal	ffffffffc0205a06 <memset>
    return page - pages + nbase;
ffffffffc020208e:	000b3783          	ld	a5,0(s6)
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0202092:	6b02                	ld	s6,0(sp)
ffffffffc0202094:	40f486b3          	sub	a3,s1,a5
ffffffffc0202098:	8699                	srai	a3,a3,0x6
ffffffffc020209a:	96d2                	add	a3,a3,s4
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc020209c:	06aa                	slli	a3,a3,0xa
ffffffffc020209e:	0116e693          	ori	a3,a3,17
        *pdep0 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc02020a2:	e014                	sd	a3,0(s0)
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc02020a4:	0009b703          	ld	a4,0(s3)
ffffffffc02020a8:	77fd                	lui	a5,0xfffff
ffffffffc02020aa:	068a                	slli	a3,a3,0x2
ffffffffc02020ac:	8efd                	and	a3,a3,a5
ffffffffc02020ae:	00c6d793          	srli	a5,a3,0xc
ffffffffc02020b2:	06e7f163          	bgeu	a5,a4,ffffffffc0202114 <get_pte+0x1c8>
ffffffffc02020b6:	000ab783          	ld	a5,0(s5)
ffffffffc02020ba:	00c95913          	srli	s2,s2,0xc
ffffffffc02020be:	1ff97913          	andi	s2,s2,511
ffffffffc02020c2:	96be                	add	a3,a3,a5
ffffffffc02020c4:	090e                	slli	s2,s2,0x3
ffffffffc02020c6:	01268533          	add	a0,a3,s2
}
ffffffffc02020ca:	70e2                	ld	ra,56(sp)
ffffffffc02020cc:	7442                	ld	s0,48(sp)
ffffffffc02020ce:	74a2                	ld	s1,40(sp)
ffffffffc02020d0:	7902                	ld	s2,32(sp)
ffffffffc02020d2:	69e2                	ld	s3,24(sp)
ffffffffc02020d4:	6a42                	ld	s4,16(sp)
ffffffffc02020d6:	6aa2                	ld	s5,8(sp)
ffffffffc02020d8:	6121                	addi	sp,sp,64
ffffffffc02020da:	8082                	ret
            return NULL;
ffffffffc02020dc:	4501                	li	a0,0
ffffffffc02020de:	b7f5                	j	ffffffffc02020ca <get_pte+0x17e>
        intr_disable();
ffffffffc02020e0:	84dfe0ef          	jal	ffffffffc020092c <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc02020e4:	00099797          	auipc	a5,0x99
ffffffffc02020e8:	1e47b783          	ld	a5,484(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc02020ec:	6f9c                	ld	a5,24(a5)
ffffffffc02020ee:	4505                	li	a0,1
ffffffffc02020f0:	9782                	jalr	a5
ffffffffc02020f2:	842a                	mv	s0,a0
        intr_enable();
ffffffffc02020f4:	833fe0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc02020f8:	b555                	j	ffffffffc0201f9c <get_pte+0x50>
        intr_disable();
ffffffffc02020fa:	833fe0ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc02020fe:	00099797          	auipc	a5,0x99
ffffffffc0202102:	1ca7b783          	ld	a5,458(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0202106:	6f9c                	ld	a5,24(a5)
ffffffffc0202108:	4505                	li	a0,1
ffffffffc020210a:	9782                	jalr	a5
ffffffffc020210c:	84aa                	mv	s1,a0
        intr_enable();
ffffffffc020210e:	819fe0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc0202112:	bf3d                	j	ffffffffc0202050 <get_pte+0x104>
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0202114:	00004617          	auipc	a2,0x4
ffffffffc0202118:	67c60613          	addi	a2,a2,1660 # ffffffffc0206790 <etext+0xd60>
ffffffffc020211c:	11b00593          	li	a1,283
ffffffffc0202120:	00004517          	auipc	a0,0x4
ffffffffc0202124:	76050513          	addi	a0,a0,1888 # ffffffffc0206880 <etext+0xe50>
ffffffffc0202128:	e05a                	sd	s6,0(sp)
ffffffffc020212a:	b10fe0ef          	jal	ffffffffc020043a <__panic>
    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc020212e:	00004617          	auipc	a2,0x4
ffffffffc0202132:	66260613          	addi	a2,a2,1634 # ffffffffc0206790 <etext+0xd60>
ffffffffc0202136:	10e00593          	li	a1,270
ffffffffc020213a:	00004517          	auipc	a0,0x4
ffffffffc020213e:	74650513          	addi	a0,a0,1862 # ffffffffc0206880 <etext+0xe50>
ffffffffc0202142:	e05a                	sd	s6,0(sp)
ffffffffc0202144:	af6fe0ef          	jal	ffffffffc020043a <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202148:	86aa                	mv	a3,a0
ffffffffc020214a:	00004617          	auipc	a2,0x4
ffffffffc020214e:	64660613          	addi	a2,a2,1606 # ffffffffc0206790 <etext+0xd60>
ffffffffc0202152:	10a00593          	li	a1,266
ffffffffc0202156:	00004517          	auipc	a0,0x4
ffffffffc020215a:	72a50513          	addi	a0,a0,1834 # ffffffffc0206880 <etext+0xe50>
ffffffffc020215e:	adcfe0ef          	jal	ffffffffc020043a <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202162:	00004617          	auipc	a2,0x4
ffffffffc0202166:	62e60613          	addi	a2,a2,1582 # ffffffffc0206790 <etext+0xd60>
ffffffffc020216a:	11800593          	li	a1,280
ffffffffc020216e:	00004517          	auipc	a0,0x4
ffffffffc0202172:	71250513          	addi	a0,a0,1810 # ffffffffc0206880 <etext+0xe50>
ffffffffc0202176:	ac4fe0ef          	jal	ffffffffc020043a <__panic>

ffffffffc020217a <get_page>:
{
ffffffffc020217a:	1141                	addi	sp,sp,-16
ffffffffc020217c:	e022                	sd	s0,0(sp)
ffffffffc020217e:	8432                	mv	s0,a2
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202180:	4601                	li	a2,0
{
ffffffffc0202182:	e406                	sd	ra,8(sp)
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202184:	dc9ff0ef          	jal	ffffffffc0201f4c <get_pte>
    if (ptep_store != NULL)
ffffffffc0202188:	c011                	beqz	s0,ffffffffc020218c <get_page+0x12>
        *ptep_store = ptep;
ffffffffc020218a:	e008                	sd	a0,0(s0)
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc020218c:	c511                	beqz	a0,ffffffffc0202198 <get_page+0x1e>
ffffffffc020218e:	611c                	ld	a5,0(a0)
    return NULL;
ffffffffc0202190:	4501                	li	a0,0
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc0202192:	0017f713          	andi	a4,a5,1
ffffffffc0202196:	e709                	bnez	a4,ffffffffc02021a0 <get_page+0x26>
}
ffffffffc0202198:	60a2                	ld	ra,8(sp)
ffffffffc020219a:	6402                	ld	s0,0(sp)
ffffffffc020219c:	0141                	addi	sp,sp,16
ffffffffc020219e:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc02021a0:	078a                	slli	a5,a5,0x2
ffffffffc02021a2:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02021a4:	00099717          	auipc	a4,0x99
ffffffffc02021a8:	14473703          	ld	a4,324(a4) # ffffffffc029b2e8 <npage>
ffffffffc02021ac:	00e7ff63          	bgeu	a5,a4,ffffffffc02021ca <get_page+0x50>
ffffffffc02021b0:	60a2                	ld	ra,8(sp)
ffffffffc02021b2:	6402                	ld	s0,0(sp)
    return &pages[PPN(pa) - nbase];
ffffffffc02021b4:	fff80737          	lui	a4,0xfff80
ffffffffc02021b8:	97ba                	add	a5,a5,a4
ffffffffc02021ba:	00099517          	auipc	a0,0x99
ffffffffc02021be:	13653503          	ld	a0,310(a0) # ffffffffc029b2f0 <pages>
ffffffffc02021c2:	079a                	slli	a5,a5,0x6
ffffffffc02021c4:	953e                	add	a0,a0,a5
ffffffffc02021c6:	0141                	addi	sp,sp,16
ffffffffc02021c8:	8082                	ret
ffffffffc02021ca:	c93ff0ef          	jal	ffffffffc0201e5c <pa2page.part.0>

ffffffffc02021ce <unmap_range>:
{
ffffffffc02021ce:	715d                	addi	sp,sp,-80
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02021d0:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc02021d4:	e486                	sd	ra,72(sp)
ffffffffc02021d6:	e0a2                	sd	s0,64(sp)
ffffffffc02021d8:	fc26                	sd	s1,56(sp)
ffffffffc02021da:	f84a                	sd	s2,48(sp)
ffffffffc02021dc:	f44e                	sd	s3,40(sp)
ffffffffc02021de:	f052                	sd	s4,32(sp)
ffffffffc02021e0:	ec56                	sd	s5,24(sp)
ffffffffc02021e2:	e85a                	sd	s6,16(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02021e4:	17d2                	slli	a5,a5,0x34
ffffffffc02021e6:	e7f9                	bnez	a5,ffffffffc02022b4 <unmap_range+0xe6>
    assert(USER_ACCESS(start, end));
ffffffffc02021e8:	002007b7          	lui	a5,0x200
ffffffffc02021ec:	842e                	mv	s0,a1
ffffffffc02021ee:	0ef5e363          	bltu	a1,a5,ffffffffc02022d4 <unmap_range+0x106>
ffffffffc02021f2:	8932                	mv	s2,a2
ffffffffc02021f4:	0ec5f063          	bgeu	a1,a2,ffffffffc02022d4 <unmap_range+0x106>
ffffffffc02021f8:	4785                	li	a5,1
ffffffffc02021fa:	07fe                	slli	a5,a5,0x1f
ffffffffc02021fc:	0cc7ec63          	bltu	a5,a2,ffffffffc02022d4 <unmap_range+0x106>
ffffffffc0202200:	89aa                	mv	s3,a0
        start += PGSIZE;
ffffffffc0202202:	6a05                	lui	s4,0x1
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202204:	00200b37          	lui	s6,0x200
ffffffffc0202208:	ffe00ab7          	lui	s5,0xffe00
        pte_t *ptep = get_pte(pgdir, start, 0);
ffffffffc020220c:	4601                	li	a2,0
ffffffffc020220e:	85a2                	mv	a1,s0
ffffffffc0202210:	854e                	mv	a0,s3
ffffffffc0202212:	d3bff0ef          	jal	ffffffffc0201f4c <get_pte>
ffffffffc0202216:	84aa                	mv	s1,a0
        if (ptep == NULL)
ffffffffc0202218:	c125                	beqz	a0,ffffffffc0202278 <unmap_range+0xaa>
        if (*ptep != 0)
ffffffffc020221a:	611c                	ld	a5,0(a0)
ffffffffc020221c:	ef99                	bnez	a5,ffffffffc020223a <unmap_range+0x6c>
        start += PGSIZE;
ffffffffc020221e:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc0202220:	c019                	beqz	s0,ffffffffc0202226 <unmap_range+0x58>
ffffffffc0202222:	ff2465e3          	bltu	s0,s2,ffffffffc020220c <unmap_range+0x3e>
}
ffffffffc0202226:	60a6                	ld	ra,72(sp)
ffffffffc0202228:	6406                	ld	s0,64(sp)
ffffffffc020222a:	74e2                	ld	s1,56(sp)
ffffffffc020222c:	7942                	ld	s2,48(sp)
ffffffffc020222e:	79a2                	ld	s3,40(sp)
ffffffffc0202230:	7a02                	ld	s4,32(sp)
ffffffffc0202232:	6ae2                	ld	s5,24(sp)
ffffffffc0202234:	6b42                	ld	s6,16(sp)
ffffffffc0202236:	6161                	addi	sp,sp,80
ffffffffc0202238:	8082                	ret
    if (*ptep & PTE_V)
ffffffffc020223a:	0017f713          	andi	a4,a5,1
ffffffffc020223e:	d365                	beqz	a4,ffffffffc020221e <unmap_range+0x50>
    return pa2page(PTE_ADDR(pte));
ffffffffc0202240:	078a                	slli	a5,a5,0x2
ffffffffc0202242:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202244:	00099717          	auipc	a4,0x99
ffffffffc0202248:	0a473703          	ld	a4,164(a4) # ffffffffc029b2e8 <npage>
ffffffffc020224c:	0ae7f463          	bgeu	a5,a4,ffffffffc02022f4 <unmap_range+0x126>
    return &pages[PPN(pa) - nbase];
ffffffffc0202250:	fff80737          	lui	a4,0xfff80
ffffffffc0202254:	97ba                	add	a5,a5,a4
ffffffffc0202256:	079a                	slli	a5,a5,0x6
ffffffffc0202258:	00099517          	auipc	a0,0x99
ffffffffc020225c:	09853503          	ld	a0,152(a0) # ffffffffc029b2f0 <pages>
ffffffffc0202260:	953e                	add	a0,a0,a5
    page->ref -= 1;
ffffffffc0202262:	411c                	lw	a5,0(a0)
ffffffffc0202264:	fff7871b          	addiw	a4,a5,-1 # 1fffff <_binary_obj___user_exit_out_size+0x1f5ec7>
ffffffffc0202268:	c118                	sw	a4,0(a0)
        if (page_ref(page) == 0)
ffffffffc020226a:	cb19                	beqz	a4,ffffffffc0202280 <unmap_range+0xb2>
        *ptep = 0;
ffffffffc020226c:	0004b023          	sd	zero,0(s1)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202270:	12040073          	sfence.vma	s0
        start += PGSIZE;
ffffffffc0202274:	9452                	add	s0,s0,s4
ffffffffc0202276:	b76d                	j	ffffffffc0202220 <unmap_range+0x52>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202278:	945a                	add	s0,s0,s6
ffffffffc020227a:	01547433          	and	s0,s0,s5
            continue;
ffffffffc020227e:	b74d                	j	ffffffffc0202220 <unmap_range+0x52>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202280:	100027f3          	csrr	a5,sstatus
ffffffffc0202284:	8b89                	andi	a5,a5,2
ffffffffc0202286:	eb89                	bnez	a5,ffffffffc0202298 <unmap_range+0xca>
        pmm_manager->free_pages(base, n);
ffffffffc0202288:	00099797          	auipc	a5,0x99
ffffffffc020228c:	0407b783          	ld	a5,64(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0202290:	739c                	ld	a5,32(a5)
ffffffffc0202292:	4585                	li	a1,1
ffffffffc0202294:	9782                	jalr	a5
    if (flag)
ffffffffc0202296:	bfd9                	j	ffffffffc020226c <unmap_range+0x9e>
        intr_disable();
ffffffffc0202298:	e42a                	sd	a0,8(sp)
ffffffffc020229a:	e92fe0ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc020229e:	00099797          	auipc	a5,0x99
ffffffffc02022a2:	02a7b783          	ld	a5,42(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc02022a6:	739c                	ld	a5,32(a5)
ffffffffc02022a8:	6522                	ld	a0,8(sp)
ffffffffc02022aa:	4585                	li	a1,1
ffffffffc02022ac:	9782                	jalr	a5
        intr_enable();
ffffffffc02022ae:	e78fe0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc02022b2:	bf6d                	j	ffffffffc020226c <unmap_range+0x9e>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02022b4:	00004697          	auipc	a3,0x4
ffffffffc02022b8:	62468693          	addi	a3,a3,1572 # ffffffffc02068d8 <etext+0xea8>
ffffffffc02022bc:	00004617          	auipc	a2,0x4
ffffffffc02022c0:	12460613          	addi	a2,a2,292 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02022c4:	14100593          	li	a1,321
ffffffffc02022c8:	00004517          	auipc	a0,0x4
ffffffffc02022cc:	5b850513          	addi	a0,a0,1464 # ffffffffc0206880 <etext+0xe50>
ffffffffc02022d0:	96afe0ef          	jal	ffffffffc020043a <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc02022d4:	00004697          	auipc	a3,0x4
ffffffffc02022d8:	63468693          	addi	a3,a3,1588 # ffffffffc0206908 <etext+0xed8>
ffffffffc02022dc:	00004617          	auipc	a2,0x4
ffffffffc02022e0:	10460613          	addi	a2,a2,260 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02022e4:	14200593          	li	a1,322
ffffffffc02022e8:	00004517          	auipc	a0,0x4
ffffffffc02022ec:	59850513          	addi	a0,a0,1432 # ffffffffc0206880 <etext+0xe50>
ffffffffc02022f0:	94afe0ef          	jal	ffffffffc020043a <__panic>
ffffffffc02022f4:	b69ff0ef          	jal	ffffffffc0201e5c <pa2page.part.0>

ffffffffc02022f8 <exit_range>:
{
ffffffffc02022f8:	7175                	addi	sp,sp,-144
ffffffffc02022fa:	00c5e7b3          	or	a5,a1,a2
ffffffffc02022fe:	e506                	sd	ra,136(sp)
ffffffffc0202300:	e122                	sd	s0,128(sp)
ffffffffc0202302:	fca6                	sd	s1,120(sp)
ffffffffc0202304:	f8ca                	sd	s2,112(sp)
ffffffffc0202306:	f4ce                	sd	s3,104(sp)
ffffffffc0202308:	f0d2                	sd	s4,96(sp)
ffffffffc020230a:	ecd6                	sd	s5,88(sp)
ffffffffc020230c:	e8da                	sd	s6,80(sp)
ffffffffc020230e:	e4de                	sd	s7,72(sp)
ffffffffc0202310:	e0e2                	sd	s8,64(sp)
ffffffffc0202312:	fc66                	sd	s9,56(sp)
ffffffffc0202314:	f86a                	sd	s10,48(sp)
ffffffffc0202316:	f46e                	sd	s11,40(sp)
ffffffffc0202318:	17d2                	slli	a5,a5,0x34
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020231a:	20079063          	bnez	a5,ffffffffc020251a <exit_range+0x222>
    assert(USER_ACCESS(start, end));
ffffffffc020231e:	002007b7          	lui	a5,0x200
ffffffffc0202322:	24f5e763          	bltu	a1,a5,ffffffffc0202570 <exit_range+0x278>
ffffffffc0202326:	8ab2                	mv	s5,a2
ffffffffc0202328:	24c5f463          	bgeu	a1,a2,ffffffffc0202570 <exit_range+0x278>
ffffffffc020232c:	4785                	li	a5,1
ffffffffc020232e:	07fe                	slli	a5,a5,0x1f
ffffffffc0202330:	24c7e063          	bltu	a5,a2,ffffffffc0202570 <exit_range+0x278>
    d1start = ROUNDDOWN(start, PDSIZE);
ffffffffc0202334:	c0000a37          	lui	s4,0xc0000
    d0start = ROUNDDOWN(start, PTSIZE);
ffffffffc0202338:	ffe007b7          	lui	a5,0xffe00
ffffffffc020233c:	8c2a                	mv	s8,a0
    d1start = ROUNDDOWN(start, PDSIZE);
ffffffffc020233e:	0145fa33          	and	s4,a1,s4
    d0start = ROUNDDOWN(start, PTSIZE);
ffffffffc0202342:	00f5f433          	and	s0,a1,a5
    if (PPN(pa) >= npage)
ffffffffc0202346:	00099c97          	auipc	s9,0x99
ffffffffc020234a:	fa2c8c93          	addi	s9,s9,-94 # ffffffffc029b2e8 <npage>
    return KADDR(page2pa(page));
ffffffffc020234e:	00099d17          	auipc	s10,0x99
ffffffffc0202352:	f92d0d13          	addi	s10,s10,-110 # ffffffffc029b2e0 <va_pa_offset>
    return &pages[PPN(pa) - nbase];
ffffffffc0202356:	00099d97          	auipc	s11,0x99
ffffffffc020235a:	f9ad8d93          	addi	s11,s11,-102 # ffffffffc029b2f0 <pages>
                d0start += PTSIZE;
ffffffffc020235e:	00200bb7          	lui	s7,0x200
            while (entry < NPDEENTRY && !(pd0[entry] & PTE_V))
ffffffffc0202362:	20000b13          	li	s6,512
ffffffffc0202366:	a821                	j	ffffffffc020237e <exit_range+0x86>
        d1start += PDSIZE;
ffffffffc0202368:	400007b7          	lui	a5,0x40000
ffffffffc020236c:	97d2                	add	a5,a5,s4
    } while (d1start != 0 && d1start < end);
ffffffffc020236e:	12078a63          	beqz	a5,ffffffffc02024a2 <exit_range+0x1aa>
        d1start += PDSIZE;
ffffffffc0202372:	40000a37          	lui	s4,0x40000
        d0start = d1start;
ffffffffc0202376:	40000437          	lui	s0,0x40000
    } while (d1start != 0 && d1start < end);
ffffffffc020237a:	1357f463          	bgeu	a5,s5,ffffffffc02024a2 <exit_range+0x1aa>
        pde1 = pgdir[PDX1(d1start)];
ffffffffc020237e:	01ea5993          	srli	s3,s4,0x1e
ffffffffc0202382:	1ff9f993          	andi	s3,s3,511
ffffffffc0202386:	098e                	slli	s3,s3,0x3
ffffffffc0202388:	99e2                	add	s3,s3,s8
ffffffffc020238a:	0009b703          	ld	a4,0(s3)
        if (pde1 & PTE_V)
ffffffffc020238e:	00177793          	andi	a5,a4,1
ffffffffc0202392:	dbf9                	beqz	a5,ffffffffc0202368 <exit_range+0x70>
    if (PPN(pa) >= npage)
ffffffffc0202394:	000cb603          	ld	a2,0(s9)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202398:	070a                	slli	a4,a4,0x2
ffffffffc020239a:	8331                	srli	a4,a4,0xc
    if (PPN(pa) >= npage)
ffffffffc020239c:	1cc77863          	bgeu	a4,a2,ffffffffc020256c <exit_range+0x274>
    return &pages[PPN(pa) - nbase];
ffffffffc02023a0:	fff80837          	lui	a6,0xfff80
ffffffffc02023a4:	983a                	add	a6,a6,a4
    return page - pages + nbase;
ffffffffc02023a6:	000807b7          	lui	a5,0x80
ffffffffc02023aa:	97c2                	add	a5,a5,a6
    return page2ppn(page) << PGSHIFT;
ffffffffc02023ac:	00c79913          	slli	s2,a5,0xc
    return &pages[PPN(pa) - nbase];
ffffffffc02023b0:	081a                	slli	a6,a6,0x6
    return KADDR(page2pa(page));
ffffffffc02023b2:	1ac7f063          	bgeu	a5,a2,ffffffffc0202552 <exit_range+0x25a>
ffffffffc02023b6:	000d3783          	ld	a5,0(s10)
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc02023ba:	40000637          	lui	a2,0x40000
    return &pages[PPN(pa) - nbase];
ffffffffc02023be:	fff80337          	lui	t1,0xfff80
    return KADDR(page2pa(page));
ffffffffc02023c2:	993e                	add	s2,s2,a5
    return page - pages + nbase;
ffffffffc02023c4:	00080e37          	lui	t3,0x80
ffffffffc02023c8:	6885                	lui	a7,0x1
ffffffffc02023ca:	9652                	add	a2,a2,s4
ffffffffc02023cc:	a039                	j	ffffffffc02023da <exit_range+0xe2>
                d0start += PTSIZE;
ffffffffc02023ce:	945e                	add	s0,s0,s7
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc02023d0:	c451                	beqz	s0,ffffffffc020245c <exit_range+0x164>
ffffffffc02023d2:	0ec47763          	bgeu	s0,a2,ffffffffc02024c0 <exit_range+0x1c8>
ffffffffc02023d6:	0f547563          	bgeu	s0,s5,ffffffffc02024c0 <exit_range+0x1c8>
                pde0 = pd0[PDX0(d0start)];
ffffffffc02023da:	01545493          	srli	s1,s0,0x15
ffffffffc02023de:	1ff4f493          	andi	s1,s1,511
ffffffffc02023e2:	048e                	slli	s1,s1,0x3
ffffffffc02023e4:	94ca                	add	s1,s1,s2
ffffffffc02023e6:	609c                	ld	a5,0(s1)
                if (pde0 & PTE_V)
ffffffffc02023e8:	0017f693          	andi	a3,a5,1
ffffffffc02023ec:	d2ed                	beqz	a3,ffffffffc02023ce <exit_range+0xd6>
    if (PPN(pa) >= npage)
ffffffffc02023ee:	000cbe83          	ld	t4,0(s9)
    return pa2page(PDE_ADDR(pde));
ffffffffc02023f2:	078a                	slli	a5,a5,0x2
ffffffffc02023f4:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02023f6:	17d7fb63          	bgeu	a5,t4,ffffffffc020256c <exit_range+0x274>
    return &pages[PPN(pa) - nbase];
ffffffffc02023fa:	979a                	add	a5,a5,t1
    return page - pages + nbase;
ffffffffc02023fc:	01c78f33          	add	t5,a5,t3
    return &pages[PPN(pa) - nbase];
ffffffffc0202400:	000db503          	ld	a0,0(s11)
ffffffffc0202404:	00679593          	slli	a1,a5,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc0202408:	00cf1693          	slli	a3,t5,0xc
    return KADDR(page2pa(page));
ffffffffc020240c:	13df7763          	bgeu	t5,t4,ffffffffc020253a <exit_range+0x242>
ffffffffc0202410:	000d3783          	ld	a5,0(s10)
ffffffffc0202414:	96be                	add	a3,a3,a5
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc0202416:	01168eb3          	add	t4,a3,a7
                        if (pt[i] & PTE_V)
ffffffffc020241a:	629c                	ld	a5,0(a3)
ffffffffc020241c:	8b85                	andi	a5,a5,1
ffffffffc020241e:	fbc5                	bnez	a5,ffffffffc02023ce <exit_range+0xd6>
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc0202420:	06a1                	addi	a3,a3,8
ffffffffc0202422:	fede9ce3          	bne	t4,a3,ffffffffc020241a <exit_range+0x122>
    return &pages[PPN(pa) - nbase];
ffffffffc0202426:	952e                	add	a0,a0,a1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202428:	100027f3          	csrr	a5,sstatus
ffffffffc020242c:	8b89                	andi	a5,a5,2
ffffffffc020242e:	ebd9                	bnez	a5,ffffffffc02024c4 <exit_range+0x1cc>
        pmm_manager->free_pages(base, n);
ffffffffc0202430:	00099797          	auipc	a5,0x99
ffffffffc0202434:	e987b783          	ld	a5,-360(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0202438:	739c                	ld	a5,32(a5)
ffffffffc020243a:	4585                	li	a1,1
ffffffffc020243c:	e832                	sd	a2,16(sp)
ffffffffc020243e:	e43a                	sd	a4,8(sp)
ffffffffc0202440:	e042                	sd	a6,0(sp)
ffffffffc0202442:	9782                	jalr	a5
    if (flag)
ffffffffc0202444:	6802                	ld	a6,0(sp)
ffffffffc0202446:	6722                	ld	a4,8(sp)
ffffffffc0202448:	6642                	ld	a2,16(sp)
                        pd0[PDX0(d0start)] = 0;
ffffffffc020244a:	fff80337          	lui	t1,0xfff80
ffffffffc020244e:	00080e37          	lui	t3,0x80
ffffffffc0202452:	6885                	lui	a7,0x1
ffffffffc0202454:	0004b023          	sd	zero,0(s1)
                d0start += PTSIZE;
ffffffffc0202458:	945e                	add	s0,s0,s7
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc020245a:	fc25                	bnez	s0,ffffffffc02023d2 <exit_range+0xda>
            while (entry < NPDEENTRY && !(pd0[entry] & PTE_V))
ffffffffc020245c:	00093783          	ld	a5,0(s2) # 1000 <_binary_obj___user_softint_out_size-0x7bc0>
ffffffffc0202460:	8b85                	andi	a5,a5,1
ffffffffc0202462:	f399                	bnez	a5,ffffffffc0202368 <exit_range+0x70>
                entry++;
ffffffffc0202464:	0405                	addi	s0,s0,1 # 40000001 <_binary_obj___user_exit_out_size+0x3fff5ec9>
            while (entry < NPDEENTRY && !(pd0[entry] & PTE_V))
ffffffffc0202466:	0921                	addi	s2,s2,8
ffffffffc0202468:	ff641ae3          	bne	s0,s6,ffffffffc020245c <exit_range+0x164>
    if (PPN(pa) >= npage)
ffffffffc020246c:	000cb783          	ld	a5,0(s9)
ffffffffc0202470:	0ef77e63          	bgeu	a4,a5,ffffffffc020256c <exit_range+0x274>
    return &pages[PPN(pa) - nbase];
ffffffffc0202474:	00099517          	auipc	a0,0x99
ffffffffc0202478:	e7c53503          	ld	a0,-388(a0) # ffffffffc029b2f0 <pages>
ffffffffc020247c:	9542                	add	a0,a0,a6
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020247e:	100027f3          	csrr	a5,sstatus
ffffffffc0202482:	8b89                	andi	a5,a5,2
ffffffffc0202484:	ebbd                	bnez	a5,ffffffffc02024fa <exit_range+0x202>
        pmm_manager->free_pages(base, n);
ffffffffc0202486:	00099797          	auipc	a5,0x99
ffffffffc020248a:	e427b783          	ld	a5,-446(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc020248e:	739c                	ld	a5,32(a5)
ffffffffc0202490:	4585                	li	a1,1
ffffffffc0202492:	9782                	jalr	a5
                pgdir[PDX1(d1start)] = 0;
ffffffffc0202494:	0009b023          	sd	zero,0(s3)
        d1start += PDSIZE;
ffffffffc0202498:	400007b7          	lui	a5,0x40000
ffffffffc020249c:	97d2                	add	a5,a5,s4
    } while (d1start != 0 && d1start < end);
ffffffffc020249e:	ec079ae3          	bnez	a5,ffffffffc0202372 <exit_range+0x7a>
}
ffffffffc02024a2:	60aa                	ld	ra,136(sp)
ffffffffc02024a4:	640a                	ld	s0,128(sp)
ffffffffc02024a6:	74e6                	ld	s1,120(sp)
ffffffffc02024a8:	7946                	ld	s2,112(sp)
ffffffffc02024aa:	79a6                	ld	s3,104(sp)
ffffffffc02024ac:	7a06                	ld	s4,96(sp)
ffffffffc02024ae:	6ae6                	ld	s5,88(sp)
ffffffffc02024b0:	6b46                	ld	s6,80(sp)
ffffffffc02024b2:	6ba6                	ld	s7,72(sp)
ffffffffc02024b4:	6c06                	ld	s8,64(sp)
ffffffffc02024b6:	7ce2                	ld	s9,56(sp)
ffffffffc02024b8:	7d42                	ld	s10,48(sp)
ffffffffc02024ba:	7da2                	ld	s11,40(sp)
ffffffffc02024bc:	6149                	addi	sp,sp,144
ffffffffc02024be:	8082                	ret
ffffffffc02024c0:	4401                	li	s0,0
ffffffffc02024c2:	bf69                	j	ffffffffc020245c <exit_range+0x164>
        intr_disable();
ffffffffc02024c4:	ec32                	sd	a2,24(sp)
ffffffffc02024c6:	e83a                	sd	a4,16(sp)
ffffffffc02024c8:	e042                	sd	a6,0(sp)
ffffffffc02024ca:	e42a                	sd	a0,8(sp)
ffffffffc02024cc:	c60fe0ef          	jal	ffffffffc020092c <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02024d0:	00099797          	auipc	a5,0x99
ffffffffc02024d4:	df87b783          	ld	a5,-520(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc02024d8:	739c                	ld	a5,32(a5)
ffffffffc02024da:	6522                	ld	a0,8(sp)
ffffffffc02024dc:	4585                	li	a1,1
ffffffffc02024de:	9782                	jalr	a5
        intr_enable();
ffffffffc02024e0:	c46fe0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc02024e4:	6662                	ld	a2,24(sp)
ffffffffc02024e6:	6742                	ld	a4,16(sp)
ffffffffc02024e8:	6802                	ld	a6,0(sp)
ffffffffc02024ea:	6885                	lui	a7,0x1
ffffffffc02024ec:	00080e37          	lui	t3,0x80
ffffffffc02024f0:	fff80337          	lui	t1,0xfff80
                        pd0[PDX0(d0start)] = 0;
ffffffffc02024f4:	0004b023          	sd	zero,0(s1)
ffffffffc02024f8:	b785                	j	ffffffffc0202458 <exit_range+0x160>
        intr_disable();
ffffffffc02024fa:	e02a                	sd	a0,0(sp)
ffffffffc02024fc:	c30fe0ef          	jal	ffffffffc020092c <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202500:	00099797          	auipc	a5,0x99
ffffffffc0202504:	dc87b783          	ld	a5,-568(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0202508:	739c                	ld	a5,32(a5)
ffffffffc020250a:	6502                	ld	a0,0(sp)
ffffffffc020250c:	4585                	li	a1,1
ffffffffc020250e:	9782                	jalr	a5
        intr_enable();
ffffffffc0202510:	c16fe0ef          	jal	ffffffffc0200926 <intr_enable>
                pgdir[PDX1(d1start)] = 0;
ffffffffc0202514:	0009b023          	sd	zero,0(s3)
ffffffffc0202518:	b741                	j	ffffffffc0202498 <exit_range+0x1a0>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020251a:	00004697          	auipc	a3,0x4
ffffffffc020251e:	3be68693          	addi	a3,a3,958 # ffffffffc02068d8 <etext+0xea8>
ffffffffc0202522:	00004617          	auipc	a2,0x4
ffffffffc0202526:	ebe60613          	addi	a2,a2,-322 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020252a:	15600593          	li	a1,342
ffffffffc020252e:	00004517          	auipc	a0,0x4
ffffffffc0202532:	35250513          	addi	a0,a0,850 # ffffffffc0206880 <etext+0xe50>
ffffffffc0202536:	f05fd0ef          	jal	ffffffffc020043a <__panic>
    return KADDR(page2pa(page));
ffffffffc020253a:	00004617          	auipc	a2,0x4
ffffffffc020253e:	25660613          	addi	a2,a2,598 # ffffffffc0206790 <etext+0xd60>
ffffffffc0202542:	07100593          	li	a1,113
ffffffffc0202546:	00004517          	auipc	a0,0x4
ffffffffc020254a:	27250513          	addi	a0,a0,626 # ffffffffc02067b8 <etext+0xd88>
ffffffffc020254e:	eedfd0ef          	jal	ffffffffc020043a <__panic>
ffffffffc0202552:	86ca                	mv	a3,s2
ffffffffc0202554:	00004617          	auipc	a2,0x4
ffffffffc0202558:	23c60613          	addi	a2,a2,572 # ffffffffc0206790 <etext+0xd60>
ffffffffc020255c:	07100593          	li	a1,113
ffffffffc0202560:	00004517          	auipc	a0,0x4
ffffffffc0202564:	25850513          	addi	a0,a0,600 # ffffffffc02067b8 <etext+0xd88>
ffffffffc0202568:	ed3fd0ef          	jal	ffffffffc020043a <__panic>
ffffffffc020256c:	8f1ff0ef          	jal	ffffffffc0201e5c <pa2page.part.0>
    assert(USER_ACCESS(start, end));
ffffffffc0202570:	00004697          	auipc	a3,0x4
ffffffffc0202574:	39868693          	addi	a3,a3,920 # ffffffffc0206908 <etext+0xed8>
ffffffffc0202578:	00004617          	auipc	a2,0x4
ffffffffc020257c:	e6860613          	addi	a2,a2,-408 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0202580:	15700593          	li	a1,343
ffffffffc0202584:	00004517          	auipc	a0,0x4
ffffffffc0202588:	2fc50513          	addi	a0,a0,764 # ffffffffc0206880 <etext+0xe50>
ffffffffc020258c:	eaffd0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0202590 <page_insert>:
    pde_t *root_entry = &pgdir[PDX1(la)];
ffffffffc0202590:	01e65793          	srli	a5,a2,0x1e
{
ffffffffc0202594:	7179                	addi	sp,sp,-48
    pde_t *root_entry = &pgdir[PDX1(la)];
ffffffffc0202596:	1ff7f793          	andi	a5,a5,511
{
ffffffffc020259a:	e44e                	sd	s3,8(sp)
    pde_t *root_entry = &pgdir[PDX1(la)];
ffffffffc020259c:	078e                	slli	a5,a5,0x3
{
ffffffffc020259e:	89b2                	mv	s3,a2
ffffffffc02025a0:	f022                	sd	s0,32(sp)
ffffffffc02025a2:	e84a                	sd	s2,16(sp)
    pde_t *root_entry = &pgdir[PDX1(la)];
ffffffffc02025a4:	00f50433          	add	s0,a0,a5
{
ffffffffc02025a8:	892e                	mv	s2,a1
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc02025aa:	4605                	li	a2,1
ffffffffc02025ac:	85ce                	mv	a1,s3
{
ffffffffc02025ae:	ec26                	sd	s1,24(sp)
ffffffffc02025b0:	e052                	sd	s4,0(sp)
ffffffffc02025b2:	f406                	sd	ra,40(sp)
    pde_t original_entry = *root_entry;
ffffffffc02025b4:	00043a03          	ld	s4,0(s0)
{
ffffffffc02025b8:	84b6                	mv	s1,a3
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc02025ba:	993ff0ef          	jal	ffffffffc0201f4c <get_pte>
    if (ptep == NULL)
ffffffffc02025be:	cd4d                	beqz	a0,ffffffffc0202678 <page_insert+0xe8>
    struct Page *old = (*ptep & PTE_V) ? pte2page(*ptep) : NULL;
ffffffffc02025c0:	611c                	ld	a5,0(a0)
ffffffffc02025c2:	0017f713          	andi	a4,a5,1
ffffffffc02025c6:	ef21                	bnez	a4,ffffffffc020261e <page_insert+0x8e>
    return &pages[PPN(pa) - nbase];
ffffffffc02025c8:	00099797          	auipc	a5,0x99
ffffffffc02025cc:	d287b783          	ld	a5,-728(a5) # ffffffffc029b2f0 <pages>
ffffffffc02025d0:	4401                	li	s0,0
    if (old != page)
ffffffffc02025d2:	01240763          	beq	s0,s2,ffffffffc02025e0 <page_insert+0x50>
    page->ref += 1;
ffffffffc02025d6:	00092703          	lw	a4,0(s2)
ffffffffc02025da:	2705                	addiw	a4,a4,1 # fffffffffff80001 <end+0x3fce4ce9>
ffffffffc02025dc:	00e92023          	sw	a4,0(s2)
    return page - pages + nbase;
ffffffffc02025e0:	40f907b3          	sub	a5,s2,a5
ffffffffc02025e4:	4067d693          	srai	a3,a5,0x6
ffffffffc02025e8:	000807b7          	lui	a5,0x80
ffffffffc02025ec:	96be                	add	a3,a3,a5
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc02025ee:	06aa                	slli	a3,a3,0xa
ffffffffc02025f0:	8ec5                	or	a3,a3,s1
ffffffffc02025f2:	0016e693          	ori	a3,a3,1
    *ptep = pte_create(page2ppn(page), perm);
ffffffffc02025f6:	e114                	sd	a3,0(a0)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc02025f8:	12098073          	sfence.vma	s3
    if (old != NULL && old != page && page_ref_dec(old) == 0)
ffffffffc02025fc:	c801                	beqz	s0,ffffffffc020260c <page_insert+0x7c>
ffffffffc02025fe:	01240763          	beq	s0,s2,ffffffffc020260c <page_insert+0x7c>
    page->ref -= 1;
ffffffffc0202602:	401c                	lw	a5,0(s0)
ffffffffc0202604:	fff7871b          	addiw	a4,a5,-1 # 7ffff <_binary_obj___user_exit_out_size+0x75ec7>
ffffffffc0202608:	c018                	sw	a4,0(s0)
ffffffffc020260a:	cf0d                	beqz	a4,ffffffffc0202644 <page_insert+0xb4>
    return 0;
ffffffffc020260c:	4501                	li	a0,0
}
ffffffffc020260e:	70a2                	ld	ra,40(sp)
ffffffffc0202610:	7402                	ld	s0,32(sp)
ffffffffc0202612:	64e2                	ld	s1,24(sp)
ffffffffc0202614:	6942                	ld	s2,16(sp)
ffffffffc0202616:	69a2                	ld	s3,8(sp)
ffffffffc0202618:	6a02                	ld	s4,0(sp)
ffffffffc020261a:	6145                	addi	sp,sp,48
ffffffffc020261c:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc020261e:	078a                	slli	a5,a5,0x2
ffffffffc0202620:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202622:	00099717          	auipc	a4,0x99
ffffffffc0202626:	cc673703          	ld	a4,-826(a4) # ffffffffc029b2e8 <npage>
ffffffffc020262a:	08e7fc63          	bgeu	a5,a4,ffffffffc02026c2 <page_insert+0x132>
    return &pages[PPN(pa) - nbase];
ffffffffc020262e:	fff80737          	lui	a4,0xfff80
ffffffffc0202632:	00e78433          	add	s0,a5,a4
ffffffffc0202636:	041a                	slli	s0,s0,0x6
ffffffffc0202638:	00099797          	auipc	a5,0x99
ffffffffc020263c:	cb87b783          	ld	a5,-840(a5) # ffffffffc029b2f0 <pages>
ffffffffc0202640:	943e                	add	s0,s0,a5
ffffffffc0202642:	bf41                	j	ffffffffc02025d2 <page_insert+0x42>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202644:	100027f3          	csrr	a5,sstatus
ffffffffc0202648:	8b89                	andi	a5,a5,2
ffffffffc020264a:	eb91                	bnez	a5,ffffffffc020265e <page_insert+0xce>
        pmm_manager->free_pages(base, n);
ffffffffc020264c:	00099797          	auipc	a5,0x99
ffffffffc0202650:	c7c7b783          	ld	a5,-900(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0202654:	739c                	ld	a5,32(a5)
ffffffffc0202656:	4585                	li	a1,1
ffffffffc0202658:	8522                	mv	a0,s0
ffffffffc020265a:	9782                	jalr	a5
    if (flag)
ffffffffc020265c:	bf45                	j	ffffffffc020260c <page_insert+0x7c>
        intr_disable();
ffffffffc020265e:	acefe0ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc0202662:	00099797          	auipc	a5,0x99
ffffffffc0202666:	c667b783          	ld	a5,-922(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc020266a:	739c                	ld	a5,32(a5)
ffffffffc020266c:	4585                	li	a1,1
ffffffffc020266e:	8522                	mv	a0,s0
ffffffffc0202670:	9782                	jalr	a5
        intr_enable();
ffffffffc0202672:	ab4fe0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc0202676:	bf59                	j	ffffffffc020260c <page_insert+0x7c>
        if (!(original_entry & PTE_V) && (*root_entry & PTE_V))
ffffffffc0202678:	001a7793          	andi	a5,s4,1
ffffffffc020267c:	e789                	bnez	a5,ffffffffc0202686 <page_insert+0xf6>
ffffffffc020267e:	601c                	ld	a5,0(s0)
ffffffffc0202680:	0017f713          	andi	a4,a5,1
ffffffffc0202684:	e319                	bnez	a4,ffffffffc020268a <page_insert+0xfa>
        return -E_NO_MEM;
ffffffffc0202686:	5571                	li	a0,-4
ffffffffc0202688:	b759                	j	ffffffffc020260e <page_insert+0x7e>
    return pa2page(PDE_ADDR(pde));
ffffffffc020268a:	078a                	slli	a5,a5,0x2
ffffffffc020268c:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020268e:	00099717          	auipc	a4,0x99
ffffffffc0202692:	c5a73703          	ld	a4,-934(a4) # ffffffffc029b2e8 <npage>
ffffffffc0202696:	02e7f663          	bgeu	a5,a4,ffffffffc02026c2 <page_insert+0x132>
    return &pages[PPN(pa) - nbase];
ffffffffc020269a:	fff80737          	lui	a4,0xfff80
ffffffffc020269e:	97ba                	add	a5,a5,a4
ffffffffc02026a0:	00099517          	auipc	a0,0x99
ffffffffc02026a4:	c5053503          	ld	a0,-944(a0) # ffffffffc029b2f0 <pages>
ffffffffc02026a8:	079a                	slli	a5,a5,0x6
ffffffffc02026aa:	953e                	add	a0,a0,a5
            *root_entry = original_entry;
ffffffffc02026ac:	01443023          	sd	s4,0(s0)
    asm volatile("sfence.vma");
ffffffffc02026b0:	12000073          	sfence.vma
            free_page(table);
ffffffffc02026b4:	4585                	li	a1,1
    page->ref = val;
ffffffffc02026b6:	00052023          	sw	zero,0(a0)
ffffffffc02026ba:	819ff0ef          	jal	ffffffffc0201ed2 <free_pages>
        return -E_NO_MEM;
ffffffffc02026be:	5571                	li	a0,-4
ffffffffc02026c0:	b7b9                	j	ffffffffc020260e <page_insert+0x7e>
ffffffffc02026c2:	f9aff0ef          	jal	ffffffffc0201e5c <pa2page.part.0>

ffffffffc02026c6 <copy_range>:
{
ffffffffc02026c6:	7119                	addi	sp,sp,-128
ffffffffc02026c8:	f06a                	sd	s10,32(sp)
ffffffffc02026ca:	8d32                	mv	s10,a2
    assert(PGOFF(start) == 0 && PGOFF(end) == 0);
ffffffffc02026cc:	8e55                	or	a2,a2,a3
{
ffffffffc02026ce:	e8d2                	sd	s4,80(sp)
ffffffffc02026d0:	fc86                	sd	ra,120(sp)
ffffffffc02026d2:	8a3a                	mv	s4,a4
ffffffffc02026d4:	f8a2                	sd	s0,112(sp)
ffffffffc02026d6:	f4a6                	sd	s1,104(sp)
ffffffffc02026d8:	f0ca                	sd	s2,96(sp)
ffffffffc02026da:	ecce                	sd	s3,88(sp)
ffffffffc02026dc:	e4d6                	sd	s5,72(sp)
ffffffffc02026de:	e0da                	sd	s6,64(sp)
ffffffffc02026e0:	fc5e                	sd	s7,56(sp)
ffffffffc02026e2:	f862                	sd	s8,48(sp)
ffffffffc02026e4:	f466                	sd	s9,40(sp)
ffffffffc02026e6:	ec6e                	sd	s11,24(sp)
ffffffffc02026e8:	e42a                	sd	a0,8(sp)
    assert(PGOFF(start) == 0 && PGOFF(end) == 0);
ffffffffc02026ea:	03461713          	slli	a4,a2,0x34
ffffffffc02026ee:	1e071363          	bnez	a4,ffffffffc02028d4 <copy_range+0x20e>
    assert(USER_ACCESS(start, end));
ffffffffc02026f2:	00200737          	lui	a4,0x200
ffffffffc02026f6:	18ed6563          	bltu	s10,a4,ffffffffc0202880 <copy_range+0x1ba>
ffffffffc02026fa:	18dd7363          	bgeu	s10,a3,ffffffffc0202880 <copy_range+0x1ba>
ffffffffc02026fe:	4705                	li	a4,1
ffffffffc0202700:	077e                	slli	a4,a4,0x1f
ffffffffc0202702:	16d76f63          	bltu	a4,a3,ffffffffc0202880 <copy_range+0x1ba>
ffffffffc0202706:	fff68413          	addi	s0,a3,-1
ffffffffc020270a:	777d                	lui	a4,0xfffff
ffffffffc020270c:	41a40433          	sub	s0,s0,s10
ffffffffc0202710:	8c79                	and	s0,s0,a4
ffffffffc0202712:	6705                	lui	a4,0x1
ffffffffc0202714:	976a                	add	a4,a4,s10
    return KADDR(page2pa(page));
ffffffffc0202716:	5b7d                	li	s6,-1
ffffffffc0202718:	84ae                	mv	s1,a1
ffffffffc020271a:	943a                	add	s0,s0,a4
    if (PPN(pa) >= npage)
ffffffffc020271c:	00099997          	auipc	s3,0x99
ffffffffc0202720:	bcc98993          	addi	s3,s3,-1076 # ffffffffc029b2e8 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc0202724:	00099917          	auipc	s2,0x99
ffffffffc0202728:	bcc90913          	addi	s2,s2,-1076 # ffffffffc029b2f0 <pages>
ffffffffc020272c:	fff80bb7          	lui	s7,0xfff80
    return KADDR(page2pa(page));
ffffffffc0202730:	00cb5b13          	srli	s6,s6,0xc
        page = pmm_manager->alloc_pages(n);
ffffffffc0202734:	00099c97          	auipc	s9,0x99
ffffffffc0202738:	b94c8c93          	addi	s9,s9,-1132 # ffffffffc029b2c8 <pmm_manager>
        pte_t *ptep = get_pte(from, addr, 0);
ffffffffc020273c:	4601                	li	a2,0
ffffffffc020273e:	85ea                	mv	a1,s10
ffffffffc0202740:	8526                	mv	a0,s1
ffffffffc0202742:	80bff0ef          	jal	ffffffffc0201f4c <get_pte>
        if (ptep == NULL || !(*ptep & PTE_V))
ffffffffc0202746:	cd59                	beqz	a0,ffffffffc02027e4 <copy_range+0x11e>
ffffffffc0202748:	6114                	ld	a3,0(a0)
ffffffffc020274a:	0016f713          	andi	a4,a3,1
ffffffffc020274e:	cb59                	beqz	a4,ffffffffc02027e4 <copy_range+0x11e>
    if (PPN(pa) >= npage)
ffffffffc0202750:	0009b603          	ld	a2,0(s3)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202754:	00269713          	slli	a4,a3,0x2
ffffffffc0202758:	8331                	srli	a4,a4,0xc
    if (PPN(pa) >= npage)
ffffffffc020275a:	10c77763          	bgeu	a4,a2,ffffffffc0202868 <copy_range+0x1a2>
    return &pages[PPN(pa) - nbase];
ffffffffc020275e:	00093d83          	ld	s11,0(s2)
ffffffffc0202762:	975e                	add	a4,a4,s7
ffffffffc0202764:	071a                	slli	a4,a4,0x6
ffffffffc0202766:	9dba                	add	s11,s11,a4
        uint32_t perm = *ptep & PTE_USER;
ffffffffc0202768:	01f6fa93          	andi	s5,a3,31
        if (!share)
ffffffffc020276c:	060a1463          	bnez	s4,ffffffffc02027d4 <copy_range+0x10e>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202770:	10002773          	csrr	a4,sstatus
ffffffffc0202774:	8b09                	andi	a4,a4,2
ffffffffc0202776:	ef41                	bnez	a4,ffffffffc020280e <copy_range+0x148>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202778:	000cb703          	ld	a4,0(s9)
ffffffffc020277c:	4505                	li	a0,1
ffffffffc020277e:	6f18                	ld	a4,24(a4)
ffffffffc0202780:	9702                	jalr	a4
ffffffffc0202782:	8c2a                	mv	s8,a0
            if (dst == NULL)
ffffffffc0202784:	0a0c0163          	beqz	s8,ffffffffc0202826 <copy_range+0x160>
    return page - pages + nbase;
ffffffffc0202788:	00093703          	ld	a4,0(s2)
ffffffffc020278c:	000807b7          	lui	a5,0x80
    return KADDR(page2pa(page));
ffffffffc0202790:	0009b883          	ld	a7,0(s3)
    return page - pages + nbase;
ffffffffc0202794:	40ec0633          	sub	a2,s8,a4
ffffffffc0202798:	8619                	srai	a2,a2,0x6
ffffffffc020279a:	963e                	add	a2,a2,a5
    return KADDR(page2pa(page));
ffffffffc020279c:	016675b3          	and	a1,a2,s6
    return page2ppn(page) << PGSHIFT;
ffffffffc02027a0:	0632                	slli	a2,a2,0xc
    return KADDR(page2pa(page));
ffffffffc02027a2:	1115fc63          	bgeu	a1,a7,ffffffffc02028ba <copy_range+0x1f4>
ffffffffc02027a6:	00099797          	auipc	a5,0x99
ffffffffc02027aa:	b3a78793          	addi	a5,a5,-1222 # ffffffffc029b2e0 <va_pa_offset>
    return page - pages + nbase;
ffffffffc02027ae:	40ed8733          	sub	a4,s11,a4
    return KADDR(page2pa(page));
ffffffffc02027b2:	638c                	ld	a1,0(a5)
    return page - pages + nbase;
ffffffffc02027b4:	8719                	srai	a4,a4,0x6
ffffffffc02027b6:	000807b7          	lui	a5,0x80
ffffffffc02027ba:	973e                	add	a4,a4,a5
    return KADDR(page2pa(page));
ffffffffc02027bc:	01677333          	and	t1,a4,s6
ffffffffc02027c0:	00b60533          	add	a0,a2,a1
    return page2ppn(page) << PGSHIFT;
ffffffffc02027c4:	0732                	slli	a4,a4,0xc
    return KADDR(page2pa(page));
ffffffffc02027c6:	0d137d63          	bgeu	t1,a7,ffffffffc02028a0 <copy_range+0x1da>
            memcpy(page2kva(dst), page2kva(src), PGSIZE);
ffffffffc02027ca:	6605                	lui	a2,0x1
ffffffffc02027cc:	95ba                	add	a1,a1,a4
ffffffffc02027ce:	24a030ef          	jal	ffffffffc0205a18 <memcpy>
            dst = alloc_page();
ffffffffc02027d2:	8de2                	mv	s11,s8
        int ret = page_insert(to, dst, addr, perm);
ffffffffc02027d4:	6522                	ld	a0,8(sp)
ffffffffc02027d6:	86d6                	mv	a3,s5
ffffffffc02027d8:	866a                	mv	a2,s10
ffffffffc02027da:	85ee                	mv	a1,s11
ffffffffc02027dc:	db5ff0ef          	jal	ffffffffc0202590 <page_insert>
ffffffffc02027e0:	872a                	mv	a4,a0
        if (ret != 0)
ffffffffc02027e2:	e521                	bnez	a0,ffffffffc020282a <copy_range+0x164>
    for (uintptr_t addr = start; addr < end; addr += PGSIZE)
ffffffffc02027e4:	6705                	lui	a4,0x1
ffffffffc02027e6:	9d3a                	add	s10,s10,a4
ffffffffc02027e8:	f48d1ae3          	bne	s10,s0,ffffffffc020273c <copy_range+0x76>
    return 0;
ffffffffc02027ec:	4701                	li	a4,0
}
ffffffffc02027ee:	70e6                	ld	ra,120(sp)
ffffffffc02027f0:	7446                	ld	s0,112(sp)
ffffffffc02027f2:	74a6                	ld	s1,104(sp)
ffffffffc02027f4:	7906                	ld	s2,96(sp)
ffffffffc02027f6:	69e6                	ld	s3,88(sp)
ffffffffc02027f8:	6a46                	ld	s4,80(sp)
ffffffffc02027fa:	6aa6                	ld	s5,72(sp)
ffffffffc02027fc:	6b06                	ld	s6,64(sp)
ffffffffc02027fe:	7be2                	ld	s7,56(sp)
ffffffffc0202800:	7c42                	ld	s8,48(sp)
ffffffffc0202802:	7ca2                	ld	s9,40(sp)
ffffffffc0202804:	7d02                	ld	s10,32(sp)
ffffffffc0202806:	6de2                	ld	s11,24(sp)
ffffffffc0202808:	853a                	mv	a0,a4
ffffffffc020280a:	6109                	addi	sp,sp,128
ffffffffc020280c:	8082                	ret
        intr_disable();
ffffffffc020280e:	91efe0ef          	jal	ffffffffc020092c <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202812:	000cb703          	ld	a4,0(s9)
ffffffffc0202816:	4505                	li	a0,1
ffffffffc0202818:	6f18                	ld	a4,24(a4)
ffffffffc020281a:	9702                	jalr	a4
ffffffffc020281c:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc020281e:	908fe0ef          	jal	ffffffffc0200926 <intr_enable>
            if (dst == NULL)
ffffffffc0202822:	f60c13e3          	bnez	s8,ffffffffc0202788 <copy_range+0xc2>
                return -E_NO_MEM;
ffffffffc0202826:	5771                	li	a4,-4
ffffffffc0202828:	b7d9                	j	ffffffffc02027ee <copy_range+0x128>
            if (!share)
ffffffffc020282a:	fc0a12e3          	bnez	s4,ffffffffc02027ee <copy_range+0x128>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020282e:	100027f3          	csrr	a5,sstatus
ffffffffc0202832:	8b89                	andi	a5,a5,2
ffffffffc0202834:	e42a                	sd	a0,8(sp)
ffffffffc0202836:	eb99                	bnez	a5,ffffffffc020284c <copy_range+0x186>
        pmm_manager->free_pages(base, n);
ffffffffc0202838:	00099797          	auipc	a5,0x99
ffffffffc020283c:	a907b783          	ld	a5,-1392(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0202840:	739c                	ld	a5,32(a5)
ffffffffc0202842:	4585                	li	a1,1
ffffffffc0202844:	856e                	mv	a0,s11
ffffffffc0202846:	9782                	jalr	a5
    if (flag)
ffffffffc0202848:	6722                	ld	a4,8(sp)
ffffffffc020284a:	b755                	j	ffffffffc02027ee <copy_range+0x128>
        intr_disable();
ffffffffc020284c:	8e0fe0ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc0202850:	00099797          	auipc	a5,0x99
ffffffffc0202854:	a787b783          	ld	a5,-1416(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0202858:	739c                	ld	a5,32(a5)
ffffffffc020285a:	4585                	li	a1,1
ffffffffc020285c:	856e                	mv	a0,s11
ffffffffc020285e:	9782                	jalr	a5
        intr_enable();
ffffffffc0202860:	8c6fe0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc0202864:	6722                	ld	a4,8(sp)
ffffffffc0202866:	b761                	j	ffffffffc02027ee <copy_range+0x128>
        panic("pa2page called with invalid pa");
ffffffffc0202868:	00004617          	auipc	a2,0x4
ffffffffc020286c:	ff860613          	addi	a2,a2,-8 # ffffffffc0206860 <etext+0xe30>
ffffffffc0202870:	06900593          	li	a1,105
ffffffffc0202874:	00004517          	auipc	a0,0x4
ffffffffc0202878:	f4450513          	addi	a0,a0,-188 # ffffffffc02067b8 <etext+0xd88>
ffffffffc020287c:	bbffd0ef          	jal	ffffffffc020043a <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc0202880:	00004697          	auipc	a3,0x4
ffffffffc0202884:	08868693          	addi	a3,a3,136 # ffffffffc0206908 <etext+0xed8>
ffffffffc0202888:	00004617          	auipc	a2,0x4
ffffffffc020288c:	b5860613          	addi	a2,a2,-1192 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0202890:	19800593          	li	a1,408
ffffffffc0202894:	00004517          	auipc	a0,0x4
ffffffffc0202898:	fec50513          	addi	a0,a0,-20 # ffffffffc0206880 <etext+0xe50>
ffffffffc020289c:	b9ffd0ef          	jal	ffffffffc020043a <__panic>
    return KADDR(page2pa(page));
ffffffffc02028a0:	86ba                	mv	a3,a4
ffffffffc02028a2:	00004617          	auipc	a2,0x4
ffffffffc02028a6:	eee60613          	addi	a2,a2,-274 # ffffffffc0206790 <etext+0xd60>
ffffffffc02028aa:	07100593          	li	a1,113
ffffffffc02028ae:	00004517          	auipc	a0,0x4
ffffffffc02028b2:	f0a50513          	addi	a0,a0,-246 # ffffffffc02067b8 <etext+0xd88>
ffffffffc02028b6:	b85fd0ef          	jal	ffffffffc020043a <__panic>
ffffffffc02028ba:	86b2                	mv	a3,a2
ffffffffc02028bc:	07100593          	li	a1,113
ffffffffc02028c0:	00004617          	auipc	a2,0x4
ffffffffc02028c4:	ed060613          	addi	a2,a2,-304 # ffffffffc0206790 <etext+0xd60>
ffffffffc02028c8:	00004517          	auipc	a0,0x4
ffffffffc02028cc:	ef050513          	addi	a0,a0,-272 # ffffffffc02067b8 <etext+0xd88>
ffffffffc02028d0:	b6bfd0ef          	jal	ffffffffc020043a <__panic>
    assert(PGOFF(start) == 0 && PGOFF(end) == 0);
ffffffffc02028d4:	00004697          	auipc	a3,0x4
ffffffffc02028d8:	04c68693          	addi	a3,a3,76 # ffffffffc0206920 <etext+0xef0>
ffffffffc02028dc:	00004617          	auipc	a2,0x4
ffffffffc02028e0:	b0460613          	addi	a2,a2,-1276 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02028e4:	19700593          	li	a1,407
ffffffffc02028e8:	00004517          	auipc	a0,0x4
ffffffffc02028ec:	f9850513          	addi	a0,a0,-104 # ffffffffc0206880 <etext+0xe50>
ffffffffc02028f0:	b4bfd0ef          	jal	ffffffffc020043a <__panic>

ffffffffc02028f4 <page_remove>:
{
ffffffffc02028f4:	1101                	addi	sp,sp,-32
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02028f6:	4601                	li	a2,0
{
ffffffffc02028f8:	e822                	sd	s0,16(sp)
ffffffffc02028fa:	ec06                	sd	ra,24(sp)
ffffffffc02028fc:	842e                	mv	s0,a1
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02028fe:	e4eff0ef          	jal	ffffffffc0201f4c <get_pte>
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc0202902:	c511                	beqz	a0,ffffffffc020290e <page_remove+0x1a>
ffffffffc0202904:	6118                	ld	a4,0(a0)
ffffffffc0202906:	87aa                	mv	a5,a0
ffffffffc0202908:	00177693          	andi	a3,a4,1
ffffffffc020290c:	e689                	bnez	a3,ffffffffc0202916 <page_remove+0x22>
}
ffffffffc020290e:	60e2                	ld	ra,24(sp)
ffffffffc0202910:	6442                	ld	s0,16(sp)
ffffffffc0202912:	6105                	addi	sp,sp,32
ffffffffc0202914:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc0202916:	070a                	slli	a4,a4,0x2
ffffffffc0202918:	8331                	srli	a4,a4,0xc
    if (PPN(pa) >= npage)
ffffffffc020291a:	00099697          	auipc	a3,0x99
ffffffffc020291e:	9ce6b683          	ld	a3,-1586(a3) # ffffffffc029b2e8 <npage>
ffffffffc0202922:	06d77363          	bgeu	a4,a3,ffffffffc0202988 <page_remove+0x94>
    return &pages[PPN(pa) - nbase];
ffffffffc0202926:	fff806b7          	lui	a3,0xfff80
ffffffffc020292a:	9736                	add	a4,a4,a3
ffffffffc020292c:	071a                	slli	a4,a4,0x6
ffffffffc020292e:	00099517          	auipc	a0,0x99
ffffffffc0202932:	9c253503          	ld	a0,-1598(a0) # ffffffffc029b2f0 <pages>
ffffffffc0202936:	953a                	add	a0,a0,a4
    if (page == NULL)
ffffffffc0202938:	d979                	beqz	a0,ffffffffc020290e <page_remove+0x1a>
    *ptep = 0;
ffffffffc020293a:	0007b023          	sd	zero,0(a5)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc020293e:	12040073          	sfence.vma	s0
    page->ref -= 1;
ffffffffc0202942:	411c                	lw	a5,0(a0)
ffffffffc0202944:	fff7871b          	addiw	a4,a5,-1
ffffffffc0202948:	c118                	sw	a4,0(a0)
    if (page_ref_dec(page) == 0)
ffffffffc020294a:	f371                	bnez	a4,ffffffffc020290e <page_remove+0x1a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020294c:	100027f3          	csrr	a5,sstatus
ffffffffc0202950:	8b89                	andi	a5,a5,2
ffffffffc0202952:	eb99                	bnez	a5,ffffffffc0202968 <page_remove+0x74>
}
ffffffffc0202954:	6442                	ld	s0,16(sp)
        pmm_manager->free_pages(base, n);
ffffffffc0202956:	00099797          	auipc	a5,0x99
ffffffffc020295a:	9727b783          	ld	a5,-1678(a5) # ffffffffc029b2c8 <pmm_manager>
}
ffffffffc020295e:	60e2                	ld	ra,24(sp)
        pmm_manager->free_pages(base, n);
ffffffffc0202960:	739c                	ld	a5,32(a5)
ffffffffc0202962:	4585                	li	a1,1
}
ffffffffc0202964:	6105                	addi	sp,sp,32
        pmm_manager->free_pages(base, n);
ffffffffc0202966:	8782                	jr	a5
        intr_disable();
ffffffffc0202968:	e42a                	sd	a0,8(sp)
ffffffffc020296a:	fc3fd0ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc020296e:	00099797          	auipc	a5,0x99
ffffffffc0202972:	95a7b783          	ld	a5,-1702(a5) # ffffffffc029b2c8 <pmm_manager>
ffffffffc0202976:	6522                	ld	a0,8(sp)
ffffffffc0202978:	739c                	ld	a5,32(a5)
ffffffffc020297a:	4585                	li	a1,1
ffffffffc020297c:	9782                	jalr	a5
}
ffffffffc020297e:	6442                	ld	s0,16(sp)
ffffffffc0202980:	60e2                	ld	ra,24(sp)
ffffffffc0202982:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0202984:	fa3fd06f          	j	ffffffffc0200926 <intr_enable>
ffffffffc0202988:	cd4ff0ef          	jal	ffffffffc0201e5c <pa2page.part.0>

ffffffffc020298c <pmm_init>:
    pmm_manager = &default_pmm_manager;
ffffffffc020298c:	00005797          	auipc	a5,0x5
ffffffffc0202990:	e0c78793          	addi	a5,a5,-500 # ffffffffc0207798 <default_pmm_manager>
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202994:	638c                	ld	a1,0(a5)
{
ffffffffc0202996:	7159                	addi	sp,sp,-112
ffffffffc0202998:	f486                	sd	ra,104(sp)
ffffffffc020299a:	e4ce                	sd	s3,72(sp)
ffffffffc020299c:	e0d2                	sd	s4,64(sp)
ffffffffc020299e:	f85a                	sd	s6,48(sp)
ffffffffc02029a0:	f0a2                	sd	s0,96(sp)
ffffffffc02029a2:	eca6                	sd	s1,88(sp)
ffffffffc02029a4:	e8ca                	sd	s2,80(sp)
ffffffffc02029a6:	fc56                	sd	s5,56(sp)
ffffffffc02029a8:	f45e                	sd	s7,40(sp)
ffffffffc02029aa:	f062                	sd	s8,32(sp)
ffffffffc02029ac:	ec66                	sd	s9,24(sp)
    pmm_manager = &default_pmm_manager;
ffffffffc02029ae:	00099b17          	auipc	s6,0x99
ffffffffc02029b2:	91ab0b13          	addi	s6,s6,-1766 # ffffffffc029b2c8 <pmm_manager>
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc02029b6:	00004517          	auipc	a0,0x4
ffffffffc02029ba:	f9250513          	addi	a0,a0,-110 # ffffffffc0206948 <etext+0xf18>
    pmm_manager = &default_pmm_manager;
ffffffffc02029be:	00fb3023          	sd	a5,0(s6)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc02029c2:	fd2fd0ef          	jal	ffffffffc0200194 <cprintf>
    pmm_manager->init();
ffffffffc02029c6:	000b3783          	ld	a5,0(s6)
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc02029ca:	00099997          	auipc	s3,0x99
ffffffffc02029ce:	91698993          	addi	s3,s3,-1770 # ffffffffc029b2e0 <va_pa_offset>
    pmm_manager->init();
ffffffffc02029d2:	679c                	ld	a5,8(a5)
ffffffffc02029d4:	9782                	jalr	a5
    uint64_t memory_base = get_memory_base();
ffffffffc02029d6:	f3dfd0ef          	jal	ffffffffc0200912 <get_memory_base>
ffffffffc02029da:	8a2a                	mv	s4,a0
    uint64_t memory_size = get_memory_size();
ffffffffc02029dc:	f41fd0ef          	jal	ffffffffc020091c <get_memory_size>
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc02029e0:	57f5                	li	a5,-3
ffffffffc02029e2:	07fa                	slli	a5,a5,0x1e
ffffffffc02029e4:	00f9b023          	sd	a5,0(s3)
    if (memory_base == 0 || memory_size == 0 ||
ffffffffc02029e8:	3e0a0de3          	beqz	s4,ffffffffc02035e2 <pmm_init+0xc56>
ffffffffc02029ec:	3e050be3          	beqz	a0,ffffffffc02035e2 <pmm_init+0xc56>
ffffffffc02029f0:	01450633          	add	a2,a0,s4
ffffffffc02029f4:	3ea667e3          	bltu	a2,a0,ffffffffc02035e2 <pmm_init+0xc56>
    npage = PPN(memory_end);
ffffffffc02029f8:	00c65813          	srli	a6,a2,0xc
ffffffffc02029fc:	00099917          	auipc	s2,0x99
ffffffffc0202a00:	8ec90913          	addi	s2,s2,-1812 # ffffffffc029b2e8 <npage>
ffffffffc0202a04:	01093023          	sd	a6,0(s2)
    if (npage <= nbase || memory_end <= DRAM_BASE ||
ffffffffc0202a08:	000807b7          	lui	a5,0x80
ffffffffc0202a0c:	3b07ffe3          	bgeu	a5,a6,ffffffffc02035ca <pmm_init+0xc3e>
ffffffffc0202a10:	40100793          	li	a5,1025
ffffffffc0202a14:	07d6                	slli	a5,a5,0x15
ffffffffc0202a16:	3b47eae3          	bltu	a5,s4,ffffffffc02035ca <pmm_init+0xc3e>
    managed_end = (memory_end < mapped_memory_end) ? memory_end
ffffffffc0202a1a:	47c5                	li	a5,17
ffffffffc0202a1c:	07ee                	slli	a5,a5,0x1b
ffffffffc0202a1e:	84b2                	mv	s1,a2
ffffffffc0202a20:	5ec7e263          	bltu	a5,a2,ffffffffc0203004 <pmm_init+0x678>
    managed_end = ROUNDDOWN(managed_end, PGSIZE);
ffffffffc0202a24:	75fd                	lui	a1,0xfffff
    kernel_end_pa = PADDR((uintptr_t)end);
ffffffffc0202a26:	00099697          	auipc	a3,0x99
ffffffffc0202a2a:	8f268693          	addi	a3,a3,-1806 # ffffffffc029b318 <end>
ffffffffc0202a2e:	c02007b7          	lui	a5,0xc0200
    managed_end = ROUNDDOWN(managed_end, PGSIZE);
ffffffffc0202a32:	8ced                	and	s1,s1,a1
    kernel_end_pa = PADDR((uintptr_t)end);
ffffffffc0202a34:	48f6efe3          	bltu	a3,a5,ffffffffc02036d2 <pmm_init+0xd46>
ffffffffc0202a38:	470d                	li	a4,3
ffffffffc0202a3a:	077a                	slli	a4,a4,0x1e
ffffffffc0202a3c:	96ba                	add	a3,a3,a4
    if (managed_end <= DRAM_BASE || kernel_end_pa >= managed_end) {
ffffffffc0202a3e:	4696fee3          	bgeu	a3,s1,ffffffffc02036ba <pmm_init+0xd2e>
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc0202a42:	0009a797          	auipc	a5,0x9a
ffffffffc0202a46:	8d578793          	addi	a5,a5,-1835 # ffffffffc029c317 <end+0xfff>
ffffffffc0202a4a:	8fed                	and	a5,a5,a1
ffffffffc0202a4c:	00099b97          	auipc	s7,0x99
ffffffffc0202a50:	8a4b8b93          	addi	s7,s7,-1884 # ffffffffc029b2f0 <pages>
    pages_pa = PADDR((uintptr_t)pages);
ffffffffc0202a54:	00e78cb3          	add	s9,a5,a4
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc0202a58:	00fbb023          	sd	a5,0(s7)
    descriptor_count = npage - nbase;
ffffffffc0202a5c:	fff80737          	lui	a4,0xfff80
ffffffffc0202a60:	9742                	add	a4,a4,a6
    if (pages_pa < memory_base || pages_pa >= managed_end ||
ffffffffc0202a62:	789cf963          	bgeu	s9,s1,ffffffffc02031f4 <pmm_init+0x868>
    pages_end_pa = pages_pa + descriptor_count * sizeof(struct Page);
ffffffffc0202a66:	00671a93          	slli	s5,a4,0x6
ffffffffc0202a6a:	9ae6                	add	s5,s5,s9
    if (pages_end_pa > managed_end) {
ffffffffc0202a6c:	7754e863          	bltu	s1,s5,ffffffffc02031dc <pmm_init+0x850>
        page->flags = 0;
ffffffffc0202a70:	0007b423          	sd	zero,8(a5)
        page->property = 0;
ffffffffc0202a74:	0007a823          	sw	zero,16(a5)
    page->ref = val;
ffffffffc0202a78:	0007a023          	sw	zero,0(a5)
ffffffffc0202a7c:	4685                	li	a3,1
ffffffffc0202a7e:	00878593          	addi	a1,a5,8
ffffffffc0202a82:	40d5b02f          	amoor.d	zero,a3,(a1)
        list_init(&page->page_link);
ffffffffc0202a86:	01878593          	addi	a1,a5,24
    elm->prev = elm->next = elm;
ffffffffc0202a8a:	f38c                	sd	a1,32(a5)
ffffffffc0202a8c:	ef8c                	sd	a1,24(a5)
    for (size_t i = 0; i < descriptor_count; i++) {
ffffffffc0202a8e:	02d70e63          	beq	a4,a3,ffffffffc0202aca <pmm_init+0x13e>
ffffffffc0202a92:	081a                	slli	a6,a6,0x6
ffffffffc0202a94:	fe0007b7          	lui	a5,0xfe000
ffffffffc0202a98:	983e                	add	a6,a6,a5
ffffffffc0202a9a:	04000713          	li	a4,64
ffffffffc0202a9e:	4885                	li	a7,1
        struct Page *page = &pages[i];
ffffffffc0202aa0:	000bb783          	ld	a5,0(s7)
ffffffffc0202aa4:	97ba                	add	a5,a5,a4
        page->flags = 0;
ffffffffc0202aa6:	0007b423          	sd	zero,8(a5) # fffffffffe000008 <end+0x3dd64cf0>
        page->property = 0;
ffffffffc0202aaa:	0007a823          	sw	zero,16(a5)
ffffffffc0202aae:	0007a023          	sw	zero,0(a5)
ffffffffc0202ab2:	00878693          	addi	a3,a5,8
ffffffffc0202ab6:	4116b02f          	amoor.d	zero,a7,(a3)
        list_init(&page->page_link);
ffffffffc0202aba:	01878693          	addi	a3,a5,24
ffffffffc0202abe:	f394                	sd	a3,32(a5)
ffffffffc0202ac0:	ef94                	sd	a3,24(a5)
    for (size_t i = 0; i < descriptor_count; i++) {
ffffffffc0202ac2:	04070713          	addi	a4,a4,64 # fffffffffff80040 <end+0x3fce4d28>
ffffffffc0202ac6:	fd071de3          	bne	a4,a6,ffffffffc0202aa0 <pmm_init+0x114>
    free_begin = ROUNDUP(pages_end_pa, PGSIZE);
ffffffffc0202aca:	6785                	lui	a5,0x1
ffffffffc0202acc:	fff78413          	addi	s0,a5,-1 # fff <_binary_obj___user_softint_out_size-0x7bc1>
ffffffffc0202ad0:	9456                	add	s0,s0,s5
ffffffffc0202ad2:	777d                	lui	a4,0xfffff
ffffffffc0202ad4:	8c79                	and	s0,s0,a4
    if (free_begin > managed_end) {
ffffffffc0202ad6:	0484e4e3          	bltu	s1,s0,ffffffffc020331e <pmm_init+0x992>
    free_count = (managed_end - free_begin) / PGSIZE;
ffffffffc0202ada:	40848733          	sub	a4,s1,s0
ffffffffc0202ade:	00c75c13          	srli	s8,a4,0xc
    if (free_count == 0) {
ffffffffc0202ae2:	02f762e3          	bltu	a4,a5,ffffffffc0203306 <pmm_init+0x97a>
    cprintf("physical memory: [0x%016lx, 0x%016lx)\n",
ffffffffc0202ae6:	85d2                	mv	a1,s4
ffffffffc0202ae8:	00004517          	auipc	a0,0x4
ffffffffc0202aec:	f4050513          	addi	a0,a0,-192 # ffffffffc0206a28 <etext+0xff8>
ffffffffc0202af0:	ea4fd0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("managed memory ends at: 0x%016lx\n", managed_end);
ffffffffc0202af4:	85a6                	mv	a1,s1
ffffffffc0202af6:	00004517          	auipc	a0,0x4
ffffffffc0202afa:	f5a50513          	addi	a0,a0,-166 # ffffffffc0206a50 <etext+0x1020>
ffffffffc0202afe:	e96fd0ef          	jal	ffffffffc0200194 <cprintf>
    cprintf("Page descriptors: [0x%016lx, 0x%016lx)\n",
ffffffffc0202b02:	8656                	mv	a2,s5
ffffffffc0202b04:	85e6                	mv	a1,s9
ffffffffc0202b06:	00004517          	auipc	a0,0x4
ffffffffc0202b0a:	f7250513          	addi	a0,a0,-142 # ffffffffc0206a78 <etext+0x1048>
ffffffffc0202b0e:	e86fd0ef          	jal	ffffffffc0200194 <cprintf>
    if (PPN(pa) >= npage)
ffffffffc0202b12:	00093783          	ld	a5,0(s2)
ffffffffc0202b16:	8031                	srli	s0,s0,0xc
ffffffffc0202b18:	66f47463          	bgeu	s0,a5,ffffffffc0203180 <pmm_init+0x7f4>
    pmm_manager->init_memmap(base, n);
ffffffffc0202b1c:	000b3783          	ld	a5,0(s6)
    return &pages[PPN(pa) - nbase];
ffffffffc0202b20:	000bb503          	ld	a0,0(s7)
ffffffffc0202b24:	fff80737          	lui	a4,0xfff80
ffffffffc0202b28:	943a                	add	s0,s0,a4
ffffffffc0202b2a:	6b9c                	ld	a5,16(a5)
ffffffffc0202b2c:	041a                	slli	s0,s0,0x6
ffffffffc0202b2e:	85e2                	mv	a1,s8
ffffffffc0202b30:	9522                	add	a0,a0,s0
ffffffffc0202b32:	9782                	jalr	a5
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202b34:	100027f3          	csrr	a5,sstatus
ffffffffc0202b38:	8b89                	andi	a5,a5,2
ffffffffc0202b3a:	50079763          	bnez	a5,ffffffffc0203048 <pmm_init+0x6bc>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202b3e:	000b3783          	ld	a5,0(s6)
ffffffffc0202b42:	779c                	ld	a5,40(a5)
ffffffffc0202b44:	9782                	jalr	a5
ffffffffc0202b46:	85aa                	mv	a1,a0
    cprintf("free physical pages: %lu\n", nr_free_pages());
ffffffffc0202b48:	00004517          	auipc	a0,0x4
ffffffffc0202b4c:	f5850513          	addi	a0,a0,-168 # ffffffffc0206aa0 <etext+0x1070>
ffffffffc0202b50:	e44fd0ef          	jal	ffffffffc0200194 <cprintf>
    pmm_manager->check();
ffffffffc0202b54:	000b3783          	ld	a5,0(s6)
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc0202b58:	00098497          	auipc	s1,0x98
ffffffffc0202b5c:	78048493          	addi	s1,s1,1920 # ffffffffc029b2d8 <boot_pgdir_va>
    pmm_manager->check();
ffffffffc0202b60:	7b9c                	ld	a5,48(a5)
ffffffffc0202b62:	9782                	jalr	a5
    cprintf("check_alloc_page() succeeded!\n");
ffffffffc0202b64:	00004517          	auipc	a0,0x4
ffffffffc0202b68:	f5c50513          	addi	a0,a0,-164 # ffffffffc0206ac0 <etext+0x1090>
ffffffffc0202b6c:	e28fd0ef          	jal	ffffffffc0200194 <cprintf>
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc0202b70:	00007697          	auipc	a3,0x7
ffffffffc0202b74:	49068693          	addi	a3,a3,1168 # ffffffffc020a000 <boot_page_table_sv39>
ffffffffc0202b78:	e094                	sd	a3,0(s1)
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc0202b7a:	c02007b7          	lui	a5,0xc0200
ffffffffc0202b7e:	60f6e363          	bltu	a3,a5,ffffffffc0203184 <pmm_init+0x7f8>
ffffffffc0202b82:	0009b783          	ld	a5,0(s3)
ffffffffc0202b86:	8e9d                	sub	a3,a3,a5
ffffffffc0202b88:	00098797          	auipc	a5,0x98
ffffffffc0202b8c:	74d7b423          	sd	a3,1864(a5) # ffffffffc029b2d0 <boot_pgdir_pa>
ffffffffc0202b90:	100027f3          	csrr	a5,sstatus
ffffffffc0202b94:	8b89                	andi	a5,a5,2
ffffffffc0202b96:	48079f63          	bnez	a5,ffffffffc0203034 <pmm_init+0x6a8>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202b9a:	000b3783          	ld	a5,0(s6)
ffffffffc0202b9e:	779c                	ld	a5,40(a5)
ffffffffc0202ba0:	9782                	jalr	a5
ffffffffc0202ba2:	842a                	mv	s0,a0
    assert(npage <= KERNTOP / PGSIZE);
ffffffffc0202ba4:	00093703          	ld	a4,0(s2)
ffffffffc0202ba8:	c80007b7          	lui	a5,0xc8000
ffffffffc0202bac:	83b1                	srli	a5,a5,0xc
ffffffffc0202bae:	6ee7ec63          	bltu	a5,a4,ffffffffc02032a6 <pmm_init+0x91a>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc0202bb2:	6088                	ld	a0,0(s1)
ffffffffc0202bb4:	6c050963          	beqz	a0,ffffffffc0203286 <pmm_init+0x8fa>
ffffffffc0202bb8:	03451793          	slli	a5,a0,0x34
ffffffffc0202bbc:	6c079563          	bnez	a5,ffffffffc0203286 <pmm_init+0x8fa>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc0202bc0:	4601                	li	a2,0
ffffffffc0202bc2:	4581                	li	a1,0
ffffffffc0202bc4:	db6ff0ef          	jal	ffffffffc020217a <get_page>
ffffffffc0202bc8:	70051f63          	bnez	a0,ffffffffc02032e6 <pmm_init+0x95a>
ffffffffc0202bcc:	100027f3          	csrr	a5,sstatus
ffffffffc0202bd0:	8b89                	andi	a5,a5,2
ffffffffc0202bd2:	44079663          	bnez	a5,ffffffffc020301e <pmm_init+0x692>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202bd6:	000b3783          	ld	a5,0(s6)
ffffffffc0202bda:	4505                	li	a0,1
ffffffffc0202bdc:	6f9c                	ld	a5,24(a5)
ffffffffc0202bde:	9782                	jalr	a5
ffffffffc0202be0:	8a2a                	mv	s4,a0
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc0202be2:	6088                	ld	a0,0(s1)
ffffffffc0202be4:	4681                	li	a3,0
ffffffffc0202be6:	4601                	li	a2,0
ffffffffc0202be8:	85d2                	mv	a1,s4
ffffffffc0202bea:	9a7ff0ef          	jal	ffffffffc0202590 <page_insert>
ffffffffc0202bee:	5c051763          	bnez	a0,ffffffffc02031bc <pmm_init+0x830>
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0202bf2:	6088                	ld	a0,0(s1)
ffffffffc0202bf4:	4601                	li	a2,0
ffffffffc0202bf6:	4581                	li	a1,0
ffffffffc0202bf8:	b54ff0ef          	jal	ffffffffc0201f4c <get_pte>
ffffffffc0202bfc:	5a050063          	beqz	a0,ffffffffc020319c <pmm_init+0x810>
    assert(pte2page(*ptep) == p1);
ffffffffc0202c00:	611c                	ld	a5,0(a0)
    if (!(pte & PTE_V))
ffffffffc0202c02:	0017f713          	andi	a4,a5,1
ffffffffc0202c06:	000700e3          	beqz	a4,ffffffffc0203406 <pmm_init+0xa7a>
    if (PPN(pa) >= npage)
ffffffffc0202c0a:	00093703          	ld	a4,0(s2)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202c0e:	078a                	slli	a5,a5,0x2
ffffffffc0202c10:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202c12:	56e7f763          	bgeu	a5,a4,ffffffffc0203180 <pmm_init+0x7f4>
    return &pages[PPN(pa) - nbase];
ffffffffc0202c16:	000bb683          	ld	a3,0(s7)
ffffffffc0202c1a:	fff80637          	lui	a2,0xfff80
ffffffffc0202c1e:	97b2                	add	a5,a5,a2
ffffffffc0202c20:	079a                	slli	a5,a5,0x6
ffffffffc0202c22:	97b6                	add	a5,a5,a3
ffffffffc0202c24:	7cfa1163          	bne	s4,a5,ffffffffc02033e6 <pmm_init+0xa5a>
    assert(page_ref(p1) == 1);
ffffffffc0202c28:	000a2683          	lw	a3,0(s4) # 40000000 <_binary_obj___user_exit_out_size+0x3fff5ec8>
ffffffffc0202c2c:	4785                	li	a5,1
ffffffffc0202c2e:	78f69c63          	bne	a3,a5,ffffffffc02033c6 <pmm_init+0xa3a>
    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc0202c32:	6088                	ld	a0,0(s1)
ffffffffc0202c34:	77fd                	lui	a5,0xfffff
ffffffffc0202c36:	6114                	ld	a3,0(a0)
ffffffffc0202c38:	068a                	slli	a3,a3,0x2
ffffffffc0202c3a:	8efd                	and	a3,a3,a5
ffffffffc0202c3c:	00c6d613          	srli	a2,a3,0xc
ffffffffc0202c40:	76e67763          	bgeu	a2,a4,ffffffffc02033ae <pmm_init+0xa22>
ffffffffc0202c44:	0009bc03          	ld	s8,0(s3)
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202c48:	96e2                	add	a3,a3,s8
ffffffffc0202c4a:	0006ba83          	ld	s5,0(a3)
ffffffffc0202c4e:	0a8a                	slli	s5,s5,0x2
ffffffffc0202c50:	00fafab3          	and	s5,s5,a5
ffffffffc0202c54:	00cad793          	srli	a5,s5,0xc
ffffffffc0202c58:	60e7fa63          	bgeu	a5,a4,ffffffffc020326c <pmm_init+0x8e0>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202c5c:	4601                	li	a2,0
ffffffffc0202c5e:	6585                	lui	a1,0x1
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202c60:	9c56                	add	s8,s8,s5
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202c62:	aeaff0ef          	jal	ffffffffc0201f4c <get_pte>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202c66:	0c21                	addi	s8,s8,8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202c68:	5f851263          	bne	a0,s8,ffffffffc020324c <pmm_init+0x8c0>
ffffffffc0202c6c:	100027f3          	csrr	a5,sstatus
ffffffffc0202c70:	8b89                	andi	a5,a5,2
ffffffffc0202c72:	38079b63          	bnez	a5,ffffffffc0203008 <pmm_init+0x67c>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202c76:	000b3783          	ld	a5,0(s6)
ffffffffc0202c7a:	4505                	li	a0,1
ffffffffc0202c7c:	6f9c                	ld	a5,24(a5)
ffffffffc0202c7e:	9782                	jalr	a5
ffffffffc0202c80:	8c2a                	mv	s8,a0
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc0202c82:	6088                	ld	a0,0(s1)
ffffffffc0202c84:	46d1                	li	a3,20
ffffffffc0202c86:	6605                	lui	a2,0x1
ffffffffc0202c88:	85e2                	mv	a1,s8
ffffffffc0202c8a:	907ff0ef          	jal	ffffffffc0202590 <page_insert>
ffffffffc0202c8e:	62051c63          	bnez	a0,ffffffffc02032c6 <pmm_init+0x93a>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202c92:	6088                	ld	a0,0(s1)
ffffffffc0202c94:	4601                	li	a2,0
ffffffffc0202c96:	6585                	lui	a1,0x1
ffffffffc0202c98:	ab4ff0ef          	jal	ffffffffc0201f4c <get_pte>
ffffffffc0202c9c:	58050863          	beqz	a0,ffffffffc020322c <pmm_init+0x8a0>
    assert(*ptep & PTE_U);
ffffffffc0202ca0:	611c                	ld	a5,0(a0)
ffffffffc0202ca2:	0107f713          	andi	a4,a5,16
ffffffffc0202ca6:	56070363          	beqz	a4,ffffffffc020320c <pmm_init+0x880>
    assert(*ptep & PTE_W);
ffffffffc0202caa:	8b91                	andi	a5,a5,4
ffffffffc0202cac:	1e0787e3          	beqz	a5,ffffffffc020369a <pmm_init+0xd0e>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc0202cb0:	6088                	ld	a0,0(s1)
ffffffffc0202cb2:	611c                	ld	a5,0(a0)
ffffffffc0202cb4:	8bc1                	andi	a5,a5,16
ffffffffc0202cb6:	1c0782e3          	beqz	a5,ffffffffc020367a <pmm_init+0xcee>
    assert(page_ref(p2) == 1);
ffffffffc0202cba:	000c2703          	lw	a4,0(s8)
ffffffffc0202cbe:	4785                	li	a5,1
ffffffffc0202cc0:	18f71de3          	bne	a4,a5,ffffffffc020365a <pmm_init+0xcce>
    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0202cc4:	4681                	li	a3,0
ffffffffc0202cc6:	6605                	lui	a2,0x1
ffffffffc0202cc8:	85d2                	mv	a1,s4
ffffffffc0202cca:	8c7ff0ef          	jal	ffffffffc0202590 <page_insert>
ffffffffc0202cce:	160516e3          	bnez	a0,ffffffffc020363a <pmm_init+0xcae>
    assert(page_ref(p1) == 2);
ffffffffc0202cd2:	000a2703          	lw	a4,0(s4)
ffffffffc0202cd6:	4789                	li	a5,2
ffffffffc0202cd8:	14f711e3          	bne	a4,a5,ffffffffc020361a <pmm_init+0xc8e>
    assert(page_ref(p2) == 0);
ffffffffc0202cdc:	000c2783          	lw	a5,0(s8)
ffffffffc0202ce0:	10079de3          	bnez	a5,ffffffffc02035fa <pmm_init+0xc6e>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202ce4:	6088                	ld	a0,0(s1)
ffffffffc0202ce6:	4601                	li	a2,0
ffffffffc0202ce8:	6585                	lui	a1,0x1
ffffffffc0202cea:	a62ff0ef          	jal	ffffffffc0201f4c <get_pte>
ffffffffc0202cee:	7e050e63          	beqz	a0,ffffffffc02034ea <pmm_init+0xb5e>
    assert(pte2page(*ptep) == p1);
ffffffffc0202cf2:	6118                	ld	a4,0(a0)
    if (!(pte & PTE_V))
ffffffffc0202cf4:	00177793          	andi	a5,a4,1
ffffffffc0202cf8:	70078763          	beqz	a5,ffffffffc0203406 <pmm_init+0xa7a>
    if (PPN(pa) >= npage)
ffffffffc0202cfc:	00093683          	ld	a3,0(s2)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202d00:	00271793          	slli	a5,a4,0x2
ffffffffc0202d04:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202d06:	46d7fd63          	bgeu	a5,a3,ffffffffc0203180 <pmm_init+0x7f4>
    return &pages[PPN(pa) - nbase];
ffffffffc0202d0a:	000bb683          	ld	a3,0(s7)
ffffffffc0202d0e:	fff80ab7          	lui	s5,0xfff80
ffffffffc0202d12:	97d6                	add	a5,a5,s5
ffffffffc0202d14:	079a                	slli	a5,a5,0x6
ffffffffc0202d16:	97b6                	add	a5,a5,a3
ffffffffc0202d18:	7afa1963          	bne	s4,a5,ffffffffc02034ca <pmm_init+0xb3e>
    assert((*ptep & PTE_U) == 0);
ffffffffc0202d1c:	8b41                	andi	a4,a4,16
ffffffffc0202d1e:	78071663          	bnez	a4,ffffffffc02034aa <pmm_init+0xb1e>
    page_remove(boot_pgdir_va, 0x0);
ffffffffc0202d22:	6088                	ld	a0,0(s1)
ffffffffc0202d24:	4581                	li	a1,0
ffffffffc0202d26:	bcfff0ef          	jal	ffffffffc02028f4 <page_remove>
    assert(page_ref(p1) == 1);
ffffffffc0202d2a:	000a2c83          	lw	s9,0(s4)
ffffffffc0202d2e:	4785                	li	a5,1
ffffffffc0202d30:	74fc9d63          	bne	s9,a5,ffffffffc020348a <pmm_init+0xafe>
    assert(page_ref(p2) == 0);
ffffffffc0202d34:	000c2783          	lw	a5,0(s8)
ffffffffc0202d38:	72079963          	bnez	a5,ffffffffc020346a <pmm_init+0xade>
    page_remove(boot_pgdir_va, PGSIZE);
ffffffffc0202d3c:	6088                	ld	a0,0(s1)
ffffffffc0202d3e:	6585                	lui	a1,0x1
ffffffffc0202d40:	bb5ff0ef          	jal	ffffffffc02028f4 <page_remove>
    assert(page_ref(p1) == 0);
ffffffffc0202d44:	000a2783          	lw	a5,0(s4)
ffffffffc0202d48:	70079163          	bnez	a5,ffffffffc020344a <pmm_init+0xabe>
    assert(page_ref(p2) == 0);
ffffffffc0202d4c:	000c2783          	lw	a5,0(s8)
ffffffffc0202d50:	6c079d63          	bnez	a5,ffffffffc020342a <pmm_init+0xa9e>
    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc0202d54:	0004ba03          	ld	s4,0(s1)
    if (PPN(pa) >= npage)
ffffffffc0202d58:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202d5c:	000a3783          	ld	a5,0(s4)
ffffffffc0202d60:	078a                	slli	a5,a5,0x2
ffffffffc0202d62:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202d64:	40e7fe63          	bgeu	a5,a4,ffffffffc0203180 <pmm_init+0x7f4>
    return &pages[PPN(pa) - nbase];
ffffffffc0202d68:	000bb503          	ld	a0,0(s7)
ffffffffc0202d6c:	97d6                	add	a5,a5,s5
ffffffffc0202d6e:	079a                	slli	a5,a5,0x6
    return page->ref;
ffffffffc0202d70:	00f506b3          	add	a3,a0,a5
ffffffffc0202d74:	4294                	lw	a3,0(a3)
ffffffffc0202d76:	69969a63          	bne	a3,s9,ffffffffc020340a <pmm_init+0xa7e>
    return page - pages + nbase;
ffffffffc0202d7a:	8799                	srai	a5,a5,0x6
ffffffffc0202d7c:	00080637          	lui	a2,0x80
ffffffffc0202d80:	97b2                	add	a5,a5,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0202d82:	00c79693          	slli	a3,a5,0xc
    return KADDR(page2pa(page));
ffffffffc0202d86:	60e7f863          	bgeu	a5,a4,ffffffffc0203396 <pmm_init+0xa0a>
    free_page(pde2page(pd0[0]));
ffffffffc0202d8a:	0009b783          	ld	a5,0(s3)
ffffffffc0202d8e:	97b6                	add	a5,a5,a3
    return pa2page(PDE_ADDR(pde));
ffffffffc0202d90:	639c                	ld	a5,0(a5)
ffffffffc0202d92:	078a                	slli	a5,a5,0x2
ffffffffc0202d94:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202d96:	3ee7f563          	bgeu	a5,a4,ffffffffc0203180 <pmm_init+0x7f4>
    return &pages[PPN(pa) - nbase];
ffffffffc0202d9a:	8f91                	sub	a5,a5,a2
ffffffffc0202d9c:	079a                	slli	a5,a5,0x6
ffffffffc0202d9e:	953e                	add	a0,a0,a5
ffffffffc0202da0:	100027f3          	csrr	a5,sstatus
ffffffffc0202da4:	8b89                	andi	a5,a5,2
ffffffffc0202da6:	2e079c63          	bnez	a5,ffffffffc020309e <pmm_init+0x712>
        pmm_manager->free_pages(base, n);
ffffffffc0202daa:	000b3783          	ld	a5,0(s6)
ffffffffc0202dae:	4585                	li	a1,1
ffffffffc0202db0:	739c                	ld	a5,32(a5)
ffffffffc0202db2:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202db4:	000a3783          	ld	a5,0(s4)
    if (PPN(pa) >= npage)
ffffffffc0202db8:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202dbc:	078a                	slli	a5,a5,0x2
ffffffffc0202dbe:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202dc0:	3ce7f063          	bgeu	a5,a4,ffffffffc0203180 <pmm_init+0x7f4>
    return &pages[PPN(pa) - nbase];
ffffffffc0202dc4:	000bb503          	ld	a0,0(s7)
ffffffffc0202dc8:	fff80737          	lui	a4,0xfff80
ffffffffc0202dcc:	97ba                	add	a5,a5,a4
ffffffffc0202dce:	079a                	slli	a5,a5,0x6
ffffffffc0202dd0:	953e                	add	a0,a0,a5
ffffffffc0202dd2:	100027f3          	csrr	a5,sstatus
ffffffffc0202dd6:	8b89                	andi	a5,a5,2
ffffffffc0202dd8:	2a079763          	bnez	a5,ffffffffc0203086 <pmm_init+0x6fa>
ffffffffc0202ddc:	000b3783          	ld	a5,0(s6)
ffffffffc0202de0:	4585                	li	a1,1
ffffffffc0202de2:	739c                	ld	a5,32(a5)
ffffffffc0202de4:	9782                	jalr	a5
    boot_pgdir_va[0] = 0;
ffffffffc0202de6:	609c                	ld	a5,0(s1)
ffffffffc0202de8:	0007b023          	sd	zero,0(a5) # fffffffffffff000 <end+0x3fd63ce8>
    asm volatile("sfence.vma");
ffffffffc0202dec:	12000073          	sfence.vma
ffffffffc0202df0:	100027f3          	csrr	a5,sstatus
ffffffffc0202df4:	8b89                	andi	a5,a5,2
ffffffffc0202df6:	26079e63          	bnez	a5,ffffffffc0203072 <pmm_init+0x6e6>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202dfa:	000b3783          	ld	a5,0(s6)
ffffffffc0202dfe:	779c                	ld	a5,40(a5)
ffffffffc0202e00:	9782                	jalr	a5
ffffffffc0202e02:	8a2a                	mv	s4,a0
    assert(nr_free_store == nr_free_pages());
ffffffffc0202e04:	57441963          	bne	s0,s4,ffffffffc0203376 <pmm_init+0x9ea>
    cprintf("check_pgdir() succeeded!\n");
ffffffffc0202e08:	00004517          	auipc	a0,0x4
ffffffffc0202e0c:	fe050513          	addi	a0,a0,-32 # ffffffffc0206de8 <etext+0x13b8>
ffffffffc0202e10:	b84fd0ef          	jal	ffffffffc0200194 <cprintf>
ffffffffc0202e14:	100027f3          	csrr	a5,sstatus
ffffffffc0202e18:	8b89                	andi	a5,a5,2
ffffffffc0202e1a:	24079263          	bnez	a5,ffffffffc020305e <pmm_init+0x6d2>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202e1e:	000b3783          	ld	a5,0(s6)
ffffffffc0202e22:	779c                	ld	a5,40(a5)
ffffffffc0202e24:	9782                	jalr	a5
ffffffffc0202e26:	8c2a                	mv	s8,a0
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202e28:	00093703          	ld	a4,0(s2)
ffffffffc0202e2c:	c0200437          	lui	s0,0xc0200
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202e30:	7afd                	lui	s5,0xfffff
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202e32:	00c71793          	slli	a5,a4,0xc
ffffffffc0202e36:	6a05                	lui	s4,0x1
ffffffffc0202e38:	02f47c63          	bgeu	s0,a5,ffffffffc0202e70 <pmm_init+0x4e4>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0202e3c:	00c45793          	srli	a5,s0,0xc
ffffffffc0202e40:	6088                	ld	a0,0(s1)
ffffffffc0202e42:	32e7f263          	bgeu	a5,a4,ffffffffc0203166 <pmm_init+0x7da>
ffffffffc0202e46:	0009b583          	ld	a1,0(s3)
ffffffffc0202e4a:	4601                	li	a2,0
ffffffffc0202e4c:	95a2                	add	a1,a1,s0
ffffffffc0202e4e:	8feff0ef          	jal	ffffffffc0201f4c <get_pte>
ffffffffc0202e52:	2e050a63          	beqz	a0,ffffffffc0203146 <pmm_init+0x7ba>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202e56:	611c                	ld	a5,0(a0)
ffffffffc0202e58:	078a                	slli	a5,a5,0x2
ffffffffc0202e5a:	0157f7b3          	and	a5,a5,s5
ffffffffc0202e5e:	2c879463          	bne	a5,s0,ffffffffc0203126 <pmm_init+0x79a>
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202e62:	00093703          	ld	a4,0(s2)
ffffffffc0202e66:	9452                	add	s0,s0,s4
ffffffffc0202e68:	00c71793          	slli	a5,a4,0xc
ffffffffc0202e6c:	fcf468e3          	bltu	s0,a5,ffffffffc0202e3c <pmm_init+0x4b0>
    assert(boot_pgdir_va[0] == 0);
ffffffffc0202e70:	609c                	ld	a5,0(s1)
ffffffffc0202e72:	639c                	ld	a5,0(a5)
ffffffffc0202e74:	4e079163          	bnez	a5,ffffffffc0203356 <pmm_init+0x9ca>
ffffffffc0202e78:	100027f3          	csrr	a5,sstatus
ffffffffc0202e7c:	8b89                	andi	a5,a5,2
ffffffffc0202e7e:	22079c63          	bnez	a5,ffffffffc02030b6 <pmm_init+0x72a>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202e82:	000b3783          	ld	a5,0(s6)
ffffffffc0202e86:	4505                	li	a0,1
ffffffffc0202e88:	6f9c                	ld	a5,24(a5)
ffffffffc0202e8a:	9782                	jalr	a5
ffffffffc0202e8c:	842a                	mv	s0,a0
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc0202e8e:	6088                	ld	a0,0(s1)
ffffffffc0202e90:	4699                	li	a3,6
ffffffffc0202e92:	10000613          	li	a2,256
ffffffffc0202e96:	85a2                	mv	a1,s0
ffffffffc0202e98:	ef8ff0ef          	jal	ffffffffc0202590 <page_insert>
ffffffffc0202e9c:	6e051763          	bnez	a0,ffffffffc020358a <pmm_init+0xbfe>
    assert(page_ref(p) == 1);
ffffffffc0202ea0:	4018                	lw	a4,0(s0)
ffffffffc0202ea2:	4785                	li	a5,1
ffffffffc0202ea4:	6cf71363          	bne	a4,a5,ffffffffc020356a <pmm_init+0xbde>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0202ea8:	6088                	ld	a0,0(s1)
ffffffffc0202eaa:	6605                	lui	a2,0x1
ffffffffc0202eac:	4699                	li	a3,6
ffffffffc0202eae:	10060613          	addi	a2,a2,256 # 1100 <_binary_obj___user_softint_out_size-0x7ac0>
ffffffffc0202eb2:	85a2                	mv	a1,s0
ffffffffc0202eb4:	edcff0ef          	jal	ffffffffc0202590 <page_insert>
ffffffffc0202eb8:	68051963          	bnez	a0,ffffffffc020354a <pmm_init+0xbbe>
    assert(page_ref(p) == 2);
ffffffffc0202ebc:	4018                	lw	a4,0(s0)
ffffffffc0202ebe:	4789                	li	a5,2
ffffffffc0202ec0:	66f71563          	bne	a4,a5,ffffffffc020352a <pmm_init+0xb9e>
    strcpy((void *)0x100, str);
ffffffffc0202ec4:	00004597          	auipc	a1,0x4
ffffffffc0202ec8:	06c58593          	addi	a1,a1,108 # ffffffffc0206f30 <etext+0x1500>
ffffffffc0202ecc:	10000513          	li	a0,256
ffffffffc0202ed0:	2af020ef          	jal	ffffffffc020597e <strcpy>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc0202ed4:	6585                	lui	a1,0x1
ffffffffc0202ed6:	10058593          	addi	a1,a1,256 # 1100 <_binary_obj___user_softint_out_size-0x7ac0>
ffffffffc0202eda:	10000513          	li	a0,256
ffffffffc0202ede:	2b3020ef          	jal	ffffffffc0205990 <strcmp>
ffffffffc0202ee2:	62051463          	bnez	a0,ffffffffc020350a <pmm_init+0xb7e>
    return page - pages + nbase;
ffffffffc0202ee6:	000bb683          	ld	a3,0(s7)
ffffffffc0202eea:	000807b7          	lui	a5,0x80
    return KADDR(page2pa(page));
ffffffffc0202eee:	00093703          	ld	a4,0(s2)
    return page - pages + nbase;
ffffffffc0202ef2:	40d406b3          	sub	a3,s0,a3
ffffffffc0202ef6:	8699                	srai	a3,a3,0x6
ffffffffc0202ef8:	96be                	add	a3,a3,a5
    return KADDR(page2pa(page));
ffffffffc0202efa:	00c69793          	slli	a5,a3,0xc
ffffffffc0202efe:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0202f00:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202f02:	48e7fa63          	bgeu	a5,a4,ffffffffc0203396 <pmm_init+0xa0a>
    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc0202f06:	0009b783          	ld	a5,0(s3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202f0a:	10000513          	li	a0,256
    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc0202f0e:	97b6                	add	a5,a5,a3
ffffffffc0202f10:	10078023          	sb	zero,256(a5) # 80100 <_binary_obj___user_exit_out_size+0x75fc8>
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202f14:	235020ef          	jal	ffffffffc0205948 <strlen>
ffffffffc0202f18:	40051f63          	bnez	a0,ffffffffc0203336 <pmm_init+0x9aa>
    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
ffffffffc0202f1c:	0004ba03          	ld	s4,0(s1)
    if (PPN(pa) >= npage)
ffffffffc0202f20:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202f24:	000a3783          	ld	a5,0(s4) # 1000 <_binary_obj___user_softint_out_size-0x7bc0>
ffffffffc0202f28:	078a                	slli	a5,a5,0x2
ffffffffc0202f2a:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202f2c:	24e7fa63          	bgeu	a5,a4,ffffffffc0203180 <pmm_init+0x7f4>
    return page2ppn(page) << PGSHIFT;
ffffffffc0202f30:	00c79693          	slli	a3,a5,0xc
    return KADDR(page2pa(page));
ffffffffc0202f34:	46e7f163          	bgeu	a5,a4,ffffffffc0203396 <pmm_init+0xa0a>
ffffffffc0202f38:	0009b783          	ld	a5,0(s3)
ffffffffc0202f3c:	00f689b3          	add	s3,a3,a5
ffffffffc0202f40:	100027f3          	csrr	a5,sstatus
ffffffffc0202f44:	8b89                	andi	a5,a5,2
ffffffffc0202f46:	1c079563          	bnez	a5,ffffffffc0203110 <pmm_init+0x784>
        pmm_manager->free_pages(base, n);
ffffffffc0202f4a:	000b3783          	ld	a5,0(s6)
ffffffffc0202f4e:	4585                	li	a1,1
ffffffffc0202f50:	8522                	mv	a0,s0
ffffffffc0202f52:	739c                	ld	a5,32(a5)
ffffffffc0202f54:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202f56:	0009b783          	ld	a5,0(s3)
    if (PPN(pa) >= npage)
ffffffffc0202f5a:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202f5e:	078a                	slli	a5,a5,0x2
ffffffffc0202f60:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202f62:	20e7ff63          	bgeu	a5,a4,ffffffffc0203180 <pmm_init+0x7f4>
    return &pages[PPN(pa) - nbase];
ffffffffc0202f66:	000bb503          	ld	a0,0(s7)
ffffffffc0202f6a:	fff80737          	lui	a4,0xfff80
ffffffffc0202f6e:	97ba                	add	a5,a5,a4
ffffffffc0202f70:	079a                	slli	a5,a5,0x6
ffffffffc0202f72:	953e                	add	a0,a0,a5
ffffffffc0202f74:	100027f3          	csrr	a5,sstatus
ffffffffc0202f78:	8b89                	andi	a5,a5,2
ffffffffc0202f7a:	16079f63          	bnez	a5,ffffffffc02030f8 <pmm_init+0x76c>
ffffffffc0202f7e:	000b3783          	ld	a5,0(s6)
ffffffffc0202f82:	4585                	li	a1,1
ffffffffc0202f84:	739c                	ld	a5,32(a5)
ffffffffc0202f86:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202f88:	000a3783          	ld	a5,0(s4)
    if (PPN(pa) >= npage)
ffffffffc0202f8c:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202f90:	078a                	slli	a5,a5,0x2
ffffffffc0202f92:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202f94:	1ee7f663          	bgeu	a5,a4,ffffffffc0203180 <pmm_init+0x7f4>
    return &pages[PPN(pa) - nbase];
ffffffffc0202f98:	000bb503          	ld	a0,0(s7)
ffffffffc0202f9c:	fff80737          	lui	a4,0xfff80
ffffffffc0202fa0:	97ba                	add	a5,a5,a4
ffffffffc0202fa2:	079a                	slli	a5,a5,0x6
ffffffffc0202fa4:	953e                	add	a0,a0,a5
ffffffffc0202fa6:	100027f3          	csrr	a5,sstatus
ffffffffc0202faa:	8b89                	andi	a5,a5,2
ffffffffc0202fac:	12079a63          	bnez	a5,ffffffffc02030e0 <pmm_init+0x754>
ffffffffc0202fb0:	000b3783          	ld	a5,0(s6)
ffffffffc0202fb4:	4585                	li	a1,1
ffffffffc0202fb6:	739c                	ld	a5,32(a5)
ffffffffc0202fb8:	9782                	jalr	a5
    boot_pgdir_va[0] = 0;
ffffffffc0202fba:	609c                	ld	a5,0(s1)
ffffffffc0202fbc:	0007b023          	sd	zero,0(a5)
    asm volatile("sfence.vma");
ffffffffc0202fc0:	12000073          	sfence.vma
ffffffffc0202fc4:	100027f3          	csrr	a5,sstatus
ffffffffc0202fc8:	8b89                	andi	a5,a5,2
ffffffffc0202fca:	10079163          	bnez	a5,ffffffffc02030cc <pmm_init+0x740>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202fce:	000b3783          	ld	a5,0(s6)
ffffffffc0202fd2:	779c                	ld	a5,40(a5)
ffffffffc0202fd4:	9782                	jalr	a5
ffffffffc0202fd6:	842a                	mv	s0,a0
    assert(nr_free_store == nr_free_pages());
ffffffffc0202fd8:	5c8c1963          	bne	s8,s0,ffffffffc02035aa <pmm_init+0xc1e>
    cprintf("check_boot_pgdir() succeeded!\n");
ffffffffc0202fdc:	00004517          	auipc	a0,0x4
ffffffffc0202fe0:	fcc50513          	addi	a0,a0,-52 # ffffffffc0206fa8 <etext+0x1578>
ffffffffc0202fe4:	9b0fd0ef          	jal	ffffffffc0200194 <cprintf>
}
ffffffffc0202fe8:	7406                	ld	s0,96(sp)
ffffffffc0202fea:	70a6                	ld	ra,104(sp)
ffffffffc0202fec:	64e6                	ld	s1,88(sp)
ffffffffc0202fee:	6946                	ld	s2,80(sp)
ffffffffc0202ff0:	69a6                	ld	s3,72(sp)
ffffffffc0202ff2:	6a06                	ld	s4,64(sp)
ffffffffc0202ff4:	7ae2                	ld	s5,56(sp)
ffffffffc0202ff6:	7b42                	ld	s6,48(sp)
ffffffffc0202ff8:	7ba2                	ld	s7,40(sp)
ffffffffc0202ffa:	7c02                	ld	s8,32(sp)
ffffffffc0202ffc:	6ce2                	ld	s9,24(sp)
ffffffffc0202ffe:	6165                	addi	sp,sp,112
    kmalloc_init();
ffffffffc0203000:	b81fe06f          	j	ffffffffc0201b80 <kmalloc_init>
    managed_end = (memory_end < mapped_memory_end) ? memory_end
ffffffffc0203004:	84be                	mv	s1,a5
ffffffffc0203006:	bc39                	j	ffffffffc0202a24 <pmm_init+0x98>
        intr_disable();
ffffffffc0203008:	925fd0ef          	jal	ffffffffc020092c <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc020300c:	000b3783          	ld	a5,0(s6)
ffffffffc0203010:	4505                	li	a0,1
ffffffffc0203012:	6f9c                	ld	a5,24(a5)
ffffffffc0203014:	9782                	jalr	a5
ffffffffc0203016:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0203018:	90ffd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc020301c:	b19d                	j	ffffffffc0202c82 <pmm_init+0x2f6>
        intr_disable();
ffffffffc020301e:	90ffd0ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc0203022:	000b3783          	ld	a5,0(s6)
ffffffffc0203026:	4505                	li	a0,1
ffffffffc0203028:	6f9c                	ld	a5,24(a5)
ffffffffc020302a:	9782                	jalr	a5
ffffffffc020302c:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc020302e:	8f9fd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc0203032:	be45                	j	ffffffffc0202be2 <pmm_init+0x256>
        intr_disable();
ffffffffc0203034:	8f9fd0ef          	jal	ffffffffc020092c <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0203038:	000b3783          	ld	a5,0(s6)
ffffffffc020303c:	779c                	ld	a5,40(a5)
ffffffffc020303e:	9782                	jalr	a5
ffffffffc0203040:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0203042:	8e5fd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc0203046:	beb9                	j	ffffffffc0202ba4 <pmm_init+0x218>
        intr_disable();
ffffffffc0203048:	8e5fd0ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc020304c:	000b3783          	ld	a5,0(s6)
ffffffffc0203050:	779c                	ld	a5,40(a5)
ffffffffc0203052:	9782                	jalr	a5
ffffffffc0203054:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc0203056:	8d1fd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc020305a:	65a2                	ld	a1,8(sp)
ffffffffc020305c:	b4f5                	j	ffffffffc0202b48 <pmm_init+0x1bc>
        intr_disable();
ffffffffc020305e:	8cffd0ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc0203062:	000b3783          	ld	a5,0(s6)
ffffffffc0203066:	779c                	ld	a5,40(a5)
ffffffffc0203068:	9782                	jalr	a5
ffffffffc020306a:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc020306c:	8bbfd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc0203070:	bb65                	j	ffffffffc0202e28 <pmm_init+0x49c>
        intr_disable();
ffffffffc0203072:	8bbfd0ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc0203076:	000b3783          	ld	a5,0(s6)
ffffffffc020307a:	779c                	ld	a5,40(a5)
ffffffffc020307c:	9782                	jalr	a5
ffffffffc020307e:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0203080:	8a7fd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc0203084:	b341                	j	ffffffffc0202e04 <pmm_init+0x478>
ffffffffc0203086:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0203088:	8a5fd0ef          	jal	ffffffffc020092c <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc020308c:	000b3783          	ld	a5,0(s6)
ffffffffc0203090:	6522                	ld	a0,8(sp)
ffffffffc0203092:	4585                	li	a1,1
ffffffffc0203094:	739c                	ld	a5,32(a5)
ffffffffc0203096:	9782                	jalr	a5
        intr_enable();
ffffffffc0203098:	88ffd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc020309c:	b3a9                	j	ffffffffc0202de6 <pmm_init+0x45a>
ffffffffc020309e:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02030a0:	88dfd0ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc02030a4:	000b3783          	ld	a5,0(s6)
ffffffffc02030a8:	6522                	ld	a0,8(sp)
ffffffffc02030aa:	4585                	li	a1,1
ffffffffc02030ac:	739c                	ld	a5,32(a5)
ffffffffc02030ae:	9782                	jalr	a5
        intr_enable();
ffffffffc02030b0:	877fd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc02030b4:	b301                	j	ffffffffc0202db4 <pmm_init+0x428>
        intr_disable();
ffffffffc02030b6:	877fd0ef          	jal	ffffffffc020092c <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc02030ba:	000b3783          	ld	a5,0(s6)
ffffffffc02030be:	4505                	li	a0,1
ffffffffc02030c0:	6f9c                	ld	a5,24(a5)
ffffffffc02030c2:	9782                	jalr	a5
ffffffffc02030c4:	842a                	mv	s0,a0
        intr_enable();
ffffffffc02030c6:	861fd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc02030ca:	b3d1                	j	ffffffffc0202e8e <pmm_init+0x502>
        intr_disable();
ffffffffc02030cc:	861fd0ef          	jal	ffffffffc020092c <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc02030d0:	000b3783          	ld	a5,0(s6)
ffffffffc02030d4:	779c                	ld	a5,40(a5)
ffffffffc02030d6:	9782                	jalr	a5
ffffffffc02030d8:	842a                	mv	s0,a0
        intr_enable();
ffffffffc02030da:	84dfd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc02030de:	bded                	j	ffffffffc0202fd8 <pmm_init+0x64c>
ffffffffc02030e0:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02030e2:	84bfd0ef          	jal	ffffffffc020092c <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02030e6:	000b3783          	ld	a5,0(s6)
ffffffffc02030ea:	6522                	ld	a0,8(sp)
ffffffffc02030ec:	4585                	li	a1,1
ffffffffc02030ee:	739c                	ld	a5,32(a5)
ffffffffc02030f0:	9782                	jalr	a5
        intr_enable();
ffffffffc02030f2:	835fd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc02030f6:	b5d1                	j	ffffffffc0202fba <pmm_init+0x62e>
ffffffffc02030f8:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02030fa:	833fd0ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc02030fe:	000b3783          	ld	a5,0(s6)
ffffffffc0203102:	6522                	ld	a0,8(sp)
ffffffffc0203104:	4585                	li	a1,1
ffffffffc0203106:	739c                	ld	a5,32(a5)
ffffffffc0203108:	9782                	jalr	a5
        intr_enable();
ffffffffc020310a:	81dfd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc020310e:	bdad                	j	ffffffffc0202f88 <pmm_init+0x5fc>
        intr_disable();
ffffffffc0203110:	81dfd0ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc0203114:	000b3783          	ld	a5,0(s6)
ffffffffc0203118:	4585                	li	a1,1
ffffffffc020311a:	8522                	mv	a0,s0
ffffffffc020311c:	739c                	ld	a5,32(a5)
ffffffffc020311e:	9782                	jalr	a5
        intr_enable();
ffffffffc0203120:	807fd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc0203124:	bd0d                	j	ffffffffc0202f56 <pmm_init+0x5ca>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0203126:	00004697          	auipc	a3,0x4
ffffffffc020312a:	d2268693          	addi	a3,a3,-734 # ffffffffc0206e48 <etext+0x1418>
ffffffffc020312e:	00003617          	auipc	a2,0x3
ffffffffc0203132:	2b260613          	addi	a2,a2,690 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203136:	26000593          	li	a1,608
ffffffffc020313a:	00003517          	auipc	a0,0x3
ffffffffc020313e:	74650513          	addi	a0,a0,1862 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203142:	af8fd0ef          	jal	ffffffffc020043a <__panic>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0203146:	00004697          	auipc	a3,0x4
ffffffffc020314a:	cc268693          	addi	a3,a3,-830 # ffffffffc0206e08 <etext+0x13d8>
ffffffffc020314e:	00003617          	auipc	a2,0x3
ffffffffc0203152:	29260613          	addi	a2,a2,658 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203156:	25f00593          	li	a1,607
ffffffffc020315a:	00003517          	auipc	a0,0x3
ffffffffc020315e:	72650513          	addi	a0,a0,1830 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203162:	ad8fd0ef          	jal	ffffffffc020043a <__panic>
ffffffffc0203166:	86a2                	mv	a3,s0
ffffffffc0203168:	00003617          	auipc	a2,0x3
ffffffffc020316c:	62860613          	addi	a2,a2,1576 # ffffffffc0206790 <etext+0xd60>
ffffffffc0203170:	25f00593          	li	a1,607
ffffffffc0203174:	00003517          	auipc	a0,0x3
ffffffffc0203178:	70c50513          	addi	a0,a0,1804 # ffffffffc0206880 <etext+0xe50>
ffffffffc020317c:	abefd0ef          	jal	ffffffffc020043a <__panic>
ffffffffc0203180:	cddfe0ef          	jal	ffffffffc0201e5c <pa2page.part.0>
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc0203184:	00003617          	auipc	a2,0x3
ffffffffc0203188:	6b460613          	addi	a2,a2,1716 # ffffffffc0206838 <etext+0xe08>
ffffffffc020318c:	0ea00593          	li	a1,234
ffffffffc0203190:	00003517          	auipc	a0,0x3
ffffffffc0203194:	6f050513          	addi	a0,a0,1776 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203198:	aa2fd0ef          	jal	ffffffffc020043a <__panic>
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc020319c:	00004697          	auipc	a3,0x4
ffffffffc02031a0:	a0468693          	addi	a3,a3,-1532 # ffffffffc0206ba0 <etext+0x1170>
ffffffffc02031a4:	00003617          	auipc	a2,0x3
ffffffffc02031a8:	23c60613          	addi	a2,a2,572 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02031ac:	22900593          	li	a1,553
ffffffffc02031b0:	00003517          	auipc	a0,0x3
ffffffffc02031b4:	6d050513          	addi	a0,a0,1744 # ffffffffc0206880 <etext+0xe50>
ffffffffc02031b8:	a82fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc02031bc:	00004697          	auipc	a3,0x4
ffffffffc02031c0:	9b468693          	addi	a3,a3,-1612 # ffffffffc0206b70 <etext+0x1140>
ffffffffc02031c4:	00003617          	auipc	a2,0x3
ffffffffc02031c8:	21c60613          	addi	a2,a2,540 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02031cc:	22600593          	li	a1,550
ffffffffc02031d0:	00003517          	auipc	a0,0x3
ffffffffc02031d4:	6b050513          	addi	a0,a0,1712 # ffffffffc0206880 <etext+0xe50>
ffffffffc02031d8:	a62fd0ef          	jal	ffffffffc020043a <__panic>
        panic("not enough physical memory for Page descriptors");
ffffffffc02031dc:	00003617          	auipc	a2,0x3
ffffffffc02031e0:	7e460613          	addi	a2,a2,2020 # ffffffffc02069c0 <etext+0xf90>
ffffffffc02031e4:	08d00593          	li	a1,141
ffffffffc02031e8:	00003517          	auipc	a0,0x3
ffffffffc02031ec:	69850513          	addi	a0,a0,1688 # ffffffffc0206880 <etext+0xe50>
ffffffffc02031f0:	a4afd0ef          	jal	ffffffffc020043a <__panic>
        panic("not enough physical memory for Page descriptors");
ffffffffc02031f4:	00003617          	auipc	a2,0x3
ffffffffc02031f8:	7cc60613          	addi	a2,a2,1996 # ffffffffc02069c0 <etext+0xf90>
ffffffffc02031fc:	08900593          	li	a1,137
ffffffffc0203200:	00003517          	auipc	a0,0x3
ffffffffc0203204:	68050513          	addi	a0,a0,1664 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203208:	a32fd0ef          	jal	ffffffffc020043a <__panic>
    assert(*ptep & PTE_U);
ffffffffc020320c:	00004697          	auipc	a3,0x4
ffffffffc0203210:	a9c68693          	addi	a3,a3,-1380 # ffffffffc0206ca8 <etext+0x1278>
ffffffffc0203214:	00003617          	auipc	a2,0x3
ffffffffc0203218:	1cc60613          	addi	a2,a2,460 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020321c:	23400593          	li	a1,564
ffffffffc0203220:	00003517          	auipc	a0,0x3
ffffffffc0203224:	66050513          	addi	a0,a0,1632 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203228:	a12fd0ef          	jal	ffffffffc020043a <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc020322c:	00004697          	auipc	a3,0x4
ffffffffc0203230:	a4468693          	addi	a3,a3,-1468 # ffffffffc0206c70 <etext+0x1240>
ffffffffc0203234:	00003617          	auipc	a2,0x3
ffffffffc0203238:	1ac60613          	addi	a2,a2,428 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020323c:	23300593          	li	a1,563
ffffffffc0203240:	00003517          	auipc	a0,0x3
ffffffffc0203244:	64050513          	addi	a0,a0,1600 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203248:	9f2fd0ef          	jal	ffffffffc020043a <__panic>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc020324c:	00004697          	auipc	a3,0x4
ffffffffc0203250:	9b468693          	addi	a3,a3,-1612 # ffffffffc0206c00 <etext+0x11d0>
ffffffffc0203254:	00003617          	auipc	a2,0x3
ffffffffc0203258:	18c60613          	addi	a2,a2,396 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020325c:	22f00593          	li	a1,559
ffffffffc0203260:	00003517          	auipc	a0,0x3
ffffffffc0203264:	62050513          	addi	a0,a0,1568 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203268:	9d2fd0ef          	jal	ffffffffc020043a <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc020326c:	86d6                	mv	a3,s5
ffffffffc020326e:	00003617          	auipc	a2,0x3
ffffffffc0203272:	52260613          	addi	a2,a2,1314 # ffffffffc0206790 <etext+0xd60>
ffffffffc0203276:	22e00593          	li	a1,558
ffffffffc020327a:	00003517          	auipc	a0,0x3
ffffffffc020327e:	60650513          	addi	a0,a0,1542 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203282:	9b8fd0ef          	jal	ffffffffc020043a <__panic>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc0203286:	00004697          	auipc	a3,0x4
ffffffffc020328a:	87a68693          	addi	a3,a3,-1926 # ffffffffc0206b00 <etext+0x10d0>
ffffffffc020328e:	00003617          	auipc	a2,0x3
ffffffffc0203292:	15260613          	addi	a2,a2,338 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203296:	22100593          	li	a1,545
ffffffffc020329a:	00003517          	auipc	a0,0x3
ffffffffc020329e:	5e650513          	addi	a0,a0,1510 # ffffffffc0206880 <etext+0xe50>
ffffffffc02032a2:	998fd0ef          	jal	ffffffffc020043a <__panic>
    assert(npage <= KERNTOP / PGSIZE);
ffffffffc02032a6:	00004697          	auipc	a3,0x4
ffffffffc02032aa:	83a68693          	addi	a3,a3,-1990 # ffffffffc0206ae0 <etext+0x10b0>
ffffffffc02032ae:	00003617          	auipc	a2,0x3
ffffffffc02032b2:	13260613          	addi	a2,a2,306 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02032b6:	22000593          	li	a1,544
ffffffffc02032ba:	00003517          	auipc	a0,0x3
ffffffffc02032be:	5c650513          	addi	a0,a0,1478 # ffffffffc0206880 <etext+0xe50>
ffffffffc02032c2:	978fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc02032c6:	00004697          	auipc	a3,0x4
ffffffffc02032ca:	96a68693          	addi	a3,a3,-1686 # ffffffffc0206c30 <etext+0x1200>
ffffffffc02032ce:	00003617          	auipc	a2,0x3
ffffffffc02032d2:	11260613          	addi	a2,a2,274 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02032d6:	23200593          	li	a1,562
ffffffffc02032da:	00003517          	auipc	a0,0x3
ffffffffc02032de:	5a650513          	addi	a0,a0,1446 # ffffffffc0206880 <etext+0xe50>
ffffffffc02032e2:	958fd0ef          	jal	ffffffffc020043a <__panic>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc02032e6:	00004697          	auipc	a3,0x4
ffffffffc02032ea:	85a68693          	addi	a3,a3,-1958 # ffffffffc0206b40 <etext+0x1110>
ffffffffc02032ee:	00003617          	auipc	a2,0x3
ffffffffc02032f2:	0f260613          	addi	a2,a2,242 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02032f6:	22200593          	li	a1,546
ffffffffc02032fa:	00003517          	auipc	a0,0x3
ffffffffc02032fe:	58650513          	addi	a0,a0,1414 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203302:	938fd0ef          	jal	ffffffffc020043a <__panic>
        panic("no complete physical page remains after reservations");
ffffffffc0203306:	00003617          	auipc	a2,0x3
ffffffffc020330a:	6ea60613          	addi	a2,a2,1770 # ffffffffc02069f0 <etext+0xfc0>
ffffffffc020330e:	0a100593          	li	a1,161
ffffffffc0203312:	00003517          	auipc	a0,0x3
ffffffffc0203316:	56e50513          	addi	a0,a0,1390 # ffffffffc0206880 <etext+0xe50>
ffffffffc020331a:	920fd0ef          	jal	ffffffffc020043a <__panic>
        panic("no complete physical page remains after reservations");
ffffffffc020331e:	00003617          	auipc	a2,0x3
ffffffffc0203322:	6d260613          	addi	a2,a2,1746 # ffffffffc02069f0 <etext+0xfc0>
ffffffffc0203326:	09d00593          	li	a1,157
ffffffffc020332a:	00003517          	auipc	a0,0x3
ffffffffc020332e:	55650513          	addi	a0,a0,1366 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203332:	908fd0ef          	jal	ffffffffc020043a <__panic>
    assert(strlen((const char *)0x100) == 0);
ffffffffc0203336:	00004697          	auipc	a3,0x4
ffffffffc020333a:	c4a68693          	addi	a3,a3,-950 # ffffffffc0206f80 <etext+0x1550>
ffffffffc020333e:	00003617          	auipc	a2,0x3
ffffffffc0203342:	0a260613          	addi	a2,a2,162 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203346:	27100593          	li	a1,625
ffffffffc020334a:	00003517          	auipc	a0,0x3
ffffffffc020334e:	53650513          	addi	a0,a0,1334 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203352:	8e8fd0ef          	jal	ffffffffc020043a <__panic>
    assert(boot_pgdir_va[0] == 0);
ffffffffc0203356:	00004697          	auipc	a3,0x4
ffffffffc020335a:	b0a68693          	addi	a3,a3,-1270 # ffffffffc0206e60 <etext+0x1430>
ffffffffc020335e:	00003617          	auipc	a2,0x3
ffffffffc0203362:	08260613          	addi	a2,a2,130 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203366:	26300593          	li	a1,611
ffffffffc020336a:	00003517          	auipc	a0,0x3
ffffffffc020336e:	51650513          	addi	a0,a0,1302 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203372:	8c8fd0ef          	jal	ffffffffc020043a <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0203376:	00004697          	auipc	a3,0x4
ffffffffc020337a:	a4a68693          	addi	a3,a3,-1462 # ffffffffc0206dc0 <etext+0x1390>
ffffffffc020337e:	00003617          	auipc	a2,0x3
ffffffffc0203382:	06260613          	addi	a2,a2,98 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203386:	25000593          	li	a1,592
ffffffffc020338a:	00003517          	auipc	a0,0x3
ffffffffc020338e:	4f650513          	addi	a0,a0,1270 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203392:	8a8fd0ef          	jal	ffffffffc020043a <__panic>
    return KADDR(page2pa(page));
ffffffffc0203396:	00003617          	auipc	a2,0x3
ffffffffc020339a:	3fa60613          	addi	a2,a2,1018 # ffffffffc0206790 <etext+0xd60>
ffffffffc020339e:	07100593          	li	a1,113
ffffffffc02033a2:	00003517          	auipc	a0,0x3
ffffffffc02033a6:	41650513          	addi	a0,a0,1046 # ffffffffc02067b8 <etext+0xd88>
ffffffffc02033aa:	890fd0ef          	jal	ffffffffc020043a <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc02033ae:	00003617          	auipc	a2,0x3
ffffffffc02033b2:	3e260613          	addi	a2,a2,994 # ffffffffc0206790 <etext+0xd60>
ffffffffc02033b6:	22d00593          	li	a1,557
ffffffffc02033ba:	00003517          	auipc	a0,0x3
ffffffffc02033be:	4c650513          	addi	a0,a0,1222 # ffffffffc0206880 <etext+0xe50>
ffffffffc02033c2:	878fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p1) == 1);
ffffffffc02033c6:	00004697          	auipc	a3,0x4
ffffffffc02033ca:	82268693          	addi	a3,a3,-2014 # ffffffffc0206be8 <etext+0x11b8>
ffffffffc02033ce:	00003617          	auipc	a2,0x3
ffffffffc02033d2:	01260613          	addi	a2,a2,18 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02033d6:	22b00593          	li	a1,555
ffffffffc02033da:	00003517          	auipc	a0,0x3
ffffffffc02033de:	4a650513          	addi	a0,a0,1190 # ffffffffc0206880 <etext+0xe50>
ffffffffc02033e2:	858fd0ef          	jal	ffffffffc020043a <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc02033e6:	00003697          	auipc	a3,0x3
ffffffffc02033ea:	7ea68693          	addi	a3,a3,2026 # ffffffffc0206bd0 <etext+0x11a0>
ffffffffc02033ee:	00003617          	auipc	a2,0x3
ffffffffc02033f2:	ff260613          	addi	a2,a2,-14 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02033f6:	22a00593          	li	a1,554
ffffffffc02033fa:	00003517          	auipc	a0,0x3
ffffffffc02033fe:	48650513          	addi	a0,a0,1158 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203402:	838fd0ef          	jal	ffffffffc020043a <__panic>
ffffffffc0203406:	a73fe0ef          	jal	ffffffffc0201e78 <pte2page.part.0>
    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc020340a:	00004697          	auipc	a3,0x4
ffffffffc020340e:	98668693          	addi	a3,a3,-1658 # ffffffffc0206d90 <etext+0x1360>
ffffffffc0203412:	00003617          	auipc	a2,0x3
ffffffffc0203416:	fce60613          	addi	a2,a2,-50 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020341a:	24800593          	li	a1,584
ffffffffc020341e:	00003517          	auipc	a0,0x3
ffffffffc0203422:	46250513          	addi	a0,a0,1122 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203426:	814fd0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p2) == 0);
ffffffffc020342a:	00004697          	auipc	a3,0x4
ffffffffc020342e:	91e68693          	addi	a3,a3,-1762 # ffffffffc0206d48 <etext+0x1318>
ffffffffc0203432:	00003617          	auipc	a2,0x3
ffffffffc0203436:	fae60613          	addi	a2,a2,-82 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020343a:	24600593          	li	a1,582
ffffffffc020343e:	00003517          	auipc	a0,0x3
ffffffffc0203442:	44250513          	addi	a0,a0,1090 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203446:	ff5fc0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p1) == 0);
ffffffffc020344a:	00004697          	auipc	a3,0x4
ffffffffc020344e:	92e68693          	addi	a3,a3,-1746 # ffffffffc0206d78 <etext+0x1348>
ffffffffc0203452:	00003617          	auipc	a2,0x3
ffffffffc0203456:	f8e60613          	addi	a2,a2,-114 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020345a:	24500593          	li	a1,581
ffffffffc020345e:	00003517          	auipc	a0,0x3
ffffffffc0203462:	42250513          	addi	a0,a0,1058 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203466:	fd5fc0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p2) == 0);
ffffffffc020346a:	00004697          	auipc	a3,0x4
ffffffffc020346e:	8de68693          	addi	a3,a3,-1826 # ffffffffc0206d48 <etext+0x1318>
ffffffffc0203472:	00003617          	auipc	a2,0x3
ffffffffc0203476:	f6e60613          	addi	a2,a2,-146 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020347a:	24200593          	li	a1,578
ffffffffc020347e:	00003517          	auipc	a0,0x3
ffffffffc0203482:	40250513          	addi	a0,a0,1026 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203486:	fb5fc0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p1) == 1);
ffffffffc020348a:	00003697          	auipc	a3,0x3
ffffffffc020348e:	75e68693          	addi	a3,a3,1886 # ffffffffc0206be8 <etext+0x11b8>
ffffffffc0203492:	00003617          	auipc	a2,0x3
ffffffffc0203496:	f4e60613          	addi	a2,a2,-178 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020349a:	24100593          	li	a1,577
ffffffffc020349e:	00003517          	auipc	a0,0x3
ffffffffc02034a2:	3e250513          	addi	a0,a0,994 # ffffffffc0206880 <etext+0xe50>
ffffffffc02034a6:	f95fc0ef          	jal	ffffffffc020043a <__panic>
    assert((*ptep & PTE_U) == 0);
ffffffffc02034aa:	00004697          	auipc	a3,0x4
ffffffffc02034ae:	8b668693          	addi	a3,a3,-1866 # ffffffffc0206d60 <etext+0x1330>
ffffffffc02034b2:	00003617          	auipc	a2,0x3
ffffffffc02034b6:	f2e60613          	addi	a2,a2,-210 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02034ba:	23e00593          	li	a1,574
ffffffffc02034be:	00003517          	auipc	a0,0x3
ffffffffc02034c2:	3c250513          	addi	a0,a0,962 # ffffffffc0206880 <etext+0xe50>
ffffffffc02034c6:	f75fc0ef          	jal	ffffffffc020043a <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc02034ca:	00003697          	auipc	a3,0x3
ffffffffc02034ce:	70668693          	addi	a3,a3,1798 # ffffffffc0206bd0 <etext+0x11a0>
ffffffffc02034d2:	00003617          	auipc	a2,0x3
ffffffffc02034d6:	f0e60613          	addi	a2,a2,-242 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02034da:	23d00593          	li	a1,573
ffffffffc02034de:	00003517          	auipc	a0,0x3
ffffffffc02034e2:	3a250513          	addi	a0,a0,930 # ffffffffc0206880 <etext+0xe50>
ffffffffc02034e6:	f55fc0ef          	jal	ffffffffc020043a <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc02034ea:	00003697          	auipc	a3,0x3
ffffffffc02034ee:	78668693          	addi	a3,a3,1926 # ffffffffc0206c70 <etext+0x1240>
ffffffffc02034f2:	00003617          	auipc	a2,0x3
ffffffffc02034f6:	eee60613          	addi	a2,a2,-274 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02034fa:	23c00593          	li	a1,572
ffffffffc02034fe:	00003517          	auipc	a0,0x3
ffffffffc0203502:	38250513          	addi	a0,a0,898 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203506:	f35fc0ef          	jal	ffffffffc020043a <__panic>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc020350a:	00004697          	auipc	a3,0x4
ffffffffc020350e:	a3e68693          	addi	a3,a3,-1474 # ffffffffc0206f48 <etext+0x1518>
ffffffffc0203512:	00003617          	auipc	a2,0x3
ffffffffc0203516:	ece60613          	addi	a2,a2,-306 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020351a:	26e00593          	li	a1,622
ffffffffc020351e:	00003517          	auipc	a0,0x3
ffffffffc0203522:	36250513          	addi	a0,a0,866 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203526:	f15fc0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p) == 2);
ffffffffc020352a:	00004697          	auipc	a3,0x4
ffffffffc020352e:	9ee68693          	addi	a3,a3,-1554 # ffffffffc0206f18 <etext+0x14e8>
ffffffffc0203532:	00003617          	auipc	a2,0x3
ffffffffc0203536:	eae60613          	addi	a2,a2,-338 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020353a:	26a00593          	li	a1,618
ffffffffc020353e:	00003517          	auipc	a0,0x3
ffffffffc0203542:	34250513          	addi	a0,a0,834 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203546:	ef5fc0ef          	jal	ffffffffc020043a <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc020354a:	00004697          	auipc	a3,0x4
ffffffffc020354e:	98668693          	addi	a3,a3,-1658 # ffffffffc0206ed0 <etext+0x14a0>
ffffffffc0203552:	00003617          	auipc	a2,0x3
ffffffffc0203556:	e8e60613          	addi	a2,a2,-370 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020355a:	26900593          	li	a1,617
ffffffffc020355e:	00003517          	auipc	a0,0x3
ffffffffc0203562:	32250513          	addi	a0,a0,802 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203566:	ed5fc0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p) == 1);
ffffffffc020356a:	00004697          	auipc	a3,0x4
ffffffffc020356e:	94e68693          	addi	a3,a3,-1714 # ffffffffc0206eb8 <etext+0x1488>
ffffffffc0203572:	00003617          	auipc	a2,0x3
ffffffffc0203576:	e6e60613          	addi	a2,a2,-402 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020357a:	26800593          	li	a1,616
ffffffffc020357e:	00003517          	auipc	a0,0x3
ffffffffc0203582:	30250513          	addi	a0,a0,770 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203586:	eb5fc0ef          	jal	ffffffffc020043a <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc020358a:	00004697          	auipc	a3,0x4
ffffffffc020358e:	8ee68693          	addi	a3,a3,-1810 # ffffffffc0206e78 <etext+0x1448>
ffffffffc0203592:	00003617          	auipc	a2,0x3
ffffffffc0203596:	e4e60613          	addi	a2,a2,-434 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020359a:	26700593          	li	a1,615
ffffffffc020359e:	00003517          	auipc	a0,0x3
ffffffffc02035a2:	2e250513          	addi	a0,a0,738 # ffffffffc0206880 <etext+0xe50>
ffffffffc02035a6:	e95fc0ef          	jal	ffffffffc020043a <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc02035aa:	00004697          	auipc	a3,0x4
ffffffffc02035ae:	81668693          	addi	a3,a3,-2026 # ffffffffc0206dc0 <etext+0x1390>
ffffffffc02035b2:	00003617          	auipc	a2,0x3
ffffffffc02035b6:	e2e60613          	addi	a2,a2,-466 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02035ba:	27a00593          	li	a1,634
ffffffffc02035be:	00003517          	auipc	a0,0x3
ffffffffc02035c2:	2c250513          	addi	a0,a0,706 # ffffffffc0206880 <etext+0xe50>
ffffffffc02035c6:	e75fc0ef          	jal	ffffffffc020043a <__panic>
        panic("physical memory does not contain the kernel");
ffffffffc02035ca:	00003617          	auipc	a2,0x3
ffffffffc02035ce:	3c660613          	addi	a2,a2,966 # ffffffffc0206990 <etext+0xf60>
ffffffffc02035d2:	07700593          	li	a1,119
ffffffffc02035d6:	00003517          	auipc	a0,0x3
ffffffffc02035da:	2aa50513          	addi	a0,a0,682 # ffffffffc0206880 <etext+0xe50>
ffffffffc02035de:	e5dfc0ef          	jal	ffffffffc020043a <__panic>
        panic("invalid physical memory range in device tree");
ffffffffc02035e2:	00003617          	auipc	a2,0x3
ffffffffc02035e6:	37e60613          	addi	a2,a2,894 # ffffffffc0206960 <etext+0xf30>
ffffffffc02035ea:	06f00593          	li	a1,111
ffffffffc02035ee:	00003517          	auipc	a0,0x3
ffffffffc02035f2:	29250513          	addi	a0,a0,658 # ffffffffc0206880 <etext+0xe50>
ffffffffc02035f6:	e45fc0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p2) == 0);
ffffffffc02035fa:	00003697          	auipc	a3,0x3
ffffffffc02035fe:	74e68693          	addi	a3,a3,1870 # ffffffffc0206d48 <etext+0x1318>
ffffffffc0203602:	00003617          	auipc	a2,0x3
ffffffffc0203606:	dde60613          	addi	a2,a2,-546 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020360a:	23b00593          	li	a1,571
ffffffffc020360e:	00003517          	auipc	a0,0x3
ffffffffc0203612:	27250513          	addi	a0,a0,626 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203616:	e25fc0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p1) == 2);
ffffffffc020361a:	00003697          	auipc	a3,0x3
ffffffffc020361e:	71668693          	addi	a3,a3,1814 # ffffffffc0206d30 <etext+0x1300>
ffffffffc0203622:	00003617          	auipc	a2,0x3
ffffffffc0203626:	dbe60613          	addi	a2,a2,-578 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020362a:	23a00593          	li	a1,570
ffffffffc020362e:	00003517          	auipc	a0,0x3
ffffffffc0203632:	25250513          	addi	a0,a0,594 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203636:	e05fc0ef          	jal	ffffffffc020043a <__panic>
    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc020363a:	00003697          	auipc	a3,0x3
ffffffffc020363e:	6c668693          	addi	a3,a3,1734 # ffffffffc0206d00 <etext+0x12d0>
ffffffffc0203642:	00003617          	auipc	a2,0x3
ffffffffc0203646:	d9e60613          	addi	a2,a2,-610 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020364a:	23900593          	li	a1,569
ffffffffc020364e:	00003517          	auipc	a0,0x3
ffffffffc0203652:	23250513          	addi	a0,a0,562 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203656:	de5fc0ef          	jal	ffffffffc020043a <__panic>
    assert(page_ref(p2) == 1);
ffffffffc020365a:	00003697          	auipc	a3,0x3
ffffffffc020365e:	68e68693          	addi	a3,a3,1678 # ffffffffc0206ce8 <etext+0x12b8>
ffffffffc0203662:	00003617          	auipc	a2,0x3
ffffffffc0203666:	d7e60613          	addi	a2,a2,-642 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020366a:	23700593          	li	a1,567
ffffffffc020366e:	00003517          	auipc	a0,0x3
ffffffffc0203672:	21250513          	addi	a0,a0,530 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203676:	dc5fc0ef          	jal	ffffffffc020043a <__panic>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc020367a:	00003697          	auipc	a3,0x3
ffffffffc020367e:	64e68693          	addi	a3,a3,1614 # ffffffffc0206cc8 <etext+0x1298>
ffffffffc0203682:	00003617          	auipc	a2,0x3
ffffffffc0203686:	d5e60613          	addi	a2,a2,-674 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020368a:	23600593          	li	a1,566
ffffffffc020368e:	00003517          	auipc	a0,0x3
ffffffffc0203692:	1f250513          	addi	a0,a0,498 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203696:	da5fc0ef          	jal	ffffffffc020043a <__panic>
    assert(*ptep & PTE_W);
ffffffffc020369a:	00003697          	auipc	a3,0x3
ffffffffc020369e:	61e68693          	addi	a3,a3,1566 # ffffffffc0206cb8 <etext+0x1288>
ffffffffc02036a2:	00003617          	auipc	a2,0x3
ffffffffc02036a6:	d3e60613          	addi	a2,a2,-706 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02036aa:	23500593          	li	a1,565
ffffffffc02036ae:	00003517          	auipc	a0,0x3
ffffffffc02036b2:	1d250513          	addi	a0,a0,466 # ffffffffc0206880 <etext+0xe50>
ffffffffc02036b6:	d85fc0ef          	jal	ffffffffc020043a <__panic>
        panic("physical memory does not contain the kernel");
ffffffffc02036ba:	00003617          	auipc	a2,0x3
ffffffffc02036be:	2d660613          	addi	a2,a2,726 # ffffffffc0206990 <etext+0xf60>
ffffffffc02036c2:	08000593          	li	a1,128
ffffffffc02036c6:	00003517          	auipc	a0,0x3
ffffffffc02036ca:	1ba50513          	addi	a0,a0,442 # ffffffffc0206880 <etext+0xe50>
ffffffffc02036ce:	d6dfc0ef          	jal	ffffffffc020043a <__panic>
    kernel_end_pa = PADDR((uintptr_t)end);
ffffffffc02036d2:	00003617          	auipc	a2,0x3
ffffffffc02036d6:	16660613          	addi	a2,a2,358 # ffffffffc0206838 <etext+0xe08>
ffffffffc02036da:	07e00593          	li	a1,126
ffffffffc02036de:	00003517          	auipc	a0,0x3
ffffffffc02036e2:	1a250513          	addi	a0,a0,418 # ffffffffc0206880 <etext+0xe50>
ffffffffc02036e6:	d55fc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc02036ea <pgdir_alloc_page>:
{
ffffffffc02036ea:	7179                	addi	sp,sp,-48
ffffffffc02036ec:	ec26                	sd	s1,24(sp)
ffffffffc02036ee:	e44e                	sd	s3,8(sp)
ffffffffc02036f0:	e052                	sd	s4,0(sp)
ffffffffc02036f2:	f406                	sd	ra,40(sp)
ffffffffc02036f4:	f022                	sd	s0,32(sp)
ffffffffc02036f6:	e84a                	sd	s2,16(sp)
ffffffffc02036f8:	8a2a                	mv	s4,a0
ffffffffc02036fa:	84ae                	mv	s1,a1
ffffffffc02036fc:	89b2                	mv	s3,a2
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02036fe:	100027f3          	csrr	a5,sstatus
ffffffffc0203702:	8b89                	andi	a5,a5,2
ffffffffc0203704:	e3a9                	bnez	a5,ffffffffc0203746 <pgdir_alloc_page+0x5c>
        page = pmm_manager->alloc_pages(n);
ffffffffc0203706:	00098917          	auipc	s2,0x98
ffffffffc020370a:	bc290913          	addi	s2,s2,-1086 # ffffffffc029b2c8 <pmm_manager>
ffffffffc020370e:	00093783          	ld	a5,0(s2)
ffffffffc0203712:	4505                	li	a0,1
ffffffffc0203714:	6f9c                	ld	a5,24(a5)
ffffffffc0203716:	9782                	jalr	a5
ffffffffc0203718:	842a                	mv	s0,a0
    if (page != NULL)
ffffffffc020371a:	c429                	beqz	s0,ffffffffc0203764 <pgdir_alloc_page+0x7a>
        if (page_insert(pgdir, page, la, perm) != 0)
ffffffffc020371c:	86ce                	mv	a3,s3
ffffffffc020371e:	8626                	mv	a2,s1
ffffffffc0203720:	85a2                	mv	a1,s0
ffffffffc0203722:	8552                	mv	a0,s4
ffffffffc0203724:	e6dfe0ef          	jal	ffffffffc0202590 <page_insert>
ffffffffc0203728:	e121                	bnez	a0,ffffffffc0203768 <pgdir_alloc_page+0x7e>
        assert(page_ref(page) == 1);
ffffffffc020372a:	4018                	lw	a4,0(s0)
        page->pra_vaddr = la;
ffffffffc020372c:	fc04                	sd	s1,56(s0)
        assert(page_ref(page) == 1);
ffffffffc020372e:	4785                	li	a5,1
ffffffffc0203730:	06f71463          	bne	a4,a5,ffffffffc0203798 <pgdir_alloc_page+0xae>
}
ffffffffc0203734:	70a2                	ld	ra,40(sp)
ffffffffc0203736:	8522                	mv	a0,s0
ffffffffc0203738:	7402                	ld	s0,32(sp)
ffffffffc020373a:	64e2                	ld	s1,24(sp)
ffffffffc020373c:	6942                	ld	s2,16(sp)
ffffffffc020373e:	69a2                	ld	s3,8(sp)
ffffffffc0203740:	6a02                	ld	s4,0(sp)
ffffffffc0203742:	6145                	addi	sp,sp,48
ffffffffc0203744:	8082                	ret
        intr_disable();
ffffffffc0203746:	9e6fd0ef          	jal	ffffffffc020092c <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc020374a:	00098917          	auipc	s2,0x98
ffffffffc020374e:	b7e90913          	addi	s2,s2,-1154 # ffffffffc029b2c8 <pmm_manager>
ffffffffc0203752:	00093783          	ld	a5,0(s2)
ffffffffc0203756:	4505                	li	a0,1
ffffffffc0203758:	6f9c                	ld	a5,24(a5)
ffffffffc020375a:	9782                	jalr	a5
ffffffffc020375c:	842a                	mv	s0,a0
        intr_enable();
ffffffffc020375e:	9c8fd0ef          	jal	ffffffffc0200926 <intr_enable>
    if (page != NULL)
ffffffffc0203762:	fc4d                	bnez	s0,ffffffffc020371c <pgdir_alloc_page+0x32>
            return NULL;
ffffffffc0203764:	4401                	li	s0,0
ffffffffc0203766:	b7f9                	j	ffffffffc0203734 <pgdir_alloc_page+0x4a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0203768:	100027f3          	csrr	a5,sstatus
ffffffffc020376c:	8b89                	andi	a5,a5,2
ffffffffc020376e:	eb89                	bnez	a5,ffffffffc0203780 <pgdir_alloc_page+0x96>
        pmm_manager->free_pages(base, n);
ffffffffc0203770:	00093783          	ld	a5,0(s2)
ffffffffc0203774:	8522                	mv	a0,s0
ffffffffc0203776:	4585                	li	a1,1
ffffffffc0203778:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc020377a:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc020377c:	9782                	jalr	a5
    if (flag)
ffffffffc020377e:	bf5d                	j	ffffffffc0203734 <pgdir_alloc_page+0x4a>
        intr_disable();
ffffffffc0203780:	9acfd0ef          	jal	ffffffffc020092c <intr_disable>
ffffffffc0203784:	00093783          	ld	a5,0(s2)
ffffffffc0203788:	8522                	mv	a0,s0
ffffffffc020378a:	4585                	li	a1,1
ffffffffc020378c:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc020378e:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc0203790:	9782                	jalr	a5
        intr_enable();
ffffffffc0203792:	994fd0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc0203796:	bf79                	j	ffffffffc0203734 <pgdir_alloc_page+0x4a>
        assert(page_ref(page) == 1);
ffffffffc0203798:	00004697          	auipc	a3,0x4
ffffffffc020379c:	83068693          	addi	a3,a3,-2000 # ffffffffc0206fc8 <etext+0x1598>
ffffffffc02037a0:	00003617          	auipc	a2,0x3
ffffffffc02037a4:	c4060613          	addi	a2,a2,-960 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02037a8:	20700593          	li	a1,519
ffffffffc02037ac:	00003517          	auipc	a0,0x3
ffffffffc02037b0:	0d450513          	addi	a0,a0,212 # ffffffffc0206880 <etext+0xe50>
ffffffffc02037b4:	c87fc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc02037b8 <print_pgdir>:

void print_pgdir(void)
{
ffffffffc02037b8:	1141                	addi	sp,sp,-16
ffffffffc02037ba:	e406                	sd	ra,8(sp)
ffffffffc02037bc:	e022                	sd	s0,0(sp)
    uintptr_t satp = read_csr(satp);
ffffffffc02037be:	18002473          	csrr	s0,satp
    uintptr_t root_pa = (satp & (((uintptr_t)1 << 44) - 1)) << PGSHIFT;
ffffffffc02037c2:	fff007b7          	lui	a5,0xfff00
ffffffffc02037c6:	83a1                	srli	a5,a5,0x8
ffffffffc02037c8:	0432                	slli	s0,s0,0xc

    cprintf("User page table:\n");
ffffffffc02037ca:	00004517          	auipc	a0,0x4
ffffffffc02037ce:	81650513          	addi	a0,a0,-2026 # ffffffffc0206fe0 <etext+0x15b0>
    uintptr_t root_pa = (satp & (((uintptr_t)1 << 44) - 1)) << PGSHIFT;
ffffffffc02037d2:	8c7d                	and	s0,s0,a5
    cprintf("User page table:\n");
ffffffffc02037d4:	9c1fc0ef          	jal	ffffffffc0200194 <cprintf>
    print_user_mappings(KADDR(root_pa), 0, PDX1SHIFT);
ffffffffc02037d8:	00c45793          	srli	a5,s0,0xc
ffffffffc02037dc:	00098717          	auipc	a4,0x98
ffffffffc02037e0:	b0c73703          	ld	a4,-1268(a4) # ffffffffc029b2e8 <npage>
ffffffffc02037e4:	00e7fe63          	bgeu	a5,a4,ffffffffc0203800 <print_pgdir+0x48>
ffffffffc02037e8:	00098517          	auipc	a0,0x98
ffffffffc02037ec:	af853503          	ld	a0,-1288(a0) # ffffffffc029b2e0 <va_pa_offset>
ffffffffc02037f0:	9522                	add	a0,a0,s0
}
ffffffffc02037f2:	6402                	ld	s0,0(sp)
ffffffffc02037f4:	60a2                	ld	ra,8(sp)
    print_user_mappings(KADDR(root_pa), 0, PDX1SHIFT);
ffffffffc02037f6:	4679                	li	a2,30
ffffffffc02037f8:	4581                	li	a1,0
}
ffffffffc02037fa:	0141                	addi	sp,sp,16
    print_user_mappings(KADDR(root_pa), 0, PDX1SHIFT);
ffffffffc02037fc:	d48fe06f          	j	ffffffffc0201d44 <print_user_mappings>
ffffffffc0203800:	86a2                	mv	a3,s0
ffffffffc0203802:	00003617          	auipc	a2,0x3
ffffffffc0203806:	f8e60613          	addi	a2,a2,-114 # ffffffffc0206790 <etext+0xd60>
ffffffffc020380a:	2dc00593          	li	a1,732
ffffffffc020380e:	00003517          	auipc	a0,0x3
ffffffffc0203812:	07250513          	addi	a0,a0,114 # ffffffffc0206880 <etext+0xe50>
ffffffffc0203816:	c25fc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc020381a <check_vma_overlap.part.0>:
    return vma;
}

// check_vma_overlap - check if vma1 overlaps vma2 ?
static inline void
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc020381a:	1141                	addi	sp,sp,-16
{
    assert(prev->vm_start < prev->vm_end);
    assert(prev->vm_end <= next->vm_start);
    assert(next->vm_start < next->vm_end);
ffffffffc020381c:	00003697          	auipc	a3,0x3
ffffffffc0203820:	7dc68693          	addi	a3,a3,2012 # ffffffffc0206ff8 <etext+0x15c8>
ffffffffc0203824:	00003617          	auipc	a2,0x3
ffffffffc0203828:	bbc60613          	addi	a2,a2,-1092 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020382c:	07400593          	li	a1,116
ffffffffc0203830:	00003517          	auipc	a0,0x3
ffffffffc0203834:	7e850513          	addi	a0,a0,2024 # ffffffffc0207018 <etext+0x15e8>
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc0203838:	e406                	sd	ra,8(sp)
    assert(next->vm_start < next->vm_end);
ffffffffc020383a:	c01fc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc020383e <mm_create>:
{
ffffffffc020383e:	1141                	addi	sp,sp,-16
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203840:	04000513          	li	a0,64
{
ffffffffc0203844:	e406                	sd	ra,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203846:	b5efe0ef          	jal	ffffffffc0201ba4 <kmalloc>
    if (mm != NULL)
ffffffffc020384a:	cd19                	beqz	a0,ffffffffc0203868 <mm_create+0x2a>
ffffffffc020384c:	e508                	sd	a0,8(a0)
ffffffffc020384e:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203850:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203854:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc0203858:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc020385c:	02053423          	sd	zero,40(a0)
}

static inline void
set_mm_count(struct mm_struct *mm, int val)
{
    mm->mm_count = val;
ffffffffc0203860:	02052823          	sw	zero,48(a0)
typedef volatile bool lock_t;

static inline void
lock_init(lock_t *lock)
{
    *lock = 0;
ffffffffc0203864:	02053c23          	sd	zero,56(a0)
}
ffffffffc0203868:	60a2                	ld	ra,8(sp)
ffffffffc020386a:	0141                	addi	sp,sp,16
ffffffffc020386c:	8082                	ret

ffffffffc020386e <find_vma>:
{
ffffffffc020386e:	86aa                	mv	a3,a0
    if (mm != NULL)
ffffffffc0203870:	c505                	beqz	a0,ffffffffc0203898 <find_vma+0x2a>
        vma = mm->mmap_cache;
ffffffffc0203872:	6908                	ld	a0,16(a0)
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc0203874:	c501                	beqz	a0,ffffffffc020387c <find_vma+0xe>
ffffffffc0203876:	651c                	ld	a5,8(a0)
ffffffffc0203878:	02f5f663          	bgeu	a1,a5,ffffffffc02038a4 <find_vma+0x36>
    return listelm->next;
ffffffffc020387c:	669c                	ld	a5,8(a3)
            while ((le = list_next(le)) != list)
ffffffffc020387e:	00f68d63          	beq	a3,a5,ffffffffc0203898 <find_vma+0x2a>
                if (vma->vm_start <= addr && addr < vma->vm_end)
ffffffffc0203882:	fe87b703          	ld	a4,-24(a5) # ffffffffffefffe8 <end+0x3fc64cd0>
ffffffffc0203886:	00e5e663          	bltu	a1,a4,ffffffffc0203892 <find_vma+0x24>
ffffffffc020388a:	ff07b703          	ld	a4,-16(a5)
ffffffffc020388e:	00e5e763          	bltu	a1,a4,ffffffffc020389c <find_vma+0x2e>
ffffffffc0203892:	679c                	ld	a5,8(a5)
            while ((le = list_next(le)) != list)
ffffffffc0203894:	fef697e3          	bne	a3,a5,ffffffffc0203882 <find_vma+0x14>
    struct vma_struct *vma = NULL;
ffffffffc0203898:	4501                	li	a0,0
}
ffffffffc020389a:	8082                	ret
                vma = le2vma(le, list_link);
ffffffffc020389c:	fe078513          	addi	a0,a5,-32
            mm->mmap_cache = vma;
ffffffffc02038a0:	ea88                	sd	a0,16(a3)
ffffffffc02038a2:	8082                	ret
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc02038a4:	691c                	ld	a5,16(a0)
ffffffffc02038a6:	fcf5fbe3          	bgeu	a1,a5,ffffffffc020387c <find_vma+0xe>
            mm->mmap_cache = vma;
ffffffffc02038aa:	ea88                	sd	a0,16(a3)
ffffffffc02038ac:	8082                	ret

ffffffffc02038ae <insert_vma_struct>:
}

// insert_vma_struct -insert vma in mm's list link
void insert_vma_struct(struct mm_struct *mm, struct vma_struct *vma)
{
    assert(vma->vm_start < vma->vm_end);
ffffffffc02038ae:	6590                	ld	a2,8(a1)
ffffffffc02038b0:	0105b803          	ld	a6,16(a1)
{
ffffffffc02038b4:	1141                	addi	sp,sp,-16
ffffffffc02038b6:	e406                	sd	ra,8(sp)
ffffffffc02038b8:	87aa                	mv	a5,a0
    assert(vma->vm_start < vma->vm_end);
ffffffffc02038ba:	01066763          	bltu	a2,a6,ffffffffc02038c8 <insert_vma_struct+0x1a>
ffffffffc02038be:	a085                	j	ffffffffc020391e <insert_vma_struct+0x70>

    list_entry_t *le = list;
    while ((le = list_next(le)) != list)
    {
        struct vma_struct *mmap_prev = le2vma(le, list_link);
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc02038c0:	fe87b703          	ld	a4,-24(a5)
ffffffffc02038c4:	04e66863          	bltu	a2,a4,ffffffffc0203914 <insert_vma_struct+0x66>
ffffffffc02038c8:	86be                	mv	a3,a5
ffffffffc02038ca:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != list)
ffffffffc02038cc:	fef51ae3          	bne	a0,a5,ffffffffc02038c0 <insert_vma_struct+0x12>
    }

    le_next = list_next(le_prev);

    /* check overlap */
    if (le_prev != list)
ffffffffc02038d0:	02a68463          	beq	a3,a0,ffffffffc02038f8 <insert_vma_struct+0x4a>
    {
        check_vma_overlap(le2vma(le_prev, list_link), vma);
ffffffffc02038d4:	ff06b703          	ld	a4,-16(a3)
    assert(prev->vm_start < prev->vm_end);
ffffffffc02038d8:	fe86b883          	ld	a7,-24(a3)
ffffffffc02038dc:	08e8f163          	bgeu	a7,a4,ffffffffc020395e <insert_vma_struct+0xb0>
    assert(prev->vm_end <= next->vm_start);
ffffffffc02038e0:	04e66f63          	bltu	a2,a4,ffffffffc020393e <insert_vma_struct+0x90>
    }
    if (le_next != list)
ffffffffc02038e4:	00f50a63          	beq	a0,a5,ffffffffc02038f8 <insert_vma_struct+0x4a>
ffffffffc02038e8:	fe87b703          	ld	a4,-24(a5)
    assert(prev->vm_end <= next->vm_start);
ffffffffc02038ec:	05076963          	bltu	a4,a6,ffffffffc020393e <insert_vma_struct+0x90>
    assert(next->vm_start < next->vm_end);
ffffffffc02038f0:	ff07b603          	ld	a2,-16(a5)
ffffffffc02038f4:	02c77363          	bgeu	a4,a2,ffffffffc020391a <insert_vma_struct+0x6c>
    }

    vma->vm_mm = mm;
    list_add_after(le_prev, &(vma->list_link));

    mm->map_count++;
ffffffffc02038f8:	5118                	lw	a4,32(a0)
    vma->vm_mm = mm;
ffffffffc02038fa:	e188                	sd	a0,0(a1)
    list_add_after(le_prev, &(vma->list_link));
ffffffffc02038fc:	02058613          	addi	a2,a1,32
    prev->next = next->prev = elm;
ffffffffc0203900:	e390                	sd	a2,0(a5)
ffffffffc0203902:	e690                	sd	a2,8(a3)
}
ffffffffc0203904:	60a2                	ld	ra,8(sp)
    elm->next = next;
ffffffffc0203906:	f59c                	sd	a5,40(a1)
    elm->prev = prev;
ffffffffc0203908:	f194                	sd	a3,32(a1)
    mm->map_count++;
ffffffffc020390a:	0017079b          	addiw	a5,a4,1
ffffffffc020390e:	d11c                	sw	a5,32(a0)
}
ffffffffc0203910:	0141                	addi	sp,sp,16
ffffffffc0203912:	8082                	ret
    if (le_prev != list)
ffffffffc0203914:	fca690e3          	bne	a3,a0,ffffffffc02038d4 <insert_vma_struct+0x26>
ffffffffc0203918:	bfd1                	j	ffffffffc02038ec <insert_vma_struct+0x3e>
ffffffffc020391a:	f01ff0ef          	jal	ffffffffc020381a <check_vma_overlap.part.0>
    assert(vma->vm_start < vma->vm_end);
ffffffffc020391e:	00003697          	auipc	a3,0x3
ffffffffc0203922:	70a68693          	addi	a3,a3,1802 # ffffffffc0207028 <etext+0x15f8>
ffffffffc0203926:	00003617          	auipc	a2,0x3
ffffffffc020392a:	aba60613          	addi	a2,a2,-1350 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020392e:	07a00593          	li	a1,122
ffffffffc0203932:	00003517          	auipc	a0,0x3
ffffffffc0203936:	6e650513          	addi	a0,a0,1766 # ffffffffc0207018 <etext+0x15e8>
ffffffffc020393a:	b01fc0ef          	jal	ffffffffc020043a <__panic>
    assert(prev->vm_end <= next->vm_start);
ffffffffc020393e:	00003697          	auipc	a3,0x3
ffffffffc0203942:	72a68693          	addi	a3,a3,1834 # ffffffffc0207068 <etext+0x1638>
ffffffffc0203946:	00003617          	auipc	a2,0x3
ffffffffc020394a:	a9a60613          	addi	a2,a2,-1382 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020394e:	07300593          	li	a1,115
ffffffffc0203952:	00003517          	auipc	a0,0x3
ffffffffc0203956:	6c650513          	addi	a0,a0,1734 # ffffffffc0207018 <etext+0x15e8>
ffffffffc020395a:	ae1fc0ef          	jal	ffffffffc020043a <__panic>
    assert(prev->vm_start < prev->vm_end);
ffffffffc020395e:	00003697          	auipc	a3,0x3
ffffffffc0203962:	6ea68693          	addi	a3,a3,1770 # ffffffffc0207048 <etext+0x1618>
ffffffffc0203966:	00003617          	auipc	a2,0x3
ffffffffc020396a:	a7a60613          	addi	a2,a2,-1414 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020396e:	07200593          	li	a1,114
ffffffffc0203972:	00003517          	auipc	a0,0x3
ffffffffc0203976:	6a650513          	addi	a0,a0,1702 # ffffffffc0207018 <etext+0x15e8>
ffffffffc020397a:	ac1fc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc020397e <mm_destroy>:

// mm_destroy - free mm and mm internal fields
void mm_destroy(struct mm_struct *mm)
{
    assert(mm_count(mm) == 0);
ffffffffc020397e:	591c                	lw	a5,48(a0)
{
ffffffffc0203980:	1141                	addi	sp,sp,-16
ffffffffc0203982:	e406                	sd	ra,8(sp)
ffffffffc0203984:	e022                	sd	s0,0(sp)
    assert(mm_count(mm) == 0);
ffffffffc0203986:	e78d                	bnez	a5,ffffffffc02039b0 <mm_destroy+0x32>
ffffffffc0203988:	842a                	mv	s0,a0
    return listelm->next;
ffffffffc020398a:	6508                	ld	a0,8(a0)

    list_entry_t *list = &(mm->mmap_list), *le;
    while ((le = list_next(list)) != list)
ffffffffc020398c:	00a40c63          	beq	s0,a0,ffffffffc02039a4 <mm_destroy+0x26>
    __list_del(listelm->prev, listelm->next);
ffffffffc0203990:	6118                	ld	a4,0(a0)
ffffffffc0203992:	651c                	ld	a5,8(a0)
    {
        list_del(le);
        kfree(le2vma(le, list_link)); // kfree vma
ffffffffc0203994:	1501                	addi	a0,a0,-32
    prev->next = next;
ffffffffc0203996:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc0203998:	e398                	sd	a4,0(a5)
ffffffffc020399a:	ab4fe0ef          	jal	ffffffffc0201c4e <kfree>
    return listelm->next;
ffffffffc020399e:	6408                	ld	a0,8(s0)
    while ((le = list_next(list)) != list)
ffffffffc02039a0:	fea418e3          	bne	s0,a0,ffffffffc0203990 <mm_destroy+0x12>
    }
    kfree(mm); // kfree mm
ffffffffc02039a4:	8522                	mv	a0,s0
    mm = NULL;
}
ffffffffc02039a6:	6402                	ld	s0,0(sp)
ffffffffc02039a8:	60a2                	ld	ra,8(sp)
ffffffffc02039aa:	0141                	addi	sp,sp,16
    kfree(mm); // kfree mm
ffffffffc02039ac:	aa2fe06f          	j	ffffffffc0201c4e <kfree>
    assert(mm_count(mm) == 0);
ffffffffc02039b0:	00003697          	auipc	a3,0x3
ffffffffc02039b4:	6d868693          	addi	a3,a3,1752 # ffffffffc0207088 <etext+0x1658>
ffffffffc02039b8:	00003617          	auipc	a2,0x3
ffffffffc02039bc:	a2860613          	addi	a2,a2,-1496 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02039c0:	09e00593          	li	a1,158
ffffffffc02039c4:	00003517          	auipc	a0,0x3
ffffffffc02039c8:	65450513          	addi	a0,a0,1620 # ffffffffc0207018 <etext+0x15e8>
ffffffffc02039cc:	a6ffc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc02039d0 <mm_map>:

int mm_map(struct mm_struct *mm, uintptr_t addr, size_t len, uint32_t vm_flags,
           struct vma_struct **vma_store)
{
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc02039d0:	6785                	lui	a5,0x1
ffffffffc02039d2:	17fd                	addi	a5,a5,-1 # fff <_binary_obj___user_softint_out_size-0x7bc1>
{
ffffffffc02039d4:	7139                	addi	sp,sp,-64
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc02039d6:	787d                	lui	a6,0xfffff
ffffffffc02039d8:	963e                	add	a2,a2,a5
{
ffffffffc02039da:	f822                	sd	s0,48(sp)
ffffffffc02039dc:	f426                	sd	s1,40(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc02039de:	962e                	add	a2,a2,a1
{
ffffffffc02039e0:	fc06                	sd	ra,56(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc02039e2:	0105f4b3          	and	s1,a1,a6
    if (!USER_ACCESS(start, end))
ffffffffc02039e6:	002007b7          	lui	a5,0x200
ffffffffc02039ea:	01067433          	and	s0,a2,a6
ffffffffc02039ee:	08f4e363          	bltu	s1,a5,ffffffffc0203a74 <mm_map+0xa4>
ffffffffc02039f2:	0884f163          	bgeu	s1,s0,ffffffffc0203a74 <mm_map+0xa4>
ffffffffc02039f6:	4785                	li	a5,1
ffffffffc02039f8:	07fe                	slli	a5,a5,0x1f
ffffffffc02039fa:	0687ed63          	bltu	a5,s0,ffffffffc0203a74 <mm_map+0xa4>
ffffffffc02039fe:	ec4e                	sd	s3,24(sp)
ffffffffc0203a00:	89aa                	mv	s3,a0
    {
        return -E_INVAL;
    }

    assert(mm != NULL);
ffffffffc0203a02:	c93d                	beqz	a0,ffffffffc0203a78 <mm_map+0xa8>

    int ret = -E_INVAL;

    struct vma_struct *vma;
    if ((vma = find_vma(mm, start)) != NULL && end > vma->vm_start)
ffffffffc0203a04:	85a6                	mv	a1,s1
ffffffffc0203a06:	e852                	sd	s4,16(sp)
ffffffffc0203a08:	e456                	sd	s5,8(sp)
ffffffffc0203a0a:	8a3a                	mv	s4,a4
ffffffffc0203a0c:	8ab6                	mv	s5,a3
ffffffffc0203a0e:	e61ff0ef          	jal	ffffffffc020386e <find_vma>
ffffffffc0203a12:	c501                	beqz	a0,ffffffffc0203a1a <mm_map+0x4a>
ffffffffc0203a14:	651c                	ld	a5,8(a0)
ffffffffc0203a16:	0487ec63          	bltu	a5,s0,ffffffffc0203a6e <mm_map+0x9e>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203a1a:	03000513          	li	a0,48
ffffffffc0203a1e:	f04a                	sd	s2,32(sp)
ffffffffc0203a20:	984fe0ef          	jal	ffffffffc0201ba4 <kmalloc>
ffffffffc0203a24:	892a                	mv	s2,a0
    {
        goto out;
    }
    ret = -E_NO_MEM;
ffffffffc0203a26:	5571                	li	a0,-4
    if (vma != NULL)
ffffffffc0203a28:	02090a63          	beqz	s2,ffffffffc0203a5c <mm_map+0x8c>
        vma->vm_start = vm_start;
ffffffffc0203a2c:	00993423          	sd	s1,8(s2)
        vma->vm_end = vm_end;
ffffffffc0203a30:	00893823          	sd	s0,16(s2)
        vma->vm_flags = vm_flags;
ffffffffc0203a34:	01592c23          	sw	s5,24(s2)

    if ((vma = vma_create(start, end, vm_flags)) == NULL)
    {
        goto out;
    }
    insert_vma_struct(mm, vma);
ffffffffc0203a38:	85ca                	mv	a1,s2
ffffffffc0203a3a:	854e                	mv	a0,s3
ffffffffc0203a3c:	e73ff0ef          	jal	ffffffffc02038ae <insert_vma_struct>
    if (vma_store != NULL)
ffffffffc0203a40:	000a0463          	beqz	s4,ffffffffc0203a48 <mm_map+0x78>
    {
        *vma_store = vma;
ffffffffc0203a44:	012a3023          	sd	s2,0(s4)
ffffffffc0203a48:	7902                	ld	s2,32(sp)
ffffffffc0203a4a:	69e2                	ld	s3,24(sp)
ffffffffc0203a4c:	6a42                	ld	s4,16(sp)
ffffffffc0203a4e:	6aa2                	ld	s5,8(sp)
    }
    ret = 0;
ffffffffc0203a50:	4501                	li	a0,0

out:
    return ret;
}
ffffffffc0203a52:	70e2                	ld	ra,56(sp)
ffffffffc0203a54:	7442                	ld	s0,48(sp)
ffffffffc0203a56:	74a2                	ld	s1,40(sp)
ffffffffc0203a58:	6121                	addi	sp,sp,64
ffffffffc0203a5a:	8082                	ret
ffffffffc0203a5c:	70e2                	ld	ra,56(sp)
ffffffffc0203a5e:	7442                	ld	s0,48(sp)
ffffffffc0203a60:	7902                	ld	s2,32(sp)
ffffffffc0203a62:	69e2                	ld	s3,24(sp)
ffffffffc0203a64:	6a42                	ld	s4,16(sp)
ffffffffc0203a66:	6aa2                	ld	s5,8(sp)
ffffffffc0203a68:	74a2                	ld	s1,40(sp)
ffffffffc0203a6a:	6121                	addi	sp,sp,64
ffffffffc0203a6c:	8082                	ret
ffffffffc0203a6e:	69e2                	ld	s3,24(sp)
ffffffffc0203a70:	6a42                	ld	s4,16(sp)
ffffffffc0203a72:	6aa2                	ld	s5,8(sp)
        return -E_INVAL;
ffffffffc0203a74:	5575                	li	a0,-3
ffffffffc0203a76:	bff1                	j	ffffffffc0203a52 <mm_map+0x82>
    assert(mm != NULL);
ffffffffc0203a78:	00003697          	auipc	a3,0x3
ffffffffc0203a7c:	62868693          	addi	a3,a3,1576 # ffffffffc02070a0 <etext+0x1670>
ffffffffc0203a80:	00003617          	auipc	a2,0x3
ffffffffc0203a84:	96060613          	addi	a2,a2,-1696 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203a88:	0b300593          	li	a1,179
ffffffffc0203a8c:	00003517          	auipc	a0,0x3
ffffffffc0203a90:	58c50513          	addi	a0,a0,1420 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203a94:	f04a                	sd	s2,32(sp)
ffffffffc0203a96:	e852                	sd	s4,16(sp)
ffffffffc0203a98:	e456                	sd	s5,8(sp)
ffffffffc0203a9a:	9a1fc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0203a9e <dup_mmap>:

//lab5 function3 2511107
int
dup_mmap(struct mm_struct *to, struct mm_struct *from)
{
ffffffffc0203a9e:	7139                	addi	sp,sp,-64
ffffffffc0203aa0:	f822                	sd	s0,48(sp)
ffffffffc0203aa2:	6580                	ld	s0,8(a1)
ffffffffc0203aa4:	fc06                	sd	ra,56(sp)
    list_entry_t *list = &from->mmap_list;
    for (list_entry_t *le = list_next(list); le != list; le = list_next(le))
ffffffffc0203aa6:	06858063          	beq	a1,s0,ffffffffc0203b06 <dup_mmap+0x68>
ffffffffc0203aaa:	f426                	sd	s1,40(sp)
ffffffffc0203aac:	f04a                	sd	s2,32(sp)
ffffffffc0203aae:	ec4e                	sd	s3,24(sp)
ffffffffc0203ab0:	e852                	sd	s4,16(sp)
ffffffffc0203ab2:	e456                	sd	s5,8(sp)
ffffffffc0203ab4:	84ae                	mv	s1,a1
ffffffffc0203ab6:	892a                	mv	s2,a0
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203ab8:	03000513          	li	a0,48
    {
        struct vma_struct *old_vma = le2vma(le, list_link);
        struct vma_struct *vma = vma_create(old_vma->vm_start, old_vma->vm_end,
ffffffffc0203abc:	fe843983          	ld	s3,-24(s0) # ffffffffc01fffe8 <_binary_obj___user_exit_out_size+0xffffffffc01f5eb0>
ffffffffc0203ac0:	ff043a03          	ld	s4,-16(s0)
ffffffffc0203ac4:	ff842a83          	lw	s5,-8(s0)
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203ac8:	8dcfe0ef          	jal	ffffffffc0201ba4 <kmalloc>
ffffffffc0203acc:	87aa                	mv	a5,a0
        {
            return -E_NO_MEM;
        }

        // The caller can tear down this range even if copying stops partway.
        insert_vma_struct(to, vma);
ffffffffc0203ace:	85be                	mv	a1,a5
ffffffffc0203ad0:	854a                	mv	a0,s2
    if (vma != NULL)
ffffffffc0203ad2:	cf9d                	beqz	a5,ffffffffc0203b10 <dup_mmap+0x72>
        vma->vm_start = vm_start;
ffffffffc0203ad4:	0137b423          	sd	s3,8(a5) # 200008 <_binary_obj___user_exit_out_size+0x1f5ed0>
        vma->vm_end = vm_end;
ffffffffc0203ad8:	0147b823          	sd	s4,16(a5)
        vma->vm_flags = vm_flags;
ffffffffc0203adc:	0157ac23          	sw	s5,24(a5)
        insert_vma_struct(to, vma);
ffffffffc0203ae0:	dcfff0ef          	jal	ffffffffc02038ae <insert_vma_struct>
        int ret = copy_range(to->pgdir, from->pgdir, vma->vm_start, vma->vm_end, 0);
ffffffffc0203ae4:	6c8c                	ld	a1,24(s1)
ffffffffc0203ae6:	01893503          	ld	a0,24(s2)
ffffffffc0203aea:	4701                	li	a4,0
ffffffffc0203aec:	86d2                	mv	a3,s4
ffffffffc0203aee:	864e                	mv	a2,s3
ffffffffc0203af0:	bd7fe0ef          	jal	ffffffffc02026c6 <copy_range>
        if (ret != 0)
ffffffffc0203af4:	ed19                	bnez	a0,ffffffffc0203b12 <dup_mmap+0x74>
ffffffffc0203af6:	6400                	ld	s0,8(s0)
    for (list_entry_t *le = list_next(list); le != list; le = list_next(le))
ffffffffc0203af8:	fc8490e3          	bne	s1,s0,ffffffffc0203ab8 <dup_mmap+0x1a>
ffffffffc0203afc:	74a2                	ld	s1,40(sp)
ffffffffc0203afe:	7902                	ld	s2,32(sp)
ffffffffc0203b00:	69e2                	ld	s3,24(sp)
ffffffffc0203b02:	6a42                	ld	s4,16(sp)
ffffffffc0203b04:	6aa2                	ld	s5,8(sp)
        {
            return ret;
        }
    }
    return 0;
}
ffffffffc0203b06:	70e2                	ld	ra,56(sp)
ffffffffc0203b08:	7442                	ld	s0,48(sp)
    return 0;
ffffffffc0203b0a:	4501                	li	a0,0
}
ffffffffc0203b0c:	6121                	addi	sp,sp,64
ffffffffc0203b0e:	8082                	ret
            return -E_NO_MEM;
ffffffffc0203b10:	5571                	li	a0,-4
}
ffffffffc0203b12:	70e2                	ld	ra,56(sp)
ffffffffc0203b14:	7442                	ld	s0,48(sp)
ffffffffc0203b16:	74a2                	ld	s1,40(sp)
ffffffffc0203b18:	7902                	ld	s2,32(sp)
ffffffffc0203b1a:	69e2                	ld	s3,24(sp)
ffffffffc0203b1c:	6a42                	ld	s4,16(sp)
ffffffffc0203b1e:	6aa2                	ld	s5,8(sp)
ffffffffc0203b20:	6121                	addi	sp,sp,64
ffffffffc0203b22:	8082                	ret

ffffffffc0203b24 <exit_mmap>:



void exit_mmap(struct mm_struct *mm)
{
ffffffffc0203b24:	1101                	addi	sp,sp,-32
ffffffffc0203b26:	ec06                	sd	ra,24(sp)
ffffffffc0203b28:	e822                	sd	s0,16(sp)
ffffffffc0203b2a:	e426                	sd	s1,8(sp)
ffffffffc0203b2c:	e04a                	sd	s2,0(sp)
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203b2e:	c531                	beqz	a0,ffffffffc0203b7a <exit_mmap+0x56>
ffffffffc0203b30:	591c                	lw	a5,48(a0)
ffffffffc0203b32:	84aa                	mv	s1,a0
ffffffffc0203b34:	e3b9                	bnez	a5,ffffffffc0203b7a <exit_mmap+0x56>
ffffffffc0203b36:	6500                	ld	s0,8(a0)
    pde_t *pgdir = mm->pgdir;
ffffffffc0203b38:	01853903          	ld	s2,24(a0)
    list_entry_t *list = &(mm->mmap_list), *le = list;
    while ((le = list_next(le)) != list)
ffffffffc0203b3c:	02850663          	beq	a0,s0,ffffffffc0203b68 <exit_mmap+0x44>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        unmap_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc0203b40:	ff043603          	ld	a2,-16(s0)
ffffffffc0203b44:	fe843583          	ld	a1,-24(s0)
ffffffffc0203b48:	854a                	mv	a0,s2
ffffffffc0203b4a:	e84fe0ef          	jal	ffffffffc02021ce <unmap_range>
ffffffffc0203b4e:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203b50:	fe8498e3          	bne	s1,s0,ffffffffc0203b40 <exit_mmap+0x1c>
ffffffffc0203b54:	6400                	ld	s0,8(s0)
    }
    while ((le = list_next(le)) != list)
ffffffffc0203b56:	00848c63          	beq	s1,s0,ffffffffc0203b6e <exit_mmap+0x4a>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        exit_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc0203b5a:	ff043603          	ld	a2,-16(s0)
ffffffffc0203b5e:	fe843583          	ld	a1,-24(s0)
ffffffffc0203b62:	854a                	mv	a0,s2
ffffffffc0203b64:	f94fe0ef          	jal	ffffffffc02022f8 <exit_range>
ffffffffc0203b68:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203b6a:	fe8498e3          	bne	s1,s0,ffffffffc0203b5a <exit_mmap+0x36>
    }
}
ffffffffc0203b6e:	60e2                	ld	ra,24(sp)
ffffffffc0203b70:	6442                	ld	s0,16(sp)
ffffffffc0203b72:	64a2                	ld	s1,8(sp)
ffffffffc0203b74:	6902                	ld	s2,0(sp)
ffffffffc0203b76:	6105                	addi	sp,sp,32
ffffffffc0203b78:	8082                	ret
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203b7a:	00003697          	auipc	a3,0x3
ffffffffc0203b7e:	53668693          	addi	a3,a3,1334 # ffffffffc02070b0 <etext+0x1680>
ffffffffc0203b82:	00003617          	auipc	a2,0x3
ffffffffc0203b86:	85e60613          	addi	a2,a2,-1954 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203b8a:	0eb00593          	li	a1,235
ffffffffc0203b8e:	00003517          	auipc	a0,0x3
ffffffffc0203b92:	48a50513          	addi	a0,a0,1162 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203b96:	8a5fc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0203b9a <vmm_init>:
}

// vmm_init - initialize virtual memory management
//          - now just call check_vmm to check correctness of vmm
void vmm_init(void)
{
ffffffffc0203b9a:	7139                	addi	sp,sp,-64
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203b9c:	04000513          	li	a0,64
{
ffffffffc0203ba0:	fc06                	sd	ra,56(sp)
ffffffffc0203ba2:	f822                	sd	s0,48(sp)
ffffffffc0203ba4:	f426                	sd	s1,40(sp)
ffffffffc0203ba6:	f04a                	sd	s2,32(sp)
ffffffffc0203ba8:	ec4e                	sd	s3,24(sp)
ffffffffc0203baa:	e852                	sd	s4,16(sp)
ffffffffc0203bac:	e456                	sd	s5,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203bae:	ff7fd0ef          	jal	ffffffffc0201ba4 <kmalloc>
    if (mm != NULL)
ffffffffc0203bb2:	18050163          	beqz	a0,ffffffffc0203d34 <vmm_init+0x19a>
ffffffffc0203bb6:	842a                	mv	s0,a0
    elm->prev = elm->next = elm;
ffffffffc0203bb8:	e508                	sd	a0,8(a0)
ffffffffc0203bba:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203bbc:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203bc0:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc0203bc4:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc0203bc8:	02053423          	sd	zero,40(a0)
ffffffffc0203bcc:	02052823          	sw	zero,48(a0)
ffffffffc0203bd0:	02053c23          	sd	zero,56(a0)
ffffffffc0203bd4:	03200493          	li	s1,50
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203bd8:	03000513          	li	a0,48
ffffffffc0203bdc:	fc9fd0ef          	jal	ffffffffc0201ba4 <kmalloc>
ffffffffc0203be0:	00248913          	addi	s2,s1,2
ffffffffc0203be4:	85aa                	mv	a1,a0
    if (vma != NULL)
ffffffffc0203be6:	12050763          	beqz	a0,ffffffffc0203d14 <vmm_init+0x17a>
        vma->vm_start = vm_start;
ffffffffc0203bea:	e504                	sd	s1,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203bec:	01253823          	sd	s2,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203bf0:	00052c23          	sw	zero,24(a0)
    assert(mm != NULL);

    int step1 = 10, step2 = step1 * 10;

    int i;
    for (i = step1; i >= 1; i--)
ffffffffc0203bf4:	14ed                	addi	s1,s1,-5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203bf6:	8522                	mv	a0,s0
ffffffffc0203bf8:	cb7ff0ef          	jal	ffffffffc02038ae <insert_vma_struct>
    for (i = step1; i >= 1; i--)
ffffffffc0203bfc:	fcf1                	bnez	s1,ffffffffc0203bd8 <vmm_init+0x3e>
ffffffffc0203bfe:	03700493          	li	s1,55
    }

    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203c02:	1f900913          	li	s2,505
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203c06:	03000513          	li	a0,48
ffffffffc0203c0a:	f9bfd0ef          	jal	ffffffffc0201ba4 <kmalloc>
ffffffffc0203c0e:	85aa                	mv	a1,a0
    if (vma != NULL)
ffffffffc0203c10:	14050263          	beqz	a0,ffffffffc0203d54 <vmm_init+0x1ba>
        vma->vm_end = vm_end;
ffffffffc0203c14:	00248793          	addi	a5,s1,2
        vma->vm_start = vm_start;
ffffffffc0203c18:	e504                	sd	s1,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203c1a:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203c1c:	00052c23          	sw	zero,24(a0)
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203c20:	0495                	addi	s1,s1,5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203c22:	8522                	mv	a0,s0
ffffffffc0203c24:	c8bff0ef          	jal	ffffffffc02038ae <insert_vma_struct>
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203c28:	fd249fe3          	bne	s1,s2,ffffffffc0203c06 <vmm_init+0x6c>
    return listelm->next;
ffffffffc0203c2c:	641c                	ld	a5,8(s0)

    list_entry_t *le = list_next(&(mm->mmap_list));

    for (i = 1; i <= step2; i++)
    {
        assert(le != &(mm->mmap_list));
ffffffffc0203c2e:	1a878363          	beq	a5,s0,ffffffffc0203dd4 <vmm_init+0x23a>
ffffffffc0203c32:	4715                	li	a4,5
    for (i = 1; i <= step2; i++)
ffffffffc0203c34:	1f400593          	li	a1,500
ffffffffc0203c38:	a021                	j	ffffffffc0203c40 <vmm_init+0xa6>
        assert(le != &(mm->mmap_list));
ffffffffc0203c3a:	0715                	addi	a4,a4,5
ffffffffc0203c3c:	18878c63          	beq	a5,s0,ffffffffc0203dd4 <vmm_init+0x23a>
        struct vma_struct *mmap = le2vma(le, list_link);
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203c40:	fe87b683          	ld	a3,-24(a5)
ffffffffc0203c44:	16e69863          	bne	a3,a4,ffffffffc0203db4 <vmm_init+0x21a>
ffffffffc0203c48:	ff07b603          	ld	a2,-16(a5)
ffffffffc0203c4c:	00270693          	addi	a3,a4,2
ffffffffc0203c50:	16d61263          	bne	a2,a3,ffffffffc0203db4 <vmm_init+0x21a>
ffffffffc0203c54:	679c                	ld	a5,8(a5)
    for (i = 1; i <= step2; i++)
ffffffffc0203c56:	feb712e3          	bne	a4,a1,ffffffffc0203c3a <vmm_init+0xa0>
ffffffffc0203c5a:	4a1d                	li	s4,7
ffffffffc0203c5c:	4495                	li	s1,5
        le = list_next(le);
    }

    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203c5e:	1f900a93          	li	s5,505
    {
        struct vma_struct *vma1 = find_vma(mm, i);
ffffffffc0203c62:	85a6                	mv	a1,s1
ffffffffc0203c64:	8522                	mv	a0,s0
ffffffffc0203c66:	c09ff0ef          	jal	ffffffffc020386e <find_vma>
ffffffffc0203c6a:	89aa                	mv	s3,a0
        assert(vma1 != NULL);
ffffffffc0203c6c:	1a050463          	beqz	a0,ffffffffc0203e14 <vmm_init+0x27a>
        struct vma_struct *vma2 = find_vma(mm, i + 1);
ffffffffc0203c70:	00148593          	addi	a1,s1,1
ffffffffc0203c74:	8522                	mv	a0,s0
ffffffffc0203c76:	bf9ff0ef          	jal	ffffffffc020386e <find_vma>
ffffffffc0203c7a:	892a                	mv	s2,a0
        assert(vma2 != NULL);
ffffffffc0203c7c:	16050c63          	beqz	a0,ffffffffc0203df4 <vmm_init+0x25a>
        struct vma_struct *vma3 = find_vma(mm, i + 2);
ffffffffc0203c80:	85d2                	mv	a1,s4
ffffffffc0203c82:	8522                	mv	a0,s0
ffffffffc0203c84:	bebff0ef          	jal	ffffffffc020386e <find_vma>
        assert(vma3 == NULL);
ffffffffc0203c88:	1e051663          	bnez	a0,ffffffffc0203e74 <vmm_init+0x2da>
        struct vma_struct *vma4 = find_vma(mm, i + 3);
ffffffffc0203c8c:	00348593          	addi	a1,s1,3
ffffffffc0203c90:	8522                	mv	a0,s0
ffffffffc0203c92:	bddff0ef          	jal	ffffffffc020386e <find_vma>
        assert(vma4 == NULL);
ffffffffc0203c96:	1a051f63          	bnez	a0,ffffffffc0203e54 <vmm_init+0x2ba>
        struct vma_struct *vma5 = find_vma(mm, i + 4);
ffffffffc0203c9a:	00448593          	addi	a1,s1,4
ffffffffc0203c9e:	8522                	mv	a0,s0
ffffffffc0203ca0:	bcfff0ef          	jal	ffffffffc020386e <find_vma>
        assert(vma5 == NULL);
ffffffffc0203ca4:	18051863          	bnez	a0,ffffffffc0203e34 <vmm_init+0x29a>

        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203ca8:	0089b783          	ld	a5,8(s3)
ffffffffc0203cac:	0e979463          	bne	a5,s1,ffffffffc0203d94 <vmm_init+0x1fa>
ffffffffc0203cb0:	0109b783          	ld	a5,16(s3)
ffffffffc0203cb4:	0f479063          	bne	a5,s4,ffffffffc0203d94 <vmm_init+0x1fa>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203cb8:	00893783          	ld	a5,8(s2)
ffffffffc0203cbc:	0a979c63          	bne	a5,s1,ffffffffc0203d74 <vmm_init+0x1da>
ffffffffc0203cc0:	01093783          	ld	a5,16(s2)
ffffffffc0203cc4:	0b479863          	bne	a5,s4,ffffffffc0203d74 <vmm_init+0x1da>
    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203cc8:	0495                	addi	s1,s1,5
ffffffffc0203cca:	0a15                	addi	s4,s4,5
ffffffffc0203ccc:	f9549be3          	bne	s1,s5,ffffffffc0203c62 <vmm_init+0xc8>
ffffffffc0203cd0:	4491                	li	s1,4
    }

    for (i = 4; i >= 0; i--)
ffffffffc0203cd2:	597d                	li	s2,-1
    {
        struct vma_struct *vma_below_5 = find_vma(mm, i);
ffffffffc0203cd4:	85a6                	mv	a1,s1
ffffffffc0203cd6:	8522                	mv	a0,s0
ffffffffc0203cd8:	b97ff0ef          	jal	ffffffffc020386e <find_vma>
        if (vma_below_5 != NULL)
ffffffffc0203cdc:	1a051c63          	bnez	a0,ffffffffc0203e94 <vmm_init+0x2fa>
    for (i = 4; i >= 0; i--)
ffffffffc0203ce0:	14fd                	addi	s1,s1,-1
ffffffffc0203ce2:	ff2499e3          	bne	s1,s2,ffffffffc0203cd4 <vmm_init+0x13a>
            cprintf("vma_below_5: i %x, start %x, end %x\n", i, vma_below_5->vm_start, vma_below_5->vm_end);
        }
        assert(vma_below_5 == NULL);
    }

    mm_destroy(mm);
ffffffffc0203ce6:	8522                	mv	a0,s0
ffffffffc0203ce8:	c97ff0ef          	jal	ffffffffc020397e <mm_destroy>

    cprintf("check_vma_struct() succeeded!\n");
ffffffffc0203cec:	00003517          	auipc	a0,0x3
ffffffffc0203cf0:	53450513          	addi	a0,a0,1332 # ffffffffc0207220 <etext+0x17f0>
ffffffffc0203cf4:	ca0fc0ef          	jal	ffffffffc0200194 <cprintf>
}
ffffffffc0203cf8:	7442                	ld	s0,48(sp)
ffffffffc0203cfa:	70e2                	ld	ra,56(sp)
ffffffffc0203cfc:	74a2                	ld	s1,40(sp)
ffffffffc0203cfe:	7902                	ld	s2,32(sp)
ffffffffc0203d00:	69e2                	ld	s3,24(sp)
ffffffffc0203d02:	6a42                	ld	s4,16(sp)
ffffffffc0203d04:	6aa2                	ld	s5,8(sp)
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203d06:	00003517          	auipc	a0,0x3
ffffffffc0203d0a:	53a50513          	addi	a0,a0,1338 # ffffffffc0207240 <etext+0x1810>
}
ffffffffc0203d0e:	6121                	addi	sp,sp,64
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203d10:	c84fc06f          	j	ffffffffc0200194 <cprintf>
        assert(vma != NULL);
ffffffffc0203d14:	00003697          	auipc	a3,0x3
ffffffffc0203d18:	3bc68693          	addi	a3,a3,956 # ffffffffc02070d0 <etext+0x16a0>
ffffffffc0203d1c:	00002617          	auipc	a2,0x2
ffffffffc0203d20:	6c460613          	addi	a2,a2,1732 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203d24:	12f00593          	li	a1,303
ffffffffc0203d28:	00003517          	auipc	a0,0x3
ffffffffc0203d2c:	2f050513          	addi	a0,a0,752 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203d30:	f0afc0ef          	jal	ffffffffc020043a <__panic>
    assert(mm != NULL);
ffffffffc0203d34:	00003697          	auipc	a3,0x3
ffffffffc0203d38:	36c68693          	addi	a3,a3,876 # ffffffffc02070a0 <etext+0x1670>
ffffffffc0203d3c:	00002617          	auipc	a2,0x2
ffffffffc0203d40:	6a460613          	addi	a2,a2,1700 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203d44:	12700593          	li	a1,295
ffffffffc0203d48:	00003517          	auipc	a0,0x3
ffffffffc0203d4c:	2d050513          	addi	a0,a0,720 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203d50:	eeafc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma != NULL);
ffffffffc0203d54:	00003697          	auipc	a3,0x3
ffffffffc0203d58:	37c68693          	addi	a3,a3,892 # ffffffffc02070d0 <etext+0x16a0>
ffffffffc0203d5c:	00002617          	auipc	a2,0x2
ffffffffc0203d60:	68460613          	addi	a2,a2,1668 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203d64:	13600593          	li	a1,310
ffffffffc0203d68:	00003517          	auipc	a0,0x3
ffffffffc0203d6c:	2b050513          	addi	a0,a0,688 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203d70:	ecafc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203d74:	00003697          	auipc	a3,0x3
ffffffffc0203d78:	43c68693          	addi	a3,a3,1084 # ffffffffc02071b0 <etext+0x1780>
ffffffffc0203d7c:	00002617          	auipc	a2,0x2
ffffffffc0203d80:	66460613          	addi	a2,a2,1636 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203d84:	15200593          	li	a1,338
ffffffffc0203d88:	00003517          	auipc	a0,0x3
ffffffffc0203d8c:	29050513          	addi	a0,a0,656 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203d90:	eaafc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203d94:	00003697          	auipc	a3,0x3
ffffffffc0203d98:	3ec68693          	addi	a3,a3,1004 # ffffffffc0207180 <etext+0x1750>
ffffffffc0203d9c:	00002617          	auipc	a2,0x2
ffffffffc0203da0:	64460613          	addi	a2,a2,1604 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203da4:	15100593          	li	a1,337
ffffffffc0203da8:	00003517          	auipc	a0,0x3
ffffffffc0203dac:	27050513          	addi	a0,a0,624 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203db0:	e8afc0ef          	jal	ffffffffc020043a <__panic>
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203db4:	00003697          	auipc	a3,0x3
ffffffffc0203db8:	34468693          	addi	a3,a3,836 # ffffffffc02070f8 <etext+0x16c8>
ffffffffc0203dbc:	00002617          	auipc	a2,0x2
ffffffffc0203dc0:	62460613          	addi	a2,a2,1572 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203dc4:	14000593          	li	a1,320
ffffffffc0203dc8:	00003517          	auipc	a0,0x3
ffffffffc0203dcc:	25050513          	addi	a0,a0,592 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203dd0:	e6afc0ef          	jal	ffffffffc020043a <__panic>
        assert(le != &(mm->mmap_list));
ffffffffc0203dd4:	00003697          	auipc	a3,0x3
ffffffffc0203dd8:	30c68693          	addi	a3,a3,780 # ffffffffc02070e0 <etext+0x16b0>
ffffffffc0203ddc:	00002617          	auipc	a2,0x2
ffffffffc0203de0:	60460613          	addi	a2,a2,1540 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203de4:	13e00593          	li	a1,318
ffffffffc0203de8:	00003517          	auipc	a0,0x3
ffffffffc0203dec:	23050513          	addi	a0,a0,560 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203df0:	e4afc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma2 != NULL);
ffffffffc0203df4:	00003697          	auipc	a3,0x3
ffffffffc0203df8:	34c68693          	addi	a3,a3,844 # ffffffffc0207140 <etext+0x1710>
ffffffffc0203dfc:	00002617          	auipc	a2,0x2
ffffffffc0203e00:	5e460613          	addi	a2,a2,1508 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203e04:	14900593          	li	a1,329
ffffffffc0203e08:	00003517          	auipc	a0,0x3
ffffffffc0203e0c:	21050513          	addi	a0,a0,528 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203e10:	e2afc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma1 != NULL);
ffffffffc0203e14:	00003697          	auipc	a3,0x3
ffffffffc0203e18:	31c68693          	addi	a3,a3,796 # ffffffffc0207130 <etext+0x1700>
ffffffffc0203e1c:	00002617          	auipc	a2,0x2
ffffffffc0203e20:	5c460613          	addi	a2,a2,1476 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203e24:	14700593          	li	a1,327
ffffffffc0203e28:	00003517          	auipc	a0,0x3
ffffffffc0203e2c:	1f050513          	addi	a0,a0,496 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203e30:	e0afc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma5 == NULL);
ffffffffc0203e34:	00003697          	auipc	a3,0x3
ffffffffc0203e38:	33c68693          	addi	a3,a3,828 # ffffffffc0207170 <etext+0x1740>
ffffffffc0203e3c:	00002617          	auipc	a2,0x2
ffffffffc0203e40:	5a460613          	addi	a2,a2,1444 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203e44:	14f00593          	li	a1,335
ffffffffc0203e48:	00003517          	auipc	a0,0x3
ffffffffc0203e4c:	1d050513          	addi	a0,a0,464 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203e50:	deafc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma4 == NULL);
ffffffffc0203e54:	00003697          	auipc	a3,0x3
ffffffffc0203e58:	30c68693          	addi	a3,a3,780 # ffffffffc0207160 <etext+0x1730>
ffffffffc0203e5c:	00002617          	auipc	a2,0x2
ffffffffc0203e60:	58460613          	addi	a2,a2,1412 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203e64:	14d00593          	li	a1,333
ffffffffc0203e68:	00003517          	auipc	a0,0x3
ffffffffc0203e6c:	1b050513          	addi	a0,a0,432 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203e70:	dcafc0ef          	jal	ffffffffc020043a <__panic>
        assert(vma3 == NULL);
ffffffffc0203e74:	00003697          	auipc	a3,0x3
ffffffffc0203e78:	2dc68693          	addi	a3,a3,732 # ffffffffc0207150 <etext+0x1720>
ffffffffc0203e7c:	00002617          	auipc	a2,0x2
ffffffffc0203e80:	56460613          	addi	a2,a2,1380 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203e84:	14b00593          	li	a1,331
ffffffffc0203e88:	00003517          	auipc	a0,0x3
ffffffffc0203e8c:	19050513          	addi	a0,a0,400 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203e90:	daafc0ef          	jal	ffffffffc020043a <__panic>
            cprintf("vma_below_5: i %x, start %x, end %x\n", i, vma_below_5->vm_start, vma_below_5->vm_end);
ffffffffc0203e94:	6914                	ld	a3,16(a0)
ffffffffc0203e96:	6510                	ld	a2,8(a0)
ffffffffc0203e98:	0004859b          	sext.w	a1,s1
ffffffffc0203e9c:	00003517          	auipc	a0,0x3
ffffffffc0203ea0:	34450513          	addi	a0,a0,836 # ffffffffc02071e0 <etext+0x17b0>
ffffffffc0203ea4:	af0fc0ef          	jal	ffffffffc0200194 <cprintf>
        assert(vma_below_5 == NULL);
ffffffffc0203ea8:	00003697          	auipc	a3,0x3
ffffffffc0203eac:	36068693          	addi	a3,a3,864 # ffffffffc0207208 <etext+0x17d8>
ffffffffc0203eb0:	00002617          	auipc	a2,0x2
ffffffffc0203eb4:	53060613          	addi	a2,a2,1328 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0203eb8:	15c00593          	li	a1,348
ffffffffc0203ebc:	00003517          	auipc	a0,0x3
ffffffffc0203ec0:	15c50513          	addi	a0,a0,348 # ffffffffc0207018 <etext+0x15e8>
ffffffffc0203ec4:	d76fc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0203ec8 <user_mem_check>:
}
bool user_mem_check(struct mm_struct *mm, uintptr_t addr, size_t len, bool write)
{
ffffffffc0203ec8:	7179                	addi	sp,sp,-48
ffffffffc0203eca:	f022                	sd	s0,32(sp)
ffffffffc0203ecc:	f406                	sd	ra,40(sp)
ffffffffc0203ece:	842e                	mv	s0,a1
    if (mm != NULL)
ffffffffc0203ed0:	c535                	beqz	a0,ffffffffc0203f3c <user_mem_check+0x74>
    {
        if (!USER_ACCESS(addr, addr + len))
ffffffffc0203ed2:	002007b7          	lui	a5,0x200
ffffffffc0203ed6:	04f5ee63          	bltu	a1,a5,ffffffffc0203f32 <user_mem_check+0x6a>
ffffffffc0203eda:	ec26                	sd	s1,24(sp)
ffffffffc0203edc:	00c584b3          	add	s1,a1,a2
ffffffffc0203ee0:	0695fc63          	bgeu	a1,s1,ffffffffc0203f58 <user_mem_check+0x90>
ffffffffc0203ee4:	4785                	li	a5,1
ffffffffc0203ee6:	07fe                	slli	a5,a5,0x1f
ffffffffc0203ee8:	0697e863          	bltu	a5,s1,ffffffffc0203f58 <user_mem_check+0x90>
ffffffffc0203eec:	e84a                	sd	s2,16(sp)
ffffffffc0203eee:	e44e                	sd	s3,8(sp)
ffffffffc0203ef0:	e052                	sd	s4,0(sp)
ffffffffc0203ef2:	892a                	mv	s2,a0
ffffffffc0203ef4:	89b6                	mv	s3,a3
            {
                return 0;
            }
            if (write && (vma->vm_flags & VM_STACK))
            {
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203ef6:	6a05                	lui	s4,0x1
ffffffffc0203ef8:	a821                	j	ffffffffc0203f10 <user_mem_check+0x48>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203efa:	0027f693          	andi	a3,a5,2
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203efe:	9752                	add	a4,a4,s4
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203f00:	8ba1                	andi	a5,a5,8
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203f02:	c685                	beqz	a3,ffffffffc0203f2a <user_mem_check+0x62>
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203f04:	c399                	beqz	a5,ffffffffc0203f0a <user_mem_check+0x42>
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203f06:	02e46263          	bltu	s0,a4,ffffffffc0203f2a <user_mem_check+0x62>
                { // check stack start & size
                    return 0;
                }
            }
            start = vma->vm_end;
ffffffffc0203f0a:	6900                	ld	s0,16(a0)
        while (start < end)
ffffffffc0203f0c:	04947863          	bgeu	s0,s1,ffffffffc0203f5c <user_mem_check+0x94>
            if ((vma = find_vma(mm, start)) == NULL || start < vma->vm_start)
ffffffffc0203f10:	85a2                	mv	a1,s0
ffffffffc0203f12:	854a                	mv	a0,s2
ffffffffc0203f14:	95bff0ef          	jal	ffffffffc020386e <find_vma>
ffffffffc0203f18:	c909                	beqz	a0,ffffffffc0203f2a <user_mem_check+0x62>
ffffffffc0203f1a:	6518                	ld	a4,8(a0)
ffffffffc0203f1c:	00e46763          	bltu	s0,a4,ffffffffc0203f2a <user_mem_check+0x62>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203f20:	4d1c                	lw	a5,24(a0)
ffffffffc0203f22:	fc099ce3          	bnez	s3,ffffffffc0203efa <user_mem_check+0x32>
ffffffffc0203f26:	8b85                	andi	a5,a5,1
ffffffffc0203f28:	f3ed                	bnez	a5,ffffffffc0203f0a <user_mem_check+0x42>
ffffffffc0203f2a:	64e2                	ld	s1,24(sp)
ffffffffc0203f2c:	6942                	ld	s2,16(sp)
ffffffffc0203f2e:	69a2                	ld	s3,8(sp)
ffffffffc0203f30:	6a02                	ld	s4,0(sp)
            return 0;
ffffffffc0203f32:	4501                	li	a0,0
        }
        return 1;
    }
    return KERN_ACCESS(addr, addr + len);
ffffffffc0203f34:	70a2                	ld	ra,40(sp)
ffffffffc0203f36:	7402                	ld	s0,32(sp)
ffffffffc0203f38:	6145                	addi	sp,sp,48
ffffffffc0203f3a:	8082                	ret
    return KERN_ACCESS(addr, addr + len);
ffffffffc0203f3c:	c02007b7          	lui	a5,0xc0200
ffffffffc0203f40:	4501                	li	a0,0
ffffffffc0203f42:	fef5e9e3          	bltu	a1,a5,ffffffffc0203f34 <user_mem_check+0x6c>
ffffffffc0203f46:	962e                	add	a2,a2,a1
ffffffffc0203f48:	fec5f6e3          	bgeu	a1,a2,ffffffffc0203f34 <user_mem_check+0x6c>
ffffffffc0203f4c:	c8000537          	lui	a0,0xc8000
ffffffffc0203f50:	0505                	addi	a0,a0,1 # ffffffffc8000001 <end+0x7d64ce9>
ffffffffc0203f52:	00a63533          	sltu	a0,a2,a0
ffffffffc0203f56:	bff9                	j	ffffffffc0203f34 <user_mem_check+0x6c>
ffffffffc0203f58:	64e2                	ld	s1,24(sp)
ffffffffc0203f5a:	bfe1                	j	ffffffffc0203f32 <user_mem_check+0x6a>
ffffffffc0203f5c:	64e2                	ld	s1,24(sp)
ffffffffc0203f5e:	6942                	ld	s2,16(sp)
ffffffffc0203f60:	69a2                	ld	s3,8(sp)
ffffffffc0203f62:	6a02                	ld	s4,0(sp)
        return 1;
ffffffffc0203f64:	4505                	li	a0,1
ffffffffc0203f66:	b7f9                	j	ffffffffc0203f34 <user_mem_check+0x6c>

ffffffffc0203f68 <kernel_thread_entry>:
.text
.globl kernel_thread_entry
kernel_thread_entry:        # void kernel_thread(void)
	move a0, s1
ffffffffc0203f68:	8526                	mv	a0,s1
	jalr s0
ffffffffc0203f6a:	9402                	jalr	s0

	jal do_exit
ffffffffc0203f6c:	562000ef          	jal	ffffffffc02044ce <do_exit>

ffffffffc0203f70 <alloc_proc>:
static int init_main(void *arg);

//lab5 function2 2513411 update alloc_proc
static struct proc_struct *
alloc_proc(void)
{
ffffffffc0203f70:	1141                	addi	sp,sp,-16
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0203f72:	10800513          	li	a0,264
{
ffffffffc0203f76:	e022                	sd	s0,0(sp)
ffffffffc0203f78:	e406                	sd	ra,8(sp)
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0203f7a:	c2bfd0ef          	jal	ffffffffc0201ba4 <kmalloc>
ffffffffc0203f7e:	842a                	mv	s0,a0
    if (proc != NULL)
ffffffffc0203f80:	c525                	beqz	a0,ffffffffc0203fe8 <alloc_proc+0x78>
    {
        proc->state = PROC_UNINIT;
ffffffffc0203f82:	57fd                	li	a5,-1
ffffffffc0203f84:	1782                	slli	a5,a5,0x20
ffffffffc0203f86:	e11c                	sd	a5,0(a0)
        proc->pid = -1;
        proc->runs = 0;
ffffffffc0203f88:	00052423          	sw	zero,8(a0)
        proc->kstack = 0;
ffffffffc0203f8c:	00053823          	sd	zero,16(a0)
        proc->need_resched = 0;
ffffffffc0203f90:	00053c23          	sd	zero,24(a0)
        proc->parent = NULL;
ffffffffc0203f94:	02053023          	sd	zero,32(a0)
        proc->mm = NULL;
ffffffffc0203f98:	02053423          	sd	zero,40(a0)
        memset(&(proc->context), 0, sizeof(struct context));
ffffffffc0203f9c:	07000613          	li	a2,112
ffffffffc0203fa0:	4581                	li	a1,0
ffffffffc0203fa2:	03050513          	addi	a0,a0,48
ffffffffc0203fa6:	261010ef          	jal	ffffffffc0205a06 <memset>
        proc->tf = NULL;
        proc->pgdir = boot_pgdir_pa;
ffffffffc0203faa:	00097797          	auipc	a5,0x97
ffffffffc0203fae:	3267b783          	ld	a5,806(a5) # ffffffffc029b2d0 <boot_pgdir_pa>
ffffffffc0203fb2:	f45c                	sd	a5,168(s0)
        proc->tf = NULL;
ffffffffc0203fb4:	0a043023          	sd	zero,160(s0)
        proc->flags = 0;
ffffffffc0203fb8:	0a042823          	sw	zero,176(s0)
        memset(proc->name, 0, PROC_NAME_LEN + 1);
ffffffffc0203fbc:	4641                	li	a2,16
ffffffffc0203fbe:	4581                	li	a1,0
ffffffffc0203fc0:	0b440513          	addi	a0,s0,180
ffffffffc0203fc4:	243010ef          	jal	ffffffffc0205a06 <memset>
        list_init(&(proc->list_link));
ffffffffc0203fc8:	0c840713          	addi	a4,s0,200
        list_init(&(proc->hash_link));
ffffffffc0203fcc:	0d840793          	addi	a5,s0,216
    elm->prev = elm->next = elm;
ffffffffc0203fd0:	e878                	sd	a4,208(s0)
ffffffffc0203fd2:	e478                	sd	a4,200(s0)
ffffffffc0203fd4:	f07c                	sd	a5,224(s0)
ffffffffc0203fd6:	ec7c                	sd	a5,216(s0)
        proc->exit_code = 0;
ffffffffc0203fd8:	0e043423          	sd	zero,232(s0)
        proc->wait_state = 0;
        proc->cptr = proc->yptr = proc->optr = NULL;
ffffffffc0203fdc:	0e043823          	sd	zero,240(s0)
ffffffffc0203fe0:	0e043c23          	sd	zero,248(s0)
ffffffffc0203fe4:	10043023          	sd	zero,256(s0)
    }
    return proc;
}
ffffffffc0203fe8:	60a2                	ld	ra,8(sp)
ffffffffc0203fea:	8522                	mv	a0,s0
ffffffffc0203fec:	6402                	ld	s0,0(sp)
ffffffffc0203fee:	0141                	addi	sp,sp,16
ffffffffc0203ff0:	8082                	ret

ffffffffc0203ff2 <forkret>:
// NOTE: the addr of forkret is setted in copy_thread function
//       after switch_to, the current proc will execute here.
static void
forkret(void)
{
    forkrets(current->tf);
ffffffffc0203ff2:	00097797          	auipc	a5,0x97
ffffffffc0203ff6:	30e7b783          	ld	a5,782(a5) # ffffffffc029b300 <current>
ffffffffc0203ffa:	73c8                	ld	a0,160(a5)
ffffffffc0203ffc:	ee5fc06f          	j	ffffffffc0200ee0 <forkrets>

ffffffffc0204000 <put_pgdir>:
    return pa2page(PADDR(kva));
ffffffffc0204000:	6d14                	ld	a3,24(a0)
}

// put_pgdir - free the memory space of PDT
static void
put_pgdir(struct mm_struct *mm)
{
ffffffffc0204002:	1141                	addi	sp,sp,-16
ffffffffc0204004:	e406                	sd	ra,8(sp)
ffffffffc0204006:	c02007b7          	lui	a5,0xc0200
ffffffffc020400a:	02f6ee63          	bltu	a3,a5,ffffffffc0204046 <put_pgdir+0x46>
ffffffffc020400e:	00097797          	auipc	a5,0x97
ffffffffc0204012:	2d27b783          	ld	a5,722(a5) # ffffffffc029b2e0 <va_pa_offset>
ffffffffc0204016:	8e9d                	sub	a3,a3,a5
    if (PPN(pa) >= npage)
ffffffffc0204018:	82b1                	srli	a3,a3,0xc
ffffffffc020401a:	00097797          	auipc	a5,0x97
ffffffffc020401e:	2ce7b783          	ld	a5,718(a5) # ffffffffc029b2e8 <npage>
ffffffffc0204022:	02f6fe63          	bgeu	a3,a5,ffffffffc020405e <put_pgdir+0x5e>
    return &pages[PPN(pa) - nbase];
ffffffffc0204026:	00004797          	auipc	a5,0x4
ffffffffc020402a:	aea7b783          	ld	a5,-1302(a5) # ffffffffc0207b10 <nbase>
    free_page(kva2page(mm->pgdir));
}
ffffffffc020402e:	60a2                	ld	ra,8(sp)
ffffffffc0204030:	8e9d                	sub	a3,a3,a5
    free_page(kva2page(mm->pgdir));
ffffffffc0204032:	00097517          	auipc	a0,0x97
ffffffffc0204036:	2be53503          	ld	a0,702(a0) # ffffffffc029b2f0 <pages>
ffffffffc020403a:	069a                	slli	a3,a3,0x6
ffffffffc020403c:	4585                	li	a1,1
ffffffffc020403e:	9536                	add	a0,a0,a3
}
ffffffffc0204040:	0141                	addi	sp,sp,16
    free_page(kva2page(mm->pgdir));
ffffffffc0204042:	e91fd06f          	j	ffffffffc0201ed2 <free_pages>
    return pa2page(PADDR(kva));
ffffffffc0204046:	00002617          	auipc	a2,0x2
ffffffffc020404a:	7f260613          	addi	a2,a2,2034 # ffffffffc0206838 <etext+0xe08>
ffffffffc020404e:	07700593          	li	a1,119
ffffffffc0204052:	00002517          	auipc	a0,0x2
ffffffffc0204056:	76650513          	addi	a0,a0,1894 # ffffffffc02067b8 <etext+0xd88>
ffffffffc020405a:	be0fc0ef          	jal	ffffffffc020043a <__panic>
        panic("pa2page called with invalid pa");
ffffffffc020405e:	00003617          	auipc	a2,0x3
ffffffffc0204062:	80260613          	addi	a2,a2,-2046 # ffffffffc0206860 <etext+0xe30>
ffffffffc0204066:	06900593          	li	a1,105
ffffffffc020406a:	00002517          	auipc	a0,0x2
ffffffffc020406e:	74e50513          	addi	a0,a0,1870 # ffffffffc02067b8 <etext+0xd88>
ffffffffc0204072:	bc8fc0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0204076 <do_fork>:


//lab5 function3 2511107
int
do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf)
{
ffffffffc0204076:	7119                	addi	sp,sp,-128
ffffffffc0204078:	f4a6                	sd	s1,104(sp)
    if (nr_process >= MAX_PROCESS)
ffffffffc020407a:	00097497          	auipc	s1,0x97
ffffffffc020407e:	27e48493          	addi	s1,s1,638 # ffffffffc029b2f8 <nr_process>
ffffffffc0204082:	4098                	lw	a4,0(s1)
{
ffffffffc0204084:	fc86                	sd	ra,120(sp)
ffffffffc0204086:	e0da                	sd	s6,64(sp)
    if (nr_process >= MAX_PROCESS)
ffffffffc0204088:	6785                	lui	a5,0x1
ffffffffc020408a:	32f75d63          	bge	a4,a5,ffffffffc02043c4 <do_fork+0x34e>
ffffffffc020408e:	f8a2                	sd	s0,112(sp)
ffffffffc0204090:	f0ca                	sd	s2,96(sp)
ffffffffc0204092:	ecce                	sd	s3,88(sp)
ffffffffc0204094:	e8d2                	sd	s4,80(sp)
ffffffffc0204096:	892e                	mv	s2,a1
ffffffffc0204098:	8a2a                	mv	s4,a0
ffffffffc020409a:	89b2                	mv	s3,a2
    {
        return -E_NO_FREE_PROC;
    }

    struct proc_struct *proc = alloc_proc();
ffffffffc020409c:	ed5ff0ef          	jal	ffffffffc0203f70 <alloc_proc>
ffffffffc02040a0:	842a                	mv	s0,a0
    if (proc == NULL)
ffffffffc02040a2:	32050d63          	beqz	a0,ffffffffc02043dc <do_fork+0x366>
ffffffffc02040a6:	fc5e                	sd	s7,56(sp)
    {
        return -E_NO_MEM;
    }
    proc->parent = current;
ffffffffc02040a8:	00097b97          	auipc	s7,0x97
ffffffffc02040ac:	258b8b93          	addi	s7,s7,600 # ffffffffc029b300 <current>
ffffffffc02040b0:	000bb783          	ld	a5,0(s7)
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc02040b4:	4509                	li	a0,2
    proc->parent = current;
ffffffffc02040b6:	f01c                	sd	a5,32(s0)
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc02040b8:	dddfd0ef          	jal	ffffffffc0201e94 <alloc_pages>
    if (page != NULL)
ffffffffc02040bc:	30050263          	beqz	a0,ffffffffc02043c0 <do_fork+0x34a>
ffffffffc02040c0:	f06a                	sd	s10,32(sp)
    return page - pages + nbase;
ffffffffc02040c2:	00097d17          	auipc	s10,0x97
ffffffffc02040c6:	22ed0d13          	addi	s10,s10,558 # ffffffffc029b2f0 <pages>
ffffffffc02040ca:	000d3683          	ld	a3,0(s10)
ffffffffc02040ce:	e4d6                	sd	s5,72(sp)
ffffffffc02040d0:	00004a97          	auipc	s5,0x4
ffffffffc02040d4:	a40a8a93          	addi	s5,s5,-1472 # ffffffffc0207b10 <nbase>
ffffffffc02040d8:	000ab703          	ld	a4,0(s5)
ffffffffc02040dc:	ec6e                	sd	s11,24(sp)
ffffffffc02040de:	40d506b3          	sub	a3,a0,a3
    return KADDR(page2pa(page));
ffffffffc02040e2:	00097d97          	auipc	s11,0x97
ffffffffc02040e6:	206d8d93          	addi	s11,s11,518 # ffffffffc029b2e8 <npage>
    return page - pages + nbase;
ffffffffc02040ea:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc02040ec:	5b7d                	li	s6,-1
ffffffffc02040ee:	000db783          	ld	a5,0(s11)
    return page - pages + nbase;
ffffffffc02040f2:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc02040f4:	00cb5b13          	srli	s6,s6,0xc
ffffffffc02040f8:	0166f633          	and	a2,a3,s6
    return page2ppn(page) << PGSHIFT;
ffffffffc02040fc:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02040fe:	2ef67563          	bgeu	a2,a5,ffffffffc02043e8 <do_fork+0x372>
ffffffffc0204102:	f466                	sd	s9,40(sp)
    struct mm_struct *old_mm = current->mm;
ffffffffc0204104:	000bb603          	ld	a2,0(s7)
ffffffffc0204108:	00097c97          	auipc	s9,0x97
ffffffffc020410c:	1d8c8c93          	addi	s9,s9,472 # ffffffffc029b2e0 <va_pa_offset>
ffffffffc0204110:	000cb783          	ld	a5,0(s9)
ffffffffc0204114:	02863b83          	ld	s7,40(a2)
ffffffffc0204118:	96be                	add	a3,a3,a5
        proc->kstack = (uintptr_t)page2kva(page);
ffffffffc020411a:	e814                	sd	a3,16(s0)
    if (old_mm == NULL)
ffffffffc020411c:	020b8863          	beqz	s7,ffffffffc020414c <do_fork+0xd6>
    if (!(clone_flags & CLONE_VM))
ffffffffc0204120:	100a7a13          	andi	s4,s4,256
ffffffffc0204124:	1a0a0163          	beqz	s4,ffffffffc02042c6 <do_fork+0x250>
}

static inline int
mm_count_inc(struct mm_struct *mm)
{
    mm->mm_count += 1;
ffffffffc0204128:	030ba703          	lw	a4,48(s7)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc020412c:	018bb783          	ld	a5,24(s7)
ffffffffc0204130:	c02006b7          	lui	a3,0xc0200
ffffffffc0204134:	2705                	addiw	a4,a4,1
ffffffffc0204136:	02eba823          	sw	a4,48(s7)
    proc->mm = mm;
ffffffffc020413a:	03743423          	sd	s7,40(s0)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc020413e:	2ed7eb63          	bltu	a5,a3,ffffffffc0204434 <do_fork+0x3be>
ffffffffc0204142:	000cb703          	ld	a4,0(s9)
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc0204146:	6814                	ld	a3,16(s0)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204148:	8f99                	sub	a5,a5,a4
ffffffffc020414a:	f45c                	sd	a5,168(s0)
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc020414c:	6789                	lui	a5,0x2
ffffffffc020414e:	ee078793          	addi	a5,a5,-288 # 1ee0 <_binary_obj___user_softint_out_size-0x6ce0>
ffffffffc0204152:	96be                	add	a3,a3,a5
    *(proc->tf) = *tf;
ffffffffc0204154:	864e                	mv	a2,s3
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc0204156:	f054                	sd	a3,160(s0)
    *(proc->tf) = *tf;
ffffffffc0204158:	87b6                	mv	a5,a3
ffffffffc020415a:	12098893          	addi	a7,s3,288
ffffffffc020415e:	00063803          	ld	a6,0(a2)
ffffffffc0204162:	6608                	ld	a0,8(a2)
ffffffffc0204164:	6a0c                	ld	a1,16(a2)
ffffffffc0204166:	6e18                	ld	a4,24(a2)
ffffffffc0204168:	0107b023          	sd	a6,0(a5)
ffffffffc020416c:	e788                	sd	a0,8(a5)
ffffffffc020416e:	eb8c                	sd	a1,16(a5)
ffffffffc0204170:	ef98                	sd	a4,24(a5)
ffffffffc0204172:	02060613          	addi	a2,a2,32
ffffffffc0204176:	02078793          	addi	a5,a5,32
ffffffffc020417a:	ff1612e3          	bne	a2,a7,ffffffffc020415e <do_fork+0xe8>
    proc->tf->gpr.a0 = 0;
ffffffffc020417e:	0406b823          	sd	zero,80(a3) # ffffffffc0200050 <kern_init+0x6>
    proc->tf->gpr.sp = (esp != 0) ? esp : (uintptr_t)proc->tf;
ffffffffc0204182:	14090063          	beqz	s2,ffffffffc02042c2 <do_fork+0x24c>
ffffffffc0204186:	0126b823          	sd	s2,16(a3)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc020418a:	00000797          	auipc	a5,0x0
ffffffffc020418e:	e6878793          	addi	a5,a5,-408 # ffffffffc0203ff2 <forkret>
ffffffffc0204192:	f81c                	sd	a5,48(s0)
    proc->context.sp = (uintptr_t)proc->tf;
ffffffffc0204194:	fc14                	sd	a3,56(s0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204196:	100027f3          	csrr	a5,sstatus
ffffffffc020419a:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc020419c:	4981                	li	s3,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020419e:	1a079f63          	bnez	a5,ffffffffc020435c <do_fork+0x2e6>
    if (++last_pid >= MAX_PID)
ffffffffc02041a2:	00093817          	auipc	a6,0x93
ffffffffc02041a6:	cca80813          	addi	a6,a6,-822 # ffffffffc0296e6c <last_pid.3>
ffffffffc02041aa:	00082783          	lw	a5,0(a6)
ffffffffc02041ae:	6709                	lui	a4,0x2
ffffffffc02041b0:	0017851b          	addiw	a0,a5,1
ffffffffc02041b4:	00a82023          	sw	a0,0(a6)
ffffffffc02041b8:	08e55f63          	bge	a0,a4,ffffffffc0204256 <do_fork+0x1e0>
    if (last_pid >= next_safe)
ffffffffc02041bc:	00093317          	auipc	t1,0x93
ffffffffc02041c0:	cac30313          	addi	t1,t1,-852 # ffffffffc0296e68 <next_safe.2>
ffffffffc02041c4:	00032783          	lw	a5,0(t1)
ffffffffc02041c8:	00097917          	auipc	s2,0x97
ffffffffc02041cc:	0c090913          	addi	s2,s2,192 # ffffffffc029b288 <proc_list>
ffffffffc02041d0:	08f55b63          	bge	a0,a5,ffffffffc0204266 <do_fork+0x1f0>
    }
    copy_thread(proc, stack, tf);

    bool intr_flag;
    local_intr_save(intr_flag);
    proc->pid = get_pid();
ffffffffc02041d4:	c048                	sw	a0,4(s0)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc02041d6:	45a9                	li	a1,10
ffffffffc02041d8:	2501                	sext.w	a0,a0
ffffffffc02041da:	370010ef          	jal	ffffffffc020554a <hash32>
ffffffffc02041de:	02051793          	slli	a5,a0,0x20
ffffffffc02041e2:	01c7d513          	srli	a0,a5,0x1c
ffffffffc02041e6:	00093797          	auipc	a5,0x93
ffffffffc02041ea:	0a278793          	addi	a5,a5,162 # ffffffffc0297288 <hash_list>
ffffffffc02041ee:	953e                	add	a0,a0,a5
    __list_add(elm, listelm, listelm->next);
ffffffffc02041f0:	650c                	ld	a1,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc02041f2:	7014                	ld	a3,32(s0)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc02041f4:	0d840793          	addi	a5,s0,216
    prev->next = next->prev = elm;
ffffffffc02041f8:	e19c                	sd	a5,0(a1)
    __list_add(elm, listelm, listelm->next);
ffffffffc02041fa:	00893603          	ld	a2,8(s2)
    prev->next = next->prev = elm;
ffffffffc02041fe:	e51c                	sd	a5,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc0204200:	7af8                	ld	a4,240(a3)
    list_add(&proc_list, &(proc->list_link));
ffffffffc0204202:	0c840793          	addi	a5,s0,200
    elm->next = next;
ffffffffc0204206:	f06c                	sd	a1,224(s0)
    elm->prev = prev;
ffffffffc0204208:	ec68                	sd	a0,216(s0)
    prev->next = next->prev = elm;
ffffffffc020420a:	e21c                	sd	a5,0(a2)
ffffffffc020420c:	00f93423          	sd	a5,8(s2)
    elm->next = next;
ffffffffc0204210:	e870                	sd	a2,208(s0)
    elm->prev = prev;
ffffffffc0204212:	0d243423          	sd	s2,200(s0)
    proc->yptr = NULL;
ffffffffc0204216:	0e043c23          	sd	zero,248(s0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc020421a:	10e43023          	sd	a4,256(s0)
ffffffffc020421e:	c311                	beqz	a4,ffffffffc0204222 <do_fork+0x1ac>
        proc->optr->yptr = proc;
ffffffffc0204220:	ff60                	sd	s0,248(a4)
    nr_process++;
ffffffffc0204222:	409c                	lw	a5,0(s1)
    proc->parent->cptr = proc;
ffffffffc0204224:	fae0                	sd	s0,240(a3)
    hash_proc(proc);
    set_links(proc);
    wakeup_proc(proc);
ffffffffc0204226:	8522                	mv	a0,s0
    nr_process++;
ffffffffc0204228:	2785                	addiw	a5,a5,1
ffffffffc020422a:	c09c                	sw	a5,0(s1)
    wakeup_proc(proc);
ffffffffc020422c:	0b0010ef          	jal	ffffffffc02052dc <wakeup_proc>
    if (flag)
ffffffffc0204230:	10099d63          	bnez	s3,ffffffffc020434a <do_fork+0x2d4>
    local_intr_restore(intr_flag);
    return proc->pid;
ffffffffc0204234:	00442b03          	lw	s6,4(s0)
ffffffffc0204238:	7906                	ld	s2,96(sp)
ffffffffc020423a:	7446                	ld	s0,112(sp)
ffffffffc020423c:	69e6                	ld	s3,88(sp)
ffffffffc020423e:	6a46                	ld	s4,80(sp)
ffffffffc0204240:	6aa6                	ld	s5,72(sp)
ffffffffc0204242:	7be2                	ld	s7,56(sp)
ffffffffc0204244:	7ca2                	ld	s9,40(sp)
ffffffffc0204246:	7d02                	ld	s10,32(sp)
ffffffffc0204248:	6de2                	ld	s11,24(sp)
free_stack:
    put_kstack(proc);
free_proc:
    kfree(proc);
    return ret;
}
ffffffffc020424a:	70e6                	ld	ra,120(sp)
ffffffffc020424c:	74a6                	ld	s1,104(sp)
ffffffffc020424e:	855a                	mv	a0,s6
ffffffffc0204250:	6b06                	ld	s6,64(sp)
ffffffffc0204252:	6109                	addi	sp,sp,128
ffffffffc0204254:	8082                	ret
        last_pid = 1;
ffffffffc0204256:	4785                	li	a5,1
ffffffffc0204258:	00f82023          	sw	a5,0(a6)
        goto inside;
ffffffffc020425c:	4505                	li	a0,1
ffffffffc020425e:	00093317          	auipc	t1,0x93
ffffffffc0204262:	c0a30313          	addi	t1,t1,-1014 # ffffffffc0296e68 <next_safe.2>
    return listelm->next;
ffffffffc0204266:	00097917          	auipc	s2,0x97
ffffffffc020426a:	02290913          	addi	s2,s2,34 # ffffffffc029b288 <proc_list>
ffffffffc020426e:	00893e03          	ld	t3,8(s2)
        next_safe = MAX_PID;
ffffffffc0204272:	6789                	lui	a5,0x2
ffffffffc0204274:	00f32023          	sw	a5,0(t1)
ffffffffc0204278:	86aa                	mv	a3,a0
ffffffffc020427a:	4581                	li	a1,0
        while ((le = list_next(le)) != list)
ffffffffc020427c:	032e0e63          	beq	t3,s2,ffffffffc02042b8 <do_fork+0x242>
ffffffffc0204280:	88ae                	mv	a7,a1
ffffffffc0204282:	87f2                	mv	a5,t3
ffffffffc0204284:	6609                	lui	a2,0x2
ffffffffc0204286:	a811                	j	ffffffffc020429a <do_fork+0x224>
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc0204288:	00e6d663          	bge	a3,a4,ffffffffc0204294 <do_fork+0x21e>
ffffffffc020428c:	00c75463          	bge	a4,a2,ffffffffc0204294 <do_fork+0x21e>
                next_safe = proc->pid;
ffffffffc0204290:	863a                	mv	a2,a4
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc0204292:	4885                	li	a7,1
ffffffffc0204294:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0204296:	01278d63          	beq	a5,s2,ffffffffc02042b0 <do_fork+0x23a>
            if (proc->pid == last_pid)
ffffffffc020429a:	f3c7a703          	lw	a4,-196(a5) # 1f3c <_binary_obj___user_softint_out_size-0x6c84>
ffffffffc020429e:	fed715e3          	bne	a4,a3,ffffffffc0204288 <do_fork+0x212>
                if (++last_pid >= next_safe)
ffffffffc02042a2:	2685                	addiw	a3,a3,1
ffffffffc02042a4:	0ac6d663          	bge	a3,a2,ffffffffc0204350 <do_fork+0x2da>
ffffffffc02042a8:	679c                	ld	a5,8(a5)
ffffffffc02042aa:	4585                	li	a1,1
        while ((le = list_next(le)) != list)
ffffffffc02042ac:	ff2797e3          	bne	a5,s2,ffffffffc020429a <do_fork+0x224>
ffffffffc02042b0:	00088463          	beqz	a7,ffffffffc02042b8 <do_fork+0x242>
ffffffffc02042b4:	00c32023          	sw	a2,0(t1)
ffffffffc02042b8:	dd91                	beqz	a1,ffffffffc02041d4 <do_fork+0x15e>
ffffffffc02042ba:	00d82023          	sw	a3,0(a6)
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc02042be:	8536                	mv	a0,a3
ffffffffc02042c0:	bf11                	j	ffffffffc02041d4 <do_fork+0x15e>
    proc->tf->gpr.sp = (esp != 0) ? esp : (uintptr_t)proc->tf;
ffffffffc02042c2:	8936                	mv	s2,a3
ffffffffc02042c4:	b5c9                	j	ffffffffc0204186 <do_fork+0x110>
ffffffffc02042c6:	f862                	sd	s8,48(sp)
ffffffffc02042c8:	e43a                	sd	a4,8(sp)
        mm = mm_create();
ffffffffc02042ca:	d74ff0ef          	jal	ffffffffc020383e <mm_create>
ffffffffc02042ce:	8c2a                	mv	s8,a0
        if (mm == NULL)
ffffffffc02042d0:	cd49                	beqz	a0,ffffffffc020436a <do_fork+0x2f4>
    if ((page = alloc_page()) == NULL)
ffffffffc02042d2:	4505                	li	a0,1
ffffffffc02042d4:	bc1fd0ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc02042d8:	c551                	beqz	a0,ffffffffc0204364 <do_fork+0x2ee>
    return page - pages + nbase;
ffffffffc02042da:	000d3683          	ld	a3,0(s10)
ffffffffc02042de:	6722                	ld	a4,8(sp)
    return KADDR(page2pa(page));
ffffffffc02042e0:	000db783          	ld	a5,0(s11)
    return page - pages + nbase;
ffffffffc02042e4:	40d506b3          	sub	a3,a0,a3
ffffffffc02042e8:	8699                	srai	a3,a3,0x6
ffffffffc02042ea:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc02042ec:	0166fb33          	and	s6,a3,s6
    return page2ppn(page) << PGSHIFT;
ffffffffc02042f0:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02042f2:	12fb7563          	bgeu	s6,a5,ffffffffc020441c <do_fork+0x3a6>
ffffffffc02042f6:	000cb783          	ld	a5,0(s9)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc02042fa:	6605                	lui	a2,0x1
ffffffffc02042fc:	00097597          	auipc	a1,0x97
ffffffffc0204300:	fdc5b583          	ld	a1,-36(a1) # ffffffffc029b2d8 <boot_pgdir_va>
ffffffffc0204304:	00f68a33          	add	s4,a3,a5
ffffffffc0204308:	8552                	mv	a0,s4
ffffffffc020430a:	70e010ef          	jal	ffffffffc0205a18 <memcpy>
 * test_and_set_bit - Atomically set a bit and return its old value
 * @nr:     the bit to set
 * @addr:   the address to count from
 * */
static inline bool test_and_set_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc020430e:	4785                	li	a5,1
    mm->pgdir = pgdir;
ffffffffc0204310:	014c3c23          	sd	s4,24(s8)
static inline void
lock_mm(struct mm_struct *mm)
{
    if (mm != NULL)
    {
        lock(&(mm->mm_lock));
ffffffffc0204314:	038b8a13          	addi	s4,s7,56
ffffffffc0204318:	40fa37af          	amoor.d	a5,a5,(s4)
}

static inline void
lock(lock_t *lock)
{
    while (!try_lock(lock))
ffffffffc020431c:	8b85                	andi	a5,a5,1
ffffffffc020431e:	4b05                	li	s6,1
ffffffffc0204320:	c799                	beqz	a5,ffffffffc020432e <do_fork+0x2b8>
    {
        schedule();
ffffffffc0204322:	054010ef          	jal	ffffffffc0205376 <schedule>
ffffffffc0204326:	416a37af          	amoor.d	a5,s6,(s4)
    while (!try_lock(lock))
ffffffffc020432a:	8b85                	andi	a5,a5,1
ffffffffc020432c:	fbfd                	bnez	a5,ffffffffc0204322 <do_fork+0x2ac>
        ret = dup_mmap(mm, old_mm);
ffffffffc020432e:	85de                	mv	a1,s7
ffffffffc0204330:	8562                	mv	a0,s8
ffffffffc0204332:	f6cff0ef          	jal	ffffffffc0203a9e <dup_mmap>
ffffffffc0204336:	8b2a                	mv	s6,a0
 * test_and_clear_bit - Atomically clear a bit and return its old value
 * @nr:     the bit to clear
 * @addr:   the address to count from
 * */
static inline bool test_and_clear_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0204338:	57f9                	li	a5,-2
ffffffffc020433a:	60fa37af          	amoand.d	a5,a5,(s4)
ffffffffc020433e:	8b85                	andi	a5,a5,1
}

static inline void
unlock(lock_t *lock)
{
    if (!test_and_clear_bit(0, lock))
ffffffffc0204340:	c3f1                	beqz	a5,ffffffffc0204404 <do_fork+0x38e>
        mm = mm_create();
ffffffffc0204342:	8be2                	mv	s7,s8
        if (ret != 0)
ffffffffc0204344:	e151                	bnez	a0,ffffffffc02043c8 <do_fork+0x352>
ffffffffc0204346:	7c42                	ld	s8,48(sp)
ffffffffc0204348:	b3c5                	j	ffffffffc0204128 <do_fork+0xb2>
        intr_enable();
ffffffffc020434a:	ddcfc0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc020434e:	b5dd                	j	ffffffffc0204234 <do_fork+0x1be>
                    if (last_pid >= MAX_PID)
ffffffffc0204350:	6789                	lui	a5,0x2
ffffffffc0204352:	00f6c363          	blt	a3,a5,ffffffffc0204358 <do_fork+0x2e2>
                        last_pid = 1;
ffffffffc0204356:	4685                	li	a3,1
                    goto repeat;
ffffffffc0204358:	4585                	li	a1,1
ffffffffc020435a:	b70d                	j	ffffffffc020427c <do_fork+0x206>
        intr_disable();
ffffffffc020435c:	dd0fc0ef          	jal	ffffffffc020092c <intr_disable>
        return 1;
ffffffffc0204360:	4985                	li	s3,1
ffffffffc0204362:	b581                	j	ffffffffc02041a2 <do_fork+0x12c>
            mm_destroy(mm);
ffffffffc0204364:	8562                	mv	a0,s8
ffffffffc0204366:	e18ff0ef          	jal	ffffffffc020397e <mm_destroy>
            return -E_NO_MEM;
ffffffffc020436a:	5b71                	li	s6,-4
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc020436c:	6814                	ld	a3,16(s0)
    return pa2page(PADDR(kva));
ffffffffc020436e:	c02007b7          	lui	a5,0xc0200
ffffffffc0204372:	0ef6eb63          	bltu	a3,a5,ffffffffc0204468 <do_fork+0x3f2>
ffffffffc0204376:	000cb703          	ld	a4,0(s9)
    if (PPN(pa) >= npage)
ffffffffc020437a:	000db783          	ld	a5,0(s11)
    return pa2page(PADDR(kva));
ffffffffc020437e:	8e99                	sub	a3,a3,a4
    if (PPN(pa) >= npage)
ffffffffc0204380:	82b1                	srli	a3,a3,0xc
ffffffffc0204382:	0cf6f763          	bgeu	a3,a5,ffffffffc0204450 <do_fork+0x3da>
    return &pages[PPN(pa) - nbase];
ffffffffc0204386:	000ab783          	ld	a5,0(s5)
ffffffffc020438a:	000d3503          	ld	a0,0(s10)
ffffffffc020438e:	4589                	li	a1,2
ffffffffc0204390:	8e9d                	sub	a3,a3,a5
ffffffffc0204392:	069a                	slli	a3,a3,0x6
ffffffffc0204394:	9536                	add	a0,a0,a3
ffffffffc0204396:	b3dfd0ef          	jal	ffffffffc0201ed2 <free_pages>
}
ffffffffc020439a:	6aa6                	ld	s5,72(sp)
ffffffffc020439c:	7c42                	ld	s8,48(sp)
ffffffffc020439e:	7ca2                	ld	s9,40(sp)
ffffffffc02043a0:	7d02                	ld	s10,32(sp)
ffffffffc02043a2:	6de2                	ld	s11,24(sp)
    kfree(proc);
ffffffffc02043a4:	8522                	mv	a0,s0
ffffffffc02043a6:	8a9fd0ef          	jal	ffffffffc0201c4e <kfree>
}
ffffffffc02043aa:	70e6                	ld	ra,120(sp)
    return ret;
ffffffffc02043ac:	7446                	ld	s0,112(sp)
ffffffffc02043ae:	7906                	ld	s2,96(sp)
ffffffffc02043b0:	69e6                	ld	s3,88(sp)
ffffffffc02043b2:	6a46                	ld	s4,80(sp)
ffffffffc02043b4:	7be2                	ld	s7,56(sp)
}
ffffffffc02043b6:	74a6                	ld	s1,104(sp)
ffffffffc02043b8:	855a                	mv	a0,s6
ffffffffc02043ba:	6b06                	ld	s6,64(sp)
ffffffffc02043bc:	6109                	addi	sp,sp,128
ffffffffc02043be:	8082                	ret
    int ret = setup_kstack(proc);
ffffffffc02043c0:	5b71                	li	s6,-4
ffffffffc02043c2:	b7cd                	j	ffffffffc02043a4 <do_fork+0x32e>
        return -E_NO_FREE_PROC;
ffffffffc02043c4:	5b6d                	li	s6,-5
ffffffffc02043c6:	b551                	j	ffffffffc020424a <do_fork+0x1d4>
            exit_mmap(mm);
ffffffffc02043c8:	8562                	mv	a0,s8
ffffffffc02043ca:	f5aff0ef          	jal	ffffffffc0203b24 <exit_mmap>
            put_pgdir(mm);
ffffffffc02043ce:	8562                	mv	a0,s8
ffffffffc02043d0:	c31ff0ef          	jal	ffffffffc0204000 <put_pgdir>
            mm_destroy(mm);
ffffffffc02043d4:	8562                	mv	a0,s8
ffffffffc02043d6:	da8ff0ef          	jal	ffffffffc020397e <mm_destroy>
    if (ret != 0)
ffffffffc02043da:	bf49                	j	ffffffffc020436c <do_fork+0x2f6>
        return -E_NO_MEM;
ffffffffc02043dc:	7446                	ld	s0,112(sp)
ffffffffc02043de:	7906                	ld	s2,96(sp)
ffffffffc02043e0:	69e6                	ld	s3,88(sp)
ffffffffc02043e2:	6a46                	ld	s4,80(sp)
ffffffffc02043e4:	5b71                	li	s6,-4
ffffffffc02043e6:	b595                	j	ffffffffc020424a <do_fork+0x1d4>
    return KADDR(page2pa(page));
ffffffffc02043e8:	00002617          	auipc	a2,0x2
ffffffffc02043ec:	3a860613          	addi	a2,a2,936 # ffffffffc0206790 <etext+0xd60>
ffffffffc02043f0:	07100593          	li	a1,113
ffffffffc02043f4:	00002517          	auipc	a0,0x2
ffffffffc02043f8:	3c450513          	addi	a0,a0,964 # ffffffffc02067b8 <etext+0xd88>
ffffffffc02043fc:	f862                	sd	s8,48(sp)
ffffffffc02043fe:	f466                	sd	s9,40(sp)
ffffffffc0204400:	83afc0ef          	jal	ffffffffc020043a <__panic>
    {
        panic("Unlock failed.\n");
ffffffffc0204404:	00003617          	auipc	a2,0x3
ffffffffc0204408:	e5460613          	addi	a2,a2,-428 # ffffffffc0207258 <etext+0x1828>
ffffffffc020440c:	03f00593          	li	a1,63
ffffffffc0204410:	00003517          	auipc	a0,0x3
ffffffffc0204414:	e5850513          	addi	a0,a0,-424 # ffffffffc0207268 <etext+0x1838>
ffffffffc0204418:	822fc0ef          	jal	ffffffffc020043a <__panic>
ffffffffc020441c:	00002617          	auipc	a2,0x2
ffffffffc0204420:	37460613          	addi	a2,a2,884 # ffffffffc0206790 <etext+0xd60>
ffffffffc0204424:	07100593          	li	a1,113
ffffffffc0204428:	00002517          	auipc	a0,0x2
ffffffffc020442c:	39050513          	addi	a0,a0,912 # ffffffffc02067b8 <etext+0xd88>
ffffffffc0204430:	80afc0ef          	jal	ffffffffc020043a <__panic>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204434:	86be                	mv	a3,a5
ffffffffc0204436:	00002617          	auipc	a2,0x2
ffffffffc020443a:	40260613          	addi	a2,a2,1026 # ffffffffc0206838 <etext+0xe08>
ffffffffc020443e:	16d00593          	li	a1,365
ffffffffc0204442:	00003517          	auipc	a0,0x3
ffffffffc0204446:	e3e50513          	addi	a0,a0,-450 # ffffffffc0207280 <etext+0x1850>
ffffffffc020444a:	f862                	sd	s8,48(sp)
ffffffffc020444c:	feffb0ef          	jal	ffffffffc020043a <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0204450:	00002617          	auipc	a2,0x2
ffffffffc0204454:	41060613          	addi	a2,a2,1040 # ffffffffc0206860 <etext+0xe30>
ffffffffc0204458:	06900593          	li	a1,105
ffffffffc020445c:	00002517          	auipc	a0,0x2
ffffffffc0204460:	35c50513          	addi	a0,a0,860 # ffffffffc02067b8 <etext+0xd88>
ffffffffc0204464:	fd7fb0ef          	jal	ffffffffc020043a <__panic>
    return pa2page(PADDR(kva));
ffffffffc0204468:	00002617          	auipc	a2,0x2
ffffffffc020446c:	3d060613          	addi	a2,a2,976 # ffffffffc0206838 <etext+0xe08>
ffffffffc0204470:	07700593          	li	a1,119
ffffffffc0204474:	00002517          	auipc	a0,0x2
ffffffffc0204478:	34450513          	addi	a0,a0,836 # ffffffffc02067b8 <etext+0xd88>
ffffffffc020447c:	fbffb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0204480 <kernel_thread>:
{
ffffffffc0204480:	7129                	addi	sp,sp,-320
ffffffffc0204482:	fa22                	sd	s0,304(sp)
ffffffffc0204484:	f626                	sd	s1,296(sp)
ffffffffc0204486:	f24a                	sd	s2,288(sp)
ffffffffc0204488:	84ae                	mv	s1,a1
ffffffffc020448a:	892a                	mv	s2,a0
ffffffffc020448c:	8432                	mv	s0,a2
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc020448e:	4581                	li	a1,0
ffffffffc0204490:	12000613          	li	a2,288
ffffffffc0204494:	850a                	mv	a0,sp
{
ffffffffc0204496:	fe06                	sd	ra,312(sp)
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc0204498:	56e010ef          	jal	ffffffffc0205a06 <memset>
    tf.gpr.s0 = (uintptr_t)fn;
ffffffffc020449c:	e0ca                	sd	s2,64(sp)
    tf.gpr.s1 = (uintptr_t)arg;
ffffffffc020449e:	e4a6                	sd	s1,72(sp)
    tf.status = (read_csr(sstatus) | SSTATUS_SPP | SSTATUS_SPIE) & ~(uintptr_t)SSTATUS_SIE;
ffffffffc02044a0:	100027f3          	csrr	a5,sstatus
ffffffffc02044a4:	9bf5                	andi	a5,a5,-3
ffffffffc02044a6:	1207e793          	ori	a5,a5,288
ffffffffc02044aa:	e23e                	sd	a5,256(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc02044ac:	860a                	mv	a2,sp
ffffffffc02044ae:	10046513          	ori	a0,s0,256
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc02044b2:	00000797          	auipc	a5,0x0
ffffffffc02044b6:	ab678793          	addi	a5,a5,-1354 # ffffffffc0203f68 <kernel_thread_entry>
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc02044ba:	4581                	li	a1,0
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc02044bc:	e63e                	sd	a5,264(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc02044be:	bb9ff0ef          	jal	ffffffffc0204076 <do_fork>
}
ffffffffc02044c2:	70f2                	ld	ra,312(sp)
ffffffffc02044c4:	7452                	ld	s0,304(sp)
ffffffffc02044c6:	74b2                	ld	s1,296(sp)
ffffffffc02044c8:	7912                	ld	s2,288(sp)
ffffffffc02044ca:	6131                	addi	sp,sp,320
ffffffffc02044cc:	8082                	ret

ffffffffc02044ce <do_exit>:


//lab5 function4 2513411
int
do_exit(int error_code)
{
ffffffffc02044ce:	7179                	addi	sp,sp,-48
ffffffffc02044d0:	f022                	sd	s0,32(sp)
    if (current == idleproc)
ffffffffc02044d2:	00097417          	auipc	s0,0x97
ffffffffc02044d6:	e2e40413          	addi	s0,s0,-466 # ffffffffc029b300 <current>
ffffffffc02044da:	601c                	ld	a5,0(s0)
{
ffffffffc02044dc:	f406                	sd	ra,40(sp)
    if (current == idleproc)
ffffffffc02044de:	00097717          	auipc	a4,0x97
ffffffffc02044e2:	e3273703          	ld	a4,-462(a4) # ffffffffc029b310 <idleproc>
ffffffffc02044e6:	ec26                	sd	s1,24(sp)
ffffffffc02044e8:	0ee78a63          	beq	a5,a4,ffffffffc02045dc <do_exit+0x10e>
    {
        panic("idleproc exit.\n");
    }
    if (current == initproc)
ffffffffc02044ec:	00097497          	auipc	s1,0x97
ffffffffc02044f0:	e1c48493          	addi	s1,s1,-484 # ffffffffc029b308 <initproc>
ffffffffc02044f4:	6098                	ld	a4,0(s1)
ffffffffc02044f6:	e84a                	sd	s2,16(sp)
ffffffffc02044f8:	e44e                	sd	s3,8(sp)
ffffffffc02044fa:	e052                	sd	s4,0(sp)
ffffffffc02044fc:	10e78963          	beq	a5,a4,ffffffffc020460e <do_exit+0x140>
    {
        panic("initproc exit.\n");
    }

    struct mm_struct *mm = current->mm;
ffffffffc0204500:	0287b983          	ld	s3,40(a5)
ffffffffc0204504:	892a                	mv	s2,a0
    if (mm != NULL)
ffffffffc0204506:	02098d63          	beqz	s3,ffffffffc0204540 <do_exit+0x72>
    {
        lsatp(boot_pgdir_pa);
ffffffffc020450a:	00097a17          	auipc	s4,0x97
ffffffffc020450e:	dc6a0a13          	addi	s4,s4,-570 # ffffffffc029b2d0 <boot_pgdir_pa>
#define barrier() __asm__ __volatile__("fence" ::: "memory")

static inline void
lsatp(unsigned long pgdir)
{
  write_csr(satp, 0x8000000000000000 | (pgdir >> RISCV_PGSHIFT));
ffffffffc0204512:	000a3783          	ld	a5,0(s4)
ffffffffc0204516:	577d                	li	a4,-1
ffffffffc0204518:	177e                	slli	a4,a4,0x3f
ffffffffc020451a:	83b1                	srli	a5,a5,0xc
ffffffffc020451c:	8fd9                	or	a5,a5,a4
ffffffffc020451e:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc0204522:	12000073          	sfence.vma
    mm->mm_count -= 1;
ffffffffc0204526:	0309a783          	lw	a5,48(s3)
ffffffffc020452a:	fff7871b          	addiw	a4,a5,-1
ffffffffc020452e:	02e9a823          	sw	a4,48(s3)
        flush_tlb();
        if (mm_count_dec(mm) == 0)
ffffffffc0204532:	c761                	beqz	a4,ffffffffc02045fa <do_exit+0x12c>
        {
            exit_mmap(mm);
            put_pgdir(mm);
            mm_destroy(mm);
        }
        current->mm = NULL;
ffffffffc0204534:	601c                	ld	a5,0(s0)
        current->pgdir = boot_pgdir_pa;
ffffffffc0204536:	000a3703          	ld	a4,0(s4)
        current->mm = NULL;
ffffffffc020453a:	0207b423          	sd	zero,40(a5)
        current->pgdir = boot_pgdir_pa;
ffffffffc020453e:	f7d8                	sd	a4,168(a5)
    }

    current->state = PROC_ZOMBIE;
ffffffffc0204540:	601c                	ld	a5,0(s0)
ffffffffc0204542:	470d                	li	a4,3
ffffffffc0204544:	c398                	sw	a4,0(a5)
    current->exit_code = error_code;
ffffffffc0204546:	0f27a423          	sw	s2,232(a5)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020454a:	100027f3          	csrr	a5,sstatus
ffffffffc020454e:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204550:	4a01                	li	s4,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204552:	ebf1                	bnez	a5,ffffffffc0204626 <do_exit+0x158>

    bool intr_flag;
    struct proc_struct *proc;
    local_intr_save(intr_flag);
    {
        proc = current->parent;
ffffffffc0204554:	601c                	ld	a5,0(s0)
ffffffffc0204556:	7388                	ld	a0,32(a5)
        if (proc != NULL && proc->wait_state == WT_CHILD)
ffffffffc0204558:	c901                	beqz	a0,ffffffffc0204568 <do_exit+0x9a>
ffffffffc020455a:	0ec52703          	lw	a4,236(a0)
ffffffffc020455e:	800007b7          	lui	a5,0x80000
ffffffffc0204562:	0785                	addi	a5,a5,1 # ffffffff80000001 <_binary_obj___user_exit_out_size+0xffffffff7fff5ec9>
ffffffffc0204564:	06f70963          	beq	a4,a5,ffffffffc02045d6 <do_exit+0x108>
        {
            wakeup_proc(proc);
        }
        while (current->cptr != NULL)
ffffffffc0204568:	6018                	ld	a4,0(s0)
ffffffffc020456a:	7b7c                	ld	a5,240(a4)
ffffffffc020456c:	c3a1                	beqz	a5,ffffffffc02045ac <do_exit+0xde>
            }
            proc->parent = initproc;
            initproc->cptr = proc;
            if (proc->state == PROC_ZOMBIE)
            {
                if (initproc->wait_state == WT_CHILD)
ffffffffc020456e:	800009b7          	lui	s3,0x80000
            if (proc->state == PROC_ZOMBIE)
ffffffffc0204572:	490d                	li	s2,3
                if (initproc->wait_state == WT_CHILD)
ffffffffc0204574:	0985                	addi	s3,s3,1 # ffffffff80000001 <_binary_obj___user_exit_out_size+0xffffffff7fff5ec9>
ffffffffc0204576:	a021                	j	ffffffffc020457e <do_exit+0xb0>
        while (current->cptr != NULL)
ffffffffc0204578:	6018                	ld	a4,0(s0)
ffffffffc020457a:	7b7c                	ld	a5,240(a4)
ffffffffc020457c:	cb85                	beqz	a5,ffffffffc02045ac <do_exit+0xde>
            current->cptr = proc->optr;
ffffffffc020457e:	1007b683          	ld	a3,256(a5)
            if ((proc->optr = initproc->cptr) != NULL)
ffffffffc0204582:	6088                	ld	a0,0(s1)
            current->cptr = proc->optr;
ffffffffc0204584:	fb74                	sd	a3,240(a4)
            if ((proc->optr = initproc->cptr) != NULL)
ffffffffc0204586:	7978                	ld	a4,240(a0)
            proc->yptr = NULL;
ffffffffc0204588:	0e07bc23          	sd	zero,248(a5)
            if ((proc->optr = initproc->cptr) != NULL)
ffffffffc020458c:	10e7b023          	sd	a4,256(a5)
ffffffffc0204590:	c311                	beqz	a4,ffffffffc0204594 <do_exit+0xc6>
                initproc->cptr->yptr = proc;
ffffffffc0204592:	ff7c                	sd	a5,248(a4)
            if (proc->state == PROC_ZOMBIE)
ffffffffc0204594:	4398                	lw	a4,0(a5)
            proc->parent = initproc;
ffffffffc0204596:	f388                	sd	a0,32(a5)
            initproc->cptr = proc;
ffffffffc0204598:	f97c                	sd	a5,240(a0)
            if (proc->state == PROC_ZOMBIE)
ffffffffc020459a:	fd271fe3          	bne	a4,s2,ffffffffc0204578 <do_exit+0xaa>
                if (initproc->wait_state == WT_CHILD)
ffffffffc020459e:	0ec52783          	lw	a5,236(a0)
ffffffffc02045a2:	fd379be3          	bne	a5,s3,ffffffffc0204578 <do_exit+0xaa>
                {
                    wakeup_proc(initproc);
ffffffffc02045a6:	537000ef          	jal	ffffffffc02052dc <wakeup_proc>
ffffffffc02045aa:	b7f9                	j	ffffffffc0204578 <do_exit+0xaa>
    if (flag)
ffffffffc02045ac:	020a1263          	bnez	s4,ffffffffc02045d0 <do_exit+0x102>
            }
        }
    }
    local_intr_restore(intr_flag);

    schedule();
ffffffffc02045b0:	5c7000ef          	jal	ffffffffc0205376 <schedule>
    panic("do_exit will not return!! %d.\n", current->pid);
ffffffffc02045b4:	601c                	ld	a5,0(s0)
ffffffffc02045b6:	00003617          	auipc	a2,0x3
ffffffffc02045ba:	d0260613          	addi	a2,a2,-766 # ffffffffc02072b8 <etext+0x1888>
ffffffffc02045be:	32800593          	li	a1,808
ffffffffc02045c2:	43d4                	lw	a3,4(a5)
ffffffffc02045c4:	00003517          	auipc	a0,0x3
ffffffffc02045c8:	cbc50513          	addi	a0,a0,-836 # ffffffffc0207280 <etext+0x1850>
ffffffffc02045cc:	e6ffb0ef          	jal	ffffffffc020043a <__panic>
        intr_enable();
ffffffffc02045d0:	b56fc0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc02045d4:	bff1                	j	ffffffffc02045b0 <do_exit+0xe2>
            wakeup_proc(proc);
ffffffffc02045d6:	507000ef          	jal	ffffffffc02052dc <wakeup_proc>
ffffffffc02045da:	b779                	j	ffffffffc0204568 <do_exit+0x9a>
        panic("idleproc exit.\n");
ffffffffc02045dc:	00003617          	auipc	a2,0x3
ffffffffc02045e0:	cbc60613          	addi	a2,a2,-836 # ffffffffc0207298 <etext+0x1868>
ffffffffc02045e4:	2ee00593          	li	a1,750
ffffffffc02045e8:	00003517          	auipc	a0,0x3
ffffffffc02045ec:	c9850513          	addi	a0,a0,-872 # ffffffffc0207280 <etext+0x1850>
ffffffffc02045f0:	e84a                	sd	s2,16(sp)
ffffffffc02045f2:	e44e                	sd	s3,8(sp)
ffffffffc02045f4:	e052                	sd	s4,0(sp)
ffffffffc02045f6:	e45fb0ef          	jal	ffffffffc020043a <__panic>
            exit_mmap(mm);
ffffffffc02045fa:	854e                	mv	a0,s3
ffffffffc02045fc:	d28ff0ef          	jal	ffffffffc0203b24 <exit_mmap>
            put_pgdir(mm);
ffffffffc0204600:	854e                	mv	a0,s3
ffffffffc0204602:	9ffff0ef          	jal	ffffffffc0204000 <put_pgdir>
            mm_destroy(mm);
ffffffffc0204606:	854e                	mv	a0,s3
ffffffffc0204608:	b76ff0ef          	jal	ffffffffc020397e <mm_destroy>
ffffffffc020460c:	b725                	j	ffffffffc0204534 <do_exit+0x66>
        panic("initproc exit.\n");
ffffffffc020460e:	00003617          	auipc	a2,0x3
ffffffffc0204612:	c9a60613          	addi	a2,a2,-870 # ffffffffc02072a8 <etext+0x1878>
ffffffffc0204616:	2f200593          	li	a1,754
ffffffffc020461a:	00003517          	auipc	a0,0x3
ffffffffc020461e:	c6650513          	addi	a0,a0,-922 # ffffffffc0207280 <etext+0x1850>
ffffffffc0204622:	e19fb0ef          	jal	ffffffffc020043a <__panic>
        intr_disable();
ffffffffc0204626:	b06fc0ef          	jal	ffffffffc020092c <intr_disable>
        return 1;
ffffffffc020462a:	4a05                	li	s4,1
ffffffffc020462c:	b725                	j	ffffffffc0204554 <do_exit+0x86>

ffffffffc020462e <do_wait.part.0>:
do_wait(int pid, int *code_store)
ffffffffc020462e:	7179                	addi	sp,sp,-48
ffffffffc0204630:	ec26                	sd	s1,24(sp)
ffffffffc0204632:	e84a                	sd	s2,16(sp)
ffffffffc0204634:	e44e                	sd	s3,8(sp)
ffffffffc0204636:	f406                	sd	ra,40(sp)
ffffffffc0204638:	f022                	sd	s0,32(sp)
ffffffffc020463a:	84aa                	mv	s1,a0
ffffffffc020463c:	892e                	mv	s2,a1
ffffffffc020463e:	00097997          	auipc	s3,0x97
ffffffffc0204642:	cc298993          	addi	s3,s3,-830 # ffffffffc029b300 <current>
    if (pid != 0)
ffffffffc0204646:	c105                	beqz	a0,ffffffffc0204666 <do_wait.part.0+0x38>
    if (0 < pid && pid < MAX_PID)
ffffffffc0204648:	6789                	lui	a5,0x2
ffffffffc020464a:	fff5071b          	addiw	a4,a0,-1
ffffffffc020464e:	17f9                	addi	a5,a5,-2 # 1ffe <_binary_obj___user_softint_out_size-0x6bc2>
ffffffffc0204650:	2501                	sext.w	a0,a0
ffffffffc0204652:	12e7f363          	bgeu	a5,a4,ffffffffc0204778 <do_wait.part.0+0x14a>
    return -E_BAD_PROC;
ffffffffc0204656:	5579                	li	a0,-2
}
ffffffffc0204658:	70a2                	ld	ra,40(sp)
ffffffffc020465a:	7402                	ld	s0,32(sp)
ffffffffc020465c:	64e2                	ld	s1,24(sp)
ffffffffc020465e:	6942                	ld	s2,16(sp)
ffffffffc0204660:	69a2                	ld	s3,8(sp)
ffffffffc0204662:	6145                	addi	sp,sp,48
ffffffffc0204664:	8082                	ret
        proc = current->cptr;
ffffffffc0204666:	0009b683          	ld	a3,0(s3)
ffffffffc020466a:	7ae0                	ld	s0,240(a3)
        for (; proc != NULL; proc = proc->optr)
ffffffffc020466c:	d46d                	beqz	s0,ffffffffc0204656 <do_wait.part.0+0x28>
            if (proc->state == PROC_ZOMBIE)
ffffffffc020466e:	470d                	li	a4,3
ffffffffc0204670:	a021                	j	ffffffffc0204678 <do_wait.part.0+0x4a>
        for (; proc != NULL; proc = proc->optr)
ffffffffc0204672:	10043403          	ld	s0,256(s0)
ffffffffc0204676:	cc71                	beqz	s0,ffffffffc0204752 <do_wait.part.0+0x124>
            if (proc->state == PROC_ZOMBIE)
ffffffffc0204678:	401c                	lw	a5,0(s0)
ffffffffc020467a:	fee79ce3          	bne	a5,a4,ffffffffc0204672 <do_wait.part.0+0x44>
    if (proc == idleproc || proc == initproc)
ffffffffc020467e:	00097797          	auipc	a5,0x97
ffffffffc0204682:	c927b783          	ld	a5,-878(a5) # ffffffffc029b310 <idleproc>
ffffffffc0204686:	14878c63          	beq	a5,s0,ffffffffc02047de <do_wait.part.0+0x1b0>
ffffffffc020468a:	00097797          	auipc	a5,0x97
ffffffffc020468e:	c7e7b783          	ld	a5,-898(a5) # ffffffffc029b308 <initproc>
ffffffffc0204692:	14f40663          	beq	s0,a5,ffffffffc02047de <do_wait.part.0+0x1b0>
    if (code_store != NULL)
ffffffffc0204696:	00090663          	beqz	s2,ffffffffc02046a2 <do_wait.part.0+0x74>
        *code_store = proc->exit_code;
ffffffffc020469a:	0e842783          	lw	a5,232(s0)
ffffffffc020469e:	00f92023          	sw	a5,0(s2)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02046a2:	100027f3          	csrr	a5,sstatus
ffffffffc02046a6:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02046a8:	4601                	li	a2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02046aa:	10079463          	bnez	a5,ffffffffc02047b2 <do_wait.part.0+0x184>
    __list_del(listelm->prev, listelm->next);
ffffffffc02046ae:	6c74                	ld	a3,216(s0)
ffffffffc02046b0:	7078                	ld	a4,224(s0)
    if (proc->optr != NULL)
ffffffffc02046b2:	10043783          	ld	a5,256(s0)
    prev->next = next;
ffffffffc02046b6:	e698                	sd	a4,8(a3)
    next->prev = prev;
ffffffffc02046b8:	e314                	sd	a3,0(a4)
    __list_del(listelm->prev, listelm->next);
ffffffffc02046ba:	6474                	ld	a3,200(s0)
ffffffffc02046bc:	6878                	ld	a4,208(s0)
    prev->next = next;
ffffffffc02046be:	e698                	sd	a4,8(a3)
    next->prev = prev;
ffffffffc02046c0:	e314                	sd	a3,0(a4)
ffffffffc02046c2:	c399                	beqz	a5,ffffffffc02046c8 <do_wait.part.0+0x9a>
        proc->optr->yptr = proc->yptr;
ffffffffc02046c4:	7c78                	ld	a4,248(s0)
ffffffffc02046c6:	fff8                	sd	a4,248(a5)
    if (proc->yptr != NULL)
ffffffffc02046c8:	7c78                	ld	a4,248(s0)
ffffffffc02046ca:	c36d                	beqz	a4,ffffffffc02047ac <do_wait.part.0+0x17e>
        proc->yptr->optr = proc->optr;
ffffffffc02046cc:	10f73023          	sd	a5,256(a4)
    nr_process--;
ffffffffc02046d0:	00097717          	auipc	a4,0x97
ffffffffc02046d4:	c2870713          	addi	a4,a4,-984 # ffffffffc029b2f8 <nr_process>
ffffffffc02046d8:	431c                	lw	a5,0(a4)
ffffffffc02046da:	37fd                	addiw	a5,a5,-1
ffffffffc02046dc:	c31c                	sw	a5,0(a4)
    if (flag)
ffffffffc02046de:	e661                	bnez	a2,ffffffffc02047a6 <do_wait.part.0+0x178>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc02046e0:	6814                	ld	a3,16(s0)
    return pa2page(PADDR(kva));
ffffffffc02046e2:	c02007b7          	lui	a5,0xc0200
ffffffffc02046e6:	0ef6e063          	bltu	a3,a5,ffffffffc02047c6 <do_wait.part.0+0x198>
ffffffffc02046ea:	00097797          	auipc	a5,0x97
ffffffffc02046ee:	bf67b783          	ld	a5,-1034(a5) # ffffffffc029b2e0 <va_pa_offset>
ffffffffc02046f2:	8e9d                	sub	a3,a3,a5
    if (PPN(pa) >= npage)
ffffffffc02046f4:	82b1                	srli	a3,a3,0xc
ffffffffc02046f6:	00097797          	auipc	a5,0x97
ffffffffc02046fa:	bf27b783          	ld	a5,-1038(a5) # ffffffffc029b2e8 <npage>
ffffffffc02046fe:	0ef6fc63          	bgeu	a3,a5,ffffffffc02047f6 <do_wait.part.0+0x1c8>
    return &pages[PPN(pa) - nbase];
ffffffffc0204702:	00003797          	auipc	a5,0x3
ffffffffc0204706:	40e7b783          	ld	a5,1038(a5) # ffffffffc0207b10 <nbase>
ffffffffc020470a:	8e9d                	sub	a3,a3,a5
ffffffffc020470c:	069a                	slli	a3,a3,0x6
ffffffffc020470e:	00097517          	auipc	a0,0x97
ffffffffc0204712:	be253503          	ld	a0,-1054(a0) # ffffffffc029b2f0 <pages>
ffffffffc0204716:	9536                	add	a0,a0,a3
ffffffffc0204718:	4589                	li	a1,2
ffffffffc020471a:	fb8fd0ef          	jal	ffffffffc0201ed2 <free_pages>
    kfree(proc);
ffffffffc020471e:	8522                	mv	a0,s0
ffffffffc0204720:	d2efd0ef          	jal	ffffffffc0201c4e <kfree>
}
ffffffffc0204724:	70a2                	ld	ra,40(sp)
ffffffffc0204726:	7402                	ld	s0,32(sp)
ffffffffc0204728:	64e2                	ld	s1,24(sp)
ffffffffc020472a:	6942                	ld	s2,16(sp)
ffffffffc020472c:	69a2                	ld	s3,8(sp)
    return 0;
ffffffffc020472e:	4501                	li	a0,0
}
ffffffffc0204730:	6145                	addi	sp,sp,48
ffffffffc0204732:	8082                	ret
        if (proc != NULL && proc->parent == current)
ffffffffc0204734:	00097997          	auipc	s3,0x97
ffffffffc0204738:	bcc98993          	addi	s3,s3,-1076 # ffffffffc029b300 <current>
ffffffffc020473c:	0009b683          	ld	a3,0(s3)
ffffffffc0204740:	f4843783          	ld	a5,-184(s0)
ffffffffc0204744:	f0d799e3          	bne	a5,a3,ffffffffc0204656 <do_wait.part.0+0x28>
            if (proc->state == PROC_ZOMBIE)
ffffffffc0204748:	f2842703          	lw	a4,-216(s0)
ffffffffc020474c:	478d                	li	a5,3
ffffffffc020474e:	06f70663          	beq	a4,a5,ffffffffc02047ba <do_wait.part.0+0x18c>
        current->wait_state = WT_CHILD;
ffffffffc0204752:	800007b7          	lui	a5,0x80000
ffffffffc0204756:	0785                	addi	a5,a5,1 # ffffffff80000001 <_binary_obj___user_exit_out_size+0xffffffff7fff5ec9>
        current->state = PROC_SLEEPING;
ffffffffc0204758:	4705                	li	a4,1
        current->wait_state = WT_CHILD;
ffffffffc020475a:	0ef6a623          	sw	a5,236(a3)
        current->state = PROC_SLEEPING;
ffffffffc020475e:	c298                	sw	a4,0(a3)
        schedule();
ffffffffc0204760:	417000ef          	jal	ffffffffc0205376 <schedule>
        if (current->flags & PF_EXITING)
ffffffffc0204764:	0009b783          	ld	a5,0(s3)
ffffffffc0204768:	0b07a783          	lw	a5,176(a5)
ffffffffc020476c:	8b85                	andi	a5,a5,1
ffffffffc020476e:	eba9                	bnez	a5,ffffffffc02047c0 <do_wait.part.0+0x192>
    if (0 < pid && pid < MAX_PID)
ffffffffc0204770:	0004851b          	sext.w	a0,s1
    if (pid != 0)
ffffffffc0204774:	ee0489e3          	beqz	s1,ffffffffc0204666 <do_wait.part.0+0x38>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0204778:	45a9                	li	a1,10
ffffffffc020477a:	5d1000ef          	jal	ffffffffc020554a <hash32>
ffffffffc020477e:	02051793          	slli	a5,a0,0x20
ffffffffc0204782:	01c7d513          	srli	a0,a5,0x1c
ffffffffc0204786:	00093797          	auipc	a5,0x93
ffffffffc020478a:	b0278793          	addi	a5,a5,-1278 # ffffffffc0297288 <hash_list>
ffffffffc020478e:	953e                	add	a0,a0,a5
ffffffffc0204790:	842a                	mv	s0,a0
        while ((le = list_next(le)) != list)
ffffffffc0204792:	a029                	j	ffffffffc020479c <do_wait.part.0+0x16e>
            if (proc->pid == pid)
ffffffffc0204794:	f2c42783          	lw	a5,-212(s0)
ffffffffc0204798:	f8978ee3          	beq	a5,s1,ffffffffc0204734 <do_wait.part.0+0x106>
    return listelm->next;
ffffffffc020479c:	6400                	ld	s0,8(s0)
        while ((le = list_next(le)) != list)
ffffffffc020479e:	fe851be3          	bne	a0,s0,ffffffffc0204794 <do_wait.part.0+0x166>
    return -E_BAD_PROC;
ffffffffc02047a2:	5579                	li	a0,-2
ffffffffc02047a4:	bd55                	j	ffffffffc0204658 <do_wait.part.0+0x2a>
        intr_enable();
ffffffffc02047a6:	980fc0ef          	jal	ffffffffc0200926 <intr_enable>
ffffffffc02047aa:	bf1d                	j	ffffffffc02046e0 <do_wait.part.0+0xb2>
        proc->parent->cptr = proc->optr;
ffffffffc02047ac:	7018                	ld	a4,32(s0)
ffffffffc02047ae:	fb7c                	sd	a5,240(a4)
ffffffffc02047b0:	b705                	j	ffffffffc02046d0 <do_wait.part.0+0xa2>
        intr_disable();
ffffffffc02047b2:	97afc0ef          	jal	ffffffffc020092c <intr_disable>
        return 1;
ffffffffc02047b6:	4605                	li	a2,1
ffffffffc02047b8:	bddd                	j	ffffffffc02046ae <do_wait.part.0+0x80>
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc02047ba:	f2840413          	addi	s0,s0,-216
ffffffffc02047be:	b5c1                	j	ffffffffc020467e <do_wait.part.0+0x50>
            do_exit(-E_KILLED);
ffffffffc02047c0:	555d                	li	a0,-9
ffffffffc02047c2:	d0dff0ef          	jal	ffffffffc02044ce <do_exit>
    return pa2page(PADDR(kva));
ffffffffc02047c6:	00002617          	auipc	a2,0x2
ffffffffc02047ca:	07260613          	addi	a2,a2,114 # ffffffffc0206838 <etext+0xe08>
ffffffffc02047ce:	07700593          	li	a1,119
ffffffffc02047d2:	00002517          	auipc	a0,0x2
ffffffffc02047d6:	fe650513          	addi	a0,a0,-26 # ffffffffc02067b8 <etext+0xd88>
ffffffffc02047da:	c61fb0ef          	jal	ffffffffc020043a <__panic>
        panic("wait idleproc or initproc.\n");
ffffffffc02047de:	00003617          	auipc	a2,0x3
ffffffffc02047e2:	afa60613          	addi	a2,a2,-1286 # ffffffffc02072d8 <etext+0x18a8>
ffffffffc02047e6:	1ac00593          	li	a1,428
ffffffffc02047ea:	00003517          	auipc	a0,0x3
ffffffffc02047ee:	a9650513          	addi	a0,a0,-1386 # ffffffffc0207280 <etext+0x1850>
ffffffffc02047f2:	c49fb0ef          	jal	ffffffffc020043a <__panic>
        panic("pa2page called with invalid pa");
ffffffffc02047f6:	00002617          	auipc	a2,0x2
ffffffffc02047fa:	06a60613          	addi	a2,a2,106 # ffffffffc0206860 <etext+0xe30>
ffffffffc02047fe:	06900593          	li	a1,105
ffffffffc0204802:	00002517          	auipc	a0,0x2
ffffffffc0204806:	fb650513          	addi	a0,a0,-74 # ffffffffc02067b8 <etext+0xd88>
ffffffffc020480a:	c31fb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc020480e <do_wait>:
{
ffffffffc020480e:	1101                	addi	sp,sp,-32
ffffffffc0204810:	e822                	sd	s0,16(sp)
ffffffffc0204812:	e426                	sd	s1,8(sp)
    struct mm_struct *mm = current->mm;
ffffffffc0204814:	00097797          	auipc	a5,0x97
ffffffffc0204818:	aec7b783          	ld	a5,-1300(a5) # ffffffffc029b300 <current>
{
ffffffffc020481c:	ec06                	sd	ra,24(sp)
    struct mm_struct *mm = current->mm;
ffffffffc020481e:	779c                	ld	a5,40(a5)
{
ffffffffc0204820:	842e                	mv	s0,a1
ffffffffc0204822:	84aa                	mv	s1,a0
    if (code_store != NULL)
ffffffffc0204824:	c599                	beqz	a1,ffffffffc0204832 <do_wait+0x24>
        if (!user_mem_check(mm, (uintptr_t)code_store, sizeof(int), 1))
ffffffffc0204826:	4685                	li	a3,1
ffffffffc0204828:	4611                	li	a2,4
ffffffffc020482a:	853e                	mv	a0,a5
ffffffffc020482c:	e9cff0ef          	jal	ffffffffc0203ec8 <user_mem_check>
ffffffffc0204830:	c909                	beqz	a0,ffffffffc0204842 <do_wait+0x34>
ffffffffc0204832:	85a2                	mv	a1,s0
}
ffffffffc0204834:	6442                	ld	s0,16(sp)
ffffffffc0204836:	60e2                	ld	ra,24(sp)
ffffffffc0204838:	8526                	mv	a0,s1
ffffffffc020483a:	64a2                	ld	s1,8(sp)
ffffffffc020483c:	6105                	addi	sp,sp,32
ffffffffc020483e:	df1ff06f          	j	ffffffffc020462e <do_wait.part.0>
ffffffffc0204842:	60e2                	ld	ra,24(sp)
ffffffffc0204844:	6442                	ld	s0,16(sp)
ffffffffc0204846:	64a2                	ld	s1,8(sp)
ffffffffc0204848:	5575                	li	a0,-3
ffffffffc020484a:	6105                	addi	sp,sp,32
ffffffffc020484c:	8082                	ret

ffffffffc020484e <init_main>:
#endif
    panic("user_main execve failed.\n");
}

static int init_main(void *arg)
{
ffffffffc020484e:	1141                	addi	sp,sp,-16
ffffffffc0204850:	e406                	sd	ra,8(sp)
ffffffffc0204852:	e022                	sd	s0,0(sp)
    size_t nr_free_pages_store = nr_free_pages();
ffffffffc0204854:	ebefd0ef          	jal	ffffffffc0201f12 <nr_free_pages>
    size_t kernel_allocated_store = kallocated();
ffffffffc0204858:	b48fd0ef          	jal	ffffffffc0201ba0 <kallocated>
ffffffffc020485c:	842a                	mv	s0,a0

    int pid = kernel_thread(user_main, NULL, 0);
ffffffffc020485e:	4601                	li	a2,0
ffffffffc0204860:	4581                	li	a1,0
ffffffffc0204862:	00000517          	auipc	a0,0x0
ffffffffc0204866:	6c250513          	addi	a0,a0,1730 # ffffffffc0204f24 <user_main>
ffffffffc020486a:	c17ff0ef          	jal	ffffffffc0204480 <kernel_thread>
    if (pid <= 0)
ffffffffc020486e:	00a04563          	bgtz	a0,ffffffffc0204878 <init_main+0x2a>
ffffffffc0204872:	a041                	j	ffffffffc02048f2 <init_main+0xa4>
        panic("create user_main failed.\n");
    }

    while (do_wait(0, NULL) == 0)
    {
        schedule();
ffffffffc0204874:	303000ef          	jal	ffffffffc0205376 <schedule>
    if (code_store != NULL)
ffffffffc0204878:	4581                	li	a1,0
ffffffffc020487a:	4501                	li	a0,0
ffffffffc020487c:	db3ff0ef          	jal	ffffffffc020462e <do_wait.part.0>
    while (do_wait(0, NULL) == 0)
ffffffffc0204880:	d975                	beqz	a0,ffffffffc0204874 <init_main+0x26>
    }

    cprintf("all user-mode processes have quit.\n");
ffffffffc0204882:	00003517          	auipc	a0,0x3
ffffffffc0204886:	a9650513          	addi	a0,a0,-1386 # ffffffffc0207318 <etext+0x18e8>
ffffffffc020488a:	90bfb0ef          	jal	ffffffffc0200194 <cprintf>
    assert(initproc->cptr == NULL && initproc->yptr == NULL && initproc->optr == NULL);
ffffffffc020488e:	00097797          	auipc	a5,0x97
ffffffffc0204892:	a7a7b783          	ld	a5,-1414(a5) # ffffffffc029b308 <initproc>
ffffffffc0204896:	7bf8                	ld	a4,240(a5)
ffffffffc0204898:	c30d                	beqz	a4,ffffffffc02048ba <init_main+0x6c>
ffffffffc020489a:	00003697          	auipc	a3,0x3
ffffffffc020489e:	aa668693          	addi	a3,a3,-1370 # ffffffffc0207340 <etext+0x1910>
ffffffffc02048a2:	00002617          	auipc	a2,0x2
ffffffffc02048a6:	b3e60613          	addi	a2,a2,-1218 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02048aa:	37900593          	li	a1,889
ffffffffc02048ae:	00003517          	auipc	a0,0x3
ffffffffc02048b2:	9d250513          	addi	a0,a0,-1582 # ffffffffc0207280 <etext+0x1850>
ffffffffc02048b6:	b85fb0ef          	jal	ffffffffc020043a <__panic>
ffffffffc02048ba:	7ff8                	ld	a4,248(a5)
ffffffffc02048bc:	ff79                	bnez	a4,ffffffffc020489a <init_main+0x4c>
ffffffffc02048be:	1007b703          	ld	a4,256(a5)
ffffffffc02048c2:	ff61                	bnez	a4,ffffffffc020489a <init_main+0x4c>
    assert(nr_process == 2);
ffffffffc02048c4:	00097697          	auipc	a3,0x97
ffffffffc02048c8:	a346a683          	lw	a3,-1484(a3) # ffffffffc029b2f8 <nr_process>
ffffffffc02048cc:	4709                	li	a4,2
ffffffffc02048ce:	02e68e63          	beq	a3,a4,ffffffffc020490a <init_main+0xbc>
ffffffffc02048d2:	00003697          	auipc	a3,0x3
ffffffffc02048d6:	abe68693          	addi	a3,a3,-1346 # ffffffffc0207390 <etext+0x1960>
ffffffffc02048da:	00002617          	auipc	a2,0x2
ffffffffc02048de:	b0660613          	addi	a2,a2,-1274 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02048e2:	37a00593          	li	a1,890
ffffffffc02048e6:	00003517          	auipc	a0,0x3
ffffffffc02048ea:	99a50513          	addi	a0,a0,-1638 # ffffffffc0207280 <etext+0x1850>
ffffffffc02048ee:	b4dfb0ef          	jal	ffffffffc020043a <__panic>
        panic("create user_main failed.\n");
ffffffffc02048f2:	00003617          	auipc	a2,0x3
ffffffffc02048f6:	a0660613          	addi	a2,a2,-1530 # ffffffffc02072f8 <etext+0x18c8>
ffffffffc02048fa:	37000593          	li	a1,880
ffffffffc02048fe:	00003517          	auipc	a0,0x3
ffffffffc0204902:	98250513          	addi	a0,a0,-1662 # ffffffffc0207280 <etext+0x1850>
ffffffffc0204906:	b35fb0ef          	jal	ffffffffc020043a <__panic>
ffffffffc020490a:	00097717          	auipc	a4,0x97
ffffffffc020490e:	97e70713          	addi	a4,a4,-1666 # ffffffffc029b288 <proc_list>
    assert(list_next(&proc_list) == &(initproc->list_link));
ffffffffc0204912:	6714                	ld	a3,8(a4)
ffffffffc0204914:	0c878793          	addi	a5,a5,200
ffffffffc0204918:	02d78263          	beq	a5,a3,ffffffffc020493c <init_main+0xee>
ffffffffc020491c:	00003697          	auipc	a3,0x3
ffffffffc0204920:	a8468693          	addi	a3,a3,-1404 # ffffffffc02073a0 <etext+0x1970>
ffffffffc0204924:	00002617          	auipc	a2,0x2
ffffffffc0204928:	abc60613          	addi	a2,a2,-1348 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020492c:	37b00593          	li	a1,891
ffffffffc0204930:	00003517          	auipc	a0,0x3
ffffffffc0204934:	95050513          	addi	a0,a0,-1712 # ffffffffc0207280 <etext+0x1850>
ffffffffc0204938:	b03fb0ef          	jal	ffffffffc020043a <__panic>
    assert(list_prev(&proc_list) == &(initproc->list_link));
ffffffffc020493c:	6318                	ld	a4,0(a4)
ffffffffc020493e:	02e78263          	beq	a5,a4,ffffffffc0204962 <init_main+0x114>
ffffffffc0204942:	00003697          	auipc	a3,0x3
ffffffffc0204946:	a8e68693          	addi	a3,a3,-1394 # ffffffffc02073d0 <etext+0x19a0>
ffffffffc020494a:	00002617          	auipc	a2,0x2
ffffffffc020494e:	a9660613          	addi	a2,a2,-1386 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0204952:	37c00593          	li	a1,892
ffffffffc0204956:	00003517          	auipc	a0,0x3
ffffffffc020495a:	92a50513          	addi	a0,a0,-1750 # ffffffffc0207280 <etext+0x1850>
ffffffffc020495e:	addfb0ef          	jal	ffffffffc020043a <__panic>
    assert(kernel_allocated_store == kallocated());
ffffffffc0204962:	a3efd0ef          	jal	ffffffffc0201ba0 <kallocated>
ffffffffc0204966:	02850263          	beq	a0,s0,ffffffffc020498a <init_main+0x13c>
ffffffffc020496a:	00003697          	auipc	a3,0x3
ffffffffc020496e:	a9668693          	addi	a3,a3,-1386 # ffffffffc0207400 <etext+0x19d0>
ffffffffc0204972:	00002617          	auipc	a2,0x2
ffffffffc0204976:	a6e60613          	addi	a2,a2,-1426 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020497a:	37d00593          	li	a1,893
ffffffffc020497e:	00003517          	auipc	a0,0x3
ffffffffc0204982:	90250513          	addi	a0,a0,-1790 # ffffffffc0207280 <etext+0x1850>
ffffffffc0204986:	ab5fb0ef          	jal	ffffffffc020043a <__panic>
    (void)nr_free_pages_store;
    cprintf("init check memory pass.\n");
ffffffffc020498a:	00003517          	auipc	a0,0x3
ffffffffc020498e:	a9e50513          	addi	a0,a0,-1378 # ffffffffc0207428 <etext+0x19f8>
ffffffffc0204992:	803fb0ef          	jal	ffffffffc0200194 <cprintf>
	SBI_CALL_0(SBI_SHUTDOWN);
ffffffffc0204996:	4501                	li	a0,0
ffffffffc0204998:	4581                	li	a1,0
ffffffffc020499a:	4601                	li	a2,0
ffffffffc020499c:	48a1                	li	a7,8
ffffffffc020499e:	00000073          	ecall
    // initproc cannot return through kernel_thread_entry, which calls do_exit.
    sbi_shutdown();
    panic("initproc shutdown failed.\n");
ffffffffc02049a2:	00003617          	auipc	a2,0x3
ffffffffc02049a6:	aa660613          	addi	a2,a2,-1370 # ffffffffc0207448 <etext+0x1a18>
ffffffffc02049aa:	38200593          	li	a1,898
ffffffffc02049ae:	00003517          	auipc	a0,0x3
ffffffffc02049b2:	8d250513          	addi	a0,a0,-1838 # ffffffffc0207280 <etext+0x1850>
ffffffffc02049b6:	a85fb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc02049ba <do_execve>:
{
ffffffffc02049ba:	7131                	addi	sp,sp,-192
ffffffffc02049bc:	e556                	sd	s5,136(sp)
    struct mm_struct *mm = current->mm;
ffffffffc02049be:	00097a97          	auipc	s5,0x97
ffffffffc02049c2:	942a8a93          	addi	s5,s5,-1726 # ffffffffc029b300 <current>
ffffffffc02049c6:	000ab783          	ld	a5,0(s5)
{
ffffffffc02049ca:	f526                	sd	s1,168(sp)
ffffffffc02049cc:	f14a                	sd	s2,160(sp)
ffffffffc02049ce:	fd06                	sd	ra,184(sp)
ffffffffc02049d0:	f922                	sd	s0,176(sp)
ffffffffc02049d2:	e952                	sd	s4,144(sp)
ffffffffc02049d4:	e436                	sd	a3,8(sp)
    struct mm_struct *mm = current->mm;
ffffffffc02049d6:	7784                	ld	s1,40(a5)
{
ffffffffc02049d8:	8932                	mv	s2,a2
    if (len != 0 && !user_mem_check(mm, (uintptr_t)name, len, 0))
ffffffffc02049da:	10058b63          	beqz	a1,ffffffffc0204af0 <do_execve+0x136>
ffffffffc02049de:	842e                	mv	s0,a1
ffffffffc02049e0:	8a2a                	mv	s4,a0
ffffffffc02049e2:	862e                	mv	a2,a1
ffffffffc02049e4:	4681                	li	a3,0
ffffffffc02049e6:	85aa                	mv	a1,a0
ffffffffc02049e8:	8526                	mv	a0,s1
ffffffffc02049ea:	cdeff0ef          	jal	ffffffffc0203ec8 <user_mem_check>
ffffffffc02049ee:	2c050e63          	beqz	a0,ffffffffc0204cca <do_execve+0x310>
    memset(local_name, 0, sizeof(local_name));
ffffffffc02049f2:	0088                	addi	a0,sp,64
ffffffffc02049f4:	4641                	li	a2,16
ffffffffc02049f6:	4581                	li	a1,0
ffffffffc02049f8:	ed4e                	sd	s3,152(sp)
ffffffffc02049fa:	e15a                	sd	s6,128(sp)
ffffffffc02049fc:	fcde                	sd	s7,120(sp)
ffffffffc02049fe:	f8e2                	sd	s8,112(sp)
ffffffffc0204a00:	f4e6                	sd	s9,104(sp)
ffffffffc0204a02:	f0ea                	sd	s10,96(sp)
ffffffffc0204a04:	ecee                	sd	s11,88(sp)
ffffffffc0204a06:	e02a                	sd	a0,0(sp)
ffffffffc0204a08:	7ff000ef          	jal	ffffffffc0205a06 <memset>
    if (len > PROC_NAME_LEN)
ffffffffc0204a0c:	47bd                	li	a5,15
ffffffffc0204a0e:	8622                	mv	a2,s0
ffffffffc0204a10:	0087f363          	bgeu	a5,s0,ffffffffc0204a16 <do_execve+0x5c>
ffffffffc0204a14:	463d                	li	a2,15
        memcpy(local_name, name, len);
ffffffffc0204a16:	6502                	ld	a0,0(sp)
ffffffffc0204a18:	85d2                	mv	a1,s4
ffffffffc0204a1a:	7ff000ef          	jal	ffffffffc0205a18 <memcpy>
    if (mm != NULL)
ffffffffc0204a1e:	0e048763          	beqz	s1,ffffffffc0204b0c <do_execve+0x152>
        lsatp(boot_pgdir_pa);
ffffffffc0204a22:	00097417          	auipc	s0,0x97
ffffffffc0204a26:	8ae40413          	addi	s0,s0,-1874 # ffffffffc029b2d0 <boot_pgdir_pa>
ffffffffc0204a2a:	601c                	ld	a5,0(s0)
ffffffffc0204a2c:	577d                	li	a4,-1
ffffffffc0204a2e:	177e                	slli	a4,a4,0x3f
ffffffffc0204a30:	83b1                	srli	a5,a5,0xc
ffffffffc0204a32:	8fd9                	or	a5,a5,a4
ffffffffc0204a34:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc0204a38:	12000073          	sfence.vma
ffffffffc0204a3c:	589c                	lw	a5,48(s1)
ffffffffc0204a3e:	fff7871b          	addiw	a4,a5,-1
ffffffffc0204a42:	d898                	sw	a4,48(s1)
        if (mm_count_dec(mm) == 0)
ffffffffc0204a44:	24070d63          	beqz	a4,ffffffffc0204c9e <do_execve+0x2e4>
        current->mm = NULL;
ffffffffc0204a48:	000ab783          	ld	a5,0(s5)
        current->pgdir = boot_pgdir_pa;
ffffffffc0204a4c:	6018                	ld	a4,0(s0)
        current->mm = NULL;
ffffffffc0204a4e:	0207b423          	sd	zero,40(a5)
        current->pgdir = boot_pgdir_pa;
ffffffffc0204a52:	f7d8                	sd	a4,168(a5)
    if (binary == NULL || size < sizeof(struct elfhdr))
ffffffffc0204a54:	36090663          	beqz	s2,ffffffffc0204dc0 <do_execve+0x406>
ffffffffc0204a58:	6722                	ld	a4,8(sp)
ffffffffc0204a5a:	03f00793          	li	a5,63
ffffffffc0204a5e:	36e7f163          	bgeu	a5,a4,ffffffffc0204dc0 <do_execve+0x406>
    if ((mm = mm_create()) == NULL)
ffffffffc0204a62:	dddfe0ef          	jal	ffffffffc020383e <mm_create>
ffffffffc0204a66:	842a                	mv	s0,a0
ffffffffc0204a68:	24050b63          	beqz	a0,ffffffffc0204cbe <do_execve+0x304>
    if ((page = alloc_page()) == NULL)
ffffffffc0204a6c:	4505                	li	a0,1
ffffffffc0204a6e:	c26fd0ef          	jal	ffffffffc0201e94 <alloc_pages>
ffffffffc0204a72:	44050763          	beqz	a0,ffffffffc0204ec0 <do_execve+0x506>
    return page - pages + nbase;
ffffffffc0204a76:	00097d17          	auipc	s10,0x97
ffffffffc0204a7a:	87ad0d13          	addi	s10,s10,-1926 # ffffffffc029b2f0 <pages>
ffffffffc0204a7e:	000d3783          	ld	a5,0(s10)
ffffffffc0204a82:	00003c17          	auipc	s8,0x3
ffffffffc0204a86:	08ec3c03          	ld	s8,142(s8) # ffffffffc0207b10 <nbase>
    return KADDR(page2pa(page));
ffffffffc0204a8a:	00097c97          	auipc	s9,0x97
ffffffffc0204a8e:	85ec8c93          	addi	s9,s9,-1954 # ffffffffc029b2e8 <npage>
    return page - pages + nbase;
ffffffffc0204a92:	40f506b3          	sub	a3,a0,a5
ffffffffc0204a96:	8699                	srai	a3,a3,0x6
ffffffffc0204a98:	96e2                	add	a3,a3,s8
    return KADDR(page2pa(page));
ffffffffc0204a9a:	000cb703          	ld	a4,0(s9)
ffffffffc0204a9e:	00c69793          	slli	a5,a3,0xc
ffffffffc0204aa2:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0204aa4:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204aa6:	42e7fa63          	bgeu	a5,a4,ffffffffc0204eda <do_execve+0x520>
ffffffffc0204aaa:	00097b97          	auipc	s7,0x97
ffffffffc0204aae:	836b8b93          	addi	s7,s7,-1994 # ffffffffc029b2e0 <va_pa_offset>
ffffffffc0204ab2:	000bb783          	ld	a5,0(s7)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc0204ab6:	6605                	lui	a2,0x1
ffffffffc0204ab8:	00097597          	auipc	a1,0x97
ffffffffc0204abc:	8205b583          	ld	a1,-2016(a1) # ffffffffc029b2d8 <boot_pgdir_va>
ffffffffc0204ac0:	00f684b3          	add	s1,a3,a5
ffffffffc0204ac4:	8526                	mv	a0,s1
ffffffffc0204ac6:	753000ef          	jal	ffffffffc0205a18 <memcpy>
    if (elf->e_magic != ELF_MAGIC)
ffffffffc0204aca:	00092703          	lw	a4,0(s2)
ffffffffc0204ace:	464c47b7          	lui	a5,0x464c4
    mm->pgdir = pgdir;
ffffffffc0204ad2:	ec04                	sd	s1,24(s0)
    if (elf->e_magic != ELF_MAGIC)
ffffffffc0204ad4:	57f78793          	addi	a5,a5,1407 # 464c457f <_binary_obj___user_exit_out_size+0x464ba447>
ffffffffc0204ad8:	04f70a63          	beq	a4,a5,ffffffffc0204b2c <do_execve+0x172>
        ret = -E_INVAL_ELF;
ffffffffc0204adc:	54e1                	li	s1,-8
    put_pgdir(mm);
ffffffffc0204ade:	8522                	mv	a0,s0
ffffffffc0204ae0:	d20ff0ef          	jal	ffffffffc0204000 <put_pgdir>
    mm_destroy(mm);
ffffffffc0204ae4:	8522                	mv	a0,s0
ffffffffc0204ae6:	e99fe0ef          	jal	ffffffffc020397e <mm_destroy>
    do_exit(ret);
ffffffffc0204aea:	8526                	mv	a0,s1
ffffffffc0204aec:	9e3ff0ef          	jal	ffffffffc02044ce <do_exit>
    memset(local_name, 0, sizeof(local_name));
ffffffffc0204af0:	0088                	addi	a0,sp,64
ffffffffc0204af2:	4641                	li	a2,16
ffffffffc0204af4:	ed4e                	sd	s3,152(sp)
ffffffffc0204af6:	e15a                	sd	s6,128(sp)
ffffffffc0204af8:	fcde                	sd	s7,120(sp)
ffffffffc0204afa:	f8e2                	sd	s8,112(sp)
ffffffffc0204afc:	f4e6                	sd	s9,104(sp)
ffffffffc0204afe:	f0ea                	sd	s10,96(sp)
ffffffffc0204b00:	ecee                	sd	s11,88(sp)
ffffffffc0204b02:	e02a                	sd	a0,0(sp)
ffffffffc0204b04:	703000ef          	jal	ffffffffc0205a06 <memset>
    if (mm != NULL)
ffffffffc0204b08:	f0049de3          	bnez	s1,ffffffffc0204a22 <do_execve+0x68>
    if (current->mm != NULL)
ffffffffc0204b0c:	000ab783          	ld	a5,0(s5)
ffffffffc0204b10:	779c                	ld	a5,40(a5)
ffffffffc0204b12:	d3a9                	beqz	a5,ffffffffc0204a54 <do_execve+0x9a>
        panic("load_icode: current->mm must be empty.\n");
ffffffffc0204b14:	00003617          	auipc	a2,0x3
ffffffffc0204b18:	95460613          	addi	a2,a2,-1708 # ffffffffc0207468 <etext+0x1a38>
ffffffffc0204b1c:	1c200593          	li	a1,450
ffffffffc0204b20:	00002517          	auipc	a0,0x2
ffffffffc0204b24:	76050513          	addi	a0,a0,1888 # ffffffffc0207280 <etext+0x1850>
ffffffffc0204b28:	913fb0ef          	jal	ffffffffc020043a <__panic>
    if (elf->e_phoff > size ||
ffffffffc0204b2c:	02093a03          	ld	s4,32(s2)
ffffffffc0204b30:	67a2                	ld	a5,8(sp)
ffffffffc0204b32:	fb47e5e3          	bltu	a5,s4,ffffffffc0204adc <do_execve+0x122>
        (size - elf->e_phoff) / sizeof(struct proghdr) < elf->e_phnum)
ffffffffc0204b36:	03800713          	li	a4,56
ffffffffc0204b3a:	414787b3          	sub	a5,a5,s4
ffffffffc0204b3e:	02e7d7b3          	divu	a5,a5,a4
ffffffffc0204b42:	03895703          	lhu	a4,56(s2)
    if (elf->e_phoff > size ||
ffffffffc0204b46:	f8e7ebe3          	bltu	a5,a4,ffffffffc0204adc <do_execve+0x122>
    struct proghdr *ph_end = ph + elf->e_phnum;
ffffffffc0204b4a:	00371793          	slli	a5,a4,0x3
ffffffffc0204b4e:	8f99                	sub	a5,a5,a4
    struct proghdr *ph = (struct proghdr *)(binary + elf->e_phoff);
ffffffffc0204b50:	9a4a                	add	s4,s4,s2
    struct proghdr *ph_end = ph + elf->e_phnum;
ffffffffc0204b52:	078e                	slli	a5,a5,0x3
ffffffffc0204b54:	97d2                	add	a5,a5,s4
ffffffffc0204b56:	fc3e                	sd	a5,56(sp)
    struct Page *page = NULL;
ffffffffc0204b58:	4b01                	li	s6,0
    for (; ph < ph_end; ph++)
ffffffffc0204b5a:	00fa6863          	bltu	s4,a5,ffffffffc0204b6a <do_execve+0x1b0>
ffffffffc0204b5e:	a4ad                	j	ffffffffc0204dc8 <do_execve+0x40e>
ffffffffc0204b60:	77e2                	ld	a5,56(sp)
ffffffffc0204b62:	038a0a13          	addi	s4,s4,56
ffffffffc0204b66:	26fa7163          	bgeu	s4,a5,ffffffffc0204dc8 <do_execve+0x40e>
        if (ph->p_type != ELF_PT_LOAD)
ffffffffc0204b6a:	000a2703          	lw	a4,0(s4)
ffffffffc0204b6e:	4785                	li	a5,1
ffffffffc0204b70:	fef718e3          	bne	a4,a5,ffffffffc0204b60 <do_execve+0x1a6>
        if (ph->p_filesz > ph->p_memsz || ph->p_va + ph->p_memsz < ph->p_va)
ffffffffc0204b74:	020a3683          	ld	a3,32(s4)
ffffffffc0204b78:	028a3603          	ld	a2,40(s4)
ffffffffc0204b7c:	24d66463          	bltu	a2,a3,ffffffffc0204dc4 <do_execve+0x40a>
ffffffffc0204b80:	010a3583          	ld	a1,16(s4)
ffffffffc0204b84:	00b60733          	add	a4,a2,a1
ffffffffc0204b88:	22b76e63          	bltu	a4,a1,ffffffffc0204dc4 <do_execve+0x40a>
        if (ph->p_offset > size || size - ph->p_offset < ph->p_filesz)
ffffffffc0204b8c:	008a3703          	ld	a4,8(s4)
ffffffffc0204b90:	67a2                	ld	a5,8(sp)
ffffffffc0204b92:	22e7e963          	bltu	a5,a4,ffffffffc0204dc4 <do_execve+0x40a>
ffffffffc0204b96:	40e78733          	sub	a4,a5,a4
ffffffffc0204b9a:	22d76563          	bltu	a4,a3,ffffffffc0204dc4 <do_execve+0x40a>
        if (ph->p_memsz == 0)
ffffffffc0204b9e:	d269                	beqz	a2,ffffffffc0204b60 <do_execve+0x1a6>
        if (ph->p_flags & ELF_PF_X)
ffffffffc0204ba0:	004a2703          	lw	a4,4(s4)
ffffffffc0204ba4:	00177693          	andi	a3,a4,1
ffffffffc0204ba8:	10069d63          	bnez	a3,ffffffffc0204cc2 <do_execve+0x308>
        perm = PTE_U | PTE_V;
ffffffffc0204bac:	47c5                	li	a5,17
ffffffffc0204bae:	f83e                	sd	a5,48(sp)
        if (ph->p_flags & ELF_PF_W)
ffffffffc0204bb0:	00277513          	andi	a0,a4,2
ffffffffc0204bb4:	c519                	beqz	a0,ffffffffc0204bc2 <do_execve+0x208>
            perm |= PTE_W | PTE_R;
ffffffffc0204bb6:	77c2                	ld	a5,48(sp)
            vm_flags |= VM_WRITE;
ffffffffc0204bb8:	0026e693          	ori	a3,a3,2
            perm |= PTE_W | PTE_R;
ffffffffc0204bbc:	0067e793          	ori	a5,a5,6
ffffffffc0204bc0:	f83e                	sd	a5,48(sp)
        if (ph->p_flags & ELF_PF_R)
ffffffffc0204bc2:	8b11                	andi	a4,a4,4
ffffffffc0204bc4:	c719                	beqz	a4,ffffffffc0204bd2 <do_execve+0x218>
            perm |= PTE_R;
ffffffffc0204bc6:	77c2                	ld	a5,48(sp)
            vm_flags |= VM_READ;
ffffffffc0204bc8:	0016e693          	ori	a3,a3,1
            perm |= PTE_R;
ffffffffc0204bcc:	0027e793          	ori	a5,a5,2
ffffffffc0204bd0:	f83e                	sd	a5,48(sp)
        if ((ret = mm_map(mm, ph->p_va, ph->p_memsz, vm_flags, NULL)) != 0)
ffffffffc0204bd2:	4701                	li	a4,0
ffffffffc0204bd4:	8522                	mv	a0,s0
ffffffffc0204bd6:	dfbfe0ef          	jal	ffffffffc02039d0 <mm_map>
ffffffffc0204bda:	84aa                	mv	s1,a0
ffffffffc0204bdc:	ed4d                	bnez	a0,ffffffffc0204c96 <do_execve+0x2dc>
        uintptr_t start = ph->p_va, end, la = ROUNDDOWN(start, PGSIZE);
ffffffffc0204bde:	010a3983          	ld	s3,16(s4)
        end = ph->p_va + ph->p_filesz;
ffffffffc0204be2:	020a3d83          	ld	s11,32(s4)
        unsigned char *from = binary + ph->p_offset;
ffffffffc0204be6:	008a3683          	ld	a3,8(s4)
        uintptr_t start = ph->p_va, end, la = ROUNDDOWN(start, PGSIZE);
ffffffffc0204bea:	74fd                	lui	s1,0xfffff
        end = ph->p_va + ph->p_filesz;
ffffffffc0204bec:	01b987b3          	add	a5,s3,s11
        unsigned char *from = binary + ph->p_offset;
ffffffffc0204bf0:	00d90733          	add	a4,s2,a3
        end = ph->p_va + ph->p_filesz;
ffffffffc0204bf4:	ec3e                	sd	a5,24(sp)
        unsigned char *from = binary + ph->p_offset;
ffffffffc0204bf6:	e83a                	sd	a4,16(sp)
        uintptr_t start = ph->p_va, end, la = ROUNDDOWN(start, PGSIZE);
ffffffffc0204bf8:	0099f4b3          	and	s1,s3,s1
        while (start < end)
ffffffffc0204bfc:	2cf9f463          	bgeu	s3,a5,ffffffffc0204ec4 <do_execve+0x50a>
ffffffffc0204c00:	57fd                	li	a5,-1
ffffffffc0204c02:	83b1                	srli	a5,a5,0xc
ffffffffc0204c04:	f03e                	sd	a5,32(sp)
ffffffffc0204c06:	a041                	j	ffffffffc0204c86 <do_execve+0x2cc>
            off = start - la;
ffffffffc0204c08:	6785                	lui	a5,0x1
ffffffffc0204c0a:	409988b3          	sub	a7,s3,s1
            copy_size = PGSIZE - off;
ffffffffc0204c0e:	94be                	add	s1,s1,a5
            if (end < la)
ffffffffc0204c10:	67e2                	ld	a5,24(sp)
ffffffffc0204c12:	41378db3          	sub	s11,a5,s3
ffffffffc0204c16:	0097e463          	bltu	a5,s1,ffffffffc0204c1e <do_execve+0x264>
            copy_size = PGSIZE - off;
ffffffffc0204c1a:	41348db3          	sub	s11,s1,s3
    return page - pages + nbase;
ffffffffc0204c1e:	000d3683          	ld	a3,0(s10)
    return KADDR(page2pa(page));
ffffffffc0204c22:	7782                	ld	a5,32(sp)
ffffffffc0204c24:	000cb603          	ld	a2,0(s9)
    return page - pages + nbase;
ffffffffc0204c28:	40db06b3          	sub	a3,s6,a3
ffffffffc0204c2c:	8699                	srai	a3,a3,0x6
ffffffffc0204c2e:	96e2                	add	a3,a3,s8
    return KADDR(page2pa(page));
ffffffffc0204c30:	00f6f5b3          	and	a1,a3,a5
    return page2ppn(page) << PGSHIFT;
ffffffffc0204c34:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204c36:	2ac5f263          	bgeu	a1,a2,ffffffffc0204eda <do_execve+0x520>
ffffffffc0204c3a:	000bb503          	ld	a0,0(s7)
            memset(page2kva(page), 0, PGSIZE);
ffffffffc0204c3e:	6605                	lui	a2,0x1
ffffffffc0204c40:	4581                	li	a1,0
ffffffffc0204c42:	9536                	add	a0,a0,a3
ffffffffc0204c44:	f446                	sd	a7,40(sp)
ffffffffc0204c46:	5c1000ef          	jal	ffffffffc0205a06 <memset>
    return page - pages + nbase;
ffffffffc0204c4a:	000d3683          	ld	a3,0(s10)
    return KADDR(page2pa(page));
ffffffffc0204c4e:	7782                	ld	a5,32(sp)
ffffffffc0204c50:	000cb603          	ld	a2,0(s9)
    return page - pages + nbase;
ffffffffc0204c54:	40db06b3          	sub	a3,s6,a3
ffffffffc0204c58:	8699                	srai	a3,a3,0x6
ffffffffc0204c5a:	96e2                	add	a3,a3,s8
    return KADDR(page2pa(page));
ffffffffc0204c5c:	00f6f5b3          	and	a1,a3,a5
ffffffffc0204c60:	78a2                	ld	a7,40(sp)
    return page2ppn(page) << PGSHIFT;
ffffffffc0204c62:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204c64:	26c5fb63          	bgeu	a1,a2,ffffffffc0204eda <do_execve+0x520>
ffffffffc0204c68:	000bb503          	ld	a0,0(s7)
            memcpy(page2kva(page) + off, from, copy_size);
ffffffffc0204c6c:	65c2                	ld	a1,16(sp)
ffffffffc0204c6e:	866e                	mv	a2,s11
ffffffffc0204c70:	9536                	add	a0,a0,a3
ffffffffc0204c72:	9546                	add	a0,a0,a7
ffffffffc0204c74:	5a5000ef          	jal	ffffffffc0205a18 <memcpy>
            from += copy_size;
ffffffffc0204c78:	67c2                	ld	a5,16(sp)
            start += copy_size;
ffffffffc0204c7a:	99ee                	add	s3,s3,s11
            from += copy_size;
ffffffffc0204c7c:	97ee                	add	a5,a5,s11
ffffffffc0204c7e:	e83e                	sd	a5,16(sp)
        while (start < end)
ffffffffc0204c80:	67e2                	ld	a5,24(sp)
ffffffffc0204c82:	04f9fe63          	bgeu	s3,a5,ffffffffc0204cde <do_execve+0x324>
            if ((page = pgdir_alloc_page(mm->pgdir, la, perm)) == NULL)
ffffffffc0204c86:	6c08                	ld	a0,24(s0)
ffffffffc0204c88:	7642                	ld	a2,48(sp)
ffffffffc0204c8a:	85a6                	mv	a1,s1
ffffffffc0204c8c:	a5ffe0ef          	jal	ffffffffc02036ea <pgdir_alloc_page>
ffffffffc0204c90:	8b2a                	mv	s6,a0
ffffffffc0204c92:	f93d                	bnez	a0,ffffffffc0204c08 <do_execve+0x24e>
        ret = -E_NO_MEM;
ffffffffc0204c94:	54f1                	li	s1,-4
    exit_mmap(mm);
ffffffffc0204c96:	8522                	mv	a0,s0
ffffffffc0204c98:	e8dfe0ef          	jal	ffffffffc0203b24 <exit_mmap>
ffffffffc0204c9c:	b589                	j	ffffffffc0204ade <do_execve+0x124>
            exit_mmap(mm);
ffffffffc0204c9e:	8526                	mv	a0,s1
ffffffffc0204ca0:	e85fe0ef          	jal	ffffffffc0203b24 <exit_mmap>
            put_pgdir(mm);
ffffffffc0204ca4:	8526                	mv	a0,s1
ffffffffc0204ca6:	b5aff0ef          	jal	ffffffffc0204000 <put_pgdir>
            mm_destroy(mm);
ffffffffc0204caa:	8526                	mv	a0,s1
ffffffffc0204cac:	cd3fe0ef          	jal	ffffffffc020397e <mm_destroy>
        current->mm = NULL;
ffffffffc0204cb0:	000ab783          	ld	a5,0(s5)
        current->pgdir = boot_pgdir_pa;
ffffffffc0204cb4:	6018                	ld	a4,0(s0)
        current->mm = NULL;
ffffffffc0204cb6:	0207b423          	sd	zero,40(a5) # 1028 <_binary_obj___user_softint_out_size-0x7b98>
        current->pgdir = boot_pgdir_pa;
ffffffffc0204cba:	f7d8                	sd	a4,168(a5)
    if (current->mm != NULL)
ffffffffc0204cbc:	bb61                	j	ffffffffc0204a54 <do_execve+0x9a>
    int ret = -E_NO_MEM;
ffffffffc0204cbe:	54f1                	li	s1,-4
ffffffffc0204cc0:	b52d                	j	ffffffffc0204aea <do_execve+0x130>
            perm |= PTE_X;
ffffffffc0204cc2:	47e5                	li	a5,25
ffffffffc0204cc4:	f83e                	sd	a5,48(sp)
            vm_flags |= VM_EXEC;
ffffffffc0204cc6:	4691                	li	a3,4
ffffffffc0204cc8:	b5e5                	j	ffffffffc0204bb0 <do_execve+0x1f6>
        return -E_INVAL;
ffffffffc0204cca:	54f5                	li	s1,-3
}
ffffffffc0204ccc:	70ea                	ld	ra,184(sp)
ffffffffc0204cce:	744a                	ld	s0,176(sp)
ffffffffc0204cd0:	790a                	ld	s2,160(sp)
ffffffffc0204cd2:	6a4a                	ld	s4,144(sp)
ffffffffc0204cd4:	6aaa                	ld	s5,136(sp)
ffffffffc0204cd6:	8526                	mv	a0,s1
ffffffffc0204cd8:	74aa                	ld	s1,168(sp)
ffffffffc0204cda:	6129                	addi	sp,sp,192
ffffffffc0204cdc:	8082                	ret
        end = ph->p_va + ph->p_memsz;
ffffffffc0204cde:	010a3d83          	ld	s11,16(s4)
ffffffffc0204ce2:	028a3683          	ld	a3,40(s4)
ffffffffc0204ce6:	9db6                	add	s11,s11,a3
        if (start < la)
ffffffffc0204ce8:	0699fc63          	bgeu	s3,s1,ffffffffc0204d60 <do_execve+0x3a6>
            if (start == end)
ffffffffc0204cec:	e73d8ae3          	beq	s11,s3,ffffffffc0204b60 <do_execve+0x1a6>
            off = start + PGSIZE - la;
ffffffffc0204cf0:	6505                	lui	a0,0x1
ffffffffc0204cf2:	954e                	add	a0,a0,s3
ffffffffc0204cf4:	8d05                	sub	a0,a0,s1
                copy_size -= la - end;
ffffffffc0204cf6:	413d8633          	sub	a2,s11,s3
            if (end < la)
ffffffffc0204cfa:	009de463          	bltu	s11,s1,ffffffffc0204d02 <do_execve+0x348>
            copy_size = PGSIZE - off;
ffffffffc0204cfe:	41348633          	sub	a2,s1,s3
    return page - pages + nbase;
ffffffffc0204d02:	000d3683          	ld	a3,0(s10)
    return KADDR(page2pa(page));
ffffffffc0204d06:	000cb803          	ld	a6,0(s9)
    return page - pages + nbase;
ffffffffc0204d0a:	40db06b3          	sub	a3,s6,a3
ffffffffc0204d0e:	8699                	srai	a3,a3,0x6
ffffffffc0204d10:	96e2                	add	a3,a3,s8
    return KADDR(page2pa(page));
ffffffffc0204d12:	00c69593          	slli	a1,a3,0xc
ffffffffc0204d16:	81b1                	srli	a1,a1,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0204d18:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204d1a:	1d05f063          	bgeu	a1,a6,ffffffffc0204eda <do_execve+0x520>
ffffffffc0204d1e:	000bb803          	ld	a6,0(s7)
            memset(page2kva(page) + off, 0, copy_size);
ffffffffc0204d22:	4581                	li	a1,0
ffffffffc0204d24:	e832                	sd	a2,16(sp)
ffffffffc0204d26:	96c2                	add	a3,a3,a6
ffffffffc0204d28:	9536                	add	a0,a0,a3
ffffffffc0204d2a:	4dd000ef          	jal	ffffffffc0205a06 <memset>
            start += copy_size;
ffffffffc0204d2e:	6642                	ld	a2,16(sp)
ffffffffc0204d30:	964e                	add	a2,a2,s3
            assert((end < la && start == end) || (end >= la && start == la));
ffffffffc0204d32:	029df463          	bgeu	s11,s1,ffffffffc0204d5a <do_execve+0x3a0>
ffffffffc0204d36:	e2cd85e3          	beq	s11,a2,ffffffffc0204b60 <do_execve+0x1a6>
ffffffffc0204d3a:	00002697          	auipc	a3,0x2
ffffffffc0204d3e:	75668693          	addi	a3,a3,1878 # ffffffffc0207490 <etext+0x1a60>
ffffffffc0204d42:	00001617          	auipc	a2,0x1
ffffffffc0204d46:	69e60613          	addi	a2,a2,1694 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0204d4a:	23900593          	li	a1,569
ffffffffc0204d4e:	00002517          	auipc	a0,0x2
ffffffffc0204d52:	53250513          	addi	a0,a0,1330 # ffffffffc0207280 <etext+0x1850>
ffffffffc0204d56:	ee4fb0ef          	jal	ffffffffc020043a <__panic>
ffffffffc0204d5a:	fe9610e3          	bne	a2,s1,ffffffffc0204d3a <do_execve+0x380>
            start += copy_size;
ffffffffc0204d5e:	89a6                	mv	s3,s1
        while (start < end)
ffffffffc0204d60:	e1b9f0e3          	bgeu	s3,s11,ffffffffc0204b60 <do_execve+0x1a6>
ffffffffc0204d64:	57fd                	li	a5,-1
ffffffffc0204d66:	83b1                	srli	a5,a5,0xc
ffffffffc0204d68:	ec3e                	sd	a5,24(sp)
ffffffffc0204d6a:	a099                	j	ffffffffc0204db0 <do_execve+0x3f6>
            copy_size = PGSIZE - off;
ffffffffc0204d6c:	6785                	lui	a5,0x1
ffffffffc0204d6e:	94be                	add	s1,s1,a5
            if (end < la)
ffffffffc0204d70:	413d86b3          	sub	a3,s11,s3
ffffffffc0204d74:	009de463          	bltu	s11,s1,ffffffffc0204d7c <do_execve+0x3c2>
            copy_size = PGSIZE - off;
ffffffffc0204d78:	413486b3          	sub	a3,s1,s3
    return page - pages + nbase;
ffffffffc0204d7c:	000d3503          	ld	a0,0(s10)
    return KADDR(page2pa(page));
ffffffffc0204d80:	67e2                	ld	a5,24(sp)
ffffffffc0204d82:	000cb603          	ld	a2,0(s9)
    return page - pages + nbase;
ffffffffc0204d86:	40ab0533          	sub	a0,s6,a0
ffffffffc0204d8a:	8519                	srai	a0,a0,0x6
ffffffffc0204d8c:	9562                	add	a0,a0,s8
    return KADDR(page2pa(page));
ffffffffc0204d8e:	00f575b3          	and	a1,a0,a5
    return page2ppn(page) << PGSHIFT;
ffffffffc0204d92:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0204d94:	14c5ff63          	bgeu	a1,a2,ffffffffc0204ef2 <do_execve+0x538>
ffffffffc0204d98:	000bb803          	ld	a6,0(s7)
            memset(page2kva(page), 0, PGSIZE);
ffffffffc0204d9c:	6605                	lui	a2,0x1
ffffffffc0204d9e:	4581                	li	a1,0
ffffffffc0204da0:	9542                	add	a0,a0,a6
ffffffffc0204da2:	e836                	sd	a3,16(sp)
ffffffffc0204da4:	463000ef          	jal	ffffffffc0205a06 <memset>
            start += copy_size;
ffffffffc0204da8:	66c2                	ld	a3,16(sp)
ffffffffc0204daa:	99b6                	add	s3,s3,a3
        while (start < end)
ffffffffc0204dac:	dbb9fae3          	bgeu	s3,s11,ffffffffc0204b60 <do_execve+0x1a6>
            if ((page = pgdir_alloc_page(mm->pgdir, la, perm)) == NULL)
ffffffffc0204db0:	6c08                	ld	a0,24(s0)
ffffffffc0204db2:	7642                	ld	a2,48(sp)
ffffffffc0204db4:	85a6                	mv	a1,s1
ffffffffc0204db6:	935fe0ef          	jal	ffffffffc02036ea <pgdir_alloc_page>
ffffffffc0204dba:	8b2a                	mv	s6,a0
ffffffffc0204dbc:	f945                	bnez	a0,ffffffffc0204d6c <do_execve+0x3b2>
ffffffffc0204dbe:	bdd9                	j	ffffffffc0204c94 <do_execve+0x2da>
        return -E_INVAL_ELF;
ffffffffc0204dc0:	54e1                	li	s1,-8
ffffffffc0204dc2:	b325                	j	ffffffffc0204aea <do_execve+0x130>
            ret = -E_INVAL_ELF;
ffffffffc0204dc4:	54e1                	li	s1,-8
ffffffffc0204dc6:	bdc1                	j	ffffffffc0204c96 <do_execve+0x2dc>
    if ((ret = mm_map(mm, USTACKTOP - USTACKSIZE, USTACKSIZE, vm_flags, NULL)) != 0)
ffffffffc0204dc8:	4701                	li	a4,0
ffffffffc0204dca:	46ad                	li	a3,11
ffffffffc0204dcc:	00100637          	lui	a2,0x100
ffffffffc0204dd0:	7ff005b7          	lui	a1,0x7ff00
ffffffffc0204dd4:	8522                	mv	a0,s0
ffffffffc0204dd6:	bfbfe0ef          	jal	ffffffffc02039d0 <mm_map>
ffffffffc0204dda:	84aa                	mv	s1,a0
ffffffffc0204ddc:	ea051de3          	bnez	a0,ffffffffc0204c96 <do_execve+0x2dc>
ffffffffc0204de0:	57fd                	li	a5,-1
ffffffffc0204de2:	7ffff9b7          	lui	s3,0x7ffff
ffffffffc0204de6:	00c7dd93          	srli	s11,a5,0xc
    for (int i = 1; i <= 4; i++)
ffffffffc0204dea:	7a7d                	lui	s4,0xfffff
        if ((page = pgdir_alloc_page(mm->pgdir, USTACKTOP - i * PGSIZE,
ffffffffc0204dec:	6c08                	ld	a0,24(s0)
ffffffffc0204dee:	465d                	li	a2,23
ffffffffc0204df0:	85ce                	mv	a1,s3
ffffffffc0204df2:	8f9fe0ef          	jal	ffffffffc02036ea <pgdir_alloc_page>
ffffffffc0204df6:	e8050fe3          	beqz	a0,ffffffffc0204c94 <do_execve+0x2da>
    return page - pages + nbase;
ffffffffc0204dfa:	000d3703          	ld	a4,0(s10)
    return KADDR(page2pa(page));
ffffffffc0204dfe:	000cb783          	ld	a5,0(s9)
    return page - pages + nbase;
ffffffffc0204e02:	40e506b3          	sub	a3,a0,a4
ffffffffc0204e06:	8699                	srai	a3,a3,0x6
ffffffffc0204e08:	96e2                	add	a3,a3,s8
    return KADDR(page2pa(page));
ffffffffc0204e0a:	01b6f733          	and	a4,a3,s11
    return page2ppn(page) << PGSHIFT;
ffffffffc0204e0e:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204e10:	0cf77563          	bgeu	a4,a5,ffffffffc0204eda <do_execve+0x520>
ffffffffc0204e14:	000bb503          	ld	a0,0(s7)
        memset(page2kva(page), 0, PGSIZE);
ffffffffc0204e18:	6605                	lui	a2,0x1
ffffffffc0204e1a:	4581                	li	a1,0
ffffffffc0204e1c:	9536                	add	a0,a0,a3
ffffffffc0204e1e:	3e9000ef          	jal	ffffffffc0205a06 <memset>
    for (int i = 1; i <= 4; i++)
ffffffffc0204e22:	99d2                	add	s3,s3,s4
ffffffffc0204e24:	7fffb7b7          	lui	a5,0x7fffb
ffffffffc0204e28:	fcf992e3          	bne	s3,a5,ffffffffc0204dec <do_execve+0x432>
    mm->mm_count += 1;
ffffffffc0204e2c:	581c                	lw	a5,48(s0)
    current->mm = mm;
ffffffffc0204e2e:	000ab603          	ld	a2,0(s5)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204e32:	6c14                	ld	a3,24(s0)
ffffffffc0204e34:	2785                	addiw	a5,a5,1 # 7fffb001 <_binary_obj___user_exit_out_size+0x7fff0ec9>
ffffffffc0204e36:	d81c                	sw	a5,48(s0)
    current->mm = mm;
ffffffffc0204e38:	f600                	sd	s0,40(a2)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204e3a:	c02007b7          	lui	a5,0xc0200
ffffffffc0204e3e:	0cf6e763          	bltu	a3,a5,ffffffffc0204f0c <do_execve+0x552>
ffffffffc0204e42:	000bb703          	ld	a4,0(s7)
ffffffffc0204e46:	57fd                	li	a5,-1
ffffffffc0204e48:	17fe                	slli	a5,a5,0x3f
ffffffffc0204e4a:	8e99                	sub	a3,a3,a4
ffffffffc0204e4c:	00c6d713          	srli	a4,a3,0xc
ffffffffc0204e50:	f654                	sd	a3,168(a2)
ffffffffc0204e52:	8fd9                	or	a5,a5,a4
ffffffffc0204e54:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc0204e58:	12000073          	sfence.vma
    struct trapframe *tf = current->tf;
ffffffffc0204e5c:	000ab783          	ld	a5,0(s5)
ffffffffc0204e60:	0a07b983          	ld	s3,160(a5) # ffffffffc02000a0 <kern_init+0x56>
    if (tf == NULL)
ffffffffc0204e64:	06098263          	beqz	s3,ffffffffc0204ec8 <do_execve+0x50e>
    uintptr_t sstatus = read_csr(sstatus);
ffffffffc0204e68:	10002473          	csrr	s0,sstatus
    memset(tf, 0, sizeof(struct trapframe));
ffffffffc0204e6c:	12000613          	li	a2,288
ffffffffc0204e70:	4581                	li	a1,0
ffffffffc0204e72:	854e                	mv	a0,s3
ffffffffc0204e74:	393000ef          	jal	ffffffffc0205a06 <memset>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204e78:	000ab783          	ld	a5,0(s5)
    tf->epc = elf->e_entry;
ffffffffc0204e7c:	01893683          	ld	a3,24(s2)
    tf->status = (sstatus & ~(uintptr_t)(SSTATUS_SPP | SSTATUS_SIE)) | SSTATUS_SPIE;
ffffffffc0204e80:	edd47413          	andi	s0,s0,-291
    tf->gpr.sp = USTACKTOP;
ffffffffc0204e84:	4705                	li	a4,1
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204e86:	0b478913          	addi	s2,a5,180
    tf->gpr.sp = USTACKTOP;
ffffffffc0204e8a:	077e                	slli	a4,a4,0x1f
    tf->status = (sstatus & ~(uintptr_t)(SSTATUS_SPP | SSTATUS_SIE)) | SSTATUS_SPIE;
ffffffffc0204e8c:	02046413          	ori	s0,s0,32
    tf->gpr.sp = USTACKTOP;
ffffffffc0204e90:	00e9b823          	sd	a4,16(s3) # 7ffff010 <_binary_obj___user_exit_out_size+0x7fff4ed8>
    tf->epc = elf->e_entry;
ffffffffc0204e94:	10d9b423          	sd	a3,264(s3)
    tf->status = (sstatus & ~(uintptr_t)(SSTATUS_SPP | SSTATUS_SIE)) | SSTATUS_SPIE;
ffffffffc0204e98:	1089b023          	sd	s0,256(s3)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204e9c:	4641                	li	a2,16
ffffffffc0204e9e:	4581                	li	a1,0
ffffffffc0204ea0:	854a                	mv	a0,s2
ffffffffc0204ea2:	365000ef          	jal	ffffffffc0205a06 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204ea6:	6582                	ld	a1,0(sp)
ffffffffc0204ea8:	463d                	li	a2,15
ffffffffc0204eaa:	854a                	mv	a0,s2
ffffffffc0204eac:	36d000ef          	jal	ffffffffc0205a18 <memcpy>
ffffffffc0204eb0:	69ea                	ld	s3,152(sp)
ffffffffc0204eb2:	6b0a                	ld	s6,128(sp)
ffffffffc0204eb4:	7be6                	ld	s7,120(sp)
ffffffffc0204eb6:	7c46                	ld	s8,112(sp)
ffffffffc0204eb8:	7ca6                	ld	s9,104(sp)
ffffffffc0204eba:	7d06                	ld	s10,96(sp)
ffffffffc0204ebc:	6de6                	ld	s11,88(sp)
ffffffffc0204ebe:	b539                	j	ffffffffc0204ccc <do_execve+0x312>
    int ret = -E_NO_MEM;
ffffffffc0204ec0:	54f1                	li	s1,-4
ffffffffc0204ec2:	b10d                	j	ffffffffc0204ae4 <do_execve+0x12a>
        while (start < end)
ffffffffc0204ec4:	8dce                	mv	s11,s3
ffffffffc0204ec6:	bd31                	j	ffffffffc0204ce2 <do_execve+0x328>
        tf = (struct trapframe *)(current->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc0204ec8:	0107b983          	ld	s3,16(a5)
ffffffffc0204ecc:	6709                	lui	a4,0x2
ffffffffc0204ece:	ee070713          	addi	a4,a4,-288 # 1ee0 <_binary_obj___user_softint_out_size-0x6ce0>
ffffffffc0204ed2:	99ba                	add	s3,s3,a4
        current->tf = tf;
ffffffffc0204ed4:	0b37b023          	sd	s3,160(a5)
ffffffffc0204ed8:	bf41                	j	ffffffffc0204e68 <do_execve+0x4ae>
    return KADDR(page2pa(page));
ffffffffc0204eda:	00002617          	auipc	a2,0x2
ffffffffc0204ede:	8b660613          	addi	a2,a2,-1866 # ffffffffc0206790 <etext+0xd60>
ffffffffc0204ee2:	07100593          	li	a1,113
ffffffffc0204ee6:	00002517          	auipc	a0,0x2
ffffffffc0204eea:	8d250513          	addi	a0,a0,-1838 # ffffffffc02067b8 <etext+0xd88>
ffffffffc0204eee:	d4cfb0ef          	jal	ffffffffc020043a <__panic>
ffffffffc0204ef2:	86aa                	mv	a3,a0
ffffffffc0204ef4:	00002617          	auipc	a2,0x2
ffffffffc0204ef8:	89c60613          	addi	a2,a2,-1892 # ffffffffc0206790 <etext+0xd60>
ffffffffc0204efc:	07100593          	li	a1,113
ffffffffc0204f00:	00002517          	auipc	a0,0x2
ffffffffc0204f04:	8b850513          	addi	a0,a0,-1864 # ffffffffc02067b8 <etext+0xd88>
ffffffffc0204f08:	d32fb0ef          	jal	ffffffffc020043a <__panic>
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204f0c:	00002617          	auipc	a2,0x2
ffffffffc0204f10:	92c60613          	addi	a2,a2,-1748 # ffffffffc0206838 <etext+0xe08>
ffffffffc0204f14:	25f00593          	li	a1,607
ffffffffc0204f18:	00002517          	auipc	a0,0x2
ffffffffc0204f1c:	36850513          	addi	a0,a0,872 # ffffffffc0207280 <etext+0x1850>
ffffffffc0204f20:	d1afb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0204f24 <user_main>:
{
ffffffffc0204f24:	1141                	addi	sp,sp,-16
ffffffffc0204f26:	e022                	sd	s0,0(sp)
    KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE);
ffffffffc0204f28:	00096417          	auipc	s0,0x96
ffffffffc0204f2c:	3d840413          	addi	s0,s0,984 # ffffffffc029b300 <current>
ffffffffc0204f30:	601c                	ld	a5,0(s0)
ffffffffc0204f32:	00002617          	auipc	a2,0x2
ffffffffc0204f36:	59e60613          	addi	a2,a2,1438 # ffffffffc02074d0 <etext+0x1aa0>
ffffffffc0204f3a:	00002517          	auipc	a0,0x2
ffffffffc0204f3e:	59e50513          	addi	a0,a0,1438 # ffffffffc02074d8 <etext+0x1aa8>
ffffffffc0204f42:	43cc                	lw	a1,4(a5)
{
ffffffffc0204f44:	e406                	sd	ra,8(sp)
    KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE);
ffffffffc0204f46:	a4efb0ef          	jal	ffffffffc0200194 <cprintf>
    int64_t ret = 0, len = strlen(name);
ffffffffc0204f4a:	00002517          	auipc	a0,0x2
ffffffffc0204f4e:	58650513          	addi	a0,a0,1414 # ffffffffc02074d0 <etext+0x1aa0>
ffffffffc0204f52:	1f7000ef          	jal	ffffffffc0205948 <strlen>
    current->tf = (struct trapframe *)(current->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc0204f56:	00043803          	ld	a6,0(s0)
ffffffffc0204f5a:	6709                	lui	a4,0x2
ffffffffc0204f5c:	ee070713          	addi	a4,a4,-288 # 1ee0 <_binary_obj___user_softint_out_size-0x6ce0>
ffffffffc0204f60:	01083783          	ld	a5,16(a6)
    int64_t ret = 0, len = strlen(name);
ffffffffc0204f64:	85aa                	mv	a1,a0
    ret = do_execve(name, len, binary, size);
ffffffffc0204f66:	3fe05697          	auipc	a3,0x3fe05
ffffffffc0204f6a:	1d268693          	addi	a3,a3,466 # a138 <_binary_obj___user_exit_out_size>
    current->tf = (struct trapframe *)(current->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc0204f6e:	97ba                	add	a5,a5,a4
    ret = do_execve(name, len, binary, size);
ffffffffc0204f70:	00022617          	auipc	a2,0x22
ffffffffc0204f74:	3b060613          	addi	a2,a2,944 # ffffffffc0227320 <_binary_obj___user_exit_out_start>
    current->tf = (struct trapframe *)(current->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc0204f78:	0af83023          	sd	a5,160(a6)
    ret = do_execve(name, len, binary, size);
ffffffffc0204f7c:	00002517          	auipc	a0,0x2
ffffffffc0204f80:	55450513          	addi	a0,a0,1364 # ffffffffc02074d0 <etext+0x1aa0>
ffffffffc0204f84:	a37ff0ef          	jal	ffffffffc02049ba <do_execve>
    if (ret != 0)
ffffffffc0204f88:	cd09                	beqz	a0,ffffffffc0204fa2 <user_main+0x7e>
    panic("user_main execve failed.\n");
ffffffffc0204f8a:	00002617          	auipc	a2,0x2
ffffffffc0204f8e:	59e60613          	addi	a2,a2,1438 # ffffffffc0207528 <etext+0x1af8>
ffffffffc0204f92:	36500593          	li	a1,869
ffffffffc0204f96:	00002517          	auipc	a0,0x2
ffffffffc0204f9a:	2ea50513          	addi	a0,a0,746 # ffffffffc0207280 <etext+0x1850>
ffffffffc0204f9e:	c9cfb0ef          	jal	ffffffffc020043a <__panic>
    intr_disable();
ffffffffc0204fa2:	98bfb0ef          	jal	ffffffffc020092c <intr_disable>
    forkrets(current->tf);
ffffffffc0204fa6:	601c                	ld	a5,0(s0)
ffffffffc0204fa8:	73c8                	ld	a0,160(a5)
ffffffffc0204faa:	f37fb0ef          	jal	ffffffffc0200ee0 <forkrets>
    panic("kernel_execve: forkrets returned.\n");
ffffffffc0204fae:	00002617          	auipc	a2,0x2
ffffffffc0204fb2:	55260613          	addi	a2,a2,1362 # ffffffffc0207500 <etext+0x1ad0>
ffffffffc0204fb6:	2b700593          	li	a1,695
ffffffffc0204fba:	00002517          	auipc	a0,0x2
ffffffffc0204fbe:	2c650513          	addi	a0,a0,710 # ffffffffc0207280 <etext+0x1850>
ffffffffc0204fc2:	c78fb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0204fc6 <do_yield>:
    current->need_resched = 1;
ffffffffc0204fc6:	00096797          	auipc	a5,0x96
ffffffffc0204fca:	33a7b783          	ld	a5,826(a5) # ffffffffc029b300 <current>
ffffffffc0204fce:	4705                	li	a4,1
ffffffffc0204fd0:	ef98                	sd	a4,24(a5)
}
ffffffffc0204fd2:	4501                	li	a0,0
ffffffffc0204fd4:	8082                	ret

ffffffffc0204fd6 <do_kill>:
    if (0 < pid && pid < MAX_PID)
ffffffffc0204fd6:	6789                	lui	a5,0x2
ffffffffc0204fd8:	fff5071b          	addiw	a4,a0,-1
ffffffffc0204fdc:	17f9                	addi	a5,a5,-2 # 1ffe <_binary_obj___user_softint_out_size-0x6bc2>
ffffffffc0204fde:	06e7e963          	bltu	a5,a4,ffffffffc0205050 <do_kill+0x7a>
{
ffffffffc0204fe2:	1141                	addi	sp,sp,-16
ffffffffc0204fe4:	e022                	sd	s0,0(sp)
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0204fe6:	45a9                	li	a1,10
ffffffffc0204fe8:	842a                	mv	s0,a0
ffffffffc0204fea:	2501                	sext.w	a0,a0
{
ffffffffc0204fec:	e406                	sd	ra,8(sp)
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0204fee:	55c000ef          	jal	ffffffffc020554a <hash32>
ffffffffc0204ff2:	02051793          	slli	a5,a0,0x20
ffffffffc0204ff6:	01c7d513          	srli	a0,a5,0x1c
ffffffffc0204ffa:	00092797          	auipc	a5,0x92
ffffffffc0204ffe:	28e78793          	addi	a5,a5,654 # ffffffffc0297288 <hash_list>
ffffffffc0205002:	953e                	add	a0,a0,a5
ffffffffc0205004:	87aa                	mv	a5,a0
        while ((le = list_next(le)) != list)
ffffffffc0205006:	a029                	j	ffffffffc0205010 <do_kill+0x3a>
            if (proc->pid == pid)
ffffffffc0205008:	f2c7a703          	lw	a4,-212(a5)
ffffffffc020500c:	00870a63          	beq	a4,s0,ffffffffc0205020 <do_kill+0x4a>
ffffffffc0205010:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0205012:	fef51be3          	bne	a0,a5,ffffffffc0205008 <do_kill+0x32>
    return -E_INVAL;
ffffffffc0205016:	5575                	li	a0,-3
}
ffffffffc0205018:	60a2                	ld	ra,8(sp)
ffffffffc020501a:	6402                	ld	s0,0(sp)
ffffffffc020501c:	0141                	addi	sp,sp,16
ffffffffc020501e:	8082                	ret
        if (!(proc->flags & PF_EXITING))
ffffffffc0205020:	fd87a703          	lw	a4,-40(a5)
        return -E_KILLED;
ffffffffc0205024:	555d                	li	a0,-9
        if (!(proc->flags & PF_EXITING))
ffffffffc0205026:	00177693          	andi	a3,a4,1
ffffffffc020502a:	f6fd                	bnez	a3,ffffffffc0205018 <do_kill+0x42>
            if (proc->wait_state & WT_INTERRUPTED)
ffffffffc020502c:	4bd4                	lw	a3,20(a5)
            proc->flags |= PF_EXITING;
ffffffffc020502e:	00176713          	ori	a4,a4,1
ffffffffc0205032:	fce7ac23          	sw	a4,-40(a5)
            if (proc->wait_state & WT_INTERRUPTED)
ffffffffc0205036:	0006c763          	bltz	a3,ffffffffc0205044 <do_kill+0x6e>
            return 0;
ffffffffc020503a:	4501                	li	a0,0
}
ffffffffc020503c:	60a2                	ld	ra,8(sp)
ffffffffc020503e:	6402                	ld	s0,0(sp)
ffffffffc0205040:	0141                	addi	sp,sp,16
ffffffffc0205042:	8082                	ret
                wakeup_proc(proc);
ffffffffc0205044:	f2878513          	addi	a0,a5,-216
ffffffffc0205048:	294000ef          	jal	ffffffffc02052dc <wakeup_proc>
            return 0;
ffffffffc020504c:	4501                	li	a0,0
ffffffffc020504e:	b7fd                	j	ffffffffc020503c <do_kill+0x66>
    return -E_INVAL;
ffffffffc0205050:	5575                	li	a0,-3
}
ffffffffc0205052:	8082                	ret

ffffffffc0205054 <proc_init>:
}

void proc_init(void)
{
ffffffffc0205054:	7179                	addi	sp,sp,-48
ffffffffc0205056:	ec26                	sd	s1,24(sp)
    elm->prev = elm->next = elm;
ffffffffc0205058:	00096797          	auipc	a5,0x96
ffffffffc020505c:	23078793          	addi	a5,a5,560 # ffffffffc029b288 <proc_list>
ffffffffc0205060:	f406                	sd	ra,40(sp)
ffffffffc0205062:	f022                	sd	s0,32(sp)
ffffffffc0205064:	e84a                	sd	s2,16(sp)
ffffffffc0205066:	e44e                	sd	s3,8(sp)
ffffffffc0205068:	00092497          	auipc	s1,0x92
ffffffffc020506c:	22048493          	addi	s1,s1,544 # ffffffffc0297288 <hash_list>
ffffffffc0205070:	e79c                	sd	a5,8(a5)
ffffffffc0205072:	e39c                	sd	a5,0(a5)
    static const char idle_name[PROC_NAME_LEN + 1] = "idle";
    static const char init_name[PROC_NAME_LEN + 1] = "init";

    list_init(&proc_list);
    for (size_t i = 0; i < HASH_LIST_SIZE; i++)
ffffffffc0205074:	00096717          	auipc	a4,0x96
ffffffffc0205078:	21470713          	addi	a4,a4,532 # ffffffffc029b288 <proc_list>
ffffffffc020507c:	87a6                	mv	a5,s1
ffffffffc020507e:	e79c                	sd	a5,8(a5)
ffffffffc0205080:	e39c                	sd	a5,0(a5)
ffffffffc0205082:	07c1                	addi	a5,a5,16
ffffffffc0205084:	fee79de3          	bne	a5,a4,ffffffffc020507e <proc_init+0x2a>
    {
        list_init(&hash_list[i]);
    }

    idleproc = alloc_proc();
ffffffffc0205088:	ee9fe0ef          	jal	ffffffffc0203f70 <alloc_proc>
ffffffffc020508c:	00096917          	auipc	s2,0x96
ffffffffc0205090:	28490913          	addi	s2,s2,644 # ffffffffc029b310 <idleproc>
ffffffffc0205094:	00a93023          	sd	a0,0(s2)
    if (idleproc == NULL)
ffffffffc0205098:	12050063          	beqz	a0,ffffffffc02051b8 <proc_init+0x164>
    {
        panic("cannot allocate idleproc");
    }
    idleproc->pid = 0;
    idleproc->state = PROC_RUNNABLE;
ffffffffc020509c:	4789                	li	a5,2
    idleproc->kstack = (uintptr_t)bootstack;
    idleproc->need_resched = 1;
ffffffffc020509e:	4405                	li	s0,1
    idleproc->state = PROC_RUNNABLE;
ffffffffc02050a0:	e11c                	sd	a5,0(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc02050a2:	0b450993          	addi	s3,a0,180
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc02050a6:	00003797          	auipc	a5,0x3
ffffffffc02050aa:	f5a78793          	addi	a5,a5,-166 # ffffffffc0208000 <bootstack>
ffffffffc02050ae:	e91c                	sd	a5,16(a0)
    idleproc->need_resched = 1;
ffffffffc02050b0:	ed00                	sd	s0,24(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc02050b2:	4641                	li	a2,16
ffffffffc02050b4:	4581                	li	a1,0
ffffffffc02050b6:	854e                	mv	a0,s3
ffffffffc02050b8:	14f000ef          	jal	ffffffffc0205a06 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc02050bc:	463d                	li	a2,15
ffffffffc02050be:	00002597          	auipc	a1,0x2
ffffffffc02050c2:	72258593          	addi	a1,a1,1826 # ffffffffc02077e0 <idle_name.1>
ffffffffc02050c6:	854e                	mv	a0,s3
ffffffffc02050c8:	151000ef          	jal	ffffffffc0205a18 <memcpy>
    set_proc_name(idleproc, idle_name);
    current = idleproc;
ffffffffc02050cc:	00093783          	ld	a5,0(s2)
    nr_process = 1;

    int pid = kernel_thread(init_main, NULL, 0);
ffffffffc02050d0:	4601                	li	a2,0
ffffffffc02050d2:	4581                	li	a1,0
ffffffffc02050d4:	fffff517          	auipc	a0,0xfffff
ffffffffc02050d8:	77a50513          	addi	a0,a0,1914 # ffffffffc020484e <init_main>
    current = idleproc;
ffffffffc02050dc:	00096717          	auipc	a4,0x96
ffffffffc02050e0:	22f73223          	sd	a5,548(a4) # ffffffffc029b300 <current>
    nr_process = 1;
ffffffffc02050e4:	00096797          	auipc	a5,0x96
ffffffffc02050e8:	2087aa23          	sw	s0,532(a5) # ffffffffc029b2f8 <nr_process>
    int pid = kernel_thread(init_main, NULL, 0);
ffffffffc02050ec:	b94ff0ef          	jal	ffffffffc0204480 <kernel_thread>
ffffffffc02050f0:	842a                	mv	s0,a0
    if (pid <= 0)
ffffffffc02050f2:	0aa05763          	blez	a0,ffffffffc02051a0 <proc_init+0x14c>
    if (0 < pid && pid < MAX_PID)
ffffffffc02050f6:	6789                	lui	a5,0x2
ffffffffc02050f8:	fff5071b          	addiw	a4,a0,-1
ffffffffc02050fc:	17f9                	addi	a5,a5,-2 # 1ffe <_binary_obj___user_softint_out_size-0x6bc2>
ffffffffc02050fe:	2501                	sext.w	a0,a0
ffffffffc0205100:	02e7e463          	bltu	a5,a4,ffffffffc0205128 <proc_init+0xd4>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0205104:	45a9                	li	a1,10
ffffffffc0205106:	444000ef          	jal	ffffffffc020554a <hash32>
ffffffffc020510a:	02051713          	slli	a4,a0,0x20
ffffffffc020510e:	01c75793          	srli	a5,a4,0x1c
ffffffffc0205112:	00f486b3          	add	a3,s1,a5
ffffffffc0205116:	87b6                	mv	a5,a3
        while ((le = list_next(le)) != list)
ffffffffc0205118:	a029                	j	ffffffffc0205122 <proc_init+0xce>
            if (proc->pid == pid)
ffffffffc020511a:	f2c7a703          	lw	a4,-212(a5)
ffffffffc020511e:	02870e63          	beq	a4,s0,ffffffffc020515a <proc_init+0x106>
    return listelm->next;
ffffffffc0205122:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0205124:	fef69be3          	bne	a3,a5,ffffffffc020511a <proc_init+0xc6>
    {
        panic("cannot create initproc");
    }
    initproc = find_proc(pid);
    assert(idleproc != NULL && idleproc->pid == 0);
ffffffffc0205128:	00093783          	ld	a5,0(s2)
    initproc = find_proc(pid);
ffffffffc020512c:	00096717          	auipc	a4,0x96
ffffffffc0205130:	1c073e23          	sd	zero,476(a4) # ffffffffc029b308 <initproc>
    assert(idleproc != NULL && idleproc->pid == 0);
ffffffffc0205134:	cfd1                	beqz	a5,ffffffffc02051d0 <proc_init+0x17c>
ffffffffc0205136:	43dc                	lw	a5,4(a5)
ffffffffc0205138:	efc1                	bnez	a5,ffffffffc02051d0 <proc_init+0x17c>
    assert(initproc != NULL && initproc->pid == 1);
ffffffffc020513a:	00002697          	auipc	a3,0x2
ffffffffc020513e:	46e68693          	addi	a3,a3,1134 # ffffffffc02075a8 <etext+0x1b78>
ffffffffc0205142:	00001617          	auipc	a2,0x1
ffffffffc0205146:	29e60613          	addi	a2,a2,670 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc020514a:	3a400593          	li	a1,932
ffffffffc020514e:	00002517          	auipc	a0,0x2
ffffffffc0205152:	13250513          	addi	a0,a0,306 # ffffffffc0207280 <etext+0x1850>
ffffffffc0205156:	ae4fb0ef          	jal	ffffffffc020043a <__panic>
    assert(idleproc != NULL && idleproc->pid == 0);
ffffffffc020515a:	00093703          	ld	a4,0(s2)
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc020515e:	f2878693          	addi	a3,a5,-216
    initproc = find_proc(pid);
ffffffffc0205162:	00096617          	auipc	a2,0x96
ffffffffc0205166:	1ad63323          	sd	a3,422(a2) # ffffffffc029b308 <initproc>
    assert(idleproc != NULL && idleproc->pid == 0);
ffffffffc020516a:	c33d                	beqz	a4,ffffffffc02051d0 <proc_init+0x17c>
ffffffffc020516c:	4358                	lw	a4,4(a4)
ffffffffc020516e:	e32d                	bnez	a4,ffffffffc02051d0 <proc_init+0x17c>
    assert(initproc != NULL && initproc->pid == 1);
ffffffffc0205170:	4705                	li	a4,1
ffffffffc0205172:	fce414e3          	bne	s0,a4,ffffffffc020513a <proc_init+0xe6>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0205176:	fdc78413          	addi	s0,a5,-36
ffffffffc020517a:	4641                	li	a2,16
ffffffffc020517c:	4581                	li	a1,0
ffffffffc020517e:	8522                	mv	a0,s0
ffffffffc0205180:	087000ef          	jal	ffffffffc0205a06 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0205184:	8522                	mv	a0,s0
    set_proc_name(initproc, init_name);
}
ffffffffc0205186:	7402                	ld	s0,32(sp)
ffffffffc0205188:	70a2                	ld	ra,40(sp)
ffffffffc020518a:	64e2                	ld	s1,24(sp)
ffffffffc020518c:	6942                	ld	s2,16(sp)
ffffffffc020518e:	69a2                	ld	s3,8(sp)
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0205190:	463d                	li	a2,15
ffffffffc0205192:	00002597          	auipc	a1,0x2
ffffffffc0205196:	63e58593          	addi	a1,a1,1598 # ffffffffc02077d0 <init_name.0>
}
ffffffffc020519a:	6145                	addi	sp,sp,48
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc020519c:	07d0006f          	j	ffffffffc0205a18 <memcpy>
        panic("cannot create initproc");
ffffffffc02051a0:	00002617          	auipc	a2,0x2
ffffffffc02051a4:	3c860613          	addi	a2,a2,968 # ffffffffc0207568 <etext+0x1b38>
ffffffffc02051a8:	3a000593          	li	a1,928
ffffffffc02051ac:	00002517          	auipc	a0,0x2
ffffffffc02051b0:	0d450513          	addi	a0,a0,212 # ffffffffc0207280 <etext+0x1850>
ffffffffc02051b4:	a86fb0ef          	jal	ffffffffc020043a <__panic>
        panic("cannot allocate idleproc");
ffffffffc02051b8:	00002617          	auipc	a2,0x2
ffffffffc02051bc:	39060613          	addi	a2,a2,912 # ffffffffc0207548 <etext+0x1b18>
ffffffffc02051c0:	39300593          	li	a1,915
ffffffffc02051c4:	00002517          	auipc	a0,0x2
ffffffffc02051c8:	0bc50513          	addi	a0,a0,188 # ffffffffc0207280 <etext+0x1850>
ffffffffc02051cc:	a6efb0ef          	jal	ffffffffc020043a <__panic>
    assert(idleproc != NULL && idleproc->pid == 0);
ffffffffc02051d0:	00002697          	auipc	a3,0x2
ffffffffc02051d4:	3b068693          	addi	a3,a3,944 # ffffffffc0207580 <etext+0x1b50>
ffffffffc02051d8:	00001617          	auipc	a2,0x1
ffffffffc02051dc:	20860613          	addi	a2,a2,520 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc02051e0:	3a300593          	li	a1,931
ffffffffc02051e4:	00002517          	auipc	a0,0x2
ffffffffc02051e8:	09c50513          	addi	a0,a0,156 # ffffffffc0207280 <etext+0x1850>
ffffffffc02051ec:	a4efb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc02051f0 <cpu_idle>:

//LAB4 function3 2511107
void cpu_idle(void)
{
ffffffffc02051f0:	1141                	addi	sp,sp,-16
ffffffffc02051f2:	e022                	sd	s0,0(sp)
ffffffffc02051f4:	e406                	sd	ra,8(sp)
ffffffffc02051f6:	00096417          	auipc	s0,0x96
ffffffffc02051fa:	10a40413          	addi	s0,s0,266 # ffffffffc029b300 <current>
    // idleproc 在这里等待调度请求。启动时 proc_init 已把它的标记设为 1。
    while (1)
    {
        if (current->need_resched)
ffffffffc02051fe:	6018                	ld	a4,0(s0)
ffffffffc0205200:	6f1c                	ld	a5,24(a4)
ffffffffc0205202:	dffd                	beqz	a5,ffffffffc0205200 <cpu_idle+0x10>
        {
            schedule();
ffffffffc0205204:	172000ef          	jal	ffffffffc0205376 <schedule>
ffffffffc0205208:	bfdd                	j	ffffffffc02051fe <cpu_idle+0xe>

ffffffffc020520a <proc_run>:
        }
    }
}

void proc_run(struct proc_struct *proc)
{
ffffffffc020520a:	7179                	addi	sp,sp,-48
ffffffffc020520c:	f026                	sd	s1,32(sp)
    // 目标已经在运行，无需切换。
    if (proc == current)
ffffffffc020520e:	00096497          	auipc	s1,0x96
ffffffffc0205212:	0f248493          	addi	s1,s1,242 # ffffffffc029b300 <current>
ffffffffc0205216:	6094                	ld	a3,0(s1)
{
ffffffffc0205218:	f406                	sd	ra,40(sp)
    if (proc == current)
ffffffffc020521a:	02a68b63          	beq	a3,a0,ffffffffc0205250 <proc_run+0x46>
ffffffffc020521e:	ec4a                	sd	s2,24(sp)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205220:	100027f3          	csrr	a5,sstatus
ffffffffc0205224:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0205226:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205228:	ef95                	bnez	a5,ffffffffc0205264 <proc_run+0x5a>
    struct proc_struct *prev = current;
    current = proc;

    // satp 高位选择 Sv39，低位填根页表的物理页号（物理地址右移 12 位）。
    // Lab4 的内核线程共享根页表，切换时仍从目标进程的 PCB 读取 pgdir。
    write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc020522a:	755c                	ld	a5,168(a0)
ffffffffc020522c:	577d                	li	a4,-1
ffffffffc020522e:	177e                	slli	a4,a4,0x3f
ffffffffc0205230:	83b1                	srli	a5,a5,0xc
    current = proc;
ffffffffc0205232:	e088                	sd	a0,0(s1)
    write_csr(satp, ((uintptr_t)SATP_MODE_SV39 << 60) |
ffffffffc0205234:	8fd9                	or	a5,a5,a4
ffffffffc0205236:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc020523a:	12000073          	sfence.vma
                        (proc->pgdir >> RISCV_PGSHIFT));
    // 刷新缓存的地址翻译结果，使后续访问使用当前页表。
    flush_tlb();
    // 保存旧进程的寄存器，加载目标进程的寄存器和栈指针。
    switch_to(&prev->context, &proc->context);
ffffffffc020523e:	03050593          	addi	a1,a0,48
ffffffffc0205242:	03068513          	addi	a0,a3,48
ffffffffc0205246:	02c000ef          	jal	ffffffffc0205272 <switch_to>
    if (flag)
ffffffffc020524a:	00091763          	bnez	s2,ffffffffc0205258 <proc_run+0x4e>
ffffffffc020524e:	6962                	ld	s2,24(sp)
    // 发起这次切换的进程被切回来后，才在自己的栈上接着恢复中断状态。
    local_intr_restore(intr_flag);
}
ffffffffc0205250:	70a2                	ld	ra,40(sp)
ffffffffc0205252:	7482                	ld	s1,32(sp)
ffffffffc0205254:	6145                	addi	sp,sp,48
ffffffffc0205256:	8082                	ret
        intr_enable();
ffffffffc0205258:	6962                	ld	s2,24(sp)
ffffffffc020525a:	70a2                	ld	ra,40(sp)
ffffffffc020525c:	7482                	ld	s1,32(sp)
ffffffffc020525e:	6145                	addi	sp,sp,48
ffffffffc0205260:	ec6fb06f          	j	ffffffffc0200926 <intr_enable>
ffffffffc0205264:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0205266:	ec6fb0ef          	jal	ffffffffc020092c <intr_disable>
    struct proc_struct *prev = current;
ffffffffc020526a:	6094                	ld	a3,0(s1)
        return 1;
ffffffffc020526c:	6522                	ld	a0,8(sp)
ffffffffc020526e:	4905                	li	s2,1
ffffffffc0205270:	bf6d                	j	ffffffffc020522a <proc_run+0x20>

ffffffffc0205272 <switch_to>:
    .globl switch_to
switch_to:
    # a0 指向旧进程的 context，a1 指向目标进程的 context。
    # 按 struct context 的字段顺序保存寄存器。RV64 每个字段占 8 字节。
    # ra 记住从哪条指令继续，sp 记住旧内核栈用到了哪里。
    STORE ra,  0*REGBYTES(a0)
ffffffffc0205272:	00153023          	sd	ra,0(a0)
    STORE sp,  1*REGBYTES(a0)
ffffffffc0205276:	00253423          	sd	sp,8(a0)
    STORE s0,  2*REGBYTES(a0)
ffffffffc020527a:	e900                	sd	s0,16(a0)
    STORE s1,  3*REGBYTES(a0)
ffffffffc020527c:	ed04                	sd	s1,24(a0)
    STORE s2,  4*REGBYTES(a0)
ffffffffc020527e:	03253023          	sd	s2,32(a0)
    STORE s3,  5*REGBYTES(a0)
ffffffffc0205282:	03353423          	sd	s3,40(a0)
    STORE s4,  6*REGBYTES(a0)
ffffffffc0205286:	03453823          	sd	s4,48(a0)
    STORE s5,  7*REGBYTES(a0)
ffffffffc020528a:	03553c23          	sd	s5,56(a0)
    STORE s6,  8*REGBYTES(a0)
ffffffffc020528e:	05653023          	sd	s6,64(a0)
    STORE s7,  9*REGBYTES(a0)
ffffffffc0205292:	05753423          	sd	s7,72(a0)
    STORE s8, 10*REGBYTES(a0)
ffffffffc0205296:	05853823          	sd	s8,80(a0)
    STORE s9, 11*REGBYTES(a0)
ffffffffc020529a:	05953c23          	sd	s9,88(a0)
    STORE s10, 12*REGBYTES(a0)
ffffffffc020529e:	07a53023          	sd	s10,96(a0)
    STORE s11, 13*REGBYTES(a0)
ffffffffc02052a2:	07b53423          	sd	s11,104(a0)

    # 从 a1 指向的 context 加载值。更新 sp 后，后续 LOAD 仍通过 a1 读 context。
    LOAD ra,  0*REGBYTES(a1)
ffffffffc02052a6:	0005b083          	ld	ra,0(a1)
    LOAD sp,  1*REGBYTES(a1)
ffffffffc02052aa:	0085b103          	ld	sp,8(a1)
    LOAD s0,  2*REGBYTES(a1)
ffffffffc02052ae:	6980                	ld	s0,16(a1)
    LOAD s1,  3*REGBYTES(a1)
ffffffffc02052b0:	6d84                	ld	s1,24(a1)
    LOAD s2,  4*REGBYTES(a1)
ffffffffc02052b2:	0205b903          	ld	s2,32(a1)
    LOAD s3,  5*REGBYTES(a1)
ffffffffc02052b6:	0285b983          	ld	s3,40(a1)
    LOAD s4,  6*REGBYTES(a1)
ffffffffc02052ba:	0305ba03          	ld	s4,48(a1)
    LOAD s5,  7*REGBYTES(a1)
ffffffffc02052be:	0385ba83          	ld	s5,56(a1)
    LOAD s6,  8*REGBYTES(a1)
ffffffffc02052c2:	0405bb03          	ld	s6,64(a1)
    LOAD s7,  9*REGBYTES(a1)
ffffffffc02052c6:	0485bb83          	ld	s7,72(a1)
    LOAD s8, 10*REGBYTES(a1)
ffffffffc02052ca:	0505bc03          	ld	s8,80(a1)
    LOAD s9, 11*REGBYTES(a1)
ffffffffc02052ce:	0585bc83          	ld	s9,88(a1)
    LOAD s10, 12*REGBYTES(a1)
ffffffffc02052d2:	0605bd03          	ld	s10,96(a1)
    LOAD s11, 13*REGBYTES(a1)
ffffffffc02052d6:	0685bd83          	ld	s11,104(a1)
    # 按目标进程的 ra 跳转。新线程进入 forkret，已运行过的线程接着执行。
    ret
ffffffffc02052da:	8082                	ret

ffffffffc02052dc <wakeup_proc>:
#include <sched.h>
#include <assert.h>

void wakeup_proc(struct proc_struct *proc)
{
    assert(proc->state != PROC_ZOMBIE);
ffffffffc02052dc:	4118                	lw	a4,0(a0)
{
ffffffffc02052de:	1141                	addi	sp,sp,-16
ffffffffc02052e0:	e406                	sd	ra,8(sp)
ffffffffc02052e2:	e022                	sd	s0,0(sp)
    assert(proc->state != PROC_ZOMBIE);
ffffffffc02052e4:	478d                	li	a5,3
ffffffffc02052e6:	06f70963          	beq	a4,a5,ffffffffc0205358 <wakeup_proc+0x7c>
ffffffffc02052ea:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02052ec:	100027f3          	csrr	a5,sstatus
ffffffffc02052f0:	8b89                	andi	a5,a5,2
ffffffffc02052f2:	eb99                	bnez	a5,ffffffffc0205308 <wakeup_proc+0x2c>
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        if (proc->state != PROC_RUNNABLE)
ffffffffc02052f4:	4789                	li	a5,2
ffffffffc02052f6:	02f70763          	beq	a4,a5,ffffffffc0205324 <wakeup_proc+0x48>
        {
            warn("wakeup runnable process.\n");
        }
    }
    local_intr_restore(intr_flag);
}
ffffffffc02052fa:	60a2                	ld	ra,8(sp)
ffffffffc02052fc:	6402                	ld	s0,0(sp)
            proc->state = PROC_RUNNABLE;
ffffffffc02052fe:	c11c                	sw	a5,0(a0)
            proc->wait_state = 0;
ffffffffc0205300:	0e052623          	sw	zero,236(a0)
}
ffffffffc0205304:	0141                	addi	sp,sp,16
ffffffffc0205306:	8082                	ret
        intr_disable();
ffffffffc0205308:	e24fb0ef          	jal	ffffffffc020092c <intr_disable>
        if (proc->state != PROC_RUNNABLE)
ffffffffc020530c:	4018                	lw	a4,0(s0)
ffffffffc020530e:	4789                	li	a5,2
ffffffffc0205310:	02f70863          	beq	a4,a5,ffffffffc0205340 <wakeup_proc+0x64>
            proc->state = PROC_RUNNABLE;
ffffffffc0205314:	c01c                	sw	a5,0(s0)
            proc->wait_state = 0;
ffffffffc0205316:	0e042623          	sw	zero,236(s0)
}
ffffffffc020531a:	6402                	ld	s0,0(sp)
ffffffffc020531c:	60a2                	ld	ra,8(sp)
ffffffffc020531e:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc0205320:	e06fb06f          	j	ffffffffc0200926 <intr_enable>
ffffffffc0205324:	6402                	ld	s0,0(sp)
ffffffffc0205326:	60a2                	ld	ra,8(sp)
            warn("wakeup runnable process.\n");
ffffffffc0205328:	00002617          	auipc	a2,0x2
ffffffffc020532c:	2e060613          	addi	a2,a2,736 # ffffffffc0207608 <etext+0x1bd8>
ffffffffc0205330:	45d1                	li	a1,20
ffffffffc0205332:	00002517          	auipc	a0,0x2
ffffffffc0205336:	2be50513          	addi	a0,a0,702 # ffffffffc02075f0 <etext+0x1bc0>
}
ffffffffc020533a:	0141                	addi	sp,sp,16
            warn("wakeup runnable process.\n");
ffffffffc020533c:	968fb06f          	j	ffffffffc02004a4 <__warn>
ffffffffc0205340:	00002617          	auipc	a2,0x2
ffffffffc0205344:	2c860613          	addi	a2,a2,712 # ffffffffc0207608 <etext+0x1bd8>
ffffffffc0205348:	45d1                	li	a1,20
ffffffffc020534a:	00002517          	auipc	a0,0x2
ffffffffc020534e:	2a650513          	addi	a0,a0,678 # ffffffffc02075f0 <etext+0x1bc0>
ffffffffc0205352:	952fb0ef          	jal	ffffffffc02004a4 <__warn>
    if (flag)
ffffffffc0205356:	b7d1                	j	ffffffffc020531a <wakeup_proc+0x3e>
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0205358:	00002697          	auipc	a3,0x2
ffffffffc020535c:	27868693          	addi	a3,a3,632 # ffffffffc02075d0 <etext+0x1ba0>
ffffffffc0205360:	00001617          	auipc	a2,0x1
ffffffffc0205364:	08060613          	addi	a2,a2,128 # ffffffffc02063e0 <etext+0x9b0>
ffffffffc0205368:	45a5                	li	a1,9
ffffffffc020536a:	00002517          	auipc	a0,0x2
ffffffffc020536e:	28650513          	addi	a0,a0,646 # ffffffffc02075f0 <etext+0x1bc0>
ffffffffc0205372:	8c8fb0ef          	jal	ffffffffc020043a <__panic>

ffffffffc0205376 <schedule>:

//lab4 请补充你在lab4中的代码
//LAB4 function3 2511107
void schedule(void)
{
ffffffffc0205376:	1141                	addi	sp,sp,-16
ffffffffc0205378:	e406                	sd	ra,8(sp)
ffffffffc020537a:	e022                	sd	s0,0(sp)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020537c:	100027f3          	csrr	a5,sstatus
ffffffffc0205380:	8b89                	andi	a5,a5,2
ffffffffc0205382:	4401                	li	s0,0
ffffffffc0205384:	eba5                	bnez	a5,ffffffffc02053f4 <schedule+0x7e>
    bool intr_flag;

    local_intr_save(intr_flag);

    current->need_resched = 0;
ffffffffc0205386:	00096817          	auipc	a6,0x96
ffffffffc020538a:	f7a83803          	ld	a6,-134(a6) # ffffffffc029b300 <current>
ffffffffc020538e:	00083c23          	sd	zero,24(a6)


    list_entry_t *start = (current == idleproc) ? &proc_list : &current->list_link;
ffffffffc0205392:	00096517          	auipc	a0,0x96
ffffffffc0205396:	f7e53503          	ld	a0,-130(a0) # ffffffffc029b310 <idleproc>
ffffffffc020539a:	04a80763          	beq	a6,a0,ffffffffc02053e8 <schedule+0x72>
ffffffffc020539e:	0c880693          	addi	a3,a6,200
ffffffffc02053a2:	00096617          	auipc	a2,0x96
ffffffffc02053a6:	ee660613          	addi	a2,a2,-282 # ffffffffc029b288 <proc_list>
    list_entry_t *entry = start;
ffffffffc02053aa:	87b6                	mv	a5,a3
        entry = list_next(entry);

        if (entry != &proc_list)
        {
            struct proc_struct *proc = le2proc(entry, list_link);
            if (proc->state == PROC_RUNNABLE)
ffffffffc02053ac:	4589                	li	a1,2
ffffffffc02053ae:	679c                	ld	a5,8(a5)
        if (entry != &proc_list)
ffffffffc02053b0:	00c78663          	beq	a5,a2,ffffffffc02053bc <schedule+0x46>
            if (proc->state == PROC_RUNNABLE)
ffffffffc02053b4:	f387a703          	lw	a4,-200(a5)
ffffffffc02053b8:	02b70063          	beq	a4,a1,ffffffffc02053d8 <schedule+0x62>
            {
                next = proc;
                break;
            }
        }
    } while (entry != start);
ffffffffc02053bc:	fef699e3          	bne	a3,a5,ffffffffc02053ae <schedule+0x38>


    next->runs++;
ffffffffc02053c0:	451c                	lw	a5,8(a0)
ffffffffc02053c2:	2785                	addiw	a5,a5,1
ffffffffc02053c4:	c51c                	sw	a5,8(a0)
    if (next != current)
ffffffffc02053c6:	00a80463          	beq	a6,a0,ffffffffc02053ce <schedule+0x58>
    {

        proc_run(next);
ffffffffc02053ca:	e41ff0ef          	jal	ffffffffc020520a <proc_run>
    if (flag)
ffffffffc02053ce:	e801                	bnez	s0,ffffffffc02053de <schedule+0x68>
    }

    local_intr_restore(intr_flag);
}
ffffffffc02053d0:	60a2                	ld	ra,8(sp)
ffffffffc02053d2:	6402                	ld	s0,0(sp)
ffffffffc02053d4:	0141                	addi	sp,sp,16
ffffffffc02053d6:	8082                	ret
            struct proc_struct *proc = le2proc(entry, list_link);
ffffffffc02053d8:	f3878513          	addi	a0,a5,-200
ffffffffc02053dc:	b7d5                	j	ffffffffc02053c0 <schedule+0x4a>
}
ffffffffc02053de:	6402                	ld	s0,0(sp)
ffffffffc02053e0:	60a2                	ld	ra,8(sp)
ffffffffc02053e2:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc02053e4:	d42fb06f          	j	ffffffffc0200926 <intr_enable>
    list_entry_t *start = (current == idleproc) ? &proc_list : &current->list_link;
ffffffffc02053e8:	00096617          	auipc	a2,0x96
ffffffffc02053ec:	ea060613          	addi	a2,a2,-352 # ffffffffc029b288 <proc_list>
ffffffffc02053f0:	86b2                	mv	a3,a2
ffffffffc02053f2:	bf65                	j	ffffffffc02053aa <schedule+0x34>
        intr_disable();
ffffffffc02053f4:	d38fb0ef          	jal	ffffffffc020092c <intr_disable>
        return 1;
ffffffffc02053f8:	4405                	li	s0,1
ffffffffc02053fa:	b771                	j	ffffffffc0205386 <schedule+0x10>

ffffffffc02053fc <sys_getpid>:
    return do_kill((int)arg[0]);
}

static int sys_getpid(uint64_t arg[])
{
    return current->pid;
ffffffffc02053fc:	00096797          	auipc	a5,0x96
ffffffffc0205400:	f047b783          	ld	a5,-252(a5) # ffffffffc029b300 <current>
}
ffffffffc0205404:	43c8                	lw	a0,4(a5)
ffffffffc0205406:	8082                	ret

ffffffffc0205408 <sys_pgdir>:
    cputchar((int)arg[0]);
    return 0;
}

static int sys_pgdir(uint64_t arg[])
{
ffffffffc0205408:	1141                	addi	sp,sp,-16
ffffffffc020540a:	e406                	sd	ra,8(sp)
    print_pgdir();
ffffffffc020540c:	bacfe0ef          	jal	ffffffffc02037b8 <print_pgdir>
    return 0;
}
ffffffffc0205410:	60a2                	ld	ra,8(sp)
ffffffffc0205412:	4501                	li	a0,0
ffffffffc0205414:	0141                	addi	sp,sp,16
ffffffffc0205416:	8082                	ret

ffffffffc0205418 <sys_putc>:
    cputchar((int)arg[0]);
ffffffffc0205418:	4108                	lw	a0,0(a0)
{
ffffffffc020541a:	1141                	addi	sp,sp,-16
ffffffffc020541c:	e406                	sd	ra,8(sp)
    cputchar((int)arg[0]);
ffffffffc020541e:	dabfa0ef          	jal	ffffffffc02001c8 <cputchar>
}
ffffffffc0205422:	60a2                	ld	ra,8(sp)
ffffffffc0205424:	4501                	li	a0,0
ffffffffc0205426:	0141                	addi	sp,sp,16
ffffffffc0205428:	8082                	ret

ffffffffc020542a <sys_kill>:
    return do_kill((int)arg[0]);
ffffffffc020542a:	4108                	lw	a0,0(a0)
ffffffffc020542c:	babff06f          	j	ffffffffc0204fd6 <do_kill>

ffffffffc0205430 <sys_yield>:
    return do_yield();
ffffffffc0205430:	b97ff06f          	j	ffffffffc0204fc6 <do_yield>

ffffffffc0205434 <sys_exec>:
{
ffffffffc0205434:	7179                	addi	sp,sp,-48
ffffffffc0205436:	ec26                	sd	s1,24(sp)
    if ((len != 0 && !user_mem_check(current->mm, (uintptr_t)name, len, 0)) ||
ffffffffc0205438:	00096497          	auipc	s1,0x96
ffffffffc020543c:	ec848493          	addi	s1,s1,-312 # ffffffffc029b300 <current>
ffffffffc0205440:	609c                	ld	a5,0(s1)
{
ffffffffc0205442:	f022                	sd	s0,32(sp)
    size_t len = (size_t)arg[1];
ffffffffc0205444:	6500                	ld	s0,8(a0)
{
ffffffffc0205446:	e84a                	sd	s2,16(sp)
ffffffffc0205448:	e44e                	sd	s3,8(sp)
ffffffffc020544a:	e052                	sd	s4,0(sp)
ffffffffc020544c:	f406                	sd	ra,40(sp)
    const char *name = (const char *)(uintptr_t)arg[0];
ffffffffc020544e:	00053a03          	ld	s4,0(a0)
    unsigned char *binary = (unsigned char *)(uintptr_t)arg[2];
ffffffffc0205452:	01053903          	ld	s2,16(a0)
    size_t size = (size_t)arg[3];
ffffffffc0205456:	01853983          	ld	s3,24(a0)
    if ((len != 0 && !user_mem_check(current->mm, (uintptr_t)name, len, 0)) ||
ffffffffc020545a:	7788                	ld	a0,40(a5)
ffffffffc020545c:	c419                	beqz	s0,ffffffffc020546a <sys_exec+0x36>
ffffffffc020545e:	4681                	li	a3,0
ffffffffc0205460:	8622                	mv	a2,s0
ffffffffc0205462:	85d2                	mv	a1,s4
ffffffffc0205464:	a65fe0ef          	jal	ffffffffc0203ec8 <user_mem_check>
ffffffffc0205468:	c515                	beqz	a0,ffffffffc0205494 <sys_exec+0x60>
        !user_mem_check(current->mm, (uintptr_t)binary, size, 0))
ffffffffc020546a:	609c                	ld	a5,0(s1)
ffffffffc020546c:	4681                	li	a3,0
ffffffffc020546e:	864e                	mv	a2,s3
ffffffffc0205470:	7788                	ld	a0,40(a5)
ffffffffc0205472:	85ca                	mv	a1,s2
ffffffffc0205474:	a55fe0ef          	jal	ffffffffc0203ec8 <user_mem_check>
    if ((len != 0 && !user_mem_check(current->mm, (uintptr_t)name, len, 0)) ||
ffffffffc0205478:	cd11                	beqz	a0,ffffffffc0205494 <sys_exec+0x60>
    return do_execve(name, len, binary, size);
ffffffffc020547a:	85a2                	mv	a1,s0
}
ffffffffc020547c:	7402                	ld	s0,32(sp)
ffffffffc020547e:	70a2                	ld	ra,40(sp)
ffffffffc0205480:	64e2                	ld	s1,24(sp)
    return do_execve(name, len, binary, size);
ffffffffc0205482:	86ce                	mv	a3,s3
ffffffffc0205484:	864a                	mv	a2,s2
}
ffffffffc0205486:	69a2                	ld	s3,8(sp)
ffffffffc0205488:	6942                	ld	s2,16(sp)
    return do_execve(name, len, binary, size);
ffffffffc020548a:	8552                	mv	a0,s4
}
ffffffffc020548c:	6a02                	ld	s4,0(sp)
ffffffffc020548e:	6145                	addi	sp,sp,48
    return do_execve(name, len, binary, size);
ffffffffc0205490:	d2aff06f          	j	ffffffffc02049ba <do_execve>
}
ffffffffc0205494:	70a2                	ld	ra,40(sp)
ffffffffc0205496:	7402                	ld	s0,32(sp)
ffffffffc0205498:	64e2                	ld	s1,24(sp)
ffffffffc020549a:	6942                	ld	s2,16(sp)
ffffffffc020549c:	69a2                	ld	s3,8(sp)
ffffffffc020549e:	6a02                	ld	s4,0(sp)
ffffffffc02054a0:	5575                	li	a0,-3
ffffffffc02054a2:	6145                	addi	sp,sp,48
ffffffffc02054a4:	8082                	ret

ffffffffc02054a6 <sys_wait>:
{
ffffffffc02054a6:	1101                	addi	sp,sp,-32
ffffffffc02054a8:	e426                	sd	s1,8(sp)
    int *code_store = (int *)(uintptr_t)arg[1];
ffffffffc02054aa:	6504                	ld	s1,8(a0)
{
ffffffffc02054ac:	e822                	sd	s0,16(sp)
ffffffffc02054ae:	ec06                	sd	ra,24(sp)
ffffffffc02054b0:	842a                	mv	s0,a0
    if (code_store != NULL &&
ffffffffc02054b2:	cc81                	beqz	s1,ffffffffc02054ca <sys_wait+0x24>
        !user_mem_check(current->mm, (uintptr_t)code_store, sizeof(*code_store), 1))
ffffffffc02054b4:	00096797          	auipc	a5,0x96
ffffffffc02054b8:	e4c7b783          	ld	a5,-436(a5) # ffffffffc029b300 <current>
ffffffffc02054bc:	7788                	ld	a0,40(a5)
ffffffffc02054be:	4685                	li	a3,1
ffffffffc02054c0:	4611                	li	a2,4
ffffffffc02054c2:	85a6                	mv	a1,s1
ffffffffc02054c4:	a05fe0ef          	jal	ffffffffc0203ec8 <user_mem_check>
    if (code_store != NULL &&
ffffffffc02054c8:	c909                	beqz	a0,ffffffffc02054da <sys_wait+0x34>
    return do_wait((int)arg[0], code_store);
ffffffffc02054ca:	4008                	lw	a0,0(s0)
}
ffffffffc02054cc:	6442                	ld	s0,16(sp)
ffffffffc02054ce:	60e2                	ld	ra,24(sp)
    return do_wait((int)arg[0], code_store);
ffffffffc02054d0:	85a6                	mv	a1,s1
}
ffffffffc02054d2:	64a2                	ld	s1,8(sp)
ffffffffc02054d4:	6105                	addi	sp,sp,32
    return do_wait((int)arg[0], code_store);
ffffffffc02054d6:	b38ff06f          	j	ffffffffc020480e <do_wait>
}
ffffffffc02054da:	60e2                	ld	ra,24(sp)
ffffffffc02054dc:	6442                	ld	s0,16(sp)
ffffffffc02054de:	64a2                	ld	s1,8(sp)
ffffffffc02054e0:	5575                	li	a0,-3
ffffffffc02054e2:	6105                	addi	sp,sp,32
ffffffffc02054e4:	8082                	ret

ffffffffc02054e6 <sys_fork>:
    struct trapframe *tf = current->tf;
ffffffffc02054e6:	00096797          	auipc	a5,0x96
ffffffffc02054ea:	e1a7b783          	ld	a5,-486(a5) # ffffffffc029b300 <current>
ffffffffc02054ee:	73d0                	ld	a2,160(a5)
    return do_fork(0, tf->gpr.sp, tf);
ffffffffc02054f0:	4501                	li	a0,0
ffffffffc02054f2:	6a0c                	ld	a1,16(a2)
ffffffffc02054f4:	b83fe06f          	j	ffffffffc0204076 <do_fork>

ffffffffc02054f8 <sys_exit>:
    return do_exit((int)arg[0]);
ffffffffc02054f8:	4108                	lw	a0,0(a0)
ffffffffc02054fa:	fd5fe06f          	j	ffffffffc02044ce <do_exit>

ffffffffc02054fe <syscall>:
};

#define NUM_SYSCALLS        ((sizeof(syscalls)) / (sizeof(syscalls[0])))

void syscall(void)
{
ffffffffc02054fe:	7139                	addi	sp,sp,-64
    struct trapframe *tf = current->tf;
ffffffffc0205500:	00096797          	auipc	a5,0x96
ffffffffc0205504:	e007b783          	ld	a5,-512(a5) # ffffffffc029b300 <current>
{
ffffffffc0205508:	f822                	sd	s0,48(sp)
    struct trapframe *tf = current->tf;
ffffffffc020550a:	73c0                	ld	s0,160(a5)
{
ffffffffc020550c:	fc06                	sd	ra,56(sp)
    uintptr_t number = tf->gpr.a0;
    if (number >= NUM_SYSCALLS || syscalls[number] == NULL)
ffffffffc020550e:	477d                	li	a4,31
    uintptr_t number = tf->gpr.a0;
ffffffffc0205510:	683c                	ld	a5,80(s0)
    if (number >= NUM_SYSCALLS || syscalls[number] == NULL)
ffffffffc0205512:	5575                	li	a0,-3
ffffffffc0205514:	02f76663          	bltu	a4,a5,ffffffffc0205540 <syscall+0x42>
ffffffffc0205518:	078e                	slli	a5,a5,0x3
ffffffffc020551a:	00002717          	auipc	a4,0x2
ffffffffc020551e:	2d670713          	addi	a4,a4,726 # ffffffffc02077f0 <syscalls>
ffffffffc0205522:	97ba                	add	a5,a5,a4
ffffffffc0205524:	639c                	ld	a5,0(a5)
ffffffffc0205526:	cf89                	beqz	a5,ffffffffc0205540 <syscall+0x42>
        tf->gpr.a0 = -E_INVAL;
        return;
    }

    uint64_t args[] = {
        tf->gpr.a1, tf->gpr.a2, tf->gpr.a3, tf->gpr.a4, tf->gpr.a5,
ffffffffc0205528:	7028                	ld	a0,96(s0)
ffffffffc020552a:	742c                	ld	a1,104(s0)
ffffffffc020552c:	7834                	ld	a3,112(s0)
ffffffffc020552e:	7c38                	ld	a4,120(s0)
    uint64_t args[] = {
ffffffffc0205530:	6c30                	ld	a2,88(s0)
ffffffffc0205532:	e82a                	sd	a0,16(sp)
ffffffffc0205534:	ec2e                	sd	a1,24(sp)
ffffffffc0205536:	e432                	sd	a2,8(sp)
ffffffffc0205538:	f036                	sd	a3,32(sp)
ffffffffc020553a:	f43a                	sd	a4,40(sp)
    };
    tf->gpr.a0 = syscalls[number](args);
ffffffffc020553c:	0028                	addi	a0,sp,8
ffffffffc020553e:	9782                	jalr	a5
}
ffffffffc0205540:	70e2                	ld	ra,56(sp)
    tf->gpr.a0 = syscalls[number](args);
ffffffffc0205542:	e828                	sd	a0,80(s0)
}
ffffffffc0205544:	7442                	ld	s0,48(sp)
ffffffffc0205546:	6121                	addi	sp,sp,64
ffffffffc0205548:	8082                	ret

ffffffffc020554a <hash32>:
 *
 * High bits are more random, so we use them.
 * */
uint32_t
hash32(uint32_t val, unsigned int bits) {
    uint32_t hash = val * GOLDEN_RATIO_PRIME_32;
ffffffffc020554a:	9e3707b7          	lui	a5,0x9e370
ffffffffc020554e:	2785                	addiw	a5,a5,1 # ffffffff9e370001 <_binary_obj___user_exit_out_size+0xffffffff9e365ec9>
ffffffffc0205550:	02a787bb          	mulw	a5,a5,a0
    return (hash >> (32 - bits));
ffffffffc0205554:	02000513          	li	a0,32
ffffffffc0205558:	9d0d                	subw	a0,a0,a1
}
ffffffffc020555a:	00a7d53b          	srlw	a0,a5,a0
ffffffffc020555e:	8082                	ret

ffffffffc0205560 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
ffffffffc0205560:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205564:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
ffffffffc0205566:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc020556a:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
ffffffffc020556c:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205570:	f022                	sd	s0,32(sp)
ffffffffc0205572:	ec26                	sd	s1,24(sp)
ffffffffc0205574:	e84a                	sd	s2,16(sp)
ffffffffc0205576:	f406                	sd	ra,40(sp)
ffffffffc0205578:	84aa                	mv	s1,a0
ffffffffc020557a:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
ffffffffc020557c:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
ffffffffc0205580:	2a01                	sext.w	s4,s4
    if (num >= base) {
ffffffffc0205582:	05067063          	bgeu	a2,a6,ffffffffc02055c2 <printnum+0x62>
ffffffffc0205586:	e44e                	sd	s3,8(sp)
ffffffffc0205588:	89be                	mv	s3,a5
        while (-- width > 0)
ffffffffc020558a:	4785                	li	a5,1
ffffffffc020558c:	00e7d763          	bge	a5,a4,ffffffffc020559a <printnum+0x3a>
            putch(padc, putdat);
ffffffffc0205590:	85ca                	mv	a1,s2
ffffffffc0205592:	854e                	mv	a0,s3
        while (-- width > 0)
ffffffffc0205594:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
ffffffffc0205596:	9482                	jalr	s1
        while (-- width > 0)
ffffffffc0205598:	fc65                	bnez	s0,ffffffffc0205590 <printnum+0x30>
ffffffffc020559a:	69a2                	ld	s3,8(sp)
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
ffffffffc020559c:	1a02                	slli	s4,s4,0x20
ffffffffc020559e:	020a5a13          	srli	s4,s4,0x20
ffffffffc02055a2:	00002797          	auipc	a5,0x2
ffffffffc02055a6:	08678793          	addi	a5,a5,134 # ffffffffc0207628 <etext+0x1bf8>
ffffffffc02055aa:	97d2                	add	a5,a5,s4
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
ffffffffc02055ac:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02055ae:	0007c503          	lbu	a0,0(a5)
}
ffffffffc02055b2:	70a2                	ld	ra,40(sp)
ffffffffc02055b4:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02055b6:	85ca                	mv	a1,s2
ffffffffc02055b8:	87a6                	mv	a5,s1
}
ffffffffc02055ba:	6942                	ld	s2,16(sp)
ffffffffc02055bc:	64e2                	ld	s1,24(sp)
ffffffffc02055be:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02055c0:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
ffffffffc02055c2:	03065633          	divu	a2,a2,a6
ffffffffc02055c6:	8722                	mv	a4,s0
ffffffffc02055c8:	f99ff0ef          	jal	ffffffffc0205560 <printnum>
ffffffffc02055cc:	bfc1                	j	ffffffffc020559c <printnum+0x3c>

ffffffffc02055ce <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
ffffffffc02055ce:	7119                	addi	sp,sp,-128
ffffffffc02055d0:	f4a6                	sd	s1,104(sp)
ffffffffc02055d2:	f0ca                	sd	s2,96(sp)
ffffffffc02055d4:	ecce                	sd	s3,88(sp)
ffffffffc02055d6:	e8d2                	sd	s4,80(sp)
ffffffffc02055d8:	e4d6                	sd	s5,72(sp)
ffffffffc02055da:	e0da                	sd	s6,64(sp)
ffffffffc02055dc:	f862                	sd	s8,48(sp)
ffffffffc02055de:	fc86                	sd	ra,120(sp)
ffffffffc02055e0:	f8a2                	sd	s0,112(sp)
ffffffffc02055e2:	fc5e                	sd	s7,56(sp)
ffffffffc02055e4:	f466                	sd	s9,40(sp)
ffffffffc02055e6:	f06a                	sd	s10,32(sp)
ffffffffc02055e8:	ec6e                	sd	s11,24(sp)
ffffffffc02055ea:	892a                	mv	s2,a0
ffffffffc02055ec:	84ae                	mv	s1,a1
ffffffffc02055ee:	8c32                	mv	s8,a2
ffffffffc02055f0:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc02055f2:	02500993          	li	s3,37
        char padc = ' ';
        width = precision = -1;
        lflag = altflag = 0;

    reswitch:
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02055f6:	05500b13          	li	s6,85
ffffffffc02055fa:	00002a97          	auipc	s5,0x2
ffffffffc02055fe:	2f6a8a93          	addi	s5,s5,758 # ffffffffc02078f0 <syscalls+0x100>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205602:	000c4503          	lbu	a0,0(s8)
ffffffffc0205606:	001c0413          	addi	s0,s8,1
ffffffffc020560a:	01350a63          	beq	a0,s3,ffffffffc020561e <vprintfmt+0x50>
            if (ch == '\0') {
ffffffffc020560e:	cd0d                	beqz	a0,ffffffffc0205648 <vprintfmt+0x7a>
            putch(ch, putdat);
ffffffffc0205610:	85a6                	mv	a1,s1
ffffffffc0205612:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205614:	00044503          	lbu	a0,0(s0)
ffffffffc0205618:	0405                	addi	s0,s0,1
ffffffffc020561a:	ff351ae3          	bne	a0,s3,ffffffffc020560e <vprintfmt+0x40>
        char padc = ' ';
ffffffffc020561e:	02000d93          	li	s11,32
        lflag = altflag = 0;
ffffffffc0205622:	4b81                	li	s7,0
ffffffffc0205624:	4601                	li	a2,0
        width = precision = -1;
ffffffffc0205626:	5d7d                	li	s10,-1
ffffffffc0205628:	5cfd                	li	s9,-1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020562a:	00044683          	lbu	a3,0(s0)
ffffffffc020562e:	00140c13          	addi	s8,s0,1
ffffffffc0205632:	fdd6859b          	addiw	a1,a3,-35
ffffffffc0205636:	0ff5f593          	zext.b	a1,a1
ffffffffc020563a:	02bb6663          	bltu	s6,a1,ffffffffc0205666 <vprintfmt+0x98>
ffffffffc020563e:	058a                	slli	a1,a1,0x2
ffffffffc0205640:	95d6                	add	a1,a1,s5
ffffffffc0205642:	4198                	lw	a4,0(a1)
ffffffffc0205644:	9756                	add	a4,a4,s5
ffffffffc0205646:	8702                	jr	a4
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
ffffffffc0205648:	70e6                	ld	ra,120(sp)
ffffffffc020564a:	7446                	ld	s0,112(sp)
ffffffffc020564c:	74a6                	ld	s1,104(sp)
ffffffffc020564e:	7906                	ld	s2,96(sp)
ffffffffc0205650:	69e6                	ld	s3,88(sp)
ffffffffc0205652:	6a46                	ld	s4,80(sp)
ffffffffc0205654:	6aa6                	ld	s5,72(sp)
ffffffffc0205656:	6b06                	ld	s6,64(sp)
ffffffffc0205658:	7be2                	ld	s7,56(sp)
ffffffffc020565a:	7c42                	ld	s8,48(sp)
ffffffffc020565c:	7ca2                	ld	s9,40(sp)
ffffffffc020565e:	7d02                	ld	s10,32(sp)
ffffffffc0205660:	6de2                	ld	s11,24(sp)
ffffffffc0205662:	6109                	addi	sp,sp,128
ffffffffc0205664:	8082                	ret
            putch('%', putdat);
ffffffffc0205666:	85a6                	mv	a1,s1
ffffffffc0205668:	02500513          	li	a0,37
ffffffffc020566c:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
ffffffffc020566e:	fff44703          	lbu	a4,-1(s0)
ffffffffc0205672:	02500793          	li	a5,37
ffffffffc0205676:	8c22                	mv	s8,s0
ffffffffc0205678:	f8f705e3          	beq	a4,a5,ffffffffc0205602 <vprintfmt+0x34>
ffffffffc020567c:	02500713          	li	a4,37
ffffffffc0205680:	ffec4783          	lbu	a5,-2(s8)
ffffffffc0205684:	1c7d                	addi	s8,s8,-1
ffffffffc0205686:	fee79de3          	bne	a5,a4,ffffffffc0205680 <vprintfmt+0xb2>
ffffffffc020568a:	bfa5                	j	ffffffffc0205602 <vprintfmt+0x34>
                ch = *fmt;
ffffffffc020568c:	00144783          	lbu	a5,1(s0)
                if (ch < '0' || ch > '9') {
ffffffffc0205690:	4725                	li	a4,9
                precision = precision * 10 + ch - '0';
ffffffffc0205692:	fd068d1b          	addiw	s10,a3,-48
                if (ch < '0' || ch > '9') {
ffffffffc0205696:	fd07859b          	addiw	a1,a5,-48
                ch = *fmt;
ffffffffc020569a:	0007869b          	sext.w	a3,a5
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020569e:	8462                	mv	s0,s8
                if (ch < '0' || ch > '9') {
ffffffffc02056a0:	02b76563          	bltu	a4,a1,ffffffffc02056ca <vprintfmt+0xfc>
ffffffffc02056a4:	4525                	li	a0,9
                ch = *fmt;
ffffffffc02056a6:	00144783          	lbu	a5,1(s0)
                precision = precision * 10 + ch - '0';
ffffffffc02056aa:	002d171b          	slliw	a4,s10,0x2
ffffffffc02056ae:	01a7073b          	addw	a4,a4,s10
ffffffffc02056b2:	0017171b          	slliw	a4,a4,0x1
ffffffffc02056b6:	9f35                	addw	a4,a4,a3
                if (ch < '0' || ch > '9') {
ffffffffc02056b8:	fd07859b          	addiw	a1,a5,-48
            for (precision = 0; ; ++ fmt) {
ffffffffc02056bc:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
ffffffffc02056be:	fd070d1b          	addiw	s10,a4,-48
                ch = *fmt;
ffffffffc02056c2:	0007869b          	sext.w	a3,a5
                if (ch < '0' || ch > '9') {
ffffffffc02056c6:	feb570e3          	bgeu	a0,a1,ffffffffc02056a6 <vprintfmt+0xd8>
            if (width < 0)
ffffffffc02056ca:	f60cd0e3          	bgez	s9,ffffffffc020562a <vprintfmt+0x5c>
                width = precision, precision = -1;
ffffffffc02056ce:	8cea                	mv	s9,s10
ffffffffc02056d0:	5d7d                	li	s10,-1
ffffffffc02056d2:	bfa1                	j	ffffffffc020562a <vprintfmt+0x5c>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02056d4:	8db6                	mv	s11,a3
ffffffffc02056d6:	8462                	mv	s0,s8
ffffffffc02056d8:	bf89                	j	ffffffffc020562a <vprintfmt+0x5c>
ffffffffc02056da:	8462                	mv	s0,s8
            altflag = 1;
ffffffffc02056dc:	4b85                	li	s7,1
            goto reswitch;
ffffffffc02056de:	b7b1                	j	ffffffffc020562a <vprintfmt+0x5c>
    if (lflag >= 2) {
ffffffffc02056e0:	4785                	li	a5,1
            precision = va_arg(ap, int);
ffffffffc02056e2:	008a0713          	addi	a4,s4,8 # fffffffffffff008 <end+0x3fd63cf0>
    if (lflag >= 2) {
ffffffffc02056e6:	00c7c463          	blt	a5,a2,ffffffffc02056ee <vprintfmt+0x120>
    else if (lflag) {
ffffffffc02056ea:	1a060163          	beqz	a2,ffffffffc020588c <vprintfmt+0x2be>
        return va_arg(*ap, unsigned long);
ffffffffc02056ee:	000a3603          	ld	a2,0(s4)
ffffffffc02056f2:	46c1                	li	a3,16
ffffffffc02056f4:	8a3a                	mv	s4,a4
            printnum(putch, putdat, num, base, width, padc);
ffffffffc02056f6:	000d879b          	sext.w	a5,s11
ffffffffc02056fa:	8766                	mv	a4,s9
ffffffffc02056fc:	85a6                	mv	a1,s1
ffffffffc02056fe:	854a                	mv	a0,s2
ffffffffc0205700:	e61ff0ef          	jal	ffffffffc0205560 <printnum>
            break;
ffffffffc0205704:	bdfd                	j	ffffffffc0205602 <vprintfmt+0x34>
            putch(va_arg(ap, int), putdat);
ffffffffc0205706:	000a2503          	lw	a0,0(s4)
ffffffffc020570a:	85a6                	mv	a1,s1
ffffffffc020570c:	0a21                	addi	s4,s4,8
ffffffffc020570e:	9902                	jalr	s2
            break;
ffffffffc0205710:	bdcd                	j	ffffffffc0205602 <vprintfmt+0x34>
    if (lflag >= 2) {
ffffffffc0205712:	4785                	li	a5,1
            precision = va_arg(ap, int);
ffffffffc0205714:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
ffffffffc0205718:	00c7c463          	blt	a5,a2,ffffffffc0205720 <vprintfmt+0x152>
    else if (lflag) {
ffffffffc020571c:	16060363          	beqz	a2,ffffffffc0205882 <vprintfmt+0x2b4>
        return va_arg(*ap, unsigned long);
ffffffffc0205720:	000a3603          	ld	a2,0(s4)
ffffffffc0205724:	46a9                	li	a3,10
ffffffffc0205726:	8a3a                	mv	s4,a4
ffffffffc0205728:	b7f9                	j	ffffffffc02056f6 <vprintfmt+0x128>
            putch('0', putdat);
ffffffffc020572a:	85a6                	mv	a1,s1
ffffffffc020572c:	03000513          	li	a0,48
ffffffffc0205730:	9902                	jalr	s2
            putch('x', putdat);
ffffffffc0205732:	85a6                	mv	a1,s1
ffffffffc0205734:	07800513          	li	a0,120
ffffffffc0205738:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc020573a:	000a3603          	ld	a2,0(s4)
            goto number;
ffffffffc020573e:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc0205740:	0a21                	addi	s4,s4,8
            goto number;
ffffffffc0205742:	bf55                	j	ffffffffc02056f6 <vprintfmt+0x128>
            putch(ch, putdat);
ffffffffc0205744:	85a6                	mv	a1,s1
ffffffffc0205746:	02500513          	li	a0,37
ffffffffc020574a:	9902                	jalr	s2
            break;
ffffffffc020574c:	bd5d                	j	ffffffffc0205602 <vprintfmt+0x34>
            precision = va_arg(ap, int);
ffffffffc020574e:	000a2d03          	lw	s10,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205752:	8462                	mv	s0,s8
            precision = va_arg(ap, int);
ffffffffc0205754:	0a21                	addi	s4,s4,8
            goto process_precision;
ffffffffc0205756:	bf95                	j	ffffffffc02056ca <vprintfmt+0xfc>
    if (lflag >= 2) {
ffffffffc0205758:	4785                	li	a5,1
            precision = va_arg(ap, int);
ffffffffc020575a:	008a0713          	addi	a4,s4,8
    if (lflag >= 2) {
ffffffffc020575e:	00c7c463          	blt	a5,a2,ffffffffc0205766 <vprintfmt+0x198>
    else if (lflag) {
ffffffffc0205762:	10060b63          	beqz	a2,ffffffffc0205878 <vprintfmt+0x2aa>
        return va_arg(*ap, unsigned long);
ffffffffc0205766:	000a3603          	ld	a2,0(s4)
ffffffffc020576a:	46a1                	li	a3,8
ffffffffc020576c:	8a3a                	mv	s4,a4
ffffffffc020576e:	b761                	j	ffffffffc02056f6 <vprintfmt+0x128>
            if (width < 0)
ffffffffc0205770:	fffcc793          	not	a5,s9
ffffffffc0205774:	97fd                	srai	a5,a5,0x3f
ffffffffc0205776:	00fcf7b3          	and	a5,s9,a5
ffffffffc020577a:	00078c9b          	sext.w	s9,a5
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020577e:	8462                	mv	s0,s8
            goto reswitch;
ffffffffc0205780:	b56d                	j	ffffffffc020562a <vprintfmt+0x5c>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0205782:	000a3403          	ld	s0,0(s4)
ffffffffc0205786:	008a0793          	addi	a5,s4,8
ffffffffc020578a:	e43e                	sd	a5,8(sp)
ffffffffc020578c:	12040063          	beqz	s0,ffffffffc02058ac <vprintfmt+0x2de>
            if (width > 0 && padc != '-') {
ffffffffc0205790:	0d905963          	blez	s9,ffffffffc0205862 <vprintfmt+0x294>
ffffffffc0205794:	02d00793          	li	a5,45
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205798:	00140a13          	addi	s4,s0,1
            if (width > 0 && padc != '-') {
ffffffffc020579c:	12fd9763          	bne	s11,a5,ffffffffc02058ca <vprintfmt+0x2fc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02057a0:	00044783          	lbu	a5,0(s0)
ffffffffc02057a4:	0007851b          	sext.w	a0,a5
ffffffffc02057a8:	cb9d                	beqz	a5,ffffffffc02057de <vprintfmt+0x210>
ffffffffc02057aa:	547d                	li	s0,-1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc02057ac:	05e00d93          	li	s11,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02057b0:	000d4563          	bltz	s10,ffffffffc02057ba <vprintfmt+0x1ec>
ffffffffc02057b4:	3d7d                	addiw	s10,s10,-1
ffffffffc02057b6:	028d0263          	beq	s10,s0,ffffffffc02057da <vprintfmt+0x20c>
                    putch('?', putdat);
ffffffffc02057ba:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc02057bc:	0c0b8d63          	beqz	s7,ffffffffc0205896 <vprintfmt+0x2c8>
ffffffffc02057c0:	3781                	addiw	a5,a5,-32
ffffffffc02057c2:	0cfdfa63          	bgeu	s11,a5,ffffffffc0205896 <vprintfmt+0x2c8>
                    putch('?', putdat);
ffffffffc02057c6:	03f00513          	li	a0,63
ffffffffc02057ca:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02057cc:	000a4783          	lbu	a5,0(s4)
ffffffffc02057d0:	3cfd                	addiw	s9,s9,-1
ffffffffc02057d2:	0a05                	addi	s4,s4,1
ffffffffc02057d4:	0007851b          	sext.w	a0,a5
ffffffffc02057d8:	ffe1                	bnez	a5,ffffffffc02057b0 <vprintfmt+0x1e2>
            for (; width > 0; width --) {
ffffffffc02057da:	01905963          	blez	s9,ffffffffc02057ec <vprintfmt+0x21e>
                putch(' ', putdat);
ffffffffc02057de:	85a6                	mv	a1,s1
ffffffffc02057e0:	02000513          	li	a0,32
            for (; width > 0; width --) {
ffffffffc02057e4:	3cfd                	addiw	s9,s9,-1
                putch(' ', putdat);
ffffffffc02057e6:	9902                	jalr	s2
            for (; width > 0; width --) {
ffffffffc02057e8:	fe0c9be3          	bnez	s9,ffffffffc02057de <vprintfmt+0x210>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc02057ec:	6a22                	ld	s4,8(sp)
ffffffffc02057ee:	bd11                	j	ffffffffc0205602 <vprintfmt+0x34>
    if (lflag >= 2) {
ffffffffc02057f0:	4785                	li	a5,1
            precision = va_arg(ap, int);
ffffffffc02057f2:	008a0b93          	addi	s7,s4,8
    if (lflag >= 2) {
ffffffffc02057f6:	00c7c363          	blt	a5,a2,ffffffffc02057fc <vprintfmt+0x22e>
    else if (lflag) {
ffffffffc02057fa:	ce25                	beqz	a2,ffffffffc0205872 <vprintfmt+0x2a4>
        return va_arg(*ap, long);
ffffffffc02057fc:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
ffffffffc0205800:	08044d63          	bltz	s0,ffffffffc020589a <vprintfmt+0x2cc>
            num = getint(&ap, lflag);
ffffffffc0205804:	8622                	mv	a2,s0
ffffffffc0205806:	8a5e                	mv	s4,s7
ffffffffc0205808:	46a9                	li	a3,10
ffffffffc020580a:	b5f5                	j	ffffffffc02056f6 <vprintfmt+0x128>
            if (err < 0) {
ffffffffc020580c:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205810:	4661                	li	a2,24
            if (err < 0) {
ffffffffc0205812:	41f7d71b          	sraiw	a4,a5,0x1f
ffffffffc0205816:	8fb9                	xor	a5,a5,a4
ffffffffc0205818:	40e786bb          	subw	a3,a5,a4
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc020581c:	02d64663          	blt	a2,a3,ffffffffc0205848 <vprintfmt+0x27a>
ffffffffc0205820:	00369713          	slli	a4,a3,0x3
ffffffffc0205824:	00002797          	auipc	a5,0x2
ffffffffc0205828:	22478793          	addi	a5,a5,548 # ffffffffc0207a48 <error_string>
ffffffffc020582c:	97ba                	add	a5,a5,a4
ffffffffc020582e:	639c                	ld	a5,0(a5)
ffffffffc0205830:	cf81                	beqz	a5,ffffffffc0205848 <vprintfmt+0x27a>
                printfmt(putch, putdat, "%s", p);
ffffffffc0205832:	86be                	mv	a3,a5
ffffffffc0205834:	00000617          	auipc	a2,0x0
ffffffffc0205838:	22460613          	addi	a2,a2,548 # ffffffffc0205a58 <etext+0x28>
ffffffffc020583c:	85a6                	mv	a1,s1
ffffffffc020583e:	854a                	mv	a0,s2
ffffffffc0205840:	0e8000ef          	jal	ffffffffc0205928 <printfmt>
            err = va_arg(ap, int);
ffffffffc0205844:	0a21                	addi	s4,s4,8
ffffffffc0205846:	bb75                	j	ffffffffc0205602 <vprintfmt+0x34>
                printfmt(putch, putdat, "error %d", err);
ffffffffc0205848:	00002617          	auipc	a2,0x2
ffffffffc020584c:	e0060613          	addi	a2,a2,-512 # ffffffffc0207648 <etext+0x1c18>
ffffffffc0205850:	85a6                	mv	a1,s1
ffffffffc0205852:	854a                	mv	a0,s2
ffffffffc0205854:	0d4000ef          	jal	ffffffffc0205928 <printfmt>
            err = va_arg(ap, int);
ffffffffc0205858:	0a21                	addi	s4,s4,8
ffffffffc020585a:	b365                	j	ffffffffc0205602 <vprintfmt+0x34>
            lflag ++;
ffffffffc020585c:	2605                	addiw	a2,a2,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020585e:	8462                	mv	s0,s8
            goto reswitch;
ffffffffc0205860:	b3e9                	j	ffffffffc020562a <vprintfmt+0x5c>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205862:	00044783          	lbu	a5,0(s0)
ffffffffc0205866:	0007851b          	sext.w	a0,a5
ffffffffc020586a:	d3c9                	beqz	a5,ffffffffc02057ec <vprintfmt+0x21e>
ffffffffc020586c:	00140a13          	addi	s4,s0,1
ffffffffc0205870:	bf2d                	j	ffffffffc02057aa <vprintfmt+0x1dc>
        return va_arg(*ap, int);
ffffffffc0205872:	000a2403          	lw	s0,0(s4)
ffffffffc0205876:	b769                	j	ffffffffc0205800 <vprintfmt+0x232>
        return va_arg(*ap, unsigned int);
ffffffffc0205878:	000a6603          	lwu	a2,0(s4)
ffffffffc020587c:	46a1                	li	a3,8
ffffffffc020587e:	8a3a                	mv	s4,a4
ffffffffc0205880:	bd9d                	j	ffffffffc02056f6 <vprintfmt+0x128>
ffffffffc0205882:	000a6603          	lwu	a2,0(s4)
ffffffffc0205886:	46a9                	li	a3,10
ffffffffc0205888:	8a3a                	mv	s4,a4
ffffffffc020588a:	b5b5                	j	ffffffffc02056f6 <vprintfmt+0x128>
ffffffffc020588c:	000a6603          	lwu	a2,0(s4)
ffffffffc0205890:	46c1                	li	a3,16
ffffffffc0205892:	8a3a                	mv	s4,a4
ffffffffc0205894:	b58d                	j	ffffffffc02056f6 <vprintfmt+0x128>
                    putch(ch, putdat);
ffffffffc0205896:	9902                	jalr	s2
ffffffffc0205898:	bf15                	j	ffffffffc02057cc <vprintfmt+0x1fe>
                putch('-', putdat);
ffffffffc020589a:	85a6                	mv	a1,s1
ffffffffc020589c:	02d00513          	li	a0,45
ffffffffc02058a0:	9902                	jalr	s2
                num = -(long long)num;
ffffffffc02058a2:	40800633          	neg	a2,s0
ffffffffc02058a6:	8a5e                	mv	s4,s7
ffffffffc02058a8:	46a9                	li	a3,10
ffffffffc02058aa:	b5b1                	j	ffffffffc02056f6 <vprintfmt+0x128>
            if (width > 0 && padc != '-') {
ffffffffc02058ac:	01905663          	blez	s9,ffffffffc02058b8 <vprintfmt+0x2ea>
ffffffffc02058b0:	02d00793          	li	a5,45
ffffffffc02058b4:	04fd9263          	bne	s11,a5,ffffffffc02058f8 <vprintfmt+0x32a>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02058b8:	02800793          	li	a5,40
ffffffffc02058bc:	00002a17          	auipc	s4,0x2
ffffffffc02058c0:	d85a0a13          	addi	s4,s4,-635 # ffffffffc0207641 <etext+0x1c11>
ffffffffc02058c4:	02800513          	li	a0,40
ffffffffc02058c8:	b5cd                	j	ffffffffc02057aa <vprintfmt+0x1dc>
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc02058ca:	85ea                	mv	a1,s10
ffffffffc02058cc:	8522                	mv	a0,s0
ffffffffc02058ce:	094000ef          	jal	ffffffffc0205962 <strnlen>
ffffffffc02058d2:	40ac8cbb          	subw	s9,s9,a0
ffffffffc02058d6:	01905963          	blez	s9,ffffffffc02058e8 <vprintfmt+0x31a>
                    putch(padc, putdat);
ffffffffc02058da:	2d81                	sext.w	s11,s11
ffffffffc02058dc:	85a6                	mv	a1,s1
ffffffffc02058de:	856e                	mv	a0,s11
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc02058e0:	3cfd                	addiw	s9,s9,-1
                    putch(padc, putdat);
ffffffffc02058e2:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc02058e4:	fe0c9ce3          	bnez	s9,ffffffffc02058dc <vprintfmt+0x30e>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02058e8:	00044783          	lbu	a5,0(s0)
ffffffffc02058ec:	0007851b          	sext.w	a0,a5
ffffffffc02058f0:	ea079de3          	bnez	a5,ffffffffc02057aa <vprintfmt+0x1dc>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc02058f4:	6a22                	ld	s4,8(sp)
ffffffffc02058f6:	b331                	j	ffffffffc0205602 <vprintfmt+0x34>
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc02058f8:	85ea                	mv	a1,s10
ffffffffc02058fa:	00002517          	auipc	a0,0x2
ffffffffc02058fe:	d4650513          	addi	a0,a0,-698 # ffffffffc0207640 <etext+0x1c10>
ffffffffc0205902:	060000ef          	jal	ffffffffc0205962 <strnlen>
ffffffffc0205906:	40ac8cbb          	subw	s9,s9,a0
                p = "(null)";
ffffffffc020590a:	00002417          	auipc	s0,0x2
ffffffffc020590e:	d3640413          	addi	s0,s0,-714 # ffffffffc0207640 <etext+0x1c10>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205912:	00002a17          	auipc	s4,0x2
ffffffffc0205916:	d2fa0a13          	addi	s4,s4,-721 # ffffffffc0207641 <etext+0x1c11>
ffffffffc020591a:	02800793          	li	a5,40
ffffffffc020591e:	02800513          	li	a0,40
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0205922:	fb904ce3          	bgtz	s9,ffffffffc02058da <vprintfmt+0x30c>
ffffffffc0205926:	b551                	j	ffffffffc02057aa <vprintfmt+0x1dc>

ffffffffc0205928 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205928:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
ffffffffc020592a:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc020592e:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0205930:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205932:	ec06                	sd	ra,24(sp)
ffffffffc0205934:	f83a                	sd	a4,48(sp)
ffffffffc0205936:	fc3e                	sd	a5,56(sp)
ffffffffc0205938:	e0c2                	sd	a6,64(sp)
ffffffffc020593a:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc020593c:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc020593e:	c91ff0ef          	jal	ffffffffc02055ce <vprintfmt>
}
ffffffffc0205942:	60e2                	ld	ra,24(sp)
ffffffffc0205944:	6161                	addi	sp,sp,80
ffffffffc0205946:	8082                	ret

ffffffffc0205948 <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
ffffffffc0205948:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
ffffffffc020594c:	872a                	mv	a4,a0
    size_t cnt = 0;
ffffffffc020594e:	4501                	li	a0,0
    while (*s ++ != '\0') {
ffffffffc0205950:	cb81                	beqz	a5,ffffffffc0205960 <strlen+0x18>
        cnt ++;
ffffffffc0205952:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
ffffffffc0205954:	00a707b3          	add	a5,a4,a0
ffffffffc0205958:	0007c783          	lbu	a5,0(a5)
ffffffffc020595c:	fbfd                	bnez	a5,ffffffffc0205952 <strlen+0xa>
ffffffffc020595e:	8082                	ret
    }
    return cnt;
}
ffffffffc0205960:	8082                	ret

ffffffffc0205962 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
ffffffffc0205962:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
ffffffffc0205964:	e589                	bnez	a1,ffffffffc020596e <strnlen+0xc>
ffffffffc0205966:	a811                	j	ffffffffc020597a <strnlen+0x18>
        cnt ++;
ffffffffc0205968:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
ffffffffc020596a:	00f58863          	beq	a1,a5,ffffffffc020597a <strnlen+0x18>
ffffffffc020596e:	00f50733          	add	a4,a0,a5
ffffffffc0205972:	00074703          	lbu	a4,0(a4)
ffffffffc0205976:	fb6d                	bnez	a4,ffffffffc0205968 <strnlen+0x6>
ffffffffc0205978:	85be                	mv	a1,a5
    }
    return cnt;
}
ffffffffc020597a:	852e                	mv	a0,a1
ffffffffc020597c:	8082                	ret

ffffffffc020597e <strcpy>:
char *
strcpy(char *dst, const char *src) {
#ifdef __HAVE_ARCH_STRCPY
    return __strcpy(dst, src);
#else
    char *p = dst;
ffffffffc020597e:	87aa                	mv	a5,a0
    while ((*p ++ = *src ++) != '\0')
ffffffffc0205980:	0005c703          	lbu	a4,0(a1)
ffffffffc0205984:	0785                	addi	a5,a5,1
ffffffffc0205986:	0585                	addi	a1,a1,1
ffffffffc0205988:	fee78fa3          	sb	a4,-1(a5)
ffffffffc020598c:	fb75                	bnez	a4,ffffffffc0205980 <strcpy+0x2>
        /* nothing */;
    return dst;
#endif /* __HAVE_ARCH_STRCPY */
}
ffffffffc020598e:	8082                	ret

ffffffffc0205990 <strcmp>:
int
strcmp(const char *s1, const char *s2) {
#ifdef __HAVE_ARCH_STRCMP
    return __strcmp(s1, s2);
#else
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0205990:	00054783          	lbu	a5,0(a0)
ffffffffc0205994:	e791                	bnez	a5,ffffffffc02059a0 <strcmp+0x10>
ffffffffc0205996:	a02d                	j	ffffffffc02059c0 <strcmp+0x30>
ffffffffc0205998:	00054783          	lbu	a5,0(a0)
ffffffffc020599c:	cf89                	beqz	a5,ffffffffc02059b6 <strcmp+0x26>
ffffffffc020599e:	85b6                	mv	a1,a3
ffffffffc02059a0:	0005c703          	lbu	a4,0(a1)
        s1 ++, s2 ++;
ffffffffc02059a4:	0505                	addi	a0,a0,1
ffffffffc02059a6:	00158693          	addi	a3,a1,1
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc02059aa:	fef707e3          	beq	a4,a5,ffffffffc0205998 <strcmp+0x8>
    }
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02059ae:	0007851b          	sext.w	a0,a5
#endif /* __HAVE_ARCH_STRCMP */
}
ffffffffc02059b2:	9d19                	subw	a0,a0,a4
ffffffffc02059b4:	8082                	ret
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02059b6:	0015c703          	lbu	a4,1(a1)
ffffffffc02059ba:	4501                	li	a0,0
}
ffffffffc02059bc:	9d19                	subw	a0,a0,a4
ffffffffc02059be:	8082                	ret
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02059c0:	0005c703          	lbu	a4,0(a1)
ffffffffc02059c4:	4501                	li	a0,0
ffffffffc02059c6:	b7f5                	j	ffffffffc02059b2 <strcmp+0x22>

ffffffffc02059c8 <strncmp>:
 * the characters differ, until a terminating null-character is reached, or
 * until @n characters match in both strings, whichever happens first.
 * */
int
strncmp(const char *s1, const char *s2, size_t n) {
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc02059c8:	ce01                	beqz	a2,ffffffffc02059e0 <strncmp+0x18>
ffffffffc02059ca:	00054783          	lbu	a5,0(a0)
        n --, s1 ++, s2 ++;
ffffffffc02059ce:	167d                	addi	a2,a2,-1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc02059d0:	cb91                	beqz	a5,ffffffffc02059e4 <strncmp+0x1c>
ffffffffc02059d2:	0005c703          	lbu	a4,0(a1)
ffffffffc02059d6:	00f71763          	bne	a4,a5,ffffffffc02059e4 <strncmp+0x1c>
        n --, s1 ++, s2 ++;
ffffffffc02059da:	0505                	addi	a0,a0,1
ffffffffc02059dc:	0585                	addi	a1,a1,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc02059de:	f675                	bnez	a2,ffffffffc02059ca <strncmp+0x2>
    }
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02059e0:	4501                	li	a0,0
ffffffffc02059e2:	8082                	ret
ffffffffc02059e4:	00054503          	lbu	a0,0(a0)
ffffffffc02059e8:	0005c783          	lbu	a5,0(a1)
ffffffffc02059ec:	9d1d                	subw	a0,a0,a5
}
ffffffffc02059ee:	8082                	ret

ffffffffc02059f0 <strchr>:
 * The strchr() function returns a pointer to the first occurrence of
 * character in @s. If the value is not found, the function returns 'NULL'.
 * */
char *
strchr(const char *s, char c) {
    while (*s != '\0') {
ffffffffc02059f0:	00054783          	lbu	a5,0(a0)
ffffffffc02059f4:	c799                	beqz	a5,ffffffffc0205a02 <strchr+0x12>
        if (*s == c) {
ffffffffc02059f6:	00f58763          	beq	a1,a5,ffffffffc0205a04 <strchr+0x14>
    while (*s != '\0') {
ffffffffc02059fa:	00154783          	lbu	a5,1(a0)
            return (char *)s;
        }
        s ++;
ffffffffc02059fe:	0505                	addi	a0,a0,1
    while (*s != '\0') {
ffffffffc0205a00:	fbfd                	bnez	a5,ffffffffc02059f6 <strchr+0x6>
    }
    return NULL;
ffffffffc0205a02:	4501                	li	a0,0
}
ffffffffc0205a04:	8082                	ret

ffffffffc0205a06 <memset>:
memset(void *s, char c, size_t n) {
#ifdef __HAVE_ARCH_MEMSET
    return __memset(s, c, n);
#else
    char *p = s;
    while (n -- > 0) {
ffffffffc0205a06:	ca01                	beqz	a2,ffffffffc0205a16 <memset+0x10>
ffffffffc0205a08:	962a                	add	a2,a2,a0
    char *p = s;
ffffffffc0205a0a:	87aa                	mv	a5,a0
        *p ++ = c;
ffffffffc0205a0c:	0785                	addi	a5,a5,1
ffffffffc0205a0e:	feb78fa3          	sb	a1,-1(a5)
    while (n -- > 0) {
ffffffffc0205a12:	fef61de3          	bne	a2,a5,ffffffffc0205a0c <memset+0x6>
    }
    return s;
#endif /* __HAVE_ARCH_MEMSET */
}
ffffffffc0205a16:	8082                	ret

ffffffffc0205a18 <memcpy>:
#ifdef __HAVE_ARCH_MEMCPY
    return __memcpy(dst, src, n);
#else
    const char *s = src;
    char *d = dst;
    while (n -- > 0) {
ffffffffc0205a18:	ca19                	beqz	a2,ffffffffc0205a2e <memcpy+0x16>
ffffffffc0205a1a:	962e                	add	a2,a2,a1
    char *d = dst;
ffffffffc0205a1c:	87aa                	mv	a5,a0
        *d ++ = *s ++;
ffffffffc0205a1e:	0005c703          	lbu	a4,0(a1)
ffffffffc0205a22:	0585                	addi	a1,a1,1
ffffffffc0205a24:	0785                	addi	a5,a5,1
ffffffffc0205a26:	fee78fa3          	sb	a4,-1(a5)
    while (n -- > 0) {
ffffffffc0205a2a:	feb61ae3          	bne	a2,a1,ffffffffc0205a1e <memcpy+0x6>
    }
    return dst;
#endif /* __HAVE_ARCH_MEMCPY */
}
ffffffffc0205a2e:	8082                	ret
