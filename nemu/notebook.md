# wave sim & NVboard

example的头文件在Makefile里面写作INC_PATH。
中途用了find命令来查找，但是有两个，usr这个才对。
INC_PATH ?= $(NVBOARD_HOME)/usr/include

fst要在cpp里检查地址是不是对的，不能只看makefile
tfp->open("obj_dir/simx.fst");

试图同时实现NVboard和fst，但是突然发现其实没有时钟，双控开关这个例子不佳。先往后面做吧。嗯，流水灯又能测到了wave了，只是clk恒为1。

感觉有很多矛盾的地方，讲了case和行为建模，马上就说不要用，推荐数据流和结构化

7段数码管NVboard不随引脚绑定的改变而改变。

非阻塞复制需要clk上升沿。

ps2提取数据位错了，所以断码识别不到，计数器也就不生效。逐行检查。\

# LCTHW

详见LCTHW的原则与目标.md

# PA1 jyy

make -nB: -n只打印，-B强制所有
grep -nri --include="*.mk" "echo" ./scripts/

make -nB\
| grep -ve '^\(\#\|echo\|mkdir\)' \
| vim -

set nowrap 

tree . | less 
搜索：输入 /关键词，然后按 Enter，按 n 查找下一个，N 查找上一个。

find . -name "*.c" -o -name "*.h"
find ... | xargs cat | wc -l 
xargs 前面的输出作为参数放在cat后面
wc word count 仅统计行数。

vim . 
打开目录

grep -n main $(find . -name "*.c")
$()类似xargs 将结果作为参数
grep 的g是所有的行，re是正则表达式，p是打印。

find . | xargs grep --color -nse '\<main\>'
--color：高亮显示匹配到的文本。
-n：显示匹配内容所在的行号。
-s：静默模式，不显示错误信息,不存在或无法读取文件.
-e '\<main\>'：指定搜索模式为 '\<main\>'。其中：
\< 和 \> 是单词边界锚点，用于匹配"独立"的单词 main，而不是 maintain 或 domain 等单词的一部分。
main 是要搜索的具体单词。

vim **/nemu-main.c
快速进入。

vim $(fzf)
快速定位并编辑文件。

命令行从不主动兜售，但它们都在那。

ctags -R .
生成一个 tags 文件，包含所有函数、类、变量的定义位置
将光标放在函数名上，按：
Ctrl + ]   # 跳转到定义
Ctrl + T   # 返回上一个位置（跳转回来）
:tag <函数名>   # 直接跳转到指定函数的定义
:tags           # 查看标签栈

jyy的版本还会批评框架代码的不足。()

man getopt_long 可以从标准库中获得例程。

NEMU本质上也是CLI，所以可以接收stdin
/home/qfbz/ysyx-workbench/nemu/build/riscv32-nemu-interpreter
故，可以使用 echo 'q' | /home/qfbz/ysyx-workbench/nemu/build/riscv32-nemu-interpreter
或者 input.txt | /home/qfbz/ysyx-workbench/nemu/build/riscv32-nemu-interpreter
亦或者 /home/qfbz/ysyx-workbench/nemu/build/riscv32-nemu-interpreter > output.txt < input.txt
来编写测试程序。
自动化的测试框架。也可写入Makefile当中。 
甚至vim也可以绑定快捷键一键测试。
对于OJ也可以进行类似的批量测试。

static inline 的两个作用

assert(1)表示正常。

“不readable”背后的故事，jyy vs yzh：
printf("Welcome to %s-NEMU!\n", ANSI_FMT(str(__GUEST_ISA__), ANSI_FG_YELLOW ANSI_BG_RED));

坚持CLI，vim，grep的切换确实一言难尽：
最开始接触，grep确实不错，但一个学期都用，效率太低了。
只要能想到的低效率，一定有天才尝试解决了。

vsc 的 ctrl + P

为c项目配置调试文件

使用gdb的bt调试segmentation fault。
vsc本质就是调用的gdb

## RTFSC
删除welcome()中的assert(0)

sdb.c & cpu-exec.c

