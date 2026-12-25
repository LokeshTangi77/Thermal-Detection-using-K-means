`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 10:29:49
// Design Name: 
// Module Name: min_selector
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


module min_selector (

    input wire [7:0] distance1,
    input wire [7:0] distance2,
    input wire [7:0] distance3,

    input wire pixel_valid,

    output reg [1:0] cluster_id,
    output wire valid_out

);

    always @(*) begin

        // Select the minimum distance

        if ((distance1 <= distance2) &&
            (distance1 <= distance3)) begin

            cluster_id = 2'b00;

        end

        else if (distance2 <= distance3) begin

            cluster_id = 2'b01;

        end

        else begin

            cluster_id = 2'b10;

        end

    end

    // Propagate validity
    assign valid_out = pixel_valid;

endmodule

