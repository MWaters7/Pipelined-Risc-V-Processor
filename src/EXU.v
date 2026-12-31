module EXU (
    input [63:0] PC,
    input [63:0] RD1,
    input [63:0] RD2,
    input [63:0] Immediatevalue,
    input [3:0] Alucontrolinput,
    input [8:0] controlsignal,
    input RegWrite_MEM,
    input RegWrite_WB,
    input [4:0] RS1,
    input [4:0] RS2,
    input [4:0] Rd2,
    input [4:0] Rd1,
    input [63:0] ALUIN,
    input [63:0] Writedatain,
    output zero,
    output BranchTaken,
    output [63:0] ALUresult,
    output [63:0] branchaddress,
    output [63:0] ForwardedRD2
);

    wire [1:0] ForwardA, ForwardB;
    wire [63:0] immediateout, ALUinput1, MUXout, ALUinput2;
    wire [3:0] Alucontrol;

    forwarding Forwarding(RegWrite_MEM, RegWrite_WB, RS1, RS2, Rd1, Rd2, ForwardA, ForwardB);
    shift Shift(Immediatevalue, immediateout);
    add Add(PC, immediateout, branchaddress);
    MUX1 Mux5(RD1, Writedatain, ALUIN, ForwardA, ALUinput1);
    MUX1 Mux6(RD2, Writedatain, ALUIN, ForwardB, MUXout);
    MUX Mux2(MUXout, Immediatevalue, controlsignal[8], ALUinput2);
    ALUControl ALU_Control(controlsignal[1:0], Alucontrolinput[3], Alucontrolinput[2:0], Alucontrol);
    ALU ALU_Unit(Alucontrol, ALUinput1, ALUinput2, ALUresult, zero);

    assign ForwardedRD2 = MUXout;
    // funct3 001 is bne, otherwise beq
    assign BranchTaken = controlsignal[3] && ((Alucontrolinput[2:0] == 3'b001) ? ~zero : zero);

endmodule
