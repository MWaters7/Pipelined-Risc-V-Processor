module instructionmemory (
    input [63:0] address,
    output [31:0] RD
);
    reg [31:0] mem1[511:0];

    initial
        $readmemh("riscvtestUpdateBeqBne.txt", mem1);

    assign RD = mem1[address >> 2];
endmodule
