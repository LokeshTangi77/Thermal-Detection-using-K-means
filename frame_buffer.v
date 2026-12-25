
module frame_buffer (
    input wire clk,
    input wire we,
    input wire [14:0] addr,
    input wire [7:0] din,
    output reg [7:0] dout
);

    reg [7:0] mem [0:19199];

    // Load thermal image from memory file
    initial begin
        $readmemh("thermal_image.mem", mem);
    end

    always @(posedge clk) begin
        if (addr < 19200) begin
            if (we)
                mem[addr] <= din;

            dout <= mem[addr];
        end
        else begin
            dout <= 8'd0;
        end
    end

endmodule

