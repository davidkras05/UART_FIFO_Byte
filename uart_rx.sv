module uart_rx (
	input logic clk,
	input logic reset,
	input logic rx,
	
	output logic busy,
	output logic done,
	output logic[7:0] data_out
);

	/*In principle, is recieving bits from the tx bit by bit and has to reconstruct it
	 to an 8 bit vector*/ 
	 
	logic[8:0] counter;
	logic[2:0] byBit;
	 
	//States
	enum {IDLE, START, DATA, STOP} ps, ns;
	 
	//Counter that makes an update every 434 cycles according to the baud rate.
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
	 
	 
	 //Next state logic
	 always_comb begin
		ns = ps;
		
			case (ps)
				IDLE: begin
					if (rx == 1'b0)
						ns = START;
				end
				
				START: begin
					//Start state when the output of busy turns to 1 and the rx turns to 0 like tx
					if (counter == 9'd433)
						ns = DATA;
				end
				
				DATA: begin
					//Data state when data begins transferring bit by bit from the tx after 434 x 8 cycles, it should end
					if ((byBit == 3'b111) && (counter == 9'd433))
						ns = STOP;
				end
				
				STOP: begin
					//Stop state when data ends transferring and the rx turns back to its idle state of 1.
					if (counter == 9'd433)
						ns = IDLE;
				end
				
			endcase
		end
		
		//Output logic since it needs to remember the last value in each state.
		
		logic[7:0] out_hold;
		
		always_ff @(posedge clk) begin
			if (reset) begin
				out_hold <= 8'b0;
			end
			else begin	
			
				case (ps)
					DATA: begin
						//fix to the boundary condition glitch where it would briefly be the past byBit and the new rx
						// standard UART protocol says to sample in the middle of the cycle
						if (counter == 9'd217)
							out_hold[byBit] <= rx;
					end
					
				endcase
			end
		end
		
		assign busy = (ps != IDLE);
		
		assign done = (ps == STOP) && (counter == 9'd217);
		
		//Next state transition registers
		always_ff @(posedge clk) begin
			if (reset)
				ps <= IDLE;
			else 
				ps <= ns;
		end
			
		//Idles on last completed byte which is traditionally how UART works
		
		logic[7:0] completed_byte;
		
		always_ff @(posedge clk) begin
			if (reset)
				completed_byte <= 8'b0;
			else if (ps == STOP)
				completed_byte <= out_hold;
		end
					
		assign data_out = completed_byte;

endmodule
