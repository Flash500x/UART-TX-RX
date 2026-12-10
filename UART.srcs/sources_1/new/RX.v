`timescale 1ns / 1ps

module RX #(parameter OVS = 16, DATA_WIDTH = 8)(
    input  wire                  rst, clk, tick, rx,
    output reg  [DATA_WIDTH-1:0] data_out,
    output reg                   rx_done, frame_err
);
    localparam CNT_W = $clog2(OVS);
    localparam IDX_W = (DATA_WIDTH > 1) ? $clog2(DATA_WIDTH) : 1;

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    wire sync;
    synchronizer u_sync (
        .clk (clk),
        .rst (rst),
        .rx  (rx),
        .sync(sync)
    );

    reg [1:0]            state;
    reg [CNT_W-1:0]      tick_cnt;
    reg [IDX_W-1:0]      bit_idx;
    reg [DATA_WIDTH-1:0] shift_reg;

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            state     <= IDLE;
            tick_cnt  <= 0;
            bit_idx   <= 0;
            shift_reg <= 0;
            data_out  <= 0;
            rx_done   <= 1'b0;
            frame_err <= 1'b0;
        end
        else begin
            rx_done <= 1'b0;

            case (state)
                IDLE: begin
                    tick_cnt <= 0;
                    bit_idx  <= 0;
                    if (!sync)
                        state <= START;
                end

                START: if (tick) begin   // half bit, confirm start
                    if (tick_cnt == OVS/2 - 1) begin
                        tick_cnt <= 0;
                        state    <= (!sync) ? DATA : IDLE;
                    end
                    else
                        tick_cnt <= tick_cnt + 1'b1;
                end

                DATA: if (tick) begin    // mid-bit, LSB first
                    if (tick_cnt == OVS - 1) begin
                        tick_cnt  <= 0;
                        shift_reg <= {sync, shift_reg[DATA_WIDTH-1:1]};
                        if (bit_idx == DATA_WIDTH - 1) begin
                            bit_idx <= 0;
                            state   <= STOP;
                        end
                        else
                            bit_idx <= bit_idx + 1'b1;
                    end
                    else
                        tick_cnt <= tick_cnt + 1'b1;
                end

                STOP: if (tick) begin
                    if (tick_cnt == OVS - 1) begin
                        tick_cnt <= 0;
                        state    <= IDLE;
                        if (sync) begin
                            data_out  <= shift_reg;
                            rx_done   <= 1'b1;
                            frame_err <= 1'b0;
                        end
                        else
                            frame_err <= 1'b1;
                    end
                    else
                        tick_cnt <= tick_cnt + 1'b1;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule

module synchronizer (
    input  wire clk, rst, rx,
    output wire sync
);
    reg [1:0] ff;
    always @(posedge clk or negedge rst)
        if (!rst) ff <= 2'b11;   // idle high
        else      ff <= {ff[0], rx};
    assign sync = ff[1];
endmodule
