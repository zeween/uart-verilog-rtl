module uart#(
    // Defualt setting
    //19200 baud , 8 data bits , 1 stop bit , 2^2 FIFO
    parameter D_BIT = 8 ,   //# data bits
              SB_TICK = 16 ,//# tick for stop bit
                            //16/24/32 for 1/1.5/2 bits 
              DVSR = 163 ,  //#baud rate divisor
                            //DVSR = 50M/(16 * baud rate)
              DVSR_BIT = 8 ,//#bits of divisor
              FIFO_W = 2    //# words in FIFO=2^FIFO_W
)(
    input clk , rstn,
    input rd_uart , wr_uart , rx ,
    input [D_BIT-1:0] Wdata,
    output tx_full , rx_empty , tx,
    output [D_BIT-1:0] Rdata
);

wire tick , rx_done_tick , tx_done_tick ;
wire tx_empty , tx_fifo_not_empty;
wire [D_BIT-1:0] tx_fifo_out , rx_data_out;

mod_m_counter #(.M(DVSR),.N(DVSR_BIT)) buad_gen_unit
    (.clk(clk),.reset(!rstn),.q(),.max_tick(tick));

uart_rx #(.D_BIT(D_BIT),.SB_TICK(SB_TICK)) uart_rx_unit
    (.clk(clk),.rstn(rstn),.rx(rx),.s_tick(tick),
     .rx_done_tick(rx_done_tick),.dout(rx_data_out));
     
FIFO #(.B(D_BIT),.W(FIFO_W)) fifo_rx_unit
    (.clk(clk),.rstn(rstn),.rd(rd_uart),.wr(wr_uart),.Wdata(Wdata),
     .empty(rx_empty),.full(),.Rdata(Rdata));

FIFO #(.B(D_BIT),.W(FIFO_W)) fifo_tx_unit
    (.clk(clk),.rstn(rstn),.rd(tx_done_tick),.wr(wr_uart),.Wdata(Wdata),
     .empty(tx_empty),.full(tx_full),.Rdata(tx_fifo_out));

uart_tx #(.D_BIT(D_BIT),.SB_TICK(SB_TICK)) uart_tx_unit
    (.clk(clk),.rstn(rstn),.tx_start(tx_fifo_not_empty),
     .s_tick(tick),.din(tx_fifo_out),.tx_done_tick(tx_done_tick),
     .tx(tx));

    assign tx_fifo_not_empty = ~ tx_empty;
    
endmodule