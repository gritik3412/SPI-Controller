`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/08/2026 02:41:24 PM
// Design Name: 
// Module Name: fifo_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter DEPTH = 16;

    reg clk;
    reg reset;
    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] din;

    wire [DATA_WIDTH-1:0] dout;
    wire full;
    wire empty;
    wire [$clog2(DEPTH):0] count;

    fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .reset(reset),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(din),
        .dout(dout),
        .full(full),
        .empty(empty),
        .count(count)
    );

    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    initial begin
        reset = 1;
        wr_en = 0;
        rd_en = 0;
        din = 0;

        #25;
        reset = 0;

        #20;

        din = 8'hA5;
        wr_en = 1;

        #20;
        wr_en = 0;

        #20;

        rd_en = 1;

        #20;
        rd_en = 0;

        #20;

        repeat (DEPTH) begin
            @(negedge clk);
            din = din + 1;
            wr_en = 1;
        end

        @(negedge clk);
        wr_en = 0;

        #20;

        @(negedge clk);
        wr_en = 1;
        din = 8'hFF;

        @(negedge clk);
        wr_en = 0;

        #20;

        repeat (DEPTH) begin
            @(negedge clk);
            rd_en = 1;
        end

        @(negedge clk);
        rd_en = 0;

        #20;

        @(negedge clk);
        rd_en = 1;

        @(negedge clk);
        rd_en = 0;

        #20;

        wr_en = 1;
        rd_en = 1;
        din = 8'h55;

        @(negedge clk);

        wr_en = 0;
        rd_en = 0;

        #50;

        $finish;
    end

endmodule
