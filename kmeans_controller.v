`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 10:57:53
// Design Name: 
// Module Name: kmeans_controller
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


module kmeans_controller (
    input wire clk,
    input wire rst,
    input wire start,

    // K-means initialization interface
    output reg init_start,
    input wire init_done,

    input wire [7:0] init_centroid1,
    input wire [7:0] init_centroid2,
    input wire [7:0] init_centroid3,

    // Pixel reader interface
    output reg pixel_start,
    input wire pixel_done,

    // Cluster accumulator interface
    output reg accumulator_start,
    input wire accumulator_done,

    // Centroid update interface
    output reg centroid_update_start,
    input wire centroid_update_done,

    input wire [7:0] updated_centroid1,
    input wire [7:0] updated_centroid2,
    input wire [7:0] updated_centroid3,

    // Current centroids
    output reg [7:0] centroid1,
    output reg [7:0] centroid2,
    output reg [7:0] centroid3,

    // Status outputs
    output reg [3:0] iteration_count,
    output reg busy,
    output reg done
);

    // FSM states
    reg [3:0] state;

    localparam IDLE         = 4'd0;
    localparam INIT_START   = 4'd1;
    localparam WAIT_INIT    = 4'd2;
    localparam ACC_START    = 4'd3;
    localparam PIX_START    = 4'd4;
    localparam WAIT_SCAN    = 4'd5;
    localparam UPDATE_START = 4'd6;
    localparam WAIT_UPDATE  = 4'd7;
    localparam FINISH       = 4'd8;

    localparam MAX_ITERATIONS = 4'd10;

    // Completion flags
    reg pixel_done_seen;
    reg accumulator_done_seen;

    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;

            init_start <= 0;
            pixel_start <= 0;
            accumulator_start <= 0;
            centroid_update_start <= 0;

            centroid1 <= 0;
            centroid2 <= 0;
            centroid3 <= 0;

            iteration_count <= 0;

            pixel_done_seen <= 0;
            accumulator_done_seen <= 0;

            busy <= 0;
            done <= 0;

        end

        else begin

            // Default pulse signals
            init_start <= 0;
            pixel_start <= 0;
            accumulator_start <= 0;
            centroid_update_start <= 0;
            done <= 0;

            case (state)

                // -------------------------
                // IDLE
                // -------------------------
                IDLE: begin

                    busy <= 0;

                    if (start) begin

                        busy <= 1;
                        iteration_count <= 0;

                        pixel_done_seen <= 0;
                        accumulator_done_seen <= 0;

                        state <= INIT_START;

                    end
                end

                // -------------------------
                // Start initialization
                // -------------------------
                INIT_START: begin

                    init_start <= 1;
                    state <= WAIT_INIT;

                end

                // -------------------------
                // Wait for initial centroids
                // -------------------------
                WAIT_INIT: begin

                    if (init_done) begin

                        centroid1 <= init_centroid1;
                        centroid2 <= init_centroid2;
                        centroid3 <= init_centroid3;

                        state <= ACC_START;

                    end
                end

                // -------------------------
                // Start accumulator
                // -------------------------
                ACC_START: begin

                    pixel_done_seen <= 0;
                    accumulator_done_seen <= 0;

                    accumulator_start <= 1;

                    state <= PIX_START;

                end

                // -------------------------
                // Start pixel reader
                // -------------------------
                PIX_START: begin

                    pixel_start <= 1;

                    state <= WAIT_SCAN;

                end

                // -------------------------
                // Wait for both operations
                // -------------------------
                WAIT_SCAN: begin

                    if (pixel_done)
                        pixel_done_seen <= 1;

                    if (accumulator_done)
                        accumulator_done_seen <= 1;

                    if ((pixel_done_seen || pixel_done) &&
                        (accumulator_done_seen || accumulator_done)) begin

                        pixel_done_seen <= 0;
                        accumulator_done_seen <= 0;

                        state <= UPDATE_START;

                    end

                end

                // -------------------------
                // Start centroid update
                // -------------------------
                UPDATE_START: begin

                    centroid_update_start <= 1;

                    state <= WAIT_UPDATE;

                end

                // -------------------------
                // Wait for updated centroids
                // -------------------------
                WAIT_UPDATE: begin

                    if (centroid_update_done) begin

                        // Store updated centroids
                        centroid1 <= updated_centroid1;
                        centroid2 <= updated_centroid2;
                        centroid3 <= updated_centroid3;

                        // Count completed iterations
                        if (iteration_count < MAX_ITERATIONS)
                            iteration_count <= iteration_count + 1'b1;

                        // Check convergence
                        if ((centroid1 == updated_centroid1) &&
                            (centroid2 == updated_centroid2) &&
                            (centroid3 == updated_centroid3)) begin

                            state <= FINISH;

                        end

                        // Maximum iteration check
                        else if (iteration_count == MAX_ITERATIONS - 1'b1) begin

                            state <= FINISH;

                        end

                        // Repeat K-means
                        else begin

                            state <= ACC_START;

                        end

                    end

                end

                // -------------------------
                // Finish
                // -------------------------
                FINISH: begin

                    busy <= 0;
                    done <= 1;

                    state <= IDLE;

                end

                // -------------------------
                // Default
                // -------------------------
                default: begin

                    state <= IDLE;
                    busy <= 0;

                end

            endcase

        end

    end

endmodule
