# Verification results

## Functional simulation
Tool: Verilator 5.54, using the supplied self-checking integration testbench.

```
CHECKPOINT: 00:00:59
CHECKPOINT: 00:01:00
CHECKPOINT: 00:59:59
CHECKPOINT: 01:00:00
CHECKPOINT: 23:59:59
CHECKPOINT: 00:00:00
PASS: divider, all 86401 seconds, carries, BCD and reset.
```

The test passed at four input cycles per simulated second. The test also verifies that the asynchronous reset clears the output away from a rising clock edge.

## Generic RTL synthesis
Tool: Yosys 0.72 (YoWASP), default 50 MHz divider parameter.

- Hierarchy elaborated successfully.
- Generic synthesis completed; `check -assert` reported 0 problems.
- Design hierarchy totals: 294 generic cells (including 43 flip-flops), excluding submodule containers.
- Generic synthesis is not a technology-mapped ASIC area or timing result. No PDK or physical layout was used.
