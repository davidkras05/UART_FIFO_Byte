module uart_tx (
	input logic clk,
	input logic reset,
	input logic start,
	input logic[7:0] data_in,
	
	output logic tx,
	output logic busy
);

	logic[8:0] counter;
	logic[7:0] data_curr;
	logic[2:0] byBit;
	
	/*	- Baud rate is 115,200 with a 50 MHz clk so 434 cycles per UART bit*/
	
	
	//states
	enum {IDLE, START, DATA, STOP} ps, ns;
	
	always_ff @(posedge clk) begin
		if (reset || (counter == 9'd433) || (ps == IDLE))
			counter <= 9'b0;
		else
			counter <= counter + 9'b1;
	end
	
	//counting bits for the DATA state
	always_ff @(posedge clk) begin
		if (reset || ((byBit == 3'b111) && (counter == 9'd433)))
			byBit <= 3'b0;
		else if ((counter == 9'd433) && (ps == DATA))
			byBit <= byBit + 3'b001;
	end
	
	//Retaining the data that was just transmitted
	always_ff @(posedge clk) begin
		if (reset)
			data_curr <= 8'b0;
		else if ((byBit == 3'b0) && (counter == 9'd0) && (ps == START))
			data_curr <= data_in;
	end

	
	//Next state logic
	always_comb begin
		ns = ps;
		
		case (ps)
			IDLE: begin
				if (start == 1'b1)
					ns = START;
			end
				
			START: begin
				//remain here for 434 clk cycles since clk is 50 MHz and baud is 115,200
				if (counter == 9'd433)
					ns = DATA;
			end
			
			DATA: begin
				//remain here for 434 x 8 clk cycles since every 434 cycles another bit is transmitted		
				if (byBit == 3'b111 && (counter == 9'd433))
					ns = STOP;
			end
			
			STOP: begin
				// remain here for 434 clk cycles and then transition immediately to idle state
				if (counter == 9'd433)
					ns = IDLE;
			end
		endcase
	end
	
	
	//Output logic
	always_comb begin
		case (ps)
			IDLE: begin
				busy = 1'b0;
				tx = 1'b1;
			end
			
			START: begin
				busy = 1'b1;
				tx = 1'b0;
			end
				
			DATA: begin
				busy = 1'b1;
				//Every 434 clk cycles output one by one the data_in to tx
				tx = data_curr[byBit];
			end
			
			STOP: begin
				busy = 1'b1;
				tx = 1'b1;
			end
			
			default: begin
				busy = 1'b0;
				tx = 1'b0;
			end
		endcase
	end
	
	//registers for transitioning from ps to ns
	always_ff @(posedge clk) begin
		if (reset) 
			ps <= IDLE;
		else 
			ps <= ns;		
	end		
	
endmodule		