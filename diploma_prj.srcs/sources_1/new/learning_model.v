`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/11/02 11:32:45
// Design Name: 
// Module Name: learning_model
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


module learning_model(
	input				sys_clk				,
	input				adc_clk				,//adc的采样时钟信号
	input				rst_n				,  
		
	input		[11	:0]	s_adc_data			,//扫频信号通过滤波器采集到的数据
	
	input				key_start			,//开始按键按下信号
	
	//fft得到的对应的频点
	input		[12	:0]	peak_index_max		,//用于知道这个信号频率
	input		[12	:0]	peak_index_sec		,
	input		[12	:0]	peak_index_thr		,
	input		[12	:0]	peak_index_fou		,
	input		[12	:0]	peak_index_fiv		,
		
	//输出对应的幅度值	
	output		[11	:0]	amp_max				,
	output		[11	:0]	amp_sec				,
	output		[11	:0]	amp_thr				,
	output		[11	:0]	amp_fou				,
	output		[11	:0]	amp_fiv				,
		
	output		[11	:0]	phase_max			,
	output		[11	:0]	phase_sec			,
	output		[11	:0]	phase_thr			,
	output		[11	:0]	phase_fou			,
	output		[11	:0]	phase_fiv			,
	
	//output滤波器类型
	output		[2	:0]	filter_type			,
	
	//输出扫频信号结束的信号
	output				flag_stop			,	
	output				flag_key			,
	
	output		[11	:0]	sin_wave_sweep		 //输出的扫频信号
	);
	

//扫频模块信号定义
wire[31	:0]		cnt				;
wire[31	:0]		FWORD_SIN		;	


wire[15	:0]		phase_diff		;
	
//捕获按键按下信号
reg				key_start_dly	;
reg				flag_start		;

//寄存一拍按键信号
always @(posedge sys_clk) begin
	if(!rst_n)
		key_start_dly		<=		1'b1		;
	else
		key_start_dly		<=		key_start	;
end 

//捕获按键的下降沿
always @(posedge sys_clk) begin
	if(!rst_n)
		flag_start			<=		1'b0		;
	else if(key_start_dly && !key_start)
		flag_start			<=		1'b1		;
	else
		flag_start			<=		1'b0		;
end

	
//产生的扫频信号
freq_sweep	u_freq_sweep(
	.sys_clk			(sys_clk			),
	.rst_n				(rst_n				),
	.flag_start			(flag_start			),//输入的按键开始信号
	.flag_key			(flag_key			),//扫频开始信号
	.flag_stop			(flag_stop			),//扫频结束信号
	.cnt				(cnt				),//判断扫频信号的频率是多少
	.FWORD_SIN			(FWORD_SIN			),//输出当前对应的频率是多少
	.sin_wave_sweep		(sin_wave_sweep		) //输出的扫频信号
    );
	
	
//得到不同频率对应的幅度值
adc_amp_storage	u_adc_amp_storage(
	.sys_clk			(sys_clk			),
	.rst_n				(rst_n				),
	.flag_key			(flag_key			),
	.flag_stop			(flag_stop			),	
	.cnt				(cnt				),
	
	//fft得到的对应的频点
	.peak_index_max		(peak_index_max		),//用于知道这个信号频率
	.peak_index_sec		(peak_index_sec		),
	.peak_index_thr		(peak_index_thr		),
	.peak_index_fou		(peak_index_fou		),
	.peak_index_fiv		(peak_index_fiv		),

	.s_adc_data			(s_adc_data			),
	
	//输出滤波器的类型
	.filter_type		(filter_type		),
	
	//输出对应的幅度值
	.amp_max			(amp_max			),
	.amp_sec			(amp_sec			),	
	.amp_thr			(amp_thr			),	
	.amp_fou			(amp_fou			),	
	.amp_fiv			(amp_fiv			)	
    );
	
//得到不同频率对应的相位差
adc_phase_storage(					 //使用fft的方式来获得对应的相位值
	.sys_clk			(sys_clk			),	
	.adc_clk			(adc_clk			),//adc_clk adc采样的时钟信号
	.rst_n				(rst_n				),
	.cnt				(cnt				),//扫频持续的时间 和所切换的扫频信号
	.flag_key			(flag_key			),//扫频开始信号
	.flag_stop			(flag_stop			),//扫频结束信号
	.sin_wave_sweep		(sin_wave_sweep		),//输入的扫频信号  
	.s_adc_data			(s_adc_data			),//adc采集的信号 有符号
	.FWORD_SIN			(FWORD_SIN			),//当前对应的扫频信号的频率
	
	//fft得到的对应的频点
	.peak_index_max		(peak_index_max		),//用于知道信号的频率
	.peak_index_sec		(peak_index_sec		),
	.peak_index_thr		(peak_index_thr		),
	.peak_index_fou		(peak_index_fou		),
	.peak_index_fiv		(peak_index_fiv		),
	        
	
	.phase_max			(phase_max			),
	.phase_sec			(phase_sec			),
	.phase_thr			(phase_thr			),
	.phase_fou			(phase_fou			),
	.phase_fiv			(phase_fiv			)
    );
	
	
	
	
	
endmodule
