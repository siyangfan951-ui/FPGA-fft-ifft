`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/10/30 22:01:14
// Design Name: 
// Module Name: tb_change_sin_freq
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


module tb_change_sin_freq();

wire[11:0]		sin_freq_data	;


reg				clk				;
reg				rst_n			;	
reg				flag_freq_add	;
reg				flag_freq_dec	;


initial begin
	clk 		=	1'b0		;
	rst_n 		=	1'b1		;
	#100 rst_n 	=	1'b0		;
	#100 rst_n 	=	1'b1		;
end 

initial begin
	#400 	flag_freq_dec = 1'b1;
	#20	 	flag_freq_dec = 1'b0;
	#10000 	flag_freq_add = 1'b1;
	#20  	flag_freq_add = 1'b0;
	#20000 	flag_freq_add = 1'b1;
	#20  	flag_freq_add = 1'b0;
	

end

always #10 clk = !clk;


change_sin_freq u_change_sin_freq(
	.clk					(clk			),
	.rst_n					(rst_n			),
	.flag_freq_add			(flag_freq_add	),
	.flag_freq_dec			(flag_freq_dec	),	
	.sin_freq_data			(sin_freq_data	)//输出的改变频率的sin值
    );








endmodule
