`timescale 1ns/1ps

module apb_avalon_bridge_tb;
    reg clk = 0;
    reg reset_n = 0;
    reg [1:0] address = 0;
    reg read = 0;
    reg write = 0;
    reg [31:0] writedata = 0;
    reg [3:0] byteenable = 4'hF;
    wire [31:0] readdata;
    wire waitrequest;

    integer index;
    integer apb_write_count = 0;
    reg passed = 0;
    reg [31:0] values [0:3];

    always #10 clk = ~clk;

    apb_avalon_bridge dut (.*);

    always @(posedge clk) begin
        if (dut.penable && !dut.psel)
            $fatal(1, "PENABLE asserted without PSEL");
        if (dut.pready && dut.pwrite)
            apb_write_count <= apb_write_count + 1;
    end

    task avalon_write(input [1:0] word_address, input [31:0] data);
        begin
            @(negedge clk);
            address = word_address;
            writedata = data;
            write = 1;
            read = 0;
            do @(posedge clk); while (waitrequest);
            @(negedge clk);
            write = 0;
            address = 0;
            writedata = 0;
        end
    endtask

    task avalon_read(input [1:0] word_address, input [31:0] expected);
        begin
            @(negedge clk);
            address = word_address;
            read = 1;
            write = 0;
            do @(posedge clk); while (waitrequest);
            if (readdata !== expected)
                $fatal(1, "Read mismatch: word=%0d actual=%08h expected=%08h",
                       word_address, readdata, expected);
            @(negedge clk);
            read = 0;
            address = 0;
        end
    endtask

    initial begin
        values[0] = 32'h00000009;
        values[1] = 32'h03122026;
        values[2] = 32'h4B4F5354;
        values[3] = 32'h564C4144;

        repeat (3) @(negedge clk);
        reset_n = 1;

        for (index = 0; index < 4; index = index + 1)
            avalon_read(index[1:0], 32'h00000000);

        for (index = 0; index < 4; index = index + 1)
            avalon_write(index[1:0], values[index]);

        for (index = 0; index < 4; index = index + 1)
            avalon_read(index[1:0], values[index]);

        if (apb_write_count != 4)
            $fatal(1, "Expected four APB writes, observed %0d", apb_write_count);

        $display("PASS: Avalon-MM writes and reads match all four APB registers");
        passed = 1;
    end

    initial #5000 $fatal(1, "Bridge test timeout");
endmodule
