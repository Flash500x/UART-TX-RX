`timescale 1ns / 1ps

module UART_top #(parameter DIV = 4, OVS = 16, DATA_WIDTH = 8)(
    input  wire                  clk, rst, tx_start,
    input  wire [DATA_WIDTH-1:0] data_in,
    output wire                  tx_busy, tx_done,
    output wire [DATA_WIDTH-1:0] rx_data,
    output wire                  rx_done, frame_err
);
    wire tick;
    wire line;                      // TX -> RX serial line
    wire [DATA_WIDTH-1:0] tx_data;

    baud_gen #(.DIVISOR(DIV)) u_bg (
        .clk(clk), .rst(rst), .tick(tick));

    TX #(.DATA_WIDTH(DATA_WIDTH)) u_tx (
        .clk(clk), .tick(tick), .rst(rst), .tx_start(tx_start),
        .data_in(data_in), .tx_data(tx_data),
        .tx_busy(tx_busy), .tx_done(tx_done), .tx(line));

    RX #(.OVS(OVS), .DATA_WIDTH(DATA_WIDTH)) u_rx (
        .clk(clk), .rst(rst), .tick(tick), .rx(line),
        .data_out(rx_data), .rx_done(rx_done), .frame_err(frame_err));

endmodule