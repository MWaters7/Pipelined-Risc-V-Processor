module DataMemory (
    input clk, MemWrite, MemRead,
    input [63:0] address, WriteData,
    output reg [63:0] ReadData
);
    reg [63:0] mem1[255:0];
    integer i;

    initial begin
        for (i = 0; i <= 12; i = i + 1)
            mem1[i] = i;
    end

    always @(*) begin
        if (MemRead)
            ReadData = mem1[address >> 2]; // 4-byte aligned
        else if (MemWrite)
            mem1[address >> 2] = WriteData;
    end
endmodule
