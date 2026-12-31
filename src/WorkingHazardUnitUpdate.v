module hazardunit (
    input clk, reset,
    input MemRead,
    input Jump, Branch, BranchTaken,
    input [4:0] RS1, RS2, RD,
    output controlmux,
    output reg PCen, IFIDen,
    output reg addrSel
);

    localparam [2:0] NoHazard = 3'b000,
                     LoadHazard = 3'b001,
                     JumpState = 3'b010,
                     Branch0 = 3'b011,
                     Branch1 = 3'b100;

    reg [2:0] state, next_state;
    reg bubble;
    wire LdHazard;

    assign LdHazard = MemRead && (RD != 5'b0) && ((RD == RS1) || (RD == RS2));
    assign controlmux = ~bubble;

    always @(posedge clk) begin
        if (reset)
            state <= NoHazard;
        else
            state <= next_state;
    end

    always @(*) begin
        next_state = NoHazard;
        PCen = 1'b1;
        IFIDen = 1'b1;
        bubble = 1'b0;
        addrSel = 1'b0;

        case (state)
            NoHazard: begin
                if (LdHazard) begin
                    next_state = LoadHazard;
                    PCen = 1'b0;
                    IFIDen = 1'b0;
                    bubble = 1'b1;
                end else if (Branch) begin
                    next_state = Branch0;
                end else if (Jump) begin
                    next_state = JumpState;
                    PCen = 1'b0;
                end
            end

            LoadHazard: begin
                if (Branch) begin
                    next_state = Branch0;
                end else if (Jump) begin
                    next_state = JumpState;
                    PCen = 1'b0;
                end
            end

            Branch0: begin
                if (BranchTaken) begin
                    next_state = Branch1;
                    IFIDen = 1'b0;
                    bubble = 1'b1;
                    addrSel = 1'b1;
                end
            end

            Branch1: begin
                bubble = 1'b1;
            end

            JumpState: begin
                next_state = Branch1;
                IFIDen = 1'b0;
                bubble = 1'b1;
                addrSel = 1'b1;
            end

            default: next_state = NoHazard;
        endcase
    end

endmodule
