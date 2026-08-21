`timescale 1ns / 1ps

module UART_FIFO_tb ();
	
	logic clk, reset, wr_en, rd_en, data_valid_wire;
	logic[7:0] data_in, final_output;
	
	initial begin
		clk = 1'b0;
		forever #10 clk = ~clk;
	end
	
	UART_FIFO DUT (.clk(clk), .reset(reset), .data_in(data_in), .wr_en(wr_en), .rd_en(rd_en), 
		.final_output(final_output), .data_valid(data_valid_wire));
	
	initial begin
	
	//Reset everything first
	reset = 1'b1; data_in = 8'b0; wr_en = 1'b0; rd_en = 1'b0; repeat(433) @(posedge clk);
	reset = 1'b0; @(posedge clk);
	
	
	//Send "255" in 8 bits through the DUT
	data_in = 8'b11111111; wr_en = 1'b1;
	@(posedge clk);
	wr_en = 1'b0;
	
	repeat (7000) @(posedge clk);
	
	rd_en = 1'b1; 
	repeat(10) @(posedge clk);
	rd_en = 1'b0;
	
	assert (final_output == 8'b11111111)
		else $error("Expected 255 (all ones), got %0d", final_output);
	
	//reset
	reset = 1'b1; data_in = 8'b0; wr_en = 1'b0; rd_en = 1'b0; @(posedge clk);
	reset = 1'b0; @(posedge clk);
	
	
	
	//Send 3, 2, 1, through the queue
	
	//Asserting 3
	data_in = 8'd3; @(posedge clk);
	
	wr_en = 1'b1; 
	@(posedge clk);
	wr_en = 1'b0;
	
	repeat (7000) @(posedge clk);
	
	rd_en = 1'b1;
	repeat(10) @(posedge clk);
	rd_en = 1'b0; 
	
	assert (final_output == 8'd3)
		else $error("Expected 3, got %0d", final_output);
	
	//Asserting 2
	
	data_in = 8'd2; @(posedge clk);
	
	wr_en = 1'b1; 
	@(posedge clk);
	wr_en = 1'b0;
	
	repeat (7000) @(posedge clk);
	
	rd_en = 1'b1;
	repeat(10) @(posedge clk);
	rd_en = 1'b0; 
	
	assert (final_output == 8'd2)
		else $error("Expected 2, got %0d", final_output);
		
	//Asserting 1
	
	data_in = 8'd1; @(posedge clk);
	
	wr_en = 1'b1; 
	@(posedge clk);
	wr_en = 1'b0;
	
	repeat (7000) @(posedge clk);
	
	rd_en = 1'b1;
	repeat(10) @(posedge clk);
	rd_en = 1'b0; 
	
	assert (final_output == 8'd1)
		else $error("Expected 1, got %0d", final_output);
	
	//END
	wr_en = 1'b0; rd_en = 1'b0; @(posedge clk); 
	$stop;
	
	
	end
	
endmodule
