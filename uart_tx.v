module uart_tx#(
    parameter D_BIT = 8 , SB_TICK = 16
)(
    input clk , rstn,
    input tx_start , s_tick,
    input [D_BIT-1:0] din,
    output reg tx_done_tick,
    output tx
);
   localparam [1:0]
        idle  = 2'b00,
        start = 2'b01,
        data  = 2'b10,
        stop  = 2'b11;

    reg [1:0] p_state , n_state;
    reg [3:0] s_reg, s_next;
    reg [$clog2(D_BIT)-1:0] n_reg , n_next;
    reg [D_BIT-1:0] b_reg , b_next;
    reg tx_reg , tx_next;

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            p_state <= idle;
            s_reg <= 0;
            n_reg <= 0;
            b_reg <= 0;
            tx_reg <= 1'b1;
        end
        else begin
            p_state <= n_state;
            s_reg <= s_next;
            n_reg <= n_next;
            b_reg <= b_next;
            tx_reg <= tx_next;
        end
    end

    always @( *) begin
        n_state = p_state;
        s_next = s_reg;
        n_next = n_reg;
        b_next = b_reg;
        tx_next = tx_reg;

        case (p_state)
            idle:
                begin
                    tx_next = 1'b1;
                    if (tx_start) begin
                        n_state = start;
                        s_next = 0;
                        b_next = din;
                    end
                end 
            start: 
                begin
                    tx_next = 1'b0;
                    if (s_tick) begin
                        if (s_reg==15) begin
                            n_state = data;
                            s_next = 0;
                            n_next = 0;
                        end
                    end else
                           s_next = s_reg + 1 ;
                end
            data:
                begin
                    tx_next = b_reg[0];
                    if (s_tick)
                        if (s_reg == 15) begin
                            s_next = 0;
                            b_next = b_reg >> 1;
                            if (n_reg == (D_BIT-1)) begin
                                n_state = stop;
                            end else
                                    n_next = n_reg + 1;
                        end else 
                                s_next = s_reg + 1;
                end
            stop:
                begin
                    tx_next = 1'b1;
                    if (s_tick)
                        if (s_reg == (SB_TICK-1)) begin
                            n_state = idle;
                            tx_done_tick = 1'b1;
                        end else 
                                s_next = s_reg + 1;
                end
        endcase
    end
assign tx = tx_reg;

endmodule