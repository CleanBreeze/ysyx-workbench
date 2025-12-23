CC=gcc
CFLAGS=-Wall -g
SOURCES=ex1.c
TARGET=ex1

.PHONY:all clean rebuild

all:$(TARGET)

$(TARGET):$(SOURCES)
	$(CC) $(CFLAGS) -o $@ $^

clean:
	rm -f $(TARGET) *.o

rebuild: clean all