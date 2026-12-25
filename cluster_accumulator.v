`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 10:47:43
// Design Name: 
// Module Name: cluster_accumulator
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



module cluster_accumulator (
    input wire clk,
    input wire rst,
    input wire start,

    input wire [7:0] pixel_in,
    input wire [1:0] cluster_id,
    input wire pixel_valid,

    output reg [22:0] sum1,
    output reg [22:0] sum2,
    output reg [22:0] sum3,

    output reg [14:0] count1,
    output reg [14:0] count2,
    output reg [14:0] count3,

    output reg done
);

    reg active;
    reg [14:0] total_pixels;

    always @(posedge clk) begin

        if (rst) begin
            sum1 <= 0;
            sum2 <= 0;
            sum3 <= 0;

            count1 <= 0;
            count2 <= 0;
            count3 <= 0;

            total_pixels <= 0;
            active <= 0;
            done <= 0;
        end

        else begin
            done <= 0;

            if (start) begin
                sum1 <= 0;
                sum2 <= 0;
                sum3 <= 0;

                count1 <= 0;
                count2 <= 0;
                count3 <= 0;

                total_pixels <= 0;
                active <= 1;
            end

            else if (active && pixel_valid) begin

                case (cluster_id)

                    2'b00: begin
                        sum1 <= sum1 + pixel_in;
                        count1 <= count1 + 1'b1;
                    end

                    2'b01: begin
                        sum2 <= sum2 + pixel_in;
                        count2 <= count2 + 1'b1;
                    end

                    2'b10: begin
                        sum3 <= sum3 + pixel_in;
                        count3 <= count3 + 1'b1;
                    end

                    default: begin
                    end

                endcase

                if (total_pixels == 15'd19199) begin
                    active <= 0;
                    done <= 1;
                end
                else begin
                    total_pixels <= total_pixels + 1'b1;
                end

            end
        end
    end

endmodule
