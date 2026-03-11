`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/11/02 10:54:52
// Design Name: 
// Module Name: tb_freq_sweep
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


module tb_freq_sweep();


wire		flag_key		;
wire		flag_stop		;
wire[31:0]	cnt				;
wire[11:0]	sin_wave_sweep  ;
wire[31:0]	FWORD_SIN		;


reg				clk			;
reg				rst_n		;
reg				flag_start	;


initial begin
	flag_start			=	1'b0;
	#410	flag_start	=	1'b1;
	#20		flag_start	=	1'b0;

end

initial begin
	clk 			=	1'b0;
	rst_n			= 	1'b1;
	#100	rst_n	=	1'b0;
	#100	rst_n	= 	1'b1;

end 

always #10	clk 	=	~clk;

	
freq_sweep u_freq_sweep(
	.sys_clk			(clk				),  
	.rst_n				(rst_n				),
	.flag_start			(flag_start			),//输入的按键开始信号
	.flag_key			(flag_key			),//扫频开始信号
	.flag_stop			(flag_stop			),//扫频结束信号
	.cnt				(cnt				),//判断扫频信号的频率是多少
	.FWORD_SIN			(FWORD_SIN			),//输出当前对应的频率是多少
	.sin_wave_sweep		(sin_wave_sweep		) //输出的扫频信号
    );
	
	
	





endmodule
