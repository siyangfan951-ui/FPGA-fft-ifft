`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/10/29 22:41:43
// Design Name: 
// Module Name: change_freq_amp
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


module change_freq_amp(
	input				clk					,
	input				rst_n				,
		
	input				key_amp				,
	input				key_amp_freq		,
	input				key_freq_add		,
	input				key_freq_dec		,
	
	//按键按下信号
	output	reg			flag_amp			,
	output	reg			flag_amp_freq		,
	output	reg			flag_freq_add		,
	output	reg			flag_freq_dec		,
	output	reg	[11:0]	sin_wave_change
    );
	
	
//输出的频率改变的sin data
wire[11	:0]		sin_freq_data				;
//输出的幅度改变的sin data
wire[11	:0]		amp_sin_wave				;

//输出当前的幅度值是多少
wire[3	:0]		cnt_amp_change				;
	

//输出那个波形的flag信号
reg				flag_choose					;

//寄存一拍按键 来判断下降沿按键按下
reg				key_amp_dly					;
reg				key_amp_freq_dly			;
reg				key_freq_add_dly			;
reg				key_freq_dec_dly			;

	

//寄存一拍
always @(posedge clk) begin
	if(!rst_n) begin
		key_amp_dly		 <= 1'b1			;
		key_amp_freq_dly <= 1'b1			;
		key_freq_add_dly <= 1'b1			;
		key_freq_dec_dly <= 1'b1			;
	end
	else begin
		key_amp_dly		 <= key_amp			;
		key_amp_freq_dly <= key_amp_freq	;
		key_freq_add_dly <= key_freq_add	;
		key_freq_dec_dly <= key_freq_dec	;
	end
end 


//判断按键按下 判断下降沿
always @(posedge clk) begin
	if(!rst_n) begin
		flag_amp		<= 1'b0				;//改变幅度值
		flag_amp_freq	<= 1'b0				;//改变频率与amp有关
		flag_freq_add	<= 1'b0				;//增加频率
		flag_freq_dec	<= 1'b0				;//减小频率
	end
	else if(key_amp_dly && !key_amp) begin
		flag_amp		<= 1'b1				;
		flag_amp_freq	<= 1'b0				;
		flag_freq_add	<= 1'b0				;
		flag_freq_dec	<= 1'b0				;
	end
	else if(key_amp_freq_dly && !key_amp_freq) begin
		flag_amp		<= 1'b0				;
		flag_amp_freq	<= 1'b1				;
		flag_freq_add	<= 1'b0				;
		flag_freq_dec	<= 1'b0				;
	end
	else if(key_freq_add_dly && !key_freq_add) begin
		flag_amp		<= 1'b0				;
		flag_amp_freq	<= 1'b0				;	
		flag_freq_add	<= 1'b1				;	
		flag_freq_dec	<= 1'b0				;	
	end
	else if(key_freq_dec_dly && !key_freq_dec) begin
		flag_amp		<= 1'b0				;
		flag_amp_freq	<= 1'b0				;	
		flag_freq_add	<= 1'b0				;	
		flag_freq_dec	<= 1'b1				;	
	end
	else begin
		flag_amp		<= 1'b0				;
		flag_amp_freq	<= 1'b0				;	
		flag_freq_add	<= 1'b0				;	
		flag_freq_dec	<= 1'b0				;	
	end	
end

//flag_choose选择信号
always @(posedge clk) begin
	if(!rst_n)
		flag_choose		<=	1'b0			;
	else if(flag_freq_add || flag_freq_dec)
		flag_choose		<= 	1'b1			;
	else if(flag_amp || flag_amp_freq)
		flag_choose		<= 	1'b0			;
	else
		flag_choose		<=	flag_choose		;
end


//判断输出的sin data选择是那个一个
always @(posedge clk) begin
	if(!rst_n) 
		sin_wave_change	<=	12'd0			;
	else if(flag_choose)
		sin_wave_change	<=	sin_freq_data	;
	else if(!flag_choose)
		sin_wave_change	<=	amp_sin_wave	;
	else
		sin_wave_change	<=	sin_wave_change	;
end
	

//输出的改变频率的sin数据与amp无关
change_sin_freq u_change_sin_freq(
	.clk					(clk			),
	.rst_n					(rst_n			),
	.flag_freq_add			(flag_freq_add	),
	.flag_freq_dec			(flag_freq_dec	),
	.sin_freq_data			(sin_freq_data	)//输出的改变频率的sin值
    );
	
	
//输出改变幅度与频率的sin数据
change_sin_amp u_change_sin_amp(
	.clk					(clk			),
	.rst_n					(rst_n			),
	.flag_amp				(flag_amp		),//幅度增加
	.flag_amp_freq			(flag_amp_freq	),//频率增加
	.cnt_amp_change			(cnt_amp_change	),//输出当前的幅度值是多少
	.amp_sin_wave			(amp_sin_wave	)
    );

	
	
	
endmodule
