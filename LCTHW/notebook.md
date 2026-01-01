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

# PA1

