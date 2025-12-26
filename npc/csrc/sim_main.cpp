#include <stdio.h>
#include <stdlib.h>
#include <assert.h>

#include "Vtop.h"
#include "verilated.h"

//#include "verilated_vcd_c.h"
#include "verilated_fst_c.h"

#include <nvboard.h>
void nvboard_bind_all_pins(Vtop* top);

const vluint64_t sim_time = 100;

Vtop* top;

void single_cycle() {
  top->clk = 0; top->eval();
  top->clk = 1; top->eval();
}

void reset(int n) {
  top->rst = 1;
  while (n -- > 0) single_cycle();
  top->rst = 0;
}

int main(int argc, char** argv) {
    VerilatedContext* contextp = new VerilatedContext; // Create a new Verilated context
    contextp->commandArgs(argc, argv); // Pass command line args to context
    top = new Vtop{contextp}; // Create instance of module

    // verilate trace setup
    Verilated::traceEverOn(true); // Enable tracing
    //VerilatedVcdC* tfp = new VerilatedVcdC; // Create VCD trace object
    VerilatedFstC* tfp = new VerilatedFstC; // Create FST trace object
    top->trace(tfp, 99);  // Trace 99 levels of hierarchy (or see below)
    // tfp->dumpvars(1, "t");  // trace 1 level under "t"
    tfp->open("build/obj_dir/simx.fst");

    // Initialize nvboard
    nvboard_bind_all_pins(top);
    nvboard_init();

    reset(10);  // 复位10个周期
    while (!contextp->gotFinish()) { //contextp->time() < sim_time && 
        nvboard_update();
        
        single_cycle();   

        contextp->timeInc(1); // Increment simulation time by 1 time unit
        top->eval(); 
        tfp->dump(contextp->time()); // Dump variables to VCD file

    }

    delete top;
    delete contextp;
    tfp->close();

    return 0;
}

