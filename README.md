# UART-TX-RX

A parameterizable Verilog UART transmitter and receiver implemented as a Vivado project.

The RTL includes a configurable baud-rate tick generator, 8-bit UART transmitter, 8-bit UART receiver, and a top-level module that internally loops the TX output into the RX input. A Vivado simulation testbench verifies several transmitted bytes.

## Features

- 8-bit data width by default
- LSB-first serial transmission
- Start bit, data bits, and stop bit framing
- Configurable clock-divider and oversampling parameters
- Transmit busy/done status outputs
- Receive done and frame-error outputs
- Two-stage receiver input synchronization
- Vivado XSim testbench with automatic PASS/FAIL reporting
- VCD waveform dumping

## Architecture

```text
                         ┌─────────────────┐
clk ────────────────────►│                  │
rst ────────────────────►│    baud_gen      │──► tick
                         └────────┬─────────┘
                                  │
                                  ▼
tx_start ──────────────►┌──────────────┐
data_in  ──────────────►│      TX      │──► tx_busy
                         │              │──► tx_done
                         │              └─────► tx ──┐
                         └──────────────┘           │
                                                     ▼
                         ┌──────────────┐      internal line
                         │      RX      │◄─────────────┘
                         │              │──► rx_data
                         │              │──► rx_done
                         │              │──► frame_err
                         └──────────────┘
