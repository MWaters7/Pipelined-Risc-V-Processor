# Pipelined RISC-V Processor

ECE 4700 project at Utah Valley University. Written in Verilog and simulated in Cadence SimVision on Linux.

## Contents
- `src/` has only my modified files: hazard unit (`WorkingHazardUnitUpdate.v`), forwarding unit (`WorkingForwardingUnitUpdate.v`), `ALUControl.v`, `DataMemory.v`, `InstructionMemory.v`, `IDU.v`, `EXU.v`, and `Pipeline.v`.
- `tb/PipelinedProcTest_Q3.v` runs the waveform simulation to `t = 1000`.
- `tb/PipelinedProcTest_Q4.v` checks the Fibonacci writes to `Mem[0-16]` and `X5-X9`.
- `mem/riscvtestUpdateBeqBne.txt` is the 20-line test program.

The remaining files needed to simulate this project were provided by the instructor, so they are not uploaded here.
