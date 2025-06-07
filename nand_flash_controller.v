module nand_flash_controller #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 8
) (
    // Inputs
    input wire clk,
    input wire rst_n,
    input wire read_en,
    input wire [ADDR_WIDTH-1:0] address,

    // Outputs
    output reg [DATA_WIDTH-1:0] data_out,
    output reg ready,
    output reg busy,
    output reg error
);

    // State machine definition
    localparam IDLE = 3'b000;
    localparam SEND_READ_COMMAND = 3'b001;
    localparam SEND_ADDRESS = 3'b010;
    localparam WAIT_FOR_DATA = 3'b011; // Simulate NAND busy time
    localparam READ_DATA = 3'b100;
    localparam DONE = 3'b101;
    localparam FSM_ERROR = 3'b111; // Renamed to avoid conflict with output 'error'

    reg [2:0] current_state, next_state;

    // Internal counter for simulating delays
    reg [7:0] delay_counter; // Example: 8-bit counter for delay

    // On reset, initialize state and outputs
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_state <= IDLE;
            data_out <= {DATA_WIDTH{1'b0}};
            ready <= 1'b1;
            busy <= 1'b0;
            error <= 1'b0;
            delay_counter <= 8'b0;
        end else begin
            current_state <= next_state;
            if (delay_counter > 0) begin
                delay_counter <= delay_counter - 1;
            end
        end
    end

    // State transition logic
    always @(*) begin
        next_state = current_state; // Default: stay in current state
        // Default output values
        ready = 1'b0; // Usually not ready unless in IDLE
        busy = 1'b1;  // Usually busy unless in IDLE
        error = 1'b0;
        data_out = {DATA_WIDTH{1'b0}}; // Default data_out

        case (current_state)
            IDLE: begin
                busy = 1'b0;
                ready = 1'b1;
                if (read_en) begin
                    next_state = SEND_READ_COMMAND;
                    delay_counter = 8'd2; // Simulate command cycle time
                end
            end
            SEND_READ_COMMAND: begin
                if (delay_counter == 0) begin
                    next_state = SEND_ADDRESS;
                    delay_counter = 8'd5; // Simulate address cycle time
                end
            end
            SEND_ADDRESS: begin
                if (delay_counter == 0) begin
                    next_state = WAIT_FOR_DATA;
                    delay_counter = 8'd50; // Simulate tWB or tR (NAND busy time)
                end
            end
            WAIT_FOR_DATA: begin
                if (delay_counter == 0) begin
                    next_state = READ_DATA;
                    delay_counter = 8'd2; // Simulate data output time
                end
            end
            READ_DATA: begin
                // In a real scenario, data would be latched from NAND bus here
                // For simulation, we can use a fixed value or based on address
                data_out = address[DATA_WIDTH-1:0]; // Example: output lower bits of address
                if (delay_counter == 0) begin
                    next_state = DONE;
                end
            end
            DONE: begin
                next_state = IDLE;
                // `ready` will be set to 1 and `busy` to 0 in IDLE state next cycle.
            end
            FSM_ERROR: begin
                error = 1'b1;
                next_state = IDLE; // Go to IDLE after error
            end
            default: begin
                next_state = FSM_ERROR; // Should not happen
            end
        endcase
    end

endmodule
