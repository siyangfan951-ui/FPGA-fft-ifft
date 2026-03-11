`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/06 16:51:56
// Design Name: 
// Module Name: tb_dac_data_out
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


module tb_dac_data_out();


reg				clk				;
reg				rst_n			;
reg				flag_start		;


wire			flag_key		;
wire			flag_stop		;
wire[31	:0]		cnt				;
wire[11	:0]		sin_wave_sweep	;
reg	[11	:0]		chang_sin_data	;
reg	[11	:0]		sin_data_p2		;

reg	[9	:0]		u_dac_data_out	;

initial begin
	clk				=	1'b0;
	rst_n			=	1'b1;
	#100	rst_n	=	1'b0;
	#100	rst_n	=	1'b1;
end 

always #1	clk		=	!clk;

initial begin
	flag_start			=	1'b0;
	chang_sin_data 		= 	12'd0;  // 初始化为确定值
	sin_data_p2			=	12'd0;
	u_dac_data_out		=	10'd0;
	#410	flag_start	=	1'b1;
	#20		flag_start	=	1'b0;


end

always #1 sin_data_p2	 = {sin_wave_sweep[11],sin_wave_sweep[11:1]}	;
always #1 chang_sin_data = sin_data_p2 + 12'd2048 ;
always #1 u_dac_data_out = chang_sin_data[11:2]	;

//产生扫频信号
test_freq_sweep u_test_freq_sweep(
	.clk				(clk				),
	.rst_n				(rst_n				),
	.flag_start			(flag_start			),//输入的按键开始信号
	.flag_key			(flag_key			),//扫频开始信号
	.flag_stop			(flag_stop			),//扫频结束信号
	.cnt				(cnt				),//判断扫频信号的频率是多少
	.FWORD_SIN			(FWORD_SIN			),
	.sin_wave_sweep		(sin_wave_sweep		) //输出的扫频信号
    );
	







endmodule
