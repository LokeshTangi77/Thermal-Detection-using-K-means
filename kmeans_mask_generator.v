
`timescale 1ns / 1ps

module kmeans_mask_generator (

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

    // Binary mask output
    output wire mask_pixel,
    output wire mask_valid,

    output wire [1:0] hottest_cluster_id,
    output wire done

);

    // --------------------------------
    // Pixel Reader signals
    // --------------------------------

    wire [7:0] pixel_out;
    wire pixel_valid;
    wire reader_done;

    // --------------------------------
    // Distance Calculator signals
    // --------------------------------

    wire [7:0] distance1;
    wire [7:0] distance2;
    wire [7:0] distance3;
    wire distance_valid;

    // --------------------------------
    // Minimum Selector signals
    // --------------------------------

    wire [1:0] cluster_id;
    wire cluster_valid;

    // --------------------------------
    // Module 1: Pixel Reader
    // --------------------------------

    pixel_reader PR (
        .clk(clk),
        .rst(rst),
        .start(start),
        .mem_dout(mem_dout),

        .mem_addr(mem_addr),
        .pixel_out(pixel_out),
        .pixel_valid(pixel_valid),
        .done(reader_done)
    );

    // --------------------------------
    // Module 2: Distance Calculator
    // --------------------------------

    distance_calculator DIST (
        .pixel_in(pixel_out),

        .centroid1(centroid1),
        .centroid2(centroid2),
        .centroid3(centroid3),

        .pixel_valid(pixel_valid),

        .distance1(distance1),
        .distance2(distance2),
        .distance3(distance3),

        .valid_out(distance_valid)
    );

    // --------------------------------
    // Module 3: Minimum Selector
    // --------------------------------

    min_selector MIN (
        .distance1(distance1),
        .distance2(distance2),
        .distance3(distance3),

        .pixel_valid(distance_valid),

        .cluster_id(cluster_id),
        .valid_out(cluster_valid)
    );

    // --------------------------------
    // Module 4: Hottest Cluster Mask
    // --------------------------------

    hottest_cluster_mask MASK (
        .centroid1(centroid1),
        .centroid2(centroid2),
        .centroid3(centroid3),

        .cluster_id(cluster_id),
        .pixel_valid(cluster_valid),

        .hottest_cluster_id(hottest_cluster_id),
        .mask_pixel(mask_pixel),
        .mask_valid(mask_valid)
    );

    // Reader completion
    assign done = reader_done;

endmodule
