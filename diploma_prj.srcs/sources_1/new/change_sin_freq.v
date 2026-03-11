`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/10/29 23:40:48
// Design Name: 
// Module Name: change_sin_freq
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


module change_sin_freq(
	input				clk						,
	input				rst_n					,
		
	input				flag_freq_add			,
	input				flag_freq_dec			,
		
	output		[11:0]	sin_freq_data			//输出的改变频率的sin值
    );
	

//parameter define
parameter		STEP_100HZ		= 	32'd8590	;//100Hz的步进
parameter		FWORD_1q5MHZ	= 	32'd12849018;//最大的频率为1.5Mhz	

//reg dds define
reg	[31:0]		FWORD_SIN				;
reg	[12:0]		PWORD_SIN				;	
	

//按键按下来实现控制频率改变
always @(posedge clk) begin
	if(!rst_n) begin
		FWORD_SIN 	<= 	32'd0			;
		PWORD_SIN 	<= 	13'd0			;
	end
	else if(FWORD_SIN > FWORD_1q5MHZ)//大于最大输出的频率时清零
		FWORD_SIN	<=	32'd0			;
	else if(flag_freq_dec) //频率减少100Hz
		FWORD_SIN 	<= (FWORD_SIN < STEP_100HZ) ? FWORD_1q5MHZ : FWORD_SIN - STEP_100HZ;
	else if(flag_freq_add)//频率增大100Hz
		FWORD_SIN 	<= FWORD_SIN + STEP_100HZ;
	else
		FWORD_SIN <= FWORD_SIN			;
end 
	
	
	
//输出的sin信号
dds_signal u_dds_signal(
	.clk				(clk			),//50Mhz
	.rst_n				(rst_n			),
	.FWORD_SIN			(FWORD_SIN		),//频率控制字 控制输出信号的频率
	.PWORD_SIN			(PWORD_SIN		),//相位的偏移与 rom_addr有关系
	.sin_wave_data		(sin_freq_data	) //输出的sin data
    );	
	
	
	
	
	
endmodule
