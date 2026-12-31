module forwarding (
    input RegWrite_MEM,
    input RegWrite_WB,
    input [4:0] RS1,
    input [4:0] RS2,
    input [4:0] RD1,
    input [4:0] RD2,
    output reg [1:0] ForwardA,
    output reg [1:0] ForwardB
);

    always @(*) begin
        if (RegWrite_MEM && RD1 != 5'b0 && RD1 == RS1)
            ForwardA = 2'b10;
        else if (RegWrite_WB && RD2 != 5'b0 && RD2 == RS1)
            ForwardA = 2'b01;
        else
            ForwardA = 2'b00;

        if (RegWrite_MEM && RD1 != 5'b0 && RD1 == RS2)
            ForwardB = 2'b10;
        else if (RegWrite_WB && RD2 != 5'b0 && RD2 == RS2)
            ForwardB = 2'b01;
        else
            ForwardB = 2'b00;
    end

endmodule
