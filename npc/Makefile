TOPNAME ?= top
NXDC_FILES = constr/top.nxdc
INC_PATH ?= $(NVBOARD_HOME)/usr/include   # include additional include paths if needed

VERILATOR = verilator
VERILATOR_CFLAGS += -MMD --build -cc  \
				-O3 --x-assign fast --x-initial fast --noassert \
				--cc --exe --build -Wall --trace-fst \
				-Wno-DECLFILENAME \
            	-Wno-UNUSEDSIGNAL # suppress unused signal warnings 以及文件名警告。


BUILD_DIR = ./build
BIN = $(BUILD_DIR)/$(TOPNAME)
OBJ_DIR = $(BUILD_DIR)/obj_dir
TRACE_OUT := $(OBJ_DIR)/simx.fst

SRC ?= $(shell find ./csrc -name '*.cpp') $(shell find ./vsrc -name '*.v')

#NVBoard
default: $(BIN)

$(shell mkdir -p $(BUILD_DIR)) # create build directory behind BUILD_DIR

# constraint file 引脚绑定
SRC_AUTO_BIND = $(abspath $(BUILD_DIR)/auto_bind.cpp)
$(SRC_AUTO_BIND): $(NXDC_FILES)
	python3 $(NVBOARD_HOME)/scripts/auto_pin_bind.py $^ $@

# project source
VSRCS = $(shell find $(abspath ./vsrc) -name "*.v")
CSRCS = $(shell find $(abspath ./csrc) -name "*.c" -or -name "*.cc" -or -name "*.cpp")
CSRCS += $(SRC_AUTO_BIND)

# rules for NVBoard
include $(NVBOARD_HOME)/scripts/nvboard.mk

# rules for verilator
INCFLAGS = $(addprefix -I, $(INC_PATH))
CXXFLAGS += $(INCFLAGS) -DTOP_NAME="\"V$(TOPNAME)\""

$(BIN): $(VSRCS) $(CSRCS) $(NVBOARD_ARCHIVE)
	@rm -rf $(OBJ_DIR)
	$(call git_commit, "sim RTL") # DO NOT REMOVE THIS LINE!!!
	$(VERILATOR) $(VERILATOR_CFLAGS) \
		--top-module $(TOPNAME) $^ \
		$(addprefix -CFLAGS , $(CXXFLAGS)) $(addprefix -LDFLAGS , $(LDFLAGS)) \
		--Mdir $(OBJ_DIR) --exe -o $(abspath $(BIN))

all: default

sim: $(BIN)
	@echo "Running simulation..."
	$(BIN)

	$(call git_commit, "sim RTL") # DO NOT REMOVE THIS LINE!!!

wave: $(TRACE_OUT)
	gtkwave $(TRACE_OUT)

$(TRACE_OUT) : $(BIN)
	@echo "Generating wave file..."
	$(BIN)

run: $(BIN)
	@$^

clean:
	rm -rf $(BUILD_DIR)

.PHONY: default all clean run

include ../Makefile
