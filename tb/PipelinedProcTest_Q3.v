module PipelinedProcTest();
    reg clk;
    reg reset;
    reg [63:0] initialPC;
    wire [63:0] WriteData, DataAdr;
    wire MemWrite;

    Pipeline dut(clk, reset, initialPC, WriteData, DataAdr, MemWrite);

    initial begin
        initialPC = 64'h00;
        reset = 1;
        #12 reset = 0;
    end

    always begin
        clk = 1; #5; clk = 0; #5;
    end

    always @(negedge clk) begin
        if (!reset && MemWrite)
            $display("t=%0t addr=%0d data=%0d", $time, DataAdr, WriteData);
    end

    initial #1000 $finish;
endmodule
