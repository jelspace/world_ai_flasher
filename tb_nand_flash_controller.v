`timescale 1ns/1ps

module tb_nand_flash_controller;

    // Parameters
    localparam ADDR_WIDTH = 32;
    localparam DATA_WIDTH = 8;
    localparam CLK_PERIOD = 10; // 10 ns clock period

    // Testbench signals
    reg clk;
    reg rst_n;
    reg read_en;
    reg [ADDR_WIDTH-1:0] address;

    wire [DATA_WIDTH-1:0] data_out;
    wire ready;
    wire busy;
    wire error;

    // Instantiate the DUT (Device Under Test)
    nand_flash_controller #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) DUT (
        .clk(clk),
        .rst_n(rst_n),
        .read_en(read_en),
        .address(address),
        .data_out(data_out),
        .ready(ready),
        .busy(busy),
        .error(error)
    );

    // Clock generation
    always begin
        clk = 0; #(CLK_PERIOD/2);
        clk = 1; #(CLK_PERIOD/2);
    end

    // Test sequence
    initial begin
        $display("Starting Testbench...");

        // Initialize signals
        rst_n = 0;
        read_en = 0;
        address = 0;

        // Apply reset
        # (CLK_PERIOD * 2) rst_n = 1;
        $display("[%0t] Reset released.", $time);

        // Wait for controller to be ready
        wait (DUT.ready === 1'b1);
        $display("[%0t] Controller is ready.", $time);

        // Test Case 1: Perform a read operation
        $display("[%0t] Test Case 1: Initiating read from address 0x12345678", $time);
        address = 32'h12345678;
        read_en = 1;
        @(posedge clk);
        read_en = 0; // De-assert read_en after one cycle

        wait (DUT.busy === 1'b1);
        $display("[%0t] Controller is busy.", $time);

        wait (DUT.ready === 1'b1); // Wait for operation to complete
        $display("[%0t] Read operation complete. Data: 0x%h, Ready: %b, Busy: %b, Error: %b",
                  $time, data_out, ready, busy, error);

        // Check data (simple check based on current controller logic)
        if (data_out === address[DATA_WIDTH-1:0]) begin
            $display("[%0t] Test Case 1 PASSED: Data matches expected value (lower bits of address).", $time);
        end else begin
            $error("[%0t] Test Case 1 FAILED: Data 0x%h does not match expected 0x%h.", $time, data_out, address[DATA_WIDTH-1:0]);
        end

        // Test Case 2: Another read operation
        # (CLK_PERIOD * 5); // Some delay
        $display("[%0t] Test Case 2: Initiating read from address 0xAABBCCDD", $time);
        address = 32'hAABBCCDD;
        read_en = 1;
        @(posedge clk);
        read_en = 0;

        wait (DUT.busy === 1'b1);
        $display("[%0t] Controller is busy.", $time);

        wait (DUT.ready === 1'b1);
        $display("[%0t] Read operation complete. Data: 0x%h, Ready: %b, Busy: %b, Error: %b",
                  $time, data_out, ready, busy, error);

        if (data_out === address[DATA_WIDTH-1:0]) begin
            $display("[%0t] Test Case 2 PASSED: Data matches expected value.", $time);
        end else begin
            $error("[%0t] Test Case 2 FAILED: Data 0x%h does not match expected 0x%h.", $time, data_out, address[DATA_WIDTH-1:0]);
        end

        # (CLK_PERIOD * 10);
        $display("Testbench finished.");
        $finish;
    end

    // Optional: Dump waves
    initial begin
        // $dumpfile("tb_nand_flash_controller.vcd");
        // $dumpvars(0, tb_nand_flash_controller);
    end

endmodule
