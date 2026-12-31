module Pipeline (
    input clk, reset,
    input [63:0] initialPC,
    output [63:0] WriteData, DataAdr,
    output MemWrite
);

    wire [63:0] PC, RD1, RD2, Immediate, ALUout, BranchTargetAdd, MemData, PCPlus4, ForwardedRD2, WriteBack;
    wire [31:0] Instruction;
    wire [4:0] W3, RS1, RS2, Rd;
    wire [3:0] Func;
    wire [8:0] Controls;
    wire [2:0] N19;
    wire Zero, BranchTaken, AddSel, addrSel, RegWrite, PCen, FetchNew, Mem2Reg;

    reg [31:0] IF2ID_Instruction;
    reg [63:0] IF2ID_PC;
    reg [63:0] ID2EX_PC, ID2EX_RD1, ID2EX_RD2, ID2EX_Immediate;
    reg [4:0] ID2EX_W3, ID2EX_RS1, ID2EX_RS2;
    reg [3:0] ID2EX_Func;
    reg [8:0] ID2EX_Controls;
    reg [63:0] EX2MeM_ALUout, EX2MeM_BranchTargetAdd, EX2MeM_RD2;
    reg EX2MeM_Zero;
    reg [4:0] EX2MeM_W3;
    reg [5:0] EX2MeM_Controls;
    reg [63:0] MeM2WB_BranchTargetAdd, MeM2WB_MemData, MeM2WB_ALUout;
    reg [2:0] MeM2WB_Controls;
    reg [4:0] MeM2WB_W3;
    reg MeM2WB_AddSel;
    reg ID2EX_PCen, IF2ID_FetchNew;

    always @(posedge clk) begin
        if (reset) begin
            IF2ID_Instruction <= 32'h00000013;
            IF2ID_PC <= initialPC;
            IF2ID_FetchNew <= 1;
            ID2EX_W3 <= 0;
            ID2EX_Controls <= 0;
            EX2MeM_W3 <= 0;
            EX2MeM_Controls <= 0;
            MeM2WB_Controls <= 0;
            MeM2WB_AddSel <= 0;
        end else begin
            if (FetchNew) begin
                IF2ID_Instruction <= Instruction;
                IF2ID_PC <= PC;
            end
            IF2ID_FetchNew <= FetchNew;
            ID2EX_W3 <= W3;
            ID2EX_Controls <= Controls;
            EX2MeM_W3 <= ID2EX_W3;
            EX2MeM_Controls <= ID2EX_Controls[7:2];
            MeM2WB_Controls <= N19;
            MeM2WB_AddSel <= AddSel;
        end

        ID2EX_PC <= IF2ID_PC;
        ID2EX_RD1 <= RD1;
        ID2EX_RD2 <= RD2;
        ID2EX_Immediate <= Immediate;
        ID2EX_Func <= Func;
        ID2EX_RS1 <= RS1;
        ID2EX_RS2 <= RS2;

        EX2MeM_ALUout <= ALUout;
        EX2MeM_BranchTargetAdd <= BranchTargetAdd;
        EX2MeM_RD2 <= ForwardedRD2;
        EX2MeM_Zero <= Zero;

        MeM2WB_BranchTargetAdd <= EX2MeM_BranchTargetAdd;
        MeM2WB_MemData <= MemData;
        MeM2WB_ALUout <= EX2MeM_ALUout;
        MeM2WB_W3 <= EX2MeM_W3;
        ID2EX_PCen <= PCen;
    end

    IFU IF(clk, reset, initialPC, addrSel, PCen, PCPlus4, BranchTargetAdd, PC, Instruction);
    IDU ID(clk, reset, RegWrite, IF2ID_Instruction, WriteBack, Rd, ID2EX_W3, ID2EX_Controls[5], BranchTaken, RD1, RD2, Immediate, W3, Func, Controls, RS1, RS2, PCen, FetchNew, addrSel);
    EXU EX(ID2EX_PC, ID2EX_RD1, ID2EX_RD2, ID2EX_Immediate, ID2EX_Func, ID2EX_Controls, EX2MeM_Controls[4], MeM2WB_Controls[1], ID2EX_RS1, ID2EX_RS2, MeM2WB_W3, EX2MeM_W3, EX2MeM_ALUout, WriteBack, Zero, BranchTaken, ALUout, BranchTargetAdd, ForwardedRD2);
    MeMU MeM(clk, EX2MeM_ALUout, EX2MeM_RD2, EX2MeM_Zero, EX2MeM_Controls, MemData, AddSel);
    WBU WB(MeM2WB_MemData, MeM2WB_ALUout, Mem2Reg, WriteBack);

    assign Mem2Reg = MeM2WB_Controls[2];
    assign N19 = {EX2MeM_Controls[5:4], EX2MeM_Controls[0]};
    assign RegWrite = MeM2WB_Controls[1];
    assign Rd = MeM2WB_W3;
    assign WriteData = EX2MeM_RD2;
    assign DataAdr = EX2MeM_ALUout;
    assign MemWrite = EX2MeM_Controls[2];

endmodule
