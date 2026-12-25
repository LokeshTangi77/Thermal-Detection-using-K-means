
`timescale 1ns / 1ps

module kmeans_morphology_top (

    input wire clk,
    input wire rst,
    input wire start,

    // Frame buffer interface
    input wire [7:0] mem_dout,
    output wire [14:0] mem_addr,

    // Final K-means centroids
    input wire [7:0] centroid1,
    input wire [7:0] centroid2,
    input wire [7:0] centroid3,

    // Clean binary mask output
    output wire mask_out,
    output wire mask_valid,

    // Status
    output reg done

);

    // --------------------------------
    // Internal signals
    // --------------------------------

    reg mask_start;
    reg morph_start;

    wire raw_mask_pixel;
    wire raw_mask_valid;

    wire [1:0] hottest_cluster_id;
    wire mask_generator_done;

    wire morphology_done;

    reg [2:0] state;

    reg mask_done_seen;
    reg morph_done_seen;

    localparam IDLE       = 3'd0;
    localparam START_MORPH = 3'd1;
    localparam START_MASK  = 3'd2;
    localparam WAIT_BOTH   = 3'd3;
    localparam FINISH      = 3'd4;

    // --------------------------------
    // Module 1: K-means Mask Generator
    // --------------------------------

    kmeans_mask_generator MASK_GEN (

        .clk(clk),
        .rst(rst),
        .start(mask_start),

        .mem_dout(mem_dout),
        .mem_addr(mem_addr),

        .centroid1(centroid1),
        .centroid2(centroid2),
        .centroid3(centroid3),

        .mask_pixel(raw_mask_pixel),
        .mask_valid(raw_mask_valid),

        .hottest_cluster_id(hottest_cluster_id),
        .done(mask_generator_done)

    );

    // --------------------------------
    // Module 2: Morphological Opening
    // --------------------------------

    morphological_opening MORPH (

        .clk(clk),
        .rst(rst),
        .start(morph_start),

        .pixel_in(raw_mask_pixel),
        .pixel_valid(raw_mask_valid),

        .mask_out(mask_out),
        .mask_valid(mask_valid),
        .done(morphology_done)

    );

    // --------------------------------
    // Main Controller
    // --------------------------------

    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;

            mask_start <= 0;
            morph_start <= 0;

            mask_done_seen <= 0;
            morph_done_seen <= 0;

            done <= 0;

        end

        else begin

            mask_start <= 0;
            morph_start <= 0;
            done <= 0;

            case (state)

                IDLE: begin

                    if (start) begin

                        mask_done_seen <= 0;
                        morph_done_seen <= 0;

                        state <= START_MORPH;

                    end

                end

                // Start morphology first
                START_MORPH: begin

                    morph_start <= 1;
                    state <= START_MASK;

                end

                // Start mask generation
                START_MASK: begin

                    mask_start <= 1;
                    state <= WAIT_BOTH;

                end

                // Wait for both modules
                WAIT_BOTH: begin

                    if (mask_generator_done)
                        mask_done_seen <= 1;

                    if (morphology_done)
                        morph_done_seen <= 1;

                    if ((mask_done_seen || mask_generator_done) &&
                        (morph_done_seen || morphology_done)) begin

                        state <= FINISH;

                    end

                end

                FINISH: begin

                    done <= 1;
                    state <= IDLE;

                end

                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule

