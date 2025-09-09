        # qemu -kernel loads the kernel at 0x80000000
        # and causes each hart (i.e. CPU) to jump there.
        # kernel.ld causes the following code to
        # be placed at 0x80000000.
.section .text
.global _entry #将_entry标签声明为全局可见，使连接器可见，设置为整个程序的入口点
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0 #sp是栈指针寄存器，la指令将stack0的地址加载到sp寄存器中 ，stack0在start.c中声明
        li a0, 1024*4 #a0是通用寄存器，暂时用于存放每个CPU的栈大小，这里是4096字节
        csrr a1, mhartid #mhartid 是一个特殊的控制状态寄存器，
                         #里面存放着当前执行代码的 CPU 核心的唯一 ID（比如 0, 1, 2...）。这行代码读取当前核心的 ID，并将其存放到通用寄存器 a1 中。
        addi a1, a1, 1 #因为栈是从高地址向低地址增长的，所以要把当前CPU的ID加1,同时避免出现0乘为0的情况
        mul a0, a0, a1 #计算出当前CPU的栈顶位置
        add sp, sp, a0 #sp的最终地址stack0 + (4096 * (hartid + 1))
        # jump to start() in start.c
        call start #将程序的控制权交给C语言，汇编语言的简单启动结束
spin:
        j spin #如果C语言的start函数返回了，就会进入一个无限循环，防止程序继续执行到未定义的区域一般来说是不会返回的。
