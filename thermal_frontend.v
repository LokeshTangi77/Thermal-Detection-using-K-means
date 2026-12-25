
`timescale 1ns / 1ps

module thermal_frontend (
    input wire clk,
    input wire rst,
    input wire start,

    output wire [7:0] centroid1,
    output wire [7:0] centroid2,
    output wire [7:0] centroid3,

    output reg busy,
    output reg done
);

    // --------------------------------
    // Internal signals
    // --------------------------------

    wire [14:0] mem_addr;
    wire [7:0] mem_dout;

    wire [7:0] pixel_out;
    wire pixel_valid;
    wire reader_done;

    wire hist_ready;
    wire hist_done;

    wire [7:0] hist_addr;
    wire [14:0] hist_count;

    wire init_done;

    reg reader_start;
    reg init_start;

    reg reader_done_seen;
    reg hist_done_seen;

    reg [2:0] state;

    // --------------------------------
    // FSM states
    // --------------------------------

    localparam IDLE       = 3'd0;
    localparam WAIT_HIST  = 3'd1;
    localparam START_READ = 3'd2;
    localparam WAIT_READ  = 3'd3;
    localparam START_INIT = 3'd4;
    localparam WAIT_INIT  = 3'd5;
    localparam FINISH     = 3'd6;

    // --------------------------------
    // Module 1: Frame Buffer
    // --------------------------------

    frame_buffer FB (
        .clk(clk),
        .we(1'b0),
        .addr(mem_addr),
        .din(8'd0),
        .dout(mem_dout)
    );

    // --------------------------------
    // Module 2: Pixel Reader
    // --------------------------------

    pixel_reader PR (
        .clk(clk),
        .rst(rst),
        .start(reader_start),
        .mem_dout(mem_dout),
        .mem_addr(mem_addr),
        .pixel_out(pixel_out),
        .pixel_valid(pixel_valid),
        .done(reader_done)
    );

    // --------------------------------
    // Module 3: Histogram
    // --------------------------------

    histogram HIST (
        .clk(clk),
        .rst(rst),
        .start(1'b0),
        .pixel_in(pixel_out),
        .pixel_valid(pixel_valid),
        .bin_addr(hist_addr),
        .bin_count(hist_count),
        .ready(hist_ready),
        .done(hist_done)
    );

    // --------------------------------
    // Module 4: K-means Initialization
    // --------------------------------

    kmeans_init KINIT (
        .clk(clk),
        .rst(rst),
        .start(init_start),
        .hist_addr(hist_addr),
        .hist_count(hist_count),
        .centroid1(centroid1),
        .centroid2(centroid2),
        .centroid3(centroid3),
        .done(init_done)
    );

    // --------------------------------
    // Main Controller
    // --------------------------------

    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;

            reader_start <= 0;
            init_start <= 0;

            reader_done_seen <= 0;
            hist_done_seen <= 0;

            busy <= 0;
            done <= 0;

        end

        else begin

            // Default pulse signals
            reader_start <= 0;
            init_start <= 0;
            done <= 0;

            case (state)

                // Wait for external start
                IDLE: begin

                    busy <= 0;

                    if (start) begin

                        busy <= 1;

                        reader_done_seen <= 0;
                        hist_done_seen <= 0;

                        state <= WAIT_HIST;

                    end

                end

                // Histogram clears its bins automatically
                WAIT_HIST: begin

                    busy <= 1;

                    if (hist_ready)
                        state <= START_READ;

                end

                // Start pixel reader
                START_READ: begin

                    reader_start <= 1;
                    state <= WAIT_READ;

                end

                // Wait for both reader and histogram
                WAIT_READ: begin

                    if (reader_done)
                        reader_done_seen <= 1;

                    if (hist_done)
                        hist_done_seen <= 1;

                    if ((reader_done_seen || reader_done) &&
                        (hist_done_seen || hist_done)) begin

                        state <= START_INIT;

                    end

                end

                // Start centroid initialization
                START_INIT: begin

                    init_start <= 1;
                    state <= WAIT_INIT;

                end

                // Wait for all three initial centroids
                WAIT_INIT: begin

                    if (init_done)
                        state <= FINISH;

                end

                // Finish
                FINISH: begin

                    busy <= 0;
                    done <= 1;

                    state <= IDLE;

                end

                default: begin

                    state <= IDLE;
                    busy <= 0;

                end

            endcase

        end

    end

endmodule
