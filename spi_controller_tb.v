`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/08/2026 02:49:43 PM
// Design Name: 
// Module Name: spi_controller_tb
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

module spi_controller_tb;

    parameter DATA_WIDTH = 8;
    parameter FIFO_DEPTH = 16;
    parameter CLK_DIV = 25;

    reg clk;
    reg reset;

    reg [DATA_WIDTH-1:0] tx_data;
    reg tx_write;

    wire tx_full;
    wire tx_empty;

    wire [DATA_WIDTH-1:0] rx_data;
    reg rx_read;

    wire rx_full;
    wire rx_empty;

    wire busy;

    wire spi_mosi;
    reg spi_miso;
    wire spi_sclk;
    wire spi_cs;

    reg [DATA_WIDTH-1:0] slave_tx_data [0:3];
    reg [DATA_WIDTH-1:0] slave_rx_data [0:3];

    reg [DATA_WIDTH-1:0] slave_rx_shift;

    integer bit_count;
    integer transaction_count;
    integer i;

    reg test_started;

    spi_controller #(
        .DATA_WIDTH(DATA_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH),
        .CLK_DIV(CLK_DIV)
    ) dut (
        .clk(clk),
        .reset(reset),
        .tx_data(tx_data),
        .tx_write(tx_write),
        .tx_full(tx_full),
        .tx_empty(tx_empty),
        .rx_data(rx_data),
        .rx_read(rx_read),
        .rx_full(rx_full),
        .rx_empty(rx_empty),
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
        slave_tx_data[0] = 8'h55;
        slave_tx_data[1] = 8'hAA;
        slave_tx_data[2] = 8'hC3;
        slave_tx_data[3] = 8'h0F;

        for (i = 0; i < 4; i = i + 1)
            slave_rx_data[i] = 0;

        reset = 1;
        tx_data = 0;
        tx_write = 0;
        rx_read = 0;
        spi_miso = 0;

        slave_rx_shift = 0;

        bit_count = 0;
        transaction_count = 0;
        test_started = 0;

        #100;

        reset = 0;

        #100;

        test_started = 1;

        @(negedge clk);
        tx_data = 8'hB2;
        tx_write = 1;

        @(negedge clk);
        tx_data = 8'hA5;

        @(negedge clk);
        tx_data = 8'h3C;

        @(negedge clk);
        tx_data = 8'hF0;

        @(negedge clk);
        tx_write = 0;

        wait(tx_empty);
        wait(!busy);

        #100;

        for (i = 0; i < 4; i = i + 1) begin
            wait(!rx_empty);

            @(negedge clk);
            rx_read = 1;

            @(posedge clk);
            #1;

            $display("RX BYTE %0d = %h", i, rx_data);

            @(negedge clk);
            rx_read = 0;
        end

        #100;

        for (i = 0; i < 4; i = i + 1) begin
            if (slave_rx_data[i] ==
                (i == 0 ? 8'hB2 :
                 i == 1 ? 8'hA5 :
                 i == 2 ? 8'h3C :
                          8'hF0)) begin

                $display("TX BYTE %0d PASSED: %h",
                         i,
                         slave_rx_data[i]);

            end
            else begin

                $display("TX BYTE %0d FAILED: Expected = %h, Received = %h",
                         i,
                         (i == 0 ? 8'hB2 :
                          i == 1 ? 8'hA5 :
                          i == 2 ? 8'h3C :
                                   8'hF0),
                         slave_rx_data[i]);

            end
        end

        #100;

        $finish;
    end

    always @(negedge spi_cs) begin
        if (test_started) begin
            bit_count = 0;
            slave_rx_shift = 0;

            if (transaction_count < 4)
                spi_miso <= slave_tx_data[transaction_count][DATA_WIDTH-1];
            else
                spi_miso <= 0;
        end
    end

    always @(negedge spi_sclk) begin
        if (!spi_cs && test_started) begin
            if (bit_count < DATA_WIDTH - 1) begin
                bit_count = bit_count + 1;

                if (transaction_count < 4)
                    spi_miso <= slave_tx_data[transaction_count]
                                           [DATA_WIDTH-1-bit_count];
                else
                    spi_miso <= 0;
            end
        end
    end

    always @(posedge spi_sclk) begin
        if (!spi_cs && test_started) begin
            slave_rx_shift <= {
                slave_rx_shift[DATA_WIDTH-2:0],
                spi_mosi
            };
        end
    end

    always @(posedge spi_cs) begin
        if (test_started && transaction_count < 4) begin
            slave_rx_data[transaction_count] <= slave_rx_shift;
            transaction_count = transaction_count + 1;
        end
    end

endmodule