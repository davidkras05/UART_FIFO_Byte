module UART_FIFO (
	input logic clk,
	input logic reset,
	input logic[7:0] data_in,
	input logic wr_en,
	input logic rd_en,
	
	output logic[7:0] final_output,
	output logic data_valid
);
	
	//SYSTEM 50 MHz CLK with a 115,200 baud. 50 MHz / 115,200 baud = 433 clk cycles for one bit transfer
	
	logic busytx_signal, busyrx_signal, start_signal, emptytx_signal, emptyrx_signal, fulltx_signal, fullrx_signal, tx_out, writerx_en;
	logic[7:0] FIFO_to_tx, rx_to_FIFO;
	
	FIFO sys1_txFIFO (.clk(clk), .reset(reset), .rd_en(~busytx_signal), .wr_en(wr_en), 
		.data_in(data_in), .data_out(FIFO_to_tx), .full(fulltx_signal), .empty(emptytx_signal));
	
	assign start_signal = ~busytx_signal & ~emptytx_signal;
	
	uart_tx sys1_tx (.clk(clk), .reset(reset), .start(start_signal), .data_in(FIFO_to_tx), .tx(tx_out), .busy(busytx_signal));
	
	uart_rx sys1_rx (.clk(clk), .reset(reset), .rx(tx_out), .busy(busyrx_signal), .done(writerx_en), .data_out(rx_to_FIFO));
	
	
	FIFO sys1_rxFIFO (.clk(clk), .reset(reset), .rd_en(rd_en), .wr_en(writerx_en), 
		.data_in(rx_to_FIFO), .data_out(final_output), .full(fullrx_signal), .empty(emptyrx_signal));
		
	assign data_valid = ~emptyrx_signal;
		
endmodule
