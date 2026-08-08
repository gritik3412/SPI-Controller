`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/08/2026 02:32:51 PM
// Design Name: 
// Module Name: spi_master_tb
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



`timescale 1ns/1ps

module spi_master_tb;

    parameter DATA_WIDTH = 8;
    parameter CLK_DIV = 25;

    reg clk;
    reg reset;
    reg [DATA_WIDTH-1:0] tx_data;
    reg tx_start;

    wire [DATA_WIDTH-1:0] rx_data;
    wire rx_valid;
    wire busy;

    wire spi_mosi;
    reg spi_miso;
    wire spi_sclk;
    wire spi_cs;

    reg [DATA_WIDTH-1:0] slave_tx_data;
    reg [DATA_WIDTH-1:0] slave_rx_data;

    integer bit_count;

    spi_master #(
        .DATA_WIDTH(DATA_WIDTH),
        .CLK_DIV(CLK_DIV)
    ) dut (
        .clk(clk),
        .reset(reset),
        .tx_data(tx_data),
        .tx_start(tx_start),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .busy(busy),
        .spi_mosi(spi_mosi),
        .spi_miso(spi_miso),
        .spi_sclk(spi_sclk),
        .spi_cs(spi_cs)
    );

    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    initial begin
        reset = 1;
        tx_data = 0;
        tx_start = 0;
        spi_miso = 0;
        slave_tx_data = 8'b01010101;
        slave_rx_data = 0;
        bit_count = 0;

        #100;

        reset = 0;

        #100;

        tx_data = 8'b10110010;
        tx_start = 1;

        #20;

        tx_start = 0;

        wait(rx_valid);

        #20;

        if (rx_data == 8'b01010101)
            $display("TEST PASSED");
        else
            $display("TEST FAILED: Expected = 01010101, Received = %b", rx_data);

        if (slave_rx_data == 8'b10110010)
            $display("SLAVE RECEIVE PASSED");
        else
            $display("SLAVE RECEIVE FAILED: Expected = 10110010, Received = %b", slave_rx_data);

        #100;

        $finish;
    end

    always @(negedge spi_cs) begin
        bit_count = 0;
        spi_miso <= slave_tx_data[DATA_WIDTH-1];
    end

    always @(negedge spi_sclk) begin
        if (!spi_cs) begin
            if (bit_count < DATA_WIDTH - 1) begin
                bit_count = bit_count + 1;
                spi_miso <= slave_tx_data[DATA_WIDTH-1-bit_count];
            end
        end
    end

    always @(posedge spi_sclk) begin
        if (!spi_cs) begin
            slave_rx_data <= {
                slave_rx_data[DATA_WIDTH-2:0],
                spi_mosi
            };
        end
    end

endmodule