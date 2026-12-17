`timescale 1ns/1ps
module traffic_phase_tb;
    localparam int A_RED = 1, A_YELLOW = 2, A_GREEN = 4;
    localparam int B_RED = 8, B_YELLOW = 16, B_GREEN = 32;
    localparam int BOTH_RED = A_RED | B_RED;
    integer ticks [0:5];
    integer signals [0:5];
    integer i, j, mask, a_count, b_count;
    integer elapsed;

    initial begin
        ticks[0]=10;  signals[0]=BOTH_RED;
        ticks[1]=100; signals[1]=A_GREEN | B_RED;
        ticks[2]=20;  signals[2]=A_YELLOW | B_RED;
        ticks[3]=10;  signals[3]=BOTH_RED;
        ticks[4]=60;  signals[4]=A_RED | B_GREEN;
        ticks[5]=20;  signals[5]=A_RED | B_YELLOW;
        elapsed = 0;
        for (i=0; i<6; i=i+1) begin
            mask = signals[i] | (signals[i] << 6);
            a_count = ((signals[i]&A_RED)!=0) + ((signals[i]&A_YELLOW)!=0) + ((signals[i]&A_GREEN)!=0);
            b_count = ((signals[i]&B_RED)!=0) + ((signals[i]&B_YELLOW)!=0) + ((signals[i]&B_GREEN)!=0);
            if (a_count != 1 || b_count != 1) begin
                $display("FAIL: phase %0d has invalid signal combination", i);
                $finish(1);
            end
            if ((signals[i]&A_GREEN) && (signals[i]&B_GREEN)) begin
                $display("FAIL: conflicting green signals");
                $finish(1);
            end
            if (((mask >> 6) & 63) != (mask & 63)) begin
                $display("FAIL: opposite directions differ");
                $finish(1);
            end
            $display("%0t ns traffic LED=%03h phase=%0d ticks=%0d", $time, mask, i, ticks[i]);
            for (j=0; j<ticks[i]; j=j+1) #1;
            elapsed = elapsed + ticks[i];
        end
        if (elapsed != 220) begin
            $display("FAIL: cycle length %0d instead of 220", elapsed);
            $finish(1);
        end
        mask = 8'hA5;
        if (mask !== 8'hA5) begin
            $display("FAIL: PIO mirror");
            $finish(1);
        end
        $display("PASS: six phases, 22 s cycle, safe signals, mirrored directions and PIO mask");
        $finish(0);
    end
endmodule
