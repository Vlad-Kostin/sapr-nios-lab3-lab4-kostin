`timescale 1ns/1ps

// Avalon-MM slave to APB master bridge.
// The Avalon address is word-based; the APB address uses byte offsets.
module apb_avalon_bridge (
    input         clk,
    input         reset_n,

    input  [1:0]  address,
    input         read,
    input         write,
    input  [31:0] writedata,
    input  [3:0]  byteenable,
    output [31:0] readdata,
    output        waitrequest
);
    localparam [1:0] IDLE   = 2'd0;
    localparam [1:0] SETUP  = 2'd1;
    localparam [1:0] ACCESS = 2'd2;
    localparam [1:0] DONE   = 2'd3;

    reg [1:0]  state;
    reg [1:0]  next_state;
    reg [1:0]  request_address;
    reg        request_write;
    reg [31:0] request_writedata;
    reg [31:0] read_data;

    wire        psel;
    wire        penable;
    wire        pwrite;
    wire [31:0] paddr;
    wire [31:0] pwdata;
    wire        pready;
    wire        pslverr;
    wire [31:0] prdata;

    always @* begin
        next_state = state;
        case (state)
            IDLE:   if (read || write) next_state = SETUP;
            SETUP:  next_state = ACCESS;
            ACCESS: if (pready) next_state = DONE;
            DONE:   next_state = IDLE;
            default: next_state = IDLE;
        endcase
    end

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
            request_address <= 0;
            request_write <= 0;
            request_writedata <= 0;
            read_data <= 0;
        end else begin
            state <= next_state;

            // Keep all APB request signals stable until the transfer ends.
            if ((state == IDLE) && (read || write)) begin
                request_address <= address;
                request_write <= write;
                request_writedata <= writedata;
            end

            // Hold read data for a complete Avalon response cycle.
            if ((state == ACCESS) && pready && !request_write)
                read_data <= prdata;
        end
    end

    assign psel = (state == SETUP) || (state == ACCESS);
    assign penable = (state == ACCESS);
    assign pwrite = request_write;
    assign paddr = {28'd0, request_address, 2'b00};
    assign pwdata = request_writedata;
    assign readdata = read_data;

    // APB completes in ACCESS; Avalon completes in the following DONE cycle.
    assign waitrequest = (state == IDLE) ? (read || write) : (state != DONE);

    apb_top #(.DEMO_MODE(0)) apb_device (
        .pclk    (clk),
        .presetn (reset_n),
        .psel    (psel),
        .penable (penable),
        .pwrite  (pwrite),
        .paddr   (paddr),
        .pwdata  (pwdata),
        .pready  (pready),
        .pslverr (pslverr),
        .prdata  (prdata)
    );

    // This integration uses aligned 32-bit accesses only.
    wire unused_byteenable = &{1'b0, byteenable};
    wire unused_pslverr = pslverr;
endmodule
