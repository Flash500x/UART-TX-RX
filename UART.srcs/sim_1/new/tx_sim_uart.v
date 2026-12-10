`timescale 1ns / 1ps
module tx_sim_uart;
    parameter DIV = 4;              // clocks per tick
    parameter OVS = 16;             // ticks per bit (must match TX)
    parameter BIT = DIV*OVS;        // clocks per bit = 64

    reg clk = 0, rst = 0, tx_start = 0;
    reg [7:0] data_in = 0;
    wire [7:0] tx_data;
    wire tx_busy, tx_done, tx, tick;
    integer i, errors = 0;
    reg [7:0] rx_byte;

    TX #(.DATA_WIDTH(8)) dut (
        .clk(clk), .tick(tick), .rst(rst), .tx_start(tx_start),
        .data_in(data_in), .tx_data(tx_data),
        .tx_busy(tx_busy), .tx_done(tx_done), .tx(tx));

    baud_gen #(.DIVISOR(DIV)) bg (.clk(clk), .rst(rst), .tick(tick));   // FIX 2: same divider as BIT

    always #5 clk = ~clk;

    task send(input [7:0] b);
        begin
            @(posedge clk);
            while (tx_busy) @(posedge clk);
            data_in <= b; tx_start <= 1;
            @(posedge clk); tx_start <= 0;
        end
    endtask

    task check(input [7:0] exp);
        begin
            @(negedge tx);
            repeat(BIT/2) @(posedge clk);                                  // middle of start bit
            if (tx !== 1'b0) begin $display("FAIL: bad start bit"); errors = errors + 1; end  // FIX 5
            for (i = 0; i < 8; i = i + 1) begin
                repeat(BIT) @(posedge clk);
                rx_byte[i] = tx;                                          // LSB first
            end
            repeat(BIT) @(posedge clk);                                    // middle of stop bit
            if (rx_byte == exp && tx === 1'b1)
                $display("PASS: sent %h, got %h", exp, rx_byte);
            else begin
                $display("FAIL: sent %h, got %h, stop=%b", exp, rx_byte, tx);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb_TX.vcd");
        $dumpvars(0, tx_sim_uart);
        repeat(3) @(posedge clk);
        @(negedge clk) rst = 1;                                           // FIX 3: release away from the edge

        fork
            begin send(8'h41); send(8'hA5); end
            begin check(8'h41); check(8'hA5); end
        join

        repeat(BIT) @(posedge clk);                                       // FIX 4: no wait on tx_done
        $display(errors == 0 ? "*** ALL PASS" : "*** %0d FAILURE(S)", errors);
        $finish;
    end

    initial begin
        #100000;
        $display("TIMEOUT");
        $finish;
    end
endmodule