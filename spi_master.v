`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07/28/2026 11:08:45 AM
// Design Name: 
// Module Name: spi_master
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


module spi_master #(
    parameter DATA_WIDTH = 8,
    parameter CLK_DIV = 25
)(
    input  wire clk,
    input  wire reset,

    input  wire [DATA_WIDTH-1:0] tx_data,
    input  wire tx_start,

    output reg [DATA_WIDTH-1:0] rx_data,
    output reg rx_valid,
    output reg busy,

    output reg spi_mosi,
    input  wire spi_miso,
    output reg spi_sclk,
    output reg spi_cs
);

    localparam IDLE = 2'b00;
    localparam TRANSFER = 2'b01;
    localparam DONE = 2'b10;

    reg [1:0] state;

    reg [DATA_WIDTH-1:0] tx_shift_reg;
    reg [DATA_WIDTH-1:0] rx_shift_reg;

    reg [$clog2(CLK_DIV)-1:0] clk_count;
    reg [$clog2(DATA_WIDTH):0] bit_count;


    always @(posedge clk or posedge reset) begin

        if (reset) begin

            state <= IDLE;

            tx_shift_reg <= 0;
            rx_shift_reg <= 0;

            clk_count <= 0;
            bit_count <= 0;

            rx_data <= 0;
            rx_valid <= 0;

            busy <= 0;

            spi_mosi <= 0;
            spi_sclk <= 0;
            spi_cs <= 1;
        end
        else begin
            rx_valid <= 0;

            case (state)
                IDLE: begin

                    spi_sclk <= 0;
                    spi_cs <= 1;
                    busy <= 0;
                    
                    if (tx_start) begin
                        tx_shift_reg <= tx_data;
                        rx_shift_reg <= 0;

                        clk_count <= 0;
                        bit_count <= 0;

                        spi_mosi <= tx_data[DATA_WIDTH-1];

                        spi_cs <= 0;

                        busy <= 1;

                        state <= TRANSFER;
                    end
                end

                TRANSFER: begin
                    busy <= 1;

                    if (clk_count == CLK_DIV-1) begin
                        clk_count <= 0;
                        spi_sclk <= ~spi_sclk;
                        
                        if (spi_sclk == 0) begin
                            rx_shift_reg <= {
                                rx_shift_reg[DATA_WIDTH-2:0],
                                spi_miso
                            };
                        end
                        else begin

                            tx_shift_reg <= {
                                tx_shift_reg[DATA_WIDTH-2:0],
                                1'b0
                            };
                            spi_mosi <= tx_shift_reg[DATA_WIDTH-2];
                            
                            if (bit_count == DATA_WIDTH-1) begin

                                state <= DONE;
                            end
                            else begin
                                bit_count <= bit_count + 1;
                            end
                        end
                    end
                    else begin
                        clk_count <= clk_count + 1;
                    end
                end

                DONE: begin
                    spi_sclk <= 0;
                    spi_cs <= 1;
                    rx_data <= rx_shift_reg;
                    rx_valid <= 1;
                    busy <= 0;
                    state <= IDLE;
                end
                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule