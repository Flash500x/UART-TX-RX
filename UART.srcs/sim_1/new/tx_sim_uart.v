`timescale 1ns / 1ps
module tx_sim_uart;
    parameter DIV = 4;
    parameter OVS = 16;
    parameter BIT = DIV*OVS;
    parameter N   = 6;

    reg clk = 0, rst = 0, tx_start = 0;
    reg [7:0] data_in = 0;
    wire [7:0] rx_data;
    wire tx_busy, tx_done, rx_done, frame_err;

    reg [7:0] vec [0:N-1];
    integer k, j, errors = 0;

    UART_top #(.DIV(DIV), .OVS(OVS), .DATA_WIDTH(8)) dut (
        .clk(clk), .rst(rst), .tx_start(tx_start), .data_in(data_in),
        .tx_busy(tx_busy), .tx_done(tx_done),
        .rx_data(rx_data), .rx_done(rx_done), .frame_err(frame_err));

    always #5 clk = ~clk;

    task send(input [7:0] b);
        begin
            @(posedge clk);
            while (tx_busy) @(posedge clk);
            data_in <= b; tx_start <= 1;
            @(posedge clk); tx_start <= 0;
        end
    endtask

    always @(posedge frame_err) begin
        $display("FAIL: frame error at %0t", $time);
        errors = errors + 1;
    end

    initial begin
        vec[0] = 8'h41; vec[1] = 8'hA5; vec[2] = 8'hA3;
        vec[3] = 8'h1A; vec[4] = 8'h00; vec[5] = 8'hFF;

        $dumpfile("tb_uart.vcd");
        $dumpvars(0, tx_sim_uart);
        repeat(3) @(posedge clk);
        @(negedge clk) rst = 1;

        fork
            for (k = 0; k < N; k = k + 1) send(vec[k]);
            for (j = 0; j < N; j = j + 1) begin
                @(posedge rx_done);
                if (rx_data === vec[j])
                    $display("PASS: sent %h, got %h", vec[j], rx_data);
                else begin
                    $display("FAIL: sent %h, got %h", vec[j], rx_data);
                    errors = errors + 1;
                end
            end
        join

        repeat(BIT) @(posedge clk);
        if (errors == 0) $display("*** ALL PASS");
        else             $display("*** %0d FAILURE(S)", errors);
        $finish;
    end

    initial begin
        #200000;
        $display("TIMEOUT");
        $finish;
    end
endmodule