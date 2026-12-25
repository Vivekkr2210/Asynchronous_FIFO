# Asynchronous FIFO (Verilog)

A parameterized dual-clock **Asynchronous FIFO** implemented in Verilog HDL with Gray-coded pointers and two-stage flip-flop clock-domain crossing (CDC) synchronizers, simulated and verified using **Verilator** and **GTKWave**.

## Features

- Parameterized data width (`DATA_WIDTH`) and address width (`ADDR_WIDTH`, giving depth `2^ADDR_WIDTH`)
- Independent write and read clock domains
- Dual-port register-array memory
- Binary pointers for memory addressing and Gray-coded pointers for safe CDC
- Two-stage flip-flop synchronizers annotated with `(* ASYNC_REG = "TRUE" *)`
- Full and empty flag generation using Gray-code comparison
- Self-checking Verilog testbench with waveform dumping (`async_fifo.vcd`)

## Design Specifications

| Parameter / Setting | Value |
| --- | --- |
| Data Width (`DATA_WIDTH`) | 8 bits (default) |
| Address Width (`ADDR_WIDTH`) | 3 bits (default) |
| FIFO Depth (`DEPTH`) | 8 words (`1 << ADDR_WIDTH`) |
| Pointer Width (`PTR_WIDTH`) | 4 bits (`ADDR_WIDTH + 1`) |
| Pointer Encoding | Binary & Gray code |
| Synchronizer Depth | 2 flip-flop stages |
| Reset | Active-high |
| Write Clock Period (TB) | 10 ns (100 MHz) |
| Read Clock Period (TB) | 14 ns (~71.4 MHz) |

## Architecture

```mermaid
flowchart LR
    subgraph WCLK["Write Clock Domain (write_clk)"]
        WP["write_pointer"]
        FL["full_logic"]
        WP --- FL
    end

    MEM["Dual-Port Memory<br/>mem[0:DEPTH-1]"]

    subgraph RCLK["Read Clock Domain (read_clk)"]
        RP["read_pointer"]
        EL["empty_logic"]
        RP --- EL
    end

    SW2R["synchronizer (2-FF)<br/>SYNC_W2R"]
    SR2W["synchronizer (2-FF)<br/>SYNC_R2W"]

    WP -- "wbin[ADDR_WIDTH-1:0]" --> MEM
    WP -- "wgray" --> SW2R --> RP
    RP -- "rbin[ADDR_WIDTH-1:0]" --> MEM
    RP -- "rgray" --> SR2W --> WP
    MEM -- "read_data" --> RCLK
```

### Top-Level Interface (`async_fifo`)

| Port | Direction | Width | Description |
| --- | --- | --- | --- |
| `write_clk` | `input` | 1 | Write clock |
| `read_clk` | `input` | 1 | Read clock |
| `reset` | `input` | 1 | Active-high reset |
| `write_en` | `input` | 1 | Write enable (ignored when `full` is asserted) |
| `read_en` | `input` | 1 | Read enable (ignored when `empty` is asserted) |
| `write_data` | `input` | `DATA_WIDTH` | Input data word |
| `read_data` | `output` | `DATA_WIDTH` | Output data word |
| `full` | `output` | 1 | FIFO full flag (write domain) |
| `empty` | `output` | 1 | FIFO empty flag (read domain) |

## Repository Structure

```text
async_fifo/
├── async_fifo.v       # Top-level module (memory, pointer handlers, synchronizers)
├── write_pointer.v    # Write pointer controller and full_logic instance
├── read_pointer.v     # Read pointer controller and empty_logic instance
├── synchronizer.v     # Parameterized 2-stage CDC synchronizer
├── full_logic.v       # Gray-code full flag comparison logic
├── empty_logic.v      # Gray-code empty flag comparison logic
├── async_fifo_tb.v    # Self-checking testbench
├── run.sh             # Verilator compile, simulate, and GTKWave script
├── specs.txt          # Design specifications and testbench checklist
├── waveform.png       # GTKWave simulation waveform
└── Async FIFO.pdf     # Handwritten design notes and architecture diagrams (9 pages)
```

## Simulation & Verification

### Prerequisites

- [Verilator](https://verilator.org/) (verified with Verilator 5.038)
- `make` and a C++20-capable compiler
- [GTKWave](https://gtkwave.sourceforge.net/) (optional, for viewing `.vcd` waveforms)

### Run Simulation

Using the helper script (compiles, runs simulation, and opens GTKWave):

```bash
./run.sh
```

Or run headless (without launching GTKWave):

```bash
verilator --binary -j 0 -Wall -Wno-fatal \
  async_fifo.v read_pointer.v write_pointer.v \
  synchronizer.v empty_logic.v full_logic.v async_fifo_tb.v \
  --top async_fifo_tb --timing --trace --CFLAGS "-std=c++20"

./obj_dir/Vasync_fifo_tb
```

> **Note:** `-Wno-fatal` lets Verilator build past non-fatal `-Wall` lint warnings (`WIDTHEXPAND`, `UNUSEDSIGNAL`, and `SYNCASYNCNET`).

### Testbench Sequence

1. Generates independent clocks (`write_clk`: 10 ns period, `read_clk`: 14 ns period).
2. Asserts and releases `reset`.
3. Writes 8 words (`8'h11` through `8'h88`) into the FIFO.
4. Verifies `full` is asserted.
5. Waits for write-to-read pointer synchronization (`4` `read_clk` cycles).
6. Reads back all 8 words and checks each against expected data.
7. Verifies `empty` is asserted.
8. Reports `PASS COUNT` and `FAIL COUNT`.

### Expected Output

```text
PASS: FIFO FULL
PASS: Expected = 11  | Received = 11
PASS: Expected = 22  | Received = 22
PASS: Expected = 33  | Received = 33
PASS: Expected = 44  | Received = 44
PASS: Expected = 55  | Received = 55
PASS: Expected = 66  | Received = 66
PASS: Expected = 77  | Received = 77
PASS: Expected = 88  | Received = 88
PASS: FIFO EMPTY
=====================================
PASS COUNT = 10
FAIL COUNT = 0
======================================
```

### Waveform

![Asynchronous FIFO Simulation Waveform](waveform.png)
