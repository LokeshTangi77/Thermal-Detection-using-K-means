`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 12:01:01
// Design Name: 
// Module Name: ccl
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



module ccl (
    input wire clk,
    input wire rst,
    input wire start,

    input wire pixel_in,
    input wire pixel_valid,

    input wire [14:0] label_addr,
    output wire [14:0] label_out,

    output reg [14:0] component_count,
    output reg done
);

    // Image dimensions
    localparam WIDTH = 160;
    localparam HEIGHT = 120;
    localparam TOTAL_PIXELS = 19200;

    // FSM states
    localparam IDLE        = 3'd0;
    localparam CAPTURE     = 3'd1;
    localparam SCAN        = 3'd2;
    localparam BFS         = 3'd3;
    localparam FINISH      = 3'd4;
    localparam BFS_ADVANCE = 3'd5;

    reg [2:0] state;

    // Input frame memory
    reg mask_mem [0:19199];

    // Label memory
    reg [14:0] label_mem [0:19199];

    // BFS queue
    reg [14:0] queue [0:19199];

    // Counters
    reg [14:0] pixel_count;
    reg [14:0] scan_addr;

    reg [14:0] head;
    reg [14:0] tail;

    // Current pixel and neighbour
    reg [14:0] current_addr;
    reg [3:0] neighbor_index;

    reg [14:0] neighbor_addr;

    // Temporary integer variables
    integer x;
    integer y;
    integer nx;
    integer ny;

    // Read component label
    assign label_out =
        (label_addr < TOTAL_PIXELS) ?
        label_mem[label_addr] : 15'd0;

    // --------------------------------
    // Neighbour address calculation
    // --------------------------------

    always @(*) begin

        x = current_addr % WIDTH;
        y = current_addr / WIDTH;

        nx = x;
        ny = y;

        case (neighbor_index)

            4'd0: begin
                nx = x - 1;
                ny = y - 1;
            end

            4'd1: begin
                nx = x;
                ny = y - 1;
            end

            4'd2: begin
                nx = x + 1;
                ny = y - 1;
            end

            4'd3: begin
                nx = x - 1;
                ny = y;
            end

            4'd4: begin
                nx = x + 1;
                ny = y;
            end

            4'd5: begin
                nx = x - 1;
                ny = y + 1;
            end

            4'd6: begin
                nx = x;
                ny = y + 1;
            end

            4'd7: begin
                nx = x + 1;
                ny = y + 1;
            end

            default: begin
                nx = x;
                ny = y;
            end

        endcase

        // Boundary checking
        if ((nx >= 0) && (nx < WIDTH) &&
            (ny >= 0) && (ny < HEIGHT)) begin

            neighbor_addr = ny * WIDTH + nx;

        end

        else begin

            neighbor_addr = 15'd19200;

        end

    end

    // --------------------------------
    // Main FSM
    // --------------------------------

    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;

            pixel_count <= 0;
            scan_addr <= 0;

            head <= 0;
            tail <= 0;

            current_addr <= 0;
            neighbor_index <= 0;

            component_count <= 0;
            done <= 0;

        end

        else begin

            done <= 0;

            case (state)

                // ---------------------
                // IDLE
                // ---------------------

                IDLE: begin

                    if (start) begin

                        pixel_count <= 0;
                        scan_addr <= 0;

                        component_count <= 0;

                        state <= CAPTURE;

                    end

                end

                // ---------------------
                // CAPTURE INPUT FRAME
                // ---------------------

                CAPTURE: begin

                    if (pixel_valid) begin

                        mask_mem[pixel_count] <= pixel_in;

                        // Initialize labels
                        label_mem[pixel_count] <= 15'd0;

                        if (pixel_count == 15'd19199) begin

                            scan_addr <= 0;

                            state <= SCAN;

                        end

                        else begin

                            pixel_count <= pixel_count + 1'b1;

                        end

                    end

                end

                // ---------------------
                // SCAN FOR NEW OBJECT
                // ---------------------

                SCAN: begin

                    if (scan_addr == 15'd19200) begin

                        state <= FINISH;

                    end

                    else if (mask_mem[scan_addr] &&
                             (label_mem[scan_addr] == 0)) begin

                        // Assign a new component label
                        component_count <= component_count + 1'b1;

                        label_mem[scan_addr] <=
                            component_count + 1'b1;

                        // Insert first pixel into queue
                        queue[0] <= scan_addr;

                        head <= 0;
                        tail <= 1;

                        current_addr <= scan_addr;

                        neighbor_index <= 0;

                        state <= BFS;

                    end

                    else begin

                        scan_addr <= scan_addr + 1'b1;

                    end

                end

                // ---------------------
                // BREADTH FIRST SEARCH
                // ---------------------

                BFS: begin

                    // Check current neighbour
                    if ((neighbor_addr < 15'd19200) &&
                        mask_mem[neighbor_addr] &&
                        (label_mem[neighbor_addr] == 0)) begin

                        // Assign current component label
                        label_mem[neighbor_addr] <= component_count;

                        // Add neighbour to queue
                        queue[tail] <= neighbor_addr;

                        tail <= tail + 1'b1;

                    end

                    // After checking all eight neighbours
                    if (neighbor_index == 4'd7) begin

                        neighbor_index <= 0;

                        state <= BFS_ADVANCE;

                    end

                    else begin

                        neighbor_index <= neighbor_index + 1'b1;

                    end

                end

                // ---------------------
                // ADVANCE BFS QUEUE
                // ---------------------

                BFS_ADVANCE: begin

                    // More pixels remain in queue
                    if ((head + 1'b1) < tail) begin

                        head <= head + 1'b1;

                        current_addr <= queue[head + 1'b1];

                        neighbor_index <= 0;

                        state <= BFS;

                    end

                    // Current component completely explored
                    else begin

                        scan_addr <= scan_addr + 1'b1;

                        state <= SCAN;

                    end

                end

                // ---------------------
                // FINISH
                // ---------------------

                FINISH: begin

                    done <= 1'b1;

                    state <= IDLE;

                end

                // ---------------------
                // DEFAULT
                // ---------------------

                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule
