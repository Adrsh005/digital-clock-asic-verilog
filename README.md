# Digital Clock ASIC RTL Design (HH:MM:SS)

A 24-hour digital clock in synthesizable Verilog, following the supplied academic RTL interface agreement. This is a reference implementation of the five-block architecture, with a board-independent top level and self-checking verification.

The 12-hour reference diagram illustrates the cascaded counter/display idea; the final interface specification requires the 24-hour range (00–23) and six BCD digit outputs.

## Architecture

```mermaid
flowchart LR
    C[System clock] --> T[tick_gen]
    T -->|tick_1s| S[seconds_counter]
    S -->|min_tick| M[minutes_counter]
    M -->|hour_tick| H[hours_counter]
    S --> D[display_ctrl]
    M --> D
    H --> D
    D --> O[HH:MM:SS BCD]
```

Every sequential block uses the same `clk` and active-low asynchronous reset `rst_n`. Carry signals are single-cycle enables, not separate clocks. They are asserted before the rollover edge so the next time unit updates on that same edge.

| RTL file | Function |
|---|---|
| `tick_gen.v` | One-second enable, parameterized by system clock frequency |
| `seconds_counter.v` | Mod-60 seconds counter and minute carry |
| `minutes_counter.v` | Mod-60 minutes counter and hour carry |
| `hours_counter.v` | Mod-24 hours counter |
| `display_ctrl.v` | Binary-to-BCD conversion with constant comparisons/subtractions |
| `digital_clock_top.v` | Integrates the five blocks and exposes six BCD digits |

## Interface

- **Inputs:** `clk`, `rst_n`.
- **Parameter:** `CLK_FREQ_HZ` (positive integer; default 50,000,000).
- **Outputs:** `hour_tens`, `hour_ones`, `min_tens`, `min_ones`, `sec_tens`, `sec_ones` (4 bits each).

Reset produces 00:00:00. The clock increments through 23:59:59 and wraps to 00:00:00. For example, 14:35:48 is exposed as the digits 1, 4, 3, 5, 4, 8. A physical seven-segment decoder or display driver is an optional downstream peripheral and is not part of the frozen interface.

## Run verification

Install Icarus Verilog (or Verilator), GNU Make, and Yosys. See the [official Yosys download page](https://yosyshq.net/yosys/download.html).

```sh
make test  # Icarus Verilog
make wave  # Generate build/digital_clock.vcd for GTKWave
make synth # Yosys generic synthesis and structural checks
```

With Verilator:

```sh
mkdir -p build
verilator --binary --timing --trace --top-module tb_digital_clock_top \
  -Wno-fatal --Mdir build/obj_dir -o sim_clock rtl/*.v tb/tb_digital_clock_top.v
build/obj_dir/sim_clock
```

The self-checking integration test uses a four-cycle simulated second and validates all 86,401 seconds spanning a full day plus one second, the hold behavior between ticks, each carry pulse, all BCD outputs, and asynchronous reset.

## ASIC synthesis

`scripts/synth.ys` reads the RTL, checks the hierarchy, performs generic logic synthesis, checks the resulting design, prints cell statistics, and exports Verilog/JSON netlists. Use a PDK-specific Liberty library and timing constraints for technology mapping and static timing analysis. Generic synthesis is not a claim of ASIC timing closure, physical implementation or sign-off.

## Reference and scope

The implementation uses the module/port names from the academic Digital Clock ASIC Design RTL interface agreement. The source is a new reference implementation, not a copy of previously authored project source or a physical ASIC layout. The internal academic document is not included.

## Verified results

The integration test passed every tick and carry over a complete 24-hour cycle plus an additional second. Yosys 0.72 completed generic synthesis with no structural problems. The evidence below is generated from real tool output and the recorded VCD trace (not mock simulation screens).

![Verilator simulation output](screenshots/01_simulation_results.png)

![Midnight rollover waveform](screenshots/02_midnight_rollover_waveform.png)

![Yosys generic synthesis results](screenshots/03_yosys_synthesis.png)

For the underlying tool outputs, see [simulation log](reports/simulation_log.txt), [synthesis log](reports/yosys_synthesis_log.txt) and [verification notes](reports/verification.md).
