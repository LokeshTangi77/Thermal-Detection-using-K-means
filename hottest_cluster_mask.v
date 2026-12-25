`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 11:11:41
// Design Name: 
// Module Name: hottest_cluster_mask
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



module hottest_cluster_mask (

    input wire [7:0] centroid1,
    input wire [7:0] centroid2,
    input wire [7:0] centroid3,

    input wire [1:0] cluster_id,
    input wire pixel_valid,

    output reg [1:0] hottest_cluster_id,
    output reg mask_pixel,
    output wire mask_valid

);

    // Select cluster having highest centroid
    // Ties are resolved in favour of lower cluster ID

    always @(*) begin

        if ((centroid1 >= centroid2) &&
            (centroid1 >= centroid3)) begin

            hottest_cluster_id = 2'b00;

        end

        else if (centroid2 >= centroid3) begin

            hottest_cluster_id = 2'b01;

        end

        else begin

            hottest_cluster_id = 2'b10;

        end

    end

    // Generate binary mask
    always @(*) begin

        if (pixel_valid && 
            (cluster_id == hottest_cluster_id))
            mask_pixel = 1'b1;

        else
            mask_pixel = 1'b0;

    end

    assign mask_valid = pixel_valid;

endmodule

