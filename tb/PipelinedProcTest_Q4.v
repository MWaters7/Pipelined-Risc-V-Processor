module PipelinedProcTest();
    reg clk;
    reg reset;
    reg [63:0] initialPC;
    wire [63:0] WriteData, DataAdr;
    wire MemWrite;

    reg [9:0] passed;
    integer fails;

    Pipeline dut(clk, reset, initialPC, WriteData, DataAdr, MemWrite);

    initial begin
        initialPC = 64'h00;
        passed = 10'b0;
        fails = 0;
        reset = 1;
        #12 reset = 0;
    end

    always begin
        clk = 1; #5; clk = 0; #5;
    end

    always @(negedge clk) begin
        if (!reset && MemWrite) begin
            case (DataAdr)
                64'd0:  if (WriteData == 64'd0)  passed[0] = 1; else begin fails = fails + 1; $display("FAIL Mem[0]: %0d", WriteData); end
                64'd4:  if (WriteData == 64'd1)  passed[1] = 1; else begin fails = fails + 1; $display("FAIL Mem[4]: %0d", WriteData); end
                64'd8:  if (WriteData == 64'd1)  passed[2] = 1; else begin fails = fails + 1; $display("FAIL Mem[8]: %0d", WriteData); end
                64'd12: if (WriteData == 64'd2)  passed[3] = 1; else begin fails = fails + 1; $display("FAIL Mem[12]: %0d", WriteData); end
                64'd16: if (WriteData == 64'd3)  passed[4] = 1; else begin fails = fails + 1; $display("FAIL Mem[16]: %0d", WriteData); end
                64'd20: if (WriteData == 64'd3)  passed[5] = 1; else begin fails = fails + 1; $display("FAIL X5: %0d", WriteData); end
                64'd24: if (WriteData == 64'd5)  passed[6] = 1; else begin fails = fails + 1; $display("FAIL X6: %0d", WriteData); end
                64'd28: if (WriteData == 64'd2)  passed[7] = 1; else begin fails = fails + 1; $display("FAIL X7: %0d", WriteData); end
                64'd32: if (WriteData == 64'd0)  passed[8] = 1; else begin fails = fails + 1; $display("FAIL X8: %0d", WriteData); end
                64'd36: if (WriteData == 64'd16) passed[9] = 1; else begin fails = fails + 1; $display("FAIL X9: %0d", WriteData); end
            endcase
        end
    end

    initial begin
        #1000;
        if (passed == 10'h3ff && fails == 0)
            $display("ALL 10 CHECKS PASSED");
        else
            $display("DONE: passed=%b fails=%0d", passed, fails);
        $finish;
    end
endmodule
