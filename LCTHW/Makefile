CC=gcc
CFLAGS=-Wall -g
SRCS=$(wildcard *.c)
# 文件名列表.c替换成无后缀
BINS=$(SRCS:.c=)

.PHONY:all clean rebuild run

all:$(BINS)

# 只有一个依赖，更严谨
%: %.c
	$(CC) $(CFLAGS) -o $@ $< 

T ?= ex1
run: $(T)
	@echo "--- Running $(T)"
	./$(T)

val: $(T)
	@echo "--- Valgrind for $(T)"
	valgrind --leak-check=full --track-origins=yes ./$(T)

clean:
	rm -f $(BINS)

rebuild: clean all