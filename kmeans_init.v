`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 10:19:24
// Design Name: 
// Module Name: kmeans_init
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


module kmeans_init (

    input wire clk,
    input wire rst,
    input wire start,

    // Histogram interface
    output reg [7:0] hist_addr,
    input wire [14:0] hist_count,

    // Initial centroids
    output reg [7:0] centroid1,
    output reg [7:0] centroid2,
    output reg [7:0] centroid3,

    output reg done

);

    // State definitions
    reg [1:0] state;

    localparam IDLE    = 2'b00;
    localparam WAIT    = 2'b01;
    localparam PROCESS = 2'b10;

    // Cumulative pixel count
    reg [15:0] cumulative_count;

    // Percentile detection flags
    reg found20;
    reg found60;
    reg found90;

    // Calculate next cumulative count
    wire [15:0] cumulative_next;

    assign cumulative_next =
        cumulative_count + {1'b0, hist_count};

    // Main controller
    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;

            hist_addr <= 0;

            cumulative_count <= 0;

            centroid1 <= 0;
            centroid2 <= 0;
            centroid3 <= 0;

            found20 <= 0;
            found60 <= 0;
            found90 <= 0;

            done <= 0;

        end

        else begin

            done <= 0;

            case (state)

                // Wait for start
                IDLE: begin

                    if (start) begin

                        hist_addr <= 0;

                        cumulative_count <= 0;

                        found20 <= 0;
                        found60 <= 0;
                        found90 <= 0;

                        centroid1 <= 0;
                        centroid2 <= 0;
                        centroid3 <= 0;

                        state <= WAIT;

                    end

                end

                // Wait for synchronous histogram output
                WAIT: begin

                    state <= PROCESS;

                end

                // Process current histogram bin
                PROCESS: begin

                    cumulative_count <= cumulative_next;

                    // Find 20th percentile
                    if (!found20 &&
                        cumulative_next >= 16'd3840) begin

                        centroid1 <= hist_addr;
                        found20 <= 1;

                    end

                    // Find 60th percentile
                    if (!found60 &&
                        cumulative_next >= 16'd11520) begin

                        centroid2 <= hist_addr;
                        found60 <= 1;

                    end

                    // Find 90th percentile
                    if (!found90 &&
                        cumulative_next >= 16'd17280) begin

                        centroid3 <= hist_addr;
                        found90 <= 1;

                    end

                    // All three centroids found
                    if ((found20 ||
                         cumulative_next >= 16'd3840) &&

                        (found60 ||
                         cumulative_next >= 16'd11520) &&

                        (found90 ||
                         cumulative_next >= 16'd17280)) begin

                        done <= 1;
                        state <= IDLE;

                    end

                    else begin

                        hist_addr <= hist_addr + 1'b1;
                        state <= WAIT;

                    end

                end

                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule

