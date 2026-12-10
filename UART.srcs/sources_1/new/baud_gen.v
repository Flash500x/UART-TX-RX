`timescale 1ns / 1ps


module baud_gen #(parameter DIVISOR = 326)(
input wire clk,rst,
output reg tick
    );
    reg [$clog2(DIVISOR)-1:0] count;
    always @(posedge clk or negedge rst)
        begin
            if(!rst)
                begin
                    count <= 0;
                    tick <= 0;
                end
    else if(count == DIVISOR - 1)
            begin
                tick <= 1'b1;
                count <= 0;
            end
    else
            begin
                tick <= 0;
                 count <= count + 1'b1;
            end
        end
endmodule
