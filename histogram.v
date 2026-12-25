`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 10:14:56
// Design Name: 
// Module Name: histogram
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



module histogram (
    input wire clk,
    input wire rst,
    input wire start,

    input wire [7:0] pixel_in,
    input wire pixel_valid,

    input wire [7:0] bin_addr,
    output reg [14:0] bin_count,

    output reg ready,
    output reg done
);

    // 256 histogram bins
    reg [14:0] hist [0:255];

    // Internal registers
    reg [7:0] clear_index;
    reg [14:0] pixel_count;

    // State definitions
    reg [1:0] state;

    localparam CLEAR  = 2'b00;
    localparam COLLECT = 2'b01;
    localparam FINISH = 2'b10;

    always @(posedge clk) begin

        if (rst) begin

            state       <= CLEAR;
            clear_index <= 0;
            pixel_count <= 0;

            ready       <= 0;
            done        <= 0;
            bin_count   <= 0;

        end

        else begin

            done <= 0;

            // Synchronous histogram read
            bin_count <= hist[bin_addr];

            case (state)

                // Clear all 256 bins
                CLEAR: begin

                    ready <= 0;

                    hist[clear_index] <= 15'd0;

                    if (clear_index == 8'd255) begin

                        clear_index <= 0;
                        pixel_count <= 0;

                        ready <= 1;
                        state <= COLLECT;

                    end

                    else begin
                        clear_index <= clear_index + 1'b1;
                    end

                end

                // Count incoming pixels
                COLLECT: begin

                    ready <= 1;

                    if (pixel_valid) begin

                        hist[pixel_in] <= hist[pixel_in] + 1'b1;

                        if (pixel_count == 15'd19199) begin

                            state <= FINISH;
                            ready <= 0;
                            done  <= 1;

                        end

                        else begin
                            pixel_count <= pixel_count + 1'b1;
                        end

                    end

                end

                // Frame histogram completed
                FINISH: begin

                    ready <= 0;

                    if (start) begin

                        clear_index <= 0;
                        pixel_count <= 0;

                        state <= CLEAR;

                    end

                end

                default: begin

                    state <= CLEAR;
                    ready <= 0;

                end

            endcase

        end

    end

endmodule
