`timescale 1ns / 1ps



module synchronizer(
input logic clk,output logic sync, rst
    );
    bit rx_meta,rxsync;
    always @(posedge clk or negedge rst)
        begin
            if(!rst)
                begin
                    rx_meta <=0;
                    rxsync <=0;
               
                end
                else begin
                    rx_meta <= clk;
                    rxsync <= rx_meta;
                end
        end
        always_comb
        begin
            sync = rxsync;
        end
        
endmodule
