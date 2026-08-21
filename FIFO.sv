module FIFO (
	input logic clk,
	input logic reset,
	input logic rd_en,
	input logic wr_en,
	input logic[7:0] data_in,
	
	output logic[7:0] data_out,
	output logic full,
	output logic empty
);
	
	logic[7:0] mem [7:0];
	logic[2:0] rd_ptr, wr_ptr;
	logic[3:0] count;
	
	//reading and writing in the memory
	
	always_ff @(posedge clk) begin
		if(reset) begin
			count <= 4'b0;
		end
		else if ((wr_en && ~full) && (rd_en && ~empty)) begin
			mem[wr_ptr] <= data_in;
			data_out <= mem[rd_ptr];
		end
		
		else if (wr_en && ~full) begin
			mem[wr_ptr] <= data_in;
			count <= count + 4'b1;
		end
		
		else if (rd_en && ~empty) begin
			data_out <= mem[rd_ptr];
			count <= count - 4'b1;
		end
		 
	end
	
	assign full = (count == 4'd8);
	assign empty = (count == 4'b0);
	
	
	//read and write pointer blocks
	
	always_ff @(posedge clk) begin
		if (reset) begin
			rd_ptr <= 0;
			wr_ptr <= 0;
		end else begin
			if (rd_en && ~empty)
				rd_ptr <= rd_ptr + 1;
			
			if (wr_en && ~full)
				wr_ptr <= wr_ptr + 1;
		end
	end
	
	
endmodule