```c
三个对调试有用的宏(在nemu/include/debug.h中定义)：

Log()是printf()的升级版, 专门用来输出调试信息, 同时还会输出使用Log()所在的源文件, 行号和函数. 当输出的调试信息过多的时候, 可以很方便地定位到代码中的相关位置
用法: 像 printf 一样使用，传入格式化字符串和参数。
示例:
int a = 10;
Log("The value of a is %d", a);
输出效果 (大致如下):
[src/cpu/cpu-exec.c:55 cpu_exec] The value of a is 10

Assert()是assert()的升级版, 当测试条件为假时, 在assertion fail之前可以输出一些信息
用法: 第一个参数是布尔条件，后面是错误提示信息的格式化字符串和参数。
示例:
void *ptr = malloc(100);
Assert(ptr != NULL, "Memory allocation failed for size %d", 100);
如果 ptr 为空，程序会打印红色错误信息 "Memory allocation failed for size 100" 并触发断言失败（通常会调用 abort() 或进入死循环）。

panic()用于输出信息并结束程序, 相当于无条件的assertion fail
用于处理不可恢复的错误。它相当于无条件的 Assert(0, ...)，直接终止程序并输出错误信息。
用法: 传入格式化字符串和参数，说明发生了什么致命错误。
示例:
if (unknown_instruction) {
    panic("Encountered unknown instruction at pc = 0x%x", pc);
}
程序执行到这里会立即停止，并打印 "Encountered unknown instruction at pc = 0x..."。

总结
想看变量值或程序跑到哪了 -> 用 Log
确信某个条件必须成立，否则程序逻辑有错 -> 用 Assert
程序进入了“不可能到达”的分支或发生了无法挽回的错误 -> 用 panic
```

## GDB

运行控制
run (或 r)：开始运行程序。
continue (或 c)：继续运行程序，直到下一个断点。
next (或 n)：单步执行（不进入函数内部）。
step (或 s)：单步执行（进入函数内部）。
finish：执行直到当前函数返回。
until：执行直到退出循环或到达指定行。
断点管理
break main (或 b main)：在 main 函数入口设置断点。
break 10 (或 b 10)：在当前文件第 10 行设置断点。
break file.c:20：在 file.c 的第 20 行设置断点。
info breakpoints (或 i b)：查看所有断点。
delete 1 (或 d 1)：删除编号为 1 的断点。
disable 1 / enable 1：禁用/启用编号为 1 的断点。
watch var：当变量 var 的值发生变化时暂停（观察点）。
查看信息
list (或 l)：显示源代码。
print var (或 p var)：打印变量 var 的值。
p/x var：以十六进制显示。
p *ptr：打印指针指向的内容。
display var：每次程序暂停时自动显示变量 var 的值。
info locals：显示当前栈帧的所有局部变量。
backtrace (或 bt)：查看函数调用栈（崩溃时非常有用）。
frame 1 (或 f 1)：切换到编号为 1 的栈帧。
内存检查
x/nfu <addr>：检查内存。
n：显示单元个数。
f：显示格式 (x: hex, d: decimal, c: char, i: instruction)。
u：单元大小 (b: byte, h: halfword, w: word, g: giant word)。
示例：x/10xw &array (以十六进制显示数组前 10 个字)。
多进程/多线程调试
info threads：查看所有线程。
thread 2：切换到线程 2。
set follow-fork-mode child：fork 后调试子进程。
set follow-fork-mode parent：fork 后调试父进程（默认）。
文本用户界面 (TUI)
启动时加参数：gdb -tui ./main
在 GDB中切换：按 Ctrl + X 然后按 A。
layout src：显示源码窗口。
layout asm：显示汇编窗口。
layout split：同时显示源码和汇编。

## 优美的退出



这样配置后：
git push -u origin master
git push 会推送到你自己的 GitHub
git pull upstream master 可以用来拉取官方框架的更新。


gpr的定义从哪来：
1. src/isa/riscv32/include/isa-def.h 正如其名。
typedef struct {
  word_t gpr[32]; // <--- 这里定义了 gpr 数组
  vaddr_t pc;
} riscv32_CPU_state;
2. 宏拼接 include/isa.h
这里利用编译选项将通用的 CPU_state 指向特定的架构结构体。
输入: 编译器传入 -D__GUEST_ISA__=riscv32。
代码: typedef concat(__GUEST_ISA__, _CPU_state) CPU_state;
展开后: typedef riscv32_CPU_state CPU_state;
现在，CPU_state 就是 riscv32_CPU_state 的代名词。
3. 全局变量声明
include/cpu/cpu.h

使用配置.vscode/c_cpp_properties.json，告知宏定义和头文件路径
```json
{
    "configurations": [
        {
            "name": "Linux",
            "includePath": [
                "${workspaceFolder}/**",
                "${workspaceFolder}/nemu/include",
                "${workspaceFolder}/nemu/src/isa/riscv32/include"
            ],
            "defines": [
                "__GUEST_ISA__=riscv32",
                "CONFIG_ISA_riscv32" 
            ],
            // ... 其他设置保持不变
        }
    ],
    "version": 4
}
```


内存通过在nemu/src/memory/paddr.c中定义的大数组pmem来模拟. 在客户程序运行的过程中, 总是使用vaddr_read()和vaddr_write() (在nemu/src/memory/vaddr.c中定义)来访问模拟的内存. vaddr, paddr分别代表虚拟地址和物理地址.

paddr.h头文件的添加。
在 NEMU 的构建系统（Makefile）中，通常已经将 include 目录添加到了编译器的头文件搜索路径（-I 选项）中。

这意味着，当你写 #include <...> 时，编译器已经站在 include 门口往里看了。