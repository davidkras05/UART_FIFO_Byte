# UART_FIFO_Byte
A simple SystemVerilog implementation of a UART Subsystem with 8-byte TX and RX FIFOs. Made this just for fun.

50 MHz clock with a 115,200 baud rate. 434 Cycles per bit transmission.


Some bugs I found and corrected while designing:

  - False START state transition: had a problem at the beginning of the debugging where after the STOP state was finished it would transition back and forth between IDLE and START states. This was an issue with the IDLE next state logic being based on rx being 1'b1 instead of 1'b0. Quick and easy fix.

  - Bit corruption through rx: As rx was building back its byte, some bits would be corrupted due to sampling based on the clk throughout the data state. Fixed by sampling in the middle of the state (217 cycles) As is usual for UART.

  - Busy signal remained high for an extra clk cycle in rx: due to non blocking logic the busy signal in rx took an extra clock cycle to set to low. It was basing its values on the old state so I made the busy logic purely combinational

  - Rx FIFO write timing: I had the writing initially based on a falling edge but this caused hosts of glitches and unnecessary time dependency. I got rid of that and instead made the write based on a combinational done signal that occurs during the stop state.

  - FIFO simultaneous read/write: initially I didn't have the FIFO set up for reading and writing at the same time. fixed the logic so it can properly do that.
