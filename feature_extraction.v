`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 12:05:10
// Design Name: 
// Module Name: feature_extraction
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



module feature_extraction (

    input wire clk,
    input wire rst,
    input wire start,

    // CCL label memory interface
    output wire [14:0] label_addr,
    input wire [14:0] label_in,

    // Select component for reading features
    input wire [6:0] feature_select,

    // Extracted features
    output wire [14:0] area,
    output wire [7:0] min_x,
    output wire [7:0] max_x,
    output wire [7:0] min_y,
    output wire [7:0] max_y,

    output wire [7:0] object_width,
    output wire [7:0] object_height,

    output wire [7:0] centroid_x,
    output wire [7:0] centroid_y,

    output reg overflow,
    output reg done

);

    localparam WIDTH = 160;
    localparam HEIGHT = 120;
    localparam TOTAL_PIXELS = 19200;
    localparam MAX_COMPONENTS = 64;

    // FSM states
    localparam IDLE  = 2'd0;
    localparam CLEAR = 2'd1;
    localparam SCAN  = 2'd2;
    localparam FINISH = 2'd3;

    reg [1:0] state;

    // Component statistics memories
    reg [14:0] area_mem [1:64];

    reg [7:0] min_x_mem [1:64];
    reg [7:0] max_x_mem [1:64];

    reg [7:0] min_y_mem [1:64];
    reg [7:0] max_y_mem [1:64];

    reg [22:0] sum_x_mem [1:64];
    reg [22:0] sum_y_mem [1:64];

    // Counters
    reg [6:0] clear_index;

    reg [14:0] scan_count;

    reg [7:0] scan_x;
    reg [6:0] scan_y;

    // Selected component validity
    wire selected_valid;

    assign selected_valid =
        (feature_select >= 1) &&
        (feature_select <= MAX_COMPONENTS) &&
        (area_mem[feature_select] != 0);

    // CCL label address
    assign label_addr = scan_count;

    // Feature outputs
    assign area =
        selected_valid ? area_mem[feature_select] : 15'd0;

    assign min_x =
        selected_valid ? min_x_mem[feature_select] : 8'd0;

    assign max_x =
        selected_valid ? max_x_mem[feature_select] : 8'd0;

    assign min_y =
        selected_valid ? min_y_mem[feature_select] : 8'd0;

    assign max_y =
        selected_valid ? max_y_mem[feature_select] : 8'd0;

    assign object_width =
        selected_valid ?
        (max_x_mem[feature_select] -
         min_x_mem[feature_select] + 1'b1) : 8'd0;

    assign object_height =
        selected_valid ?
        (max_y_mem[feature_select] -
         min_y_mem[feature_select] + 1'b1) : 8'd0;

    assign centroid_x =
        selected_valid ?
        (sum_x_mem[feature_select] /
         area_mem[feature_select]) : 8'd0;

    assign centroid_y =
        selected_valid ?
        (sum_y_mem[feature_select] /
         area_mem[feature_select]) : 8'd0;

    // Main FSM
    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;

            clear_index <= 1;
            scan_count <= 0;

            scan_x <= 0;
            scan_y <= 0;

            overflow <= 0;
            done <= 0;

        end

        else begin

            done <= 0;

            case (state)

                // -------------------------
                // IDLE
                // -------------------------

                IDLE: begin

                    if (start) begin

                        clear_index <= 1;

                        scan_count <= 0;
                        scan_x <= 0;
                        scan_y <= 0;

                        overflow <= 0;

                        state <= CLEAR;

                    end

                end

                // -------------------------
                // CLEAR STATISTICS
                // -------------------------

                CLEAR: begin

                    area_mem[clear_index] <= 0;

                    min_x_mem[clear_index] <= 0;
                    max_x_mem[clear_index] <= 0;

                    min_y_mem[clear_index] <= 0;
                    max_y_mem[clear_index] <= 0;

                    sum_x_mem[clear_index] <= 0;
                    sum_y_mem[clear_index] <= 0;

                    if (clear_index == 7'd64) begin

                        scan_count <= 0;
                        scan_x <= 0;
                        scan_y <= 0;

                        state <= SCAN;

                    end

                    else begin

                        clear_index <= clear_index + 1'b1;

                    end

                end

                // -------------------------
                // SCAN LABEL MAP
                // -------------------------

                SCAN: begin

                    // Ignore background label 0
                    if (label_in != 0) begin

                        if (label_in <= 15'd64) begin

                            // First pixel of component
                            if (area_mem[label_in] == 0) begin

                                min_x_mem[label_in] <= scan_x;
                                max_x_mem[label_in] <= scan_x;

                                min_y_mem[label_in] <= scan_y;
                                max_y_mem[label_in] <= scan_y;

                            end

                            else begin

                                // Update X boundaries
                                if (scan_x < min_x_mem[label_in])
                                    min_x_mem[label_in] <= scan_x;

                                if (scan_x > max_x_mem[label_in])
                                    max_x_mem[label_in] <= scan_x;

                                // Update Y boundaries
                                if (scan_y < min_y_mem[label_in])
                                    min_y_mem[label_in] <= scan_y;

                                if (scan_y > max_y_mem[label_in])
                                    max_y_mem[label_in] <= scan_y;

                            end

                            // Update area
                            area_mem[label_in] <=
                                area_mem[label_in] + 1'b1;

                            // Update coordinate sums
                            sum_x_mem[label_in] <=
                                sum_x_mem[label_in] + scan_x;

                            sum_y_mem[label_in] <=
                                sum_y_mem[label_in] + scan_y;

                        end

                        else begin

                            overflow <= 1;

                        end

                    end

                    // End of image
                    if (scan_count == 15'd19199) begin

                        state <= FINISH;

                    end

                    else begin

                        scan_count <= scan_count + 1'b1;

                        // Update X and Y coordinates
                        if (scan_x == 8'd159) begin

                            scan_x <= 0;
                            scan_y <= scan_y + 1'b1;

                        end

                        else begin

                            scan_x <= scan_x + 1'b1;

                        end

                    end

                end

                // -------------------------
                // FINISH
                // -------------------------

                FINISH: begin

                    done <= 1;

                    state <= IDLE;

                end

                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule

