`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 12:22:35
// Design Name: 
// Module Name: human_candidate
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



module human_candidate (

    input wire feature_valid,

    input wire [14:0] area,
    input wire [7:0] object_width,
    input wire [7:0] object_height,

    output reg human_candidate,
    output reg candidate_valid

);

    // Extended arithmetic for aspect ratio comparisons
    wire [10:0] height_times_10;
    wire [10:0] width_times_12;
    wire [10:0] width_times_4;

    assign height_times_10 =
        object_height * 11'd10;

    assign width_times_12 =
        object_width * 11'd12;

    assign width_times_4 =
        object_width * 11'd4;

    always @(*) begin

        human_candidate = 1'b0;
        candidate_valid = 1'b0;

        if (feature_valid) begin

            candidate_valid = 1'b1;

            if ((area >= 15'd150) &&
                (area <= 15'd3000) &&

                (object_width >= 8'd25) &&
                (object_width <= 8'd80) &&

                (object_height >= 8'd25) &&
                (object_height <= 8'd120) &&

                (height_times_10 >= width_times_12) &&
                (object_height <= width_times_4)) begin

                human_candidate = 1'b1;

            end

        end

    end

endmodule

