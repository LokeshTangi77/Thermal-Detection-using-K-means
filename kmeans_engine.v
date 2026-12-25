
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 15.12.2026 13:48:28
// Design Name: 
// Module Name: kmeans_engine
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



`timescale 1ns / 1ps

module kmeans_engine (

    input wire clk,
    input wire rst,
    input wire start,

    // Initial centroids from thermal_frontend
    input wire [7:0] init_centroid1,
    input wire [7:0] init_centroid2,
    input wire [7:0] init_centroid3,

    // Pixel reader interface
    output wire pixel_start,
    input wire [7:0] pixel_in,
    input wire pixel_valid,
    input wire pixel_done,

    // Final centroids
    output wire [7:0] centroid1,
    output wire [7:0] centroid2,
    output wire [7:0] centroid3,

    // Status outputs
    output wire [3:0] iteration_count,
    output wire busy,
    output wire done

);

    // --------------------------------
    // Internal signals
    // --------------------------------

    // Distance calculator
    wire [7:0] distance1;
    wire [7:0] distance2;
    wire [7:0] distance3;
    wire distance_valid;

    // Minimum selector
    wire [1:0] cluster_id;
    wire cluster_valid;

    // Cluster accumulator
    wire [22:0] sum1;
    wire [22:0] sum2;
    wire [22:0] sum3;

    wire [14:0] count1;
    wire [14:0] count2;
    wire [14:0] count3;

    wire accumulator_done;

    // Centroid update
    wire [7:0] updated_centroid1;
    wire [7:0] updated_centroid2;
    wire [7:0] updated_centroid3;

    wire centroid_update_done;

    // Controller signals
    wire init_start;
    wire accumulator_start;
    wire centroid_update_start;

    // --------------------------------
    // Module 1: Distance Calculator
    // --------------------------------

    distance_calculator DIST (
        .pixel_in(pixel_in),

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
    // Module 2: Minimum Selector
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
    // Module 3: Cluster Accumulator
    // --------------------------------

    cluster_accumulator ACC (
        .clk(clk),
        .rst(rst),
        .start(accumulator_start),

        .pixel_in(pixel_in),
        .cluster_id(cluster_id),
        .pixel_valid(cluster_valid),

        .sum1(sum1),
        .sum2(sum2),
        .sum3(sum3),

        .count1(count1),
        .count2(count2),
        .count3(count3),

        .done(accumulator_done)
    );

    // --------------------------------
    // Module 4: Centroid Update
    // --------------------------------

    centroid_update UPDATE (
        .clk(clk),
        .rst(rst),
        .start(centroid_update_start),

        .sum1(sum1),
        .sum2(sum2),
        .sum3(sum3),

        .count1(count1),
        .count2(count2),
        .count3(count3),

        .old_centroid1(centroid1),
        .old_centroid2(centroid2),
        .old_centroid3(centroid3),

        .new_centroid1(updated_centroid1),
        .new_centroid2(updated_centroid2),
        .new_centroid3(updated_centroid3),

        .done(centroid_update_done)
    );

    // --------------------------------
    // Module 5: K-means Controller
    // --------------------------------

    kmeans_controller CTRL (
        .clk(clk),
        .rst(rst),
        .start(start),

        // Initialization already completed
        // by thermal_frontend
        .init_start(init_start),
        .init_done(1'b1),

        .init_centroid1(init_centroid1),
        .init_centroid2(init_centroid2),
        .init_centroid3(init_centroid3),

        // Pixel reader
        .pixel_start(pixel_start),
        .pixel_done(pixel_done),

        // Accumulator
        .accumulator_start(accumulator_start),
        .accumulator_done(accumulator_done),

        // Centroid update
        .centroid_update_start(centroid_update_start),
        .centroid_update_done(centroid_update_done),

        .updated_centroid1(updated_centroid1),
        .updated_centroid2(updated_centroid2),
        .updated_centroid3(updated_centroid3),

        // Current centroids
        .centroid1(centroid1),
        .centroid2(centroid2),
        .centroid3(centroid3),

        // Status
        .iteration_count(iteration_count),
        .busy(busy),
        .done(done)
    );

endmodule

