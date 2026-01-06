/***************************************************************************************
* Copyright (c) 2014-2024 Zihao Yu, Nanjing University
*
* NEMU is licensed under Mulan PSL v2.
* You can use this software according to the terms and conditions of the Mulan PSL v2.
* You may obtain a copy of Mulan PSL v2 at:
*          http://license.coscl.org.cn/MulanPSL2
*
* THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
* EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
* MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
*
* See the Mulan PSL v2 for more details.
***************************************************************************************/

#include <isa.h>
#include <cpu/cpu.h>
#include <readline/readline.h>
#include <readline/history.h>
#include "sdb.h"
#include "utils.h" //NEMUState
#include "memory/paddr.h" //paddr_read

static int is_batch_mode = false;

void init_regex();
void init_wp_pool();

/* We use the `readline' library to provide more flexibility to read from stdin. */
static char* rl_gets() {
  static char *line_read = NULL;

  if (line_read) {
    free(line_read);
    line_read = NULL;
  }

  line_read = readline("(nemu) ");

  if (line_read && *line_read) {
    add_history(line_read);
  }

  return line_read;
}

static int cmd_c(char *args) {
  cpu_exec(-1); //执行最大数量的指令，即一直运行，continue
  return 0;
}


static int cmd_q(char *args) {
  nemu_state.state = NEMU_QUIT; //include <utils.h>
  return -1;
}

static int cmd_si(char *args) {
  /* 找到第一个非分隔符的字符座位token的起点，NULL表示继续解析上一次未处理完的字符串，这里应该指的是sdb_mainloop中的strtok */
  char *arg = strtok(NULL, " "); 

  if (arg == NULL) {
    cpu_exec(1);
  }
  else {
    cpu_exec(atoi(arg));
  }
  return 0;
}

static int cmd_info(char *args) {
  char *arg = strtok(NULL, " "); 

  if (strcmp(arg,"r") == 0) {
    isa_reg_display();
  }
  else if (strcmp(arg,"w") == 0) {

  }
  return 0;
}

//x 10 0x80000000
static int cmd_x(char *args) {
  char *arg = strtok(NULL, " "); 
  int N;
  sscanf(arg, "%d", &N);

  arg = strtok(NULL, " "); 
  paddr_t EXPR; //typedef MUXDEF(PMEM64, uint64_t, uint32_t) paddr_t;
  sscanf(arg, "%x", &EXPR);
  Log("The value of a is %d %x", N, EXPR);
  int i;
  for(i = 0; i < N; i++){
    //paddr_read(paddr_t addr, int len);  // include <paddr.h>
    printf("0x%08x\n", paddr_read(EXPR+i*4, 4));  //说实话这一块读的有点迷迷糊糊的，主要还是看内存这块的文件。
    //printf();form EXPR to N bytes;
  }
  return 0;
}

static int cmd_help(char *args);

static struct {
  const char *name;
  const char *description;
  int (*handler) (char *); // 一个指针指向 接受char *类型的参数的函数，返回int。
} cmd_table [] = {
  { "help", "Display information about all supported commands", cmd_help },
  { "c", "Continue the execution of the program", cmd_c },
  { "q", "Exit NEMU", cmd_q },

  /* TODO: Add more commands */
  { "si", "simulate by N steps", cmd_si },
  { "info", "info r 打印寄存器状态 info w 打印监视点信息(暂未实现)", cmd_info },
  { "x", "求出表达式EXPR的值, 将结果作为起始内存地址, 以十六进制形式输出连续的N个4字节", cmd_x },
};

#define NR_CMD ARRLEN(cmd_table)

static int cmd_help(char *args) {
  /* extract the first argument */
  char *arg = strtok(NULL, " ");
  int i;

  if (arg == NULL) {
    /* no argument given */
    for (i = 0; i < NR_CMD; i ++) {
      printf("%s - %s\n", cmd_table[i].name, cmd_table[i].description);
    }
  }
  else {
    for (i = 0; i < NR_CMD; i ++) {
      if (strcmp(arg, cmd_table[i].name) == 0) {
        printf("%s - %s\n", cmd_table[i].name, cmd_table[i].description);
        return 0;
      }
    }
    printf("Unknown command '%s'\n", arg);
  }
  return 0;
}

void sdb_set_batch_mode() {
  is_batch_mode = true;
}

// 典型的 REPL（Read-Eval-Print Loop，读取-求值-打印循环）结构
void sdb_mainloop() {
  // 批处理模式，不进入交互界面。执行c，一直运行到结束
  if (is_batch_mode) { 
    cmd_c(NULL); 
    return;
  }

  // read
  for (char *str; (str = rl_gets()) != NULL; ) { // 行编辑的readline
    char *str_end = str + strlen(str);

    /* extract the first token as the command */
    char *cmd = strtok(str, " ");
    if (cmd == NULL) { continue; }

    /* treat the remaining string as the arguments,
     * which may need further parsing
     */
    char *args = cmd + strlen(cmd) + 1;
    if (args >= str_end) {
      args = NULL;
    }

#ifdef CONFIG_DEVICE
    extern void sdl_clear_event_queue();
    sdl_clear_event_queue();
#endif

    int i;
    for (i = 0; i < NR_CMD; i ++) {
      if (strcmp(cmd, cmd_table[i].name) == 0) {
        if (cmd_table[i].handler(args) < 0) { return; } //handler()回调函数。隐式解引用。显式：(*handler)(args)
        break;
      }
    }

    if (i == NR_CMD) { printf("Unknown command '%s'\n", cmd); }
  }
}

void init_sdb() {
  /* Compile the regular expressions. */
  init_regex();

  /* Initialize the watchpoint pool. */
  init_wp_pool();
}
