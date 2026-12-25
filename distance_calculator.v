`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 10:23:03
// Design Name: 
// Module Name: distance_calculator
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



module distance_calculator (

    input wire [7:0] pixel_in,

    input wire [7:0] centroid1,
    input wire [7:0] centroid2,
    input wire [7:0] centroid3,

    input wire pixel_valid,

    output wire [7:0] distance1,
    output wire [7:0] distance2,
    output wire [7:0] distance3,

    output wire valid_out

);

    // Parallel absolute distance calculations

    assign distance1 =
        (pixel_in >= centroid1) ?
        (pixel_in - centroid1) :
        (centroid1 - pixel_in);

    assign distance2 =
        (pixel_in >= centroid2) ?
        (pixel_in - centroid2) :
        (centroid2 - pixel_in);

    assign distance3 =
        (pixel_in >= centroid3) ?
        (pixel_in - centroid3) :
        (centroid3 - pixel_in);

    // Pass the pixel validity signal
    assign valid_out = pixel_valid;

endmodule
