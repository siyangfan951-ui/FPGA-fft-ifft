`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/10/31 22:56:09
// Design Name: 
// Module Name: tb_change_sin_amp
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


module tb_change_sin_amp();





wire[11	:0]		sin_amp_data	;
wire[3	:0]		cnt_amp_change	;


reg				clk				;
reg				rst_n			;	
reg				flag_amp		;
reg				flag_amp_freq	;


initial begin
	clk 		=	1'b0		;
	rst_n 		=	1'b1		;
	#100 rst_n 	=	1'b0		;
	#100 rst_n 	=	1'b1		;
end 

initial begin
	#400 	flag_amp_freq 	= 1'b1;
	#20	 	flag_amp_freq 	= 1'b0;
	#20000	flag_amp_freq 	= 1'b1;
	#20		flag_amp_freq	= 1'b0;
	#400 	flag_amp_freq 	= 1'b1;
	#20	 	flag_amp_freq 	= 1'b0;
	#20000	flag_amp_freq 	= 1'b1;
	#20		flag_amp_freq	= 1'b0;
	#400 	flag_amp_freq 	= 1'b1;
	#20	 	flag_amp_freq 	= 1'b0;
	#20000	flag_amp_freq 	= 1'b1;
	#20		flag_amp_freq	= 1'b0;
	#400 	flag_amp_freq 	= 1'b1;
	#20	 	flag_amp_freq 	= 1'b0;
	#20000	flag_amp_freq 	= 1'b1;
	#20		flag_amp_freq	= 1'b0;
	#400 	flag_amp_freq 	= 1'b1;
	#20	 	flag_amp_freq 	= 1'b0;
	#20000	flag_amp_freq 	= 1'b1;
	#20		flag_amp_freq	= 1'b0;
	#400 	flag_amp_freq 	= 1'b1;
	#20	 	flag_amp_freq 	= 1'b0;
	#20000	flag_amp_freq 	= 1'b1;
	#20		flag_amp_freq	= 1'b0;
	#400 	flag_amp_freq 	= 1'b1;
	#20	 	flag_amp_freq 	= 1'b0;
	#20000	flag_amp_freq 	= 1'b1;
	#20		flag_amp_freq	= 1'b0;
	
	#9000000 flag_amp		= 1'b1;
	#20  	flag_amp		= 1'b0;
	#9000000 flag_amp		= 1'b1;
	#20  	flag_amp		= 1'b0;
	#9000000 flag_amp		= 1'b1;
	#20  	flag_amp		= 1'b0;
	#9000000 flag_amp		= 1'b1;
	#20  	flag_amp		= 1'b0;

end

always #10 clk = !clk;


change_sin_amp	u_change_sin_amp(
	.clk				(clk			),
	.rst_n				(rst_n			),
	.flag_amp			(flag_amp		),//幅度增加
	.flag_amp_freq		(flag_amp_freq	),//频率增加
	.cnt_amp_change		(cnt_amp_change	),//输出当前的幅度值是多少
	.amp_sin_wave		(sin_amp_data	)
    );








endmodule
