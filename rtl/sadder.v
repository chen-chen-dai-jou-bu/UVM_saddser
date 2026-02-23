`timescale	1ns/100ps
/*********************************************************************************
*
* Design Name	: Sequential Adder 
* Function		: Adder result will be stored by DFF 
* File Name 	: sadder.v
*
* Author: 	Michael Su, Sr. Consultant, Sicada, Taiwan
*
**********************************************************************************/

module sadder (
	input							clk,		// Clock input	
	input							rst_n,	// Active Low Asynchronous Reset
	input				[5:0]	in1,		// Adder input 1
	input				[6:0]	in2,		// Adder input 2
	output	reg	[7:0]	out			// Registered Adder Output
) ;

always	@(posedge clk, negedge rst_n) begin
	if (!rst_n)
		out <= 0 ;
	else
		out <= {1'b0, in1} + in2 ;
end

endmodule