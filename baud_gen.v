module baud_gen#(parameter Bits=4)(
    input clk,rstn,enable,
    input [Bits-1:0] Final_Value,
    output done
);
reg [Bits-1:0] Q_reg,Q_next;

    always@(posedge clk or negedge rstn) begin
        if (!rstn) begin
            Q_reg<=0;
        end else begin
            if (enable) begin
                Q_reg<=Q_next;
            end else begin
                Q_reg<=Q_reg;
            end
        end
    end
    assign done = Q_reg ==Final_Value;

    always @(*) begin
        Q_next= done?0:Q_reg+1;
    end 
endmodule