#all:
#	verilator --cc --exe --build -j 0 -Wall sim_main.cpp our.v --trace-fst
#	 '/home/qfbz/ysyx-workbench/test_our/obj_dir/Vour'
#	  gtkwave '/home/qfbz/ysyx-workbench/test_our/obj_dir/simx.fst'
#
TOP ?= our
SRC ?= sim_main.cpp $(TOP).v
OBJ_DIR ?= obj_dir
TRACE_FMT ?= fst

SIM_BIN := $(OBJ_DIR)/V$(TOP)
TRACE_OUT := $(OBJ_DIR)/simx.$(TRACE_FMT)

all: run wave

sim: all

run: $(SIM_BIN)
	$(SIM_BIN)

$(SIM_BIN): $(SRC)
	verilator --cc --exe --build -Wall --trace-fst $(SRC)

wave: $(TRACE_OUT)
	gtkwave $(TRACE_OUT)

$(TRACE_OUT): $(SIM_BIN)
	$(SIM_BIN)

clean:
	rm -rf $(OBJ_DIR)

.PHONY: all run wave clean
