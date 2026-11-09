// Educational Gray-QPSK mapper; Q1.15 coordinates, one accepted pair per valid.
module qpsk_symbol_mapper (
    input wire clk,
    input wire rst,
    input wire in_valid,
    input wire [1:0] bits,
    output reg out_valid,
    output reg signed [15:0] i_symbol,
    output reg signed [15:0] q_symbol
);
    localparam signed [15:0] POS = 16'sd23170;
    localparam signed [15:0] NEG = -16'sd23170;
    always @(posedge clk) begin
        if (rst) begin
            i_symbol <= 16'sd0;
            q_symbol <= 16'sd0;
            out_valid <= 1'b0;
        end else begin
            out_valid <= in_valid;
            if (in_valid) begin
                i_symbol <= bits[1] ? NEG : POS;
                q_symbol <= bits[0] ? NEG : POS;
            end
        end
    end
endmodule
