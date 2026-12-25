`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.12.2026 12:27:28
// Design Name: 
// Module Name: postprocessing_top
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


module postprocessing_top (

    input wire clk,
    input wire rst,
    input wire start,

    // Binary mask input
    input wire pixel_in,
    input wire pixel_valid,

    // Input frame handshake
    output wire frame_ready,

    // Final outputs
    output reg human_detected,
    output reg done,

    // Status
    output wire [14:0] component_count

);

    // --------------------------------
    // FSM STATES
    // --------------------------------

    localparam IDLE          = 3'd0;
    localparam CCL_START     = 3'd1;
    localparam CCL_WAIT      = 3'd2;
    localparam FEATURE_START = 3'd3;
    localparam FEATURE_WAIT  = 3'd4;
    localparam EVAL_WAIT     = 3'd5;
    localparam EVAL_CHECK    = 3'd6;
    localparam FINISH        = 3'd7;

    reg [2:0] state;

    // --------------------------------
    // CCL SIGNALS
    // --------------------------------

    wire ccl_done;

    wire [14:0] ccl_label_addr;
    wire [14:0] ccl_label_out;

    wire [14:0] ccl_component_count;

    wire ccl_start;

    assign ccl_start = (state == CCL_START);

    assign frame_ready = (state == CCL_WAIT);

    assign component_count = ccl_component_count;

    // --------------------------------
    // FEATURE EXTRACTION SIGNALS
    // --------------------------------

    wire feature_done;

    wire [14:0] feature_label_addr;
    wire [14:0] feature_label_in;

    reg [6:0] feature_select;

    wire [14:0] object_area;

    wire [7:0] min_x;
    wire [7:0] max_x;

    wire [7:0] min_y;
    wire [7:0] max_y;

    wire [7:0] object_width;
    wire [7:0] object_height;

    wire [7:0] centroid_x;
    wire [7:0] centroid_y;

    wire feature_overflow;

    wire feature_start;

    assign feature_start =
        (state == FEATURE_START);

    // CCL label memory connection
    assign feature_label_in = ccl_label_out;

    // --------------------------------
    // HUMAN DETECTOR SIGNALS
    // --------------------------------

    wire candidate_output;
    wire candidate_valid;

    wire feature_valid;

    assign feature_valid =
        (state == EVAL_CHECK);

    // --------------------------------
    // CCL INSTANCE
    // --------------------------------

    ccl u_ccl (

        .clk(clk),
        .rst(rst),
        .start(ccl_start),

        .pixel_in(pixel_in),
        .pixel_valid(pixel_valid),

        .label_addr(feature_label_addr),
        .label_out(ccl_label_out),

        .component_count(ccl_component_count),
        .done(ccl_done)

    );

    // --------------------------------
    // FEATURE EXTRACTION INSTANCE
    // --------------------------------

    feature_extraction u_feature_extraction (

        .clk(clk),
        .rst(rst),
        .start(feature_start),

        .label_addr(feature_label_addr),
        .label_in(feature_label_in),

        .feature_select(feature_select),

        .area(object_area),

        .min_x(min_x),
        .max_x(max_x),

        .min_y(min_y),
        .max_y(max_y),

        .object_width(object_width),
        .object_height(object_height),

        .centroid_x(centroid_x),
        .centroid_y(centroid_y),

        .overflow(feature_overflow),
        .done(feature_done)

    );

    // --------------------------------
    // HUMAN CANDIDATE INSTANCE
    // --------------------------------

    human_candidate u_human_candidate (

        .feature_valid(feature_valid),

        .area(object_area),
        .object_width(object_width),
        .object_height(object_height),

        .human_candidate(candidate_output),
        .candidate_valid(candidate_valid)

    );

    // --------------------------------
    // MAIN CONTROLLER
    // --------------------------------

    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;

            feature_select <= 0;

            human_detected <= 0;
            done <= 0;

        end

        else begin

            done <= 0;

            case (state)

                // ---------------------
                // IDLE
                // ---------------------

                IDLE: begin

                    if (start) begin

                        human_detected <= 0;

                        feature_select <= 0;

                        state <= CCL_START;

                    end

                end

                // ---------------------
                // START CCL
                // ---------------------

                CCL_START: begin

                    state <= CCL_WAIT;

                end

                // ---------------------
                // WAIT FOR INPUT FRAME
                // AND CCL COMPLETION
                // ---------------------

                CCL_WAIT: begin

                    if (ccl_done) begin

                        state <= FEATURE_START;

                    end

                end

                // ---------------------
                // START FEATURE EXTRACTION
                // ---------------------

                FEATURE_START: begin

                    state <= FEATURE_WAIT;

                end

                // ---------------------
                // WAIT FOR FEATURES
                // ---------------------

                FEATURE_WAIT: begin

                    if (feature_done) begin

                        if (ccl_component_count == 0) begin

                            state <= FINISH;

                        end

                        else if (ccl_component_count > 15'd64) begin

                            // More than 64 components:
                            // feature module cannot process all.
                            state <= FINISH;

                        end

                        else begin

                            feature_select <= 1;

                            state <= EVAL_WAIT;

                        end

                    end

                end

                // ---------------------
                // ALLOW FEATURES TO SETTLE
                // ---------------------

                EVAL_WAIT: begin

                    state <= EVAL_CHECK;

                end

                // ---------------------
                // CHECK CURRENT COMPONENT
                // ---------------------

                EVAL_CHECK: begin

                    if (candidate_valid &&
                        candidate_output) begin

                        human_detected <= 1'b1;

                    end

                    if (feature_select >= ccl_component_count) begin

                        state <= FINISH;

                    end

                    else begin

                        feature_select <= feature_select + 1'b1;

                        state <= EVAL_WAIT;

                    end

                end

                // ---------------------
                // FINISH
                // ---------------------

                FINISH: begin

                    done <= 1'b1;

                    state <= IDLE;

                end

                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule

