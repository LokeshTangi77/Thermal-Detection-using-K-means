`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 10:53:33
// Design Name: 
// Module Name: centroid_update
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

module centroid_update (
    input wire clk,
    input wire rst,
    input wire start,

    input wire [22:0] sum1,
    input wire [22:0] sum2,
    input wire [22:0] sum3,

    input wire [14:0] count1,
    input wire [14:0] count2,
    input wire [14:0] count3,

    input wire [7:0] old_centroid1,
    input wire [7:0] old_centroid2,
    input wire [7:0] old_centroid3,

    output reg [7:0] new_centroid1,
    output reg [7:0] new_centroid2,
    output reg [7:0] new_centroid3,

    output reg done
);

    always @(posedge clk) begin

        if (rst) begin
            new_centroid1 <= 0;
            new_centroid2 <= 0;
            new_centroid3 <= 0;
            done <= 0;
        end

        else begin
            done <= 0;

            if (start) begin

                // Cluster 1
                if (count1 != 0)
                    new_centroid1 <= sum1 / count1;
                else
                    new_centroid1 <= old_centroid1;

                // Cluster 2
                if (count2 != 0)
                    new_centroid2 <= sum2 / count2;
                else
                    new_centroid2 <= old_centroid2;

                // Cluster 3
                if (count3 != 0)
                    new_centroid3 <= sum3 / count3;
                else
                    new_centroid3 <= old_centroid3;

                done <= 1;

            end
        end
    end

endmodule

