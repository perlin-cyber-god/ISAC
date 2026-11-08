// Educational sample-enabled DSP examples; synchronous active-high reset.
// See README MF.11 for timing, rounding, overflow, and exact-arithmetic limits.
module sample_delay (
    input wire clk, input wire rst, input wire in_valid,
    input wire signed [15:0] x,
    output reg out_valid, output reg signed [15:0] y
);
    reg signed [15:0] previous;
    always @(posedge clk) begin
        if (rst) begin
            previous <= 16'sd0; y <= 16'sd0; out_valid <= 1'b0;
        end else begin
            out_valid <= in_valid;
            if (in_valid) begin y <= previous; previous <= x; end
        end
    end
endmodule

module moving_average2 (
    input wire clk, input wire rst, input wire in_valid,
    input wire signed [15:0] x,
    output reg out_valid, output reg signed [15:0] y
);
    reg signed [15:0] previous;
    wire signed [16:0] wide_sum;
    wire signed [16:0] averaged;
    assign wide_sum = {x[15], x} + {previous[15], previous};
    assign averaged = wide_sum >>> 1;
    always @(posedge clk) begin
        if (rst) begin
            previous <= 16'sd0; y <= 16'sd0; out_valid <= 1'b0;
        end else begin
            out_valid <= in_valid;
            if (in_valid) begin
                y <= averaged[15:0];
                previous <= x;
            end
        end
    end
endmodule

module accumulator16 (
    input wire clk, input wire rst, input wire in_valid,
    input wire signed [15:0] x,
    output reg out_valid, output reg signed [15:0] y
);
    always @(posedge clk) begin
        if (rst) begin y <= 16'sd0; out_valid <= 1'b0; end
        else begin
            out_valid <= in_valid;
            if (in_valid) y <= y + x;
        end
    end
endmodule
