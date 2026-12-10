`timescale 1ns / 1ps

module TX #(parameter DATA_WIDTH = 8)(
input wire clk,tick,rst,tx_start,
input wire [DATA_WIDTH-1:0] data_in,
output reg [DATA_WIDTH-1:0]tx_data,
output wire tx_busy,
output reg tx_done,tx
    );
    //local variables
    localparam IDLE = 2'b00;
    localparam START = 2'b01;
    localparam DATA = 2'b10;
    localparam STOP = 2'b11;
    localparam OVS = 16;
    //local variables

    //internal registers
    reg [1:0] state,next_state;
    reg [3:0] tick_cnt;
    reg [$clog2(DATA_WIDTH)-1:0] bit_cnt;
    reg [DATA_WIDTH-1:0] shift_reg;
    //internal registers

    assign tx_busy = state == IDLE? 1'b0:1'b1;
    //state memory
    always @(posedge clk or negedge rst)
    begin
        if(!rst)
            begin
                state <= IDLE;
                tick_cnt <= 0;
                bit_cnt <= 0;
                shift_reg <= 0;
                tx_data <= 0;
                tx_done <= 0;
            end
        else
        begin
            state <= next_state;
            tx_done <=0;
                if(state == IDLE && tx_start == 1)
                    begin
                        shift_reg <= data_in;
                        tx_data <= data_in;
                        tick_cnt <= 0;
                        bit_cnt <= 0;
                    end
                else if(state == START)
                    begin
                    if(tick)
                        begin
                        if(tick_cnt == OVS-1)
                            begin
                                tick_cnt <= 0;
                                bit_cnt <= 0;
                            end
                        else
                            tick_cnt <= tick_cnt + 1;
                        end
                    end
                else if(state == DATA)
                begin
                    if(tick)
                        begin
                        if(tick_cnt == OVS-1)
                            begin
                                tick_cnt <= 0;
                                shift_reg <= shift_reg >> 1;
                                if(bit_cnt != DATA_WIDTH-1)
                                    bit_cnt <= bit_cnt + 1;
                            end
                        else
                            tick_cnt <= tick_cnt + 1;
                        end
                end
                else if(state == STOP)
                    begin
                    if(tick)
                        begin
                        if(tick_cnt == OVS-1)
                            begin
                                tick_cnt <= 0;
                                tx_done <= 1'b1;
                            end
                        else
                            tick_cnt <= tick_cnt + 1;
                        end
                    end

    end
    end
    //state memory

    //next state logic
        always @(*)
        begin
        next_state = state;
            case(state)
                IDLE :
                begin
                        if(tx_start == 1'b1)
                        next_state = START;
                        else
                        next_state = IDLE;
                 end
                START:
                begin
                        if(tick && tick_cnt == OVS-1)
                        next_state = DATA;
                        else
                        next_state = START;
                end
                DATA:
                begin
                        if(tick && tick_cnt == OVS-1 && bit_cnt == DATA_WIDTH-1)
                        next_state = STOP;
                        else
                        next_state = DATA;
                end
                STOP:
                begin
                        if(tick && tick_cnt == OVS-1)
                        next_state = IDLE;
                        else
                        next_state = STOP;
                end
                default: next_state = IDLE;
           endcase
             end
    //next state logic


    //output logic
        always @(*)
        begin
        case(state)
            IDLE : begin
                            tx = 1'b1;
                     end
            START : begin
                            tx = 0;
                         end
            DATA: begin
                            tx = shift_reg[0];
            end
            STOP :begin
                                tx = 1'b1;
                                end
            default : tx = 1'b1;
        endcase
        end
endmodule