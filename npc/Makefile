TOP ?= our
OBJ_DIR ?= obj_dir
TRACE_OUT := $(OBJ_DIR)/simx.fst
SIM_BIN := $(OBJ_DIR)/V$(TOP)

SRC ?= $(shell find ./csrc -name '*.cpp') $(shell find ./vsrc -name '*.v')

all: sim wave
	@echo "sim and wave"

sim: $(SIM_BIN)
	@echo "Running simulation..."
	$(SIM_BIN)

	$(call git_commit, "sim RTL") # DO NOT REMOVE THIS LINE!!!

$(SIM_BIN): $(SRC)
	verilator --cc --exe --build -Wall --trace-fst $(SRC)

wave: $(TRACE_OUT)
	gtkwave $(TRACE_OUT)

$(TRACE_OUT): $(SIM_BIN)
	$(SIM_BIN)

clean:
	rm -rf $(OBJ_DIR)

include ../Makefile
