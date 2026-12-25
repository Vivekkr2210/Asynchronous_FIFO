#!/bin/bash

#use verilator to compile and generate simulation files 

verilator --binary -j 0 -Wall async_fifo.v read_pointer.v write_pointer.v synchronizer.v empty_logic.v full_logic.v async_fifo_tb.v --top async_fifo_tb --timing --trace --CFLAGS "-std=c++20"

#Enter the object directory

cd obj_dir || { echo "obj_dir not found "; exit 1; }

# compile simulation binary 

make -f Vasync_fifo_tb.mk Vasync_fifo_tb || { echo "Compilation failed" ; exit 1; }

# Run simulation 
./Vasync_fifo_tb || { echo "Simulation failed " ; exit 1; }

# Launch GTKWave to view waveform
gtkwave async_fifo.vcd

