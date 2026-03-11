`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/11/01 16:45:01
// Design Name: 
// Module Name: tb_change_freq_amp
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


module tb_change_freq_amp();

//按键按下信号
wire			flag_amp		;
wire			flag_amp_freq	;
wire			flag_freq_add	;
wire			flag_freq_dec	;

//输出的信号
wire[11	:0]		sin_wave_change	;


//按键信号
reg				key_amp			;
reg				key_amp_freq	;
reg				key_freq_add	;
reg				key_freq_dec	;		


reg				clk				;
reg				rst_n			;	


initial begin
	key_amp						=	1'b1;	
	key_amp_freq				=	1'b1;	
	key_freq_add				=	1'b1;	
	key_freq_dec				=	1'b1;
	
	#500		key_freq_dec	=	1'b0;
	#40			key_freq_dec	=	1'b1;
	#5000000	key_freq_add	=	1'b0;
	#40			key_freq_add	=	1'b1;
	
	#5000000	key_amp_freq	=	1'b0;
	#40			key_amp_freq	=	1'b1;
	#5000000	key_amp_freq	=	1'b0;
	#40			key_amp_freq	=	1'b1;
	
	#8000000	key_amp			=	1'b0;
	#40			key_amp			=	1'b1;
	#8000000	key_amp			=	1'b0;
	#40			key_amp			=	1'b1;
	#8000000	key_amp			=	1'b0;
	#40			key_amp			=	1'b1;
	#8000000	key_amp			=	1'b0;
	#40			key_amp			=	1'b1;
	
	#5000000	key_amp_freq	=	1'b0;
	#40			key_amp_freq	=	1'b1;
	#5000000	key_amp_freq	=	1'b0;
	#40			key_amp_freq	=	1'b1;
	#5000000	key_amp_freq	=	1'b0;
	#40			key_amp_freq	=	1'b1;
	
	#8000000	key_amp			=	1'b0;
	#40			key_amp			=	1'b1;
	#8000000	key_amp			=	1'b0;
	#40			key_amp			=	1'b1;
	#8000000	key_amp			=	1'b0;
	#40			key_amp			=	1'b1;
	#8000000	key_amp			=	1'b0;
	#40			key_amp			=	1'b1;

end


initial begin
	clk 		=	1'b0		;
	rst_n 		=	1'b1		;
	#100 rst_n 	=	1'b0		;
	#100 rst_n 	=	1'b1		;
end 

//产生50Mhz的时钟信号
always #10 clk 	=	~clk		;



change_freq_amp u_change_freq_amp(
	.clk					(clk				),
	.rst_n					(rst_n				),	
	.key_amp				(key_amp			),
	.key_amp_freq			(key_amp_freq		),
	.key_freq_add			(key_freq_add		),
	.key_freq_dec			(key_freq_dec		),
	.flag_amp				(flag_amp			),
	.flag_amp_freq			(flag_amp_freq		),
	.flag_freq_add			(flag_freq_add		),
	.flag_freq_dec			(flag_freq_dec		),
	.sin_wave_change		(sin_wave_change	)
    );








endmodule
