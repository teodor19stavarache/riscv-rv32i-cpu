`timescale 1ns/1ps

module tb_data_memory;

    reg        clk, mem_write, mem_read;
    reg [31:0] address, write_data;
    wire[31:0] read_data;

    data_memory uut (
        .clk(clk), .mem_write(mem_write), .mem_read(mem_read),
        .address(address), .write_data(write_data), .read_data(read_data)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task check;
        input [31:0] expected;
        input integer tid;
        begin
            #1;
            if (read_data === expected)
                $display("TEST %0d PASS | address=%0d read_data=%0d",
                          tid, address, read_data);
            else
                $display("TEST %0d FAIL | address=%0d got=%0d expected=%0d",
                          tid, address, read_data, expected);
        end
    endtask

    initial begin
        mem_write = 0; mem_read = 0;
        address = 0; write_data = 0;

        // TEST 1: scriem 42 la adresa 0, citim inapoi
        mem_write = 1; mem_read = 0;
        address = 32'd0; write_data = 32'd42;
        @(posedge clk);
        mem_write = 0; mem_read = 1;
        check(32'd42, 1);

        // TEST 2: scriem la adresa 4, verificam ca adresa 0 nu s-a schimbat
        mem_write = 1; mem_read = 0;
        address = 32'd4; write_data = 32'd99;
        @(posedge clk);
        mem_write = 0; mem_read = 1;
        address = 32'd0;
        check(32'd42, 2);

        // TEST 3: citim de la adresa 4
        address = 32'd4;
        check(32'd99, 3);

        // TEST 4: mem_read=0 intoarce 0 indiferent ce e in memorie
        mem_read = 0;
        address = 32'd0;
        check(32'd0, 4);

        // TEST 5: suprascriere
        mem_write = 1; mem_read = 0;
        address = 32'd0; write_data = 32'd777;
        @(posedge clk);
        mem_write = 0; mem_read = 1;
        check(32'd777, 5);

        $display("\nSimulare completa.");
        $finish;
    end

endmodule
