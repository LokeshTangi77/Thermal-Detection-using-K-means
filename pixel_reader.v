`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 09:51:48
// Design Name: 
// Module Name: pixel_reader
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




module pixel_reader (
    input wire clk,
    input wire rst,
    input wire start,
    input wire [7:0] mem_dout,

    output reg [14:0] mem_addr,
    output reg [7:0] pixel_out,
    output reg pixel_valid,
    output reg done
);

    reg [14:0] count;
    reg [1:0] state;

    localparam IDLE    = 2'b00;
    localparam WAIT    = 2'b01;
    localparam CAPTURE = 2'b10;

    always @(posedge clk) begin

        if (rst) begin
            count       <= 0;
            mem_addr    <= 0;
            pixel_out   <= 0;
            pixel_valid <= 0;
            done        <= 0;
            state       <= IDLE;
        end

        else begin
            pixel_valid <= 0;
            done        <= 0;

            case (state)

                IDLE: begin
                    if (start) begin
                        count    <= 0;
                        mem_addr <= 0;
                        state    <= WAIT;
                    end
                end

                WAIT: begin
                    state <= CAPTURE;
                end

                CAPTURE: begin
                    pixel_out   <= mem_dout;
                    pixel_valid <= 1;

                    if (count == 19199) begin
                        done  <= 1;
                        state <= IDLE;
                    end
                    else begin
                        count    <= count + 1'b1;
                        mem_addr <= count + 1'b1;
                        state    <= WAIT;
                    end
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule


