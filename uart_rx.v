module uart_rx#(
    parameter D_BIT = 8 , SB_TICK = 16
)(
    input clk , rstn ,rx ,s_tick,
    output reg rx_done_tick ,
    output [D_BIT-1:0]dout
);
localparam [1:0] 
            idle=2'b00,
            start=2'b01,
            data=2'b10,
            stop=2'b11;

reg [1:0] p_state , n_state;
reg [3:0] s_reg , s_next;
reg [$clog2(D_BIT)-1:0] n_reg , n_next;
reg [D_BIT-1:0] b_reg , b_next;

always @(posedge clk or negedge rstn) begin

    if (!rstn) begin
        p_state <= idle;
        s_reg <= 4'b0;
        n_reg <= 'b0;
        b_reg <= 'b0;
    end else begin
        p_state <= n_state;
        s_reg <= s_next;
        n_reg <= n_next;
        b_reg <= b_next;
    end
end

always @* begin
    n_state = p_state;
    rx_done_tick=1'b0;
    s_next = s_reg;
    n_next = n_reg;
    b_next = b_reg;

case (p_state)
    idle:begin
        if(~rx)begin
            n_state = start;
            s_next = 'b0;
        end
         end
    start:begin
        if (s_tick) begin
            if (s_reg==7) begin
                n_state = data;
                s_next = 'b0;
                n_next = 'b0;
            end else begin 
                s_next = s_reg + 1;
            end
        end
        end
    data:begin
        if (s_tick) begin
            if (s_reg==15) begin
                s_next = 'b0;
                b_next = {rx,b_reg[7:1]};
                if (n_reg==D_BIT-1) begin
                    n_state = stop;
                end else begin
                    n_next = n_reg + 1;
                end
            end else begin
                s_next = s_reg + 1;
            end
        end
        end
    stop:begin
        if (s_tick) begin
            if (s_reg==SB_TICK-1) begin
                n_state = idle;
                rx_done_tick = 1'b1;
            end else begin
                s_next =s_reg + 1;
            end
        end
        end
endcase
end
assign dout = b_reg;
endmodule