module lab3_top (
    input         CLOCK_50,
    input  [0:0]  KEY,
    input  [7:0]  SW,
    output [9:0]  LEDR,
    output [1:0]  LEDG
);
    wire [11:0] traffic_leds;

    nios_system u0 (
        .clk_clk                           (CLOCK_50),
        .reset_reset_n                     (KEY[0]),
        .switches_export                    (SW),
        .leds_export                       (traffic_leds)
    );

    assign LEDR = traffic_leds[9:0];
    assign LEDG = traffic_leds[11:10];
endmodule
