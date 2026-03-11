`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/12/04 14:26:00
// Design Name: 
// Module Name: top_sec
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


module top_sec(   //小顶层
	input				sys_clk				,
	input				rst_n				,
	input				adc_clk				,//adc_clk 采样时钟

	//输入的按键信号
	input				key_start			,
	
	//扫频信号通过未知模型采集进来的数据
	input		[11	:0]	s_adc_data			,	

	output		[2	:0]	filter_type			,

	//输出扫频信号 和ifft的数据  
	output				flag_stop			,
	output				flag_key			,
	output		[11	:0]	sin_wave_sweep		,
	output				m_axis_data_tvalid_ifft	,
	output		[11	:0]	ifft_re_data		
    );
	
	
//wire define
//wire	peak data -> index
wire[12	:0]		peak_index_max		;
wire[12	:0]		peak_index_sec		;
wire[12	:0]		peak_index_thr		;
wire[12	:0]		peak_index_fou		;
wire[12	:0]		peak_index_fiv		;

//建模学习得到的幅度与相位的值
wire[11	:0]		phase_max			;
wire[11	:0]		phase_sec			;
wire[11	:0]		phase_thr			;
wire[11	:0]		phase_fou			;
wire[11	:0]		phase_fiv			;

wire[11	:0]		amp_max				;
wire[11	:0]		amp_sec				;
wire[11	:0]		amp_thr				;
wire[11	:0]		amp_fou				;
wire[11	:0]		amp_fiv				;


	
//学习建模模块
learning_model u_learning_model(
	.sys_clk				(sys_clk				),
	.adc_clk				(adc_clk				),//adc的采样时钟信号
	.rst_n					(rst_n					),  
	.s_adc_data				(s_adc_data				),//扫频信号通过滤波器采集到的数据
	.key_start				(key_start				),//开始按键按下信号

	//fft得到的对应的频点
	.peak_index_max			(peak_index_max			),//用于知道这个信号频率
	.peak_index_sec			(peak_index_sec			),
	.peak_index_thr			(peak_index_thr			),
	.peak_index_fou			(peak_index_fou			),
	.peak_index_fiv			(peak_index_fiv			),
		
	//输出对应的幅度值	
	.amp_max				(amp_max				),
	.amp_sec				(amp_sec				),
	.amp_thr				(amp_thr				),
	.amp_fou				(amp_fou				),
	.amp_fiv				(amp_fiv				),
		
	.phase_max				(phase_max				),
	.phase_sec				(phase_sec				),
	.phase_thr				(phase_thr				),
	.phase_fou				(phase_fou				),
	.phase_fiv				(phase_fiv				),
	
	//output 滤波器类型
	.filter_type			(filter_type			),	
	
	//输出扫频信号开始与结束的信号
	.flag_stop				(flag_stop				),	
	.flag_key				(flag_key				),
	
	.sin_wave_sweep			(sin_wave_sweep			) //输出的扫频信号
	);
	
	
//实现fft到ifft输出
fft_to_ifft u_fft_to_ifft( //实现fft 通过乒乓操作再到 ifft
	.sys_clk				(sys_clk				),//系统时钟50Mhz 
	.adc_clk				(adc_clk				),//ADC采集时钟0.8192Mhz
	.rst_n					(rst_n					),//复位信号
	
	.s_adc_data				(s_adc_data				),//ADC采集的数据
	
	//output peak data -> index
	.peak_index_max			(peak_index_max			),//用于知道这个信号的谱线
	.peak_index_sec			(peak_index_sec			),
	.peak_index_thr			(peak_index_thr			),
	.peak_index_fou			(peak_index_fou			),
	.peak_index_fiv			(peak_index_fiv			),
	
	//input amp and phase data
	.phase_max				(phase_max				),
	.phase_sec				(phase_sec				),
	.phase_thr				(phase_thr				),
	.phase_fou				(phase_fou				),
	.phase_fiv				(phase_fiv				),
	
	.amp_max				(amp_max				),
	.amp_sec				(amp_sec				),
	.amp_thr				(amp_thr				),
	.amp_fou				(amp_fou				),
	.amp_fiv				(amp_fiv				),
	
	.m_axis_data_tvalid_ifft(m_axis_data_tvalid_ifft),
	.ifft_re_data			(ifft_re_data			) //输出的ifft的实部的数据 为重建后的信号
    );
	
	
//////////////////////测试信号////////////////////////////
	
ila_amp_phase u_ila_amp_phase (
	.clk(sys_clk), // input wire clk


	.probe0(amp_max		), // input wire [11:0]  probe0  
	.probe1(amp_sec		), // input wire [11:0]  probe1 
	.probe2(amp_thr		), // input wire [11:0]  probe2 
	.probe3(amp_fou		), // input wire [11:0]  probe3 
	.probe4(amp_fiv		), // input wire [11:0]  probe4 
	.probe5(phase_max	), // input wire [11:0]  probe5 
	.probe6(phase_sec	), // input wire [11:0]  probe6 
	.probe7(phase_thr	), // input wire [11:0]  probe7 
	.probe8(phase_fou	), // input wire [11:0]  probe8 
	.probe9(phase_fiv	)  // input wire [11:0]  probe9
);
	
	
	
	
//////////////////////////////////////////////////////////
	
	
endmodule
