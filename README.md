# SPI Controller

A parameterized full-duplex SPI controller implemented in Verilog with TX/RX FIFO buffering.

## Features

- Full-duplex SPI communication
- 8-bit configurable data width
- Parameterized clock divider
- TX and RX FIFO buffering
- Synchronous control logic
- Multi-byte data transfer
- Behavioral simulation and waveform verification

## Files

- `spi_master.v` - SPI master and serial data transfer logic
- `fifo.v` - Parameterized synchronous FIFO
- `spi_controller.v` - Top-level SPI controller with FIFO integration
- `spi_controller_tb.v` - Simulation testbench

## Verification

Tested multi-byte SPI communication with:

- TX: `B2 A5 3C F0`
- RX: `55 AA C3 0F`

All transmitted and received bytes were verified successfully through simulation.

## Tools

- Verilog HDL
- Xilinx Vivado
- XSim
