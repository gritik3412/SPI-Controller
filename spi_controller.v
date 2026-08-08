`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/08/2026 02:46:50 PM
// Design Name: 
// Module Name: spi_controller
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


module spi_controller #(
    parameter DATA_WIDTH = 8,
    parameter FIFO_DEPTH = 16,
    parameter CLK_DIV = 25
)(
    input wire clk,
    input wire reset,

    input wire [DATA_WIDTH-1:0] tx_data,
    input wire tx_write,
    output wire tx_full,
    output wire tx_empty,

    output wire [DATA_WIDTH-1:0] rx_data,
    input wire rx_read,
    output wire rx_full,
    output wire rx_empty,

    output wire busy,

    output wire spi_mosi,
    input wire spi_miso,
    output wire spi_sclk,
    output wire spi_cs
);

    localparam IDLE = 3'b000;
    localparam TX_READ = 3'b001;
    localparam TX_BUFFER = 3'b010;
    localparam SPI_START = 3'b011;
    localparam SPI_WAIT = 3'b100;
    localparam RX_STORE = 3'b101;

    reg [2:0] state;

    reg [DATA_WIDTH-1:0] tx_buffer;
    reg [DATA_WIDTH-1:0] rx_buffer;

    wire [DATA_WIDTH-1:0] tx_fifo_dout;
    wire [DATA_WIDTH-1:0] rx_fifo_dout;

    wire [DATA_WIDTH-1:0] spi_rx_data;
    wire spi_rx_valid;

    wire tx_fifo_rd;
    wire rx_fifo_wr;
    wire spi_tx_start;

    assign tx_fifo_rd = (state == TX_READ);
    assign spi_tx_start = (state == SPI_START);
    assign rx_fifo_wr = (state == RX_STORE);

    assign rx_data = rx_fifo_dout;

    fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(FIFO_DEPTH)
    ) tx_fifo (
        .clk(clk),
        .reset(reset),
        .wr_en(tx_write),
        .rd_en(tx_fifo_rd),
        .din(tx_data),
        .dout(tx_fifo_dout),
        .full(tx_full),
        .empty(tx_empty),
        .count()
    );

    fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(FIFO_DEPTH)
    ) rx_fifo (
        .clk(clk),
        .reset(reset),
        .wr_en(rx_fifo_wr),
        .rd_en(rx_read),
        .din(rx_buffer),
        .dout(rx_fifo_dout),
        .full(rx_full),
        .empty(rx_empty),
        .count()
    );

    spi_master #(
        .DATA_WIDTH(DATA_WIDTH),
        .CLK_DIV(CLK_DIV)
    ) spi_master_inst (
        .clk(clk),
        .reset(reset),
        .tx_data(tx_buffer),
        .tx_start(spi_tx_start),
        .rx_data(spi_rx_data),
        .rx_valid(spi_rx_valid),
        .busy(busy),
        .spi_mosi(spi_mosi),
        .spi_miso(spi_miso),
        .spi_sclk(spi_sclk),
        .spi_cs(spi_cs)
    );

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            tx_buffer <= 0;
            rx_buffer <= 0;
        end
        else begin
            case (state)

                IDLE: begin
                    if (!tx_empty && !busy)
                        state <= TX_READ;
                end

                TX_READ: begin
                    state <= TX_BUFFER;
                end

                TX_BUFFER: begin
                    tx_buffer <= tx_fifo_dout;
                    state <= SPI_START;
                end

                SPI_START: begin
                    state <= SPI_WAIT;
                end

                SPI_WAIT: begin
                    if (spi_rx_valid) begin
                        rx_buffer <= spi_rx_data;
                        state <= RX_STORE;
                    end
                end

                RX_STORE: begin
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule