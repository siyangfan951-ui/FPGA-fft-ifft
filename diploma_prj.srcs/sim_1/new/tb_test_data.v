`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/12/04 16:10:17
// Design Name: 
// Module Name: tb_test_data
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module tb_test_data();

wire[11	:0]		phase_diff_out		;

reg				clk					;
reg				rst_n				;

initial begin
	rst_n	=	1'b1			;
	clk		=	1'b0			;
	#10		rst_n	=	1'b0	;
	#10		rst_n	=	1'b1	;
end 


always #10 clk = !clk		;

test_data u_test_data(
	.clk				(clk				),
	.rst_n				(rst_n				),
	.phase_diff_out		(phase_diff_out		)	
    );







endmodule
