`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 11:46:26
// Design Name: 
// Module Name: morphological_opening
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


module morphological_opening (

    input wire clk,
    input wire rst,
    input wire start,

    input wire pixel_in,
    input wire pixel_valid,

    output reg mask_out,
    output reg mask_valid,
    output reg done

);

    // Image dimensions
    localparam WIDTH = 160;
    localparam HEIGHT = 120;
    localparam TOTAL_PIXELS = 19200;

    // FSM states
    localparam IDLE    = 2'b00;
    localparam CAPTURE = 2'b01;
    localparam ERODE   = 2'b10;
    localparam DILATE  = 2'b11;

    reg [1:0] state;

    // Frame memories
    reg mask_mem [0:19199];
    reg eroded_mem [0:19199];

    reg [14:0] pixel_count;
    reg [14:0] scan_count;

    integer x, y;
    integer dx, dy;
    integer nx, ny;
    integer addr;

    reg all_set;
    reg any_set;

    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;

            pixel_count <= 0;
            scan_count <= 0;

            mask_out <= 0;
            mask_valid <= 0;
            done <= 0;

        end

        else begin

            done <= 0;
            mask_valid <= 0;

            case (state)

                // -------------------------
                // IDLE
                // -------------------------
                IDLE: begin

                    if (start) begin

                        pixel_count <= 0;
                        scan_count <= 0;

                        state <= CAPTURE;

                    end

                end

                // -------------------------
                // Capture input mask
                // -------------------------
                CAPTURE: begin

                    if (pixel_valid) begin

                        mask_mem[pixel_count] <= pixel_in;

                        if (pixel_count == 15'd19199) begin

                            scan_count <= 0;
                            state <= ERODE;

                        end

                        else begin

                            pixel_count <= pixel_count + 1'b1;

                        end

                    end

                end

                // -------------------------
                // EROSION
                // -------------------------
                ERODE: begin

                    x = scan_count % WIDTH;
                    y = scan_count / WIDTH;

                    all_set = 1'b1;

                    // Check 3x3 neighbourhood
                    for (dy = -1; dy <= 1; dy = dy + 1) begin

                        for (dx = -1; dx <= 1; dx = dx + 1) begin

                            nx = x + dx;
                            ny = y + dy;

                            if ((nx < 0) ||
                                (nx >= WIDTH) ||
                                (ny < 0) ||
                                (ny >= HEIGHT)) begin

                                all_set = 1'b0;

                            end

                            else begin

                                addr = ny * WIDTH + nx;

                                if (mask_mem[addr] == 1'b0)
                                    all_set = 1'b0;

                            end

                        end

                    end

                    eroded_mem[scan_count] <= all_set;

                    if (scan_count == 15'd19199) begin

                        scan_count <= 0;
                        state <= DILATE;

                    end

                    else begin

                        scan_count <= scan_count + 1'b1;

                    end

                end

                // -------------------------
                // DILATION
                // -------------------------
                DILATE: begin

                    x = scan_count % WIDTH;
                    y = scan_count / WIDTH;

                    any_set = 1'b0;

                    // Check 3x3 neighbourhood
                    for (dy = -1; dy <= 1; dy = dy + 1) begin

                        for (dx = -1; dx <= 1; dx = dx + 1) begin

                            nx = x + dx;
                            ny = y + dy;

                            if ((nx >= 0) &&
                                (nx < WIDTH) &&
                                (ny >= 0) &&
                                (ny < HEIGHT)) begin

                                addr = ny * WIDTH + nx;

                                if (eroded_mem[addr] == 1'b1)
                                    any_set = 1'b1;

                            end

                        end

                    end

                    mask_out <= any_set;
                    mask_valid <= 1'b1;

                    if (scan_count == 15'd19199) begin

                        done <= 1'b1;
                        state <= IDLE;

                    end

                    else begin

                        scan_count <= scan_count + 1'b1;

                    end

                end

                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule

