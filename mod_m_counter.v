module mod_m_counter #(
    parameter M = 10,              // Modulus value (default to 10)
    parameter N = 4                // Number of bits required to store M-1 (2^N >= M)
)(
    input  wire          clk,      // System clock
    input  wire          reset,    // Active-high synchronous reset
    output reg  [N-1:0]  q,        // Counter output
    output wire          max_tick  // High for 1 clock cycle when counter reaches M-1
);

    // Counter logic
    always @(posedge clk) begin
        if (reset) begin
            q <= 0;
        end else if (q == M - 1) begin
            q <= 0;
        end else begin
            q <= q + 1;
        end
    end

    // Output tick generation (useful for enabling UART TX/RX blocks)
    assign max_tick = (q == M - 1) ? 1'b1 : 1'b0;

endmodule