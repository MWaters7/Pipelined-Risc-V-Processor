module IDU (
    input clk,
    input reset,
    input RegWrite,
    input [31:0] Instruction,
    input [63:0] WriteData,
    input [4:0] Rd,
    input [4:0] RD,
    input Memread,
    input BranchTaken,
    output [63:0] RD1,
    output [63:0] RD2,
    output [63:0] immediatevalue,
    output [4:0] rd,
    output [3:0] ALUcontrolinput,
    output [8:0] control,
    output [4:0] RS1,
    output [4:0] RS2,
    output PC_En,
    output IFID_En,
    output addrSel
);

    wire controlmux;
    wire [1:0] ALUop;
    wire ALUSrc, MemtoReg, Regwrite, MemRead, MemWrite, Branch, jump;

    assign RS1 = Instruction[19:15];
    assign RS2 = Instruction[24:20];

    hazardunit HazardUnit(
        clk, reset, Memread, jump, Branch, BranchTaken,
        RS1, RS2, RD, controlmux, PC_En, IFID_En, addrSel
    );

    mainController Controller(
        Instruction[6:0], ALUSrc, MemtoReg, Regwrite,
        MemRead, MemWrite, Branch, jump, ALUop
    );

    Registerfile RegisterFile(clk, RegWrite, RS1, RS2, Rd, WriteData, RD1, RD2);
    immediategeneration SignExtender(Instruction, immediatevalue);

    assign control = controlmux ? {ALUSrc, MemtoReg, Regwrite, MemRead, MemWrite, Branch, jump, ALUop} : 9'b0;
    assign ALUcontrolinput = {Instruction[30], Instruction[14:12]};
    assign rd = controlmux ? Instruction[11:7] : 5'b0;

endmodule
