`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/17 22:59:38
// Design Name: 
// Module Name: fft_to_ifft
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


module fft_to_ifft( //实现fft 通过乒乓操作再到 ifft
	input					sys_clk			,//系统时钟50Mhz 
	input					adc_clk			,//ADC采集时钟0.8192Mhz
	input					rst_n			,//复位信号
	
	input		[11	:0]		s_adc_data		,//ADC采集的数据
	
	//output peak data -> index
	output		[12	:0]		peak_index_max	,//用于知道这个信号的谱线
	output		[12	:0]		peak_index_sec	,
	output		[12	:0]		peak_index_thr	,
	output		[12	:0]		peak_index_fou	,
	output		[12	:0]		peak_index_fiv	,
	
	//input amp and phase data
	input		[11	:0]		phase_max		,
	input		[11	:0]		phase_sec		,
	input		[11	:0]		phase_thr		,
	input		[11	:0]		phase_fou		,
	input		[11	:0]		phase_fiv		,
	
	input		[11	:0]		amp_max			,
	input		[11	:0]		amp_sec			,
	input		[11	:0]		amp_thr			,
	input		[11	:0]		amp_fou			,
	input		[11	:0]		amp_fiv			,
	
	
	output					m_axis_data_tvalid_ifft	,
	output		[11	:0]		ifft_re_data	//输出的ifft的实部的数据 为重建后的信号
    );
	
	
//fft module define
wire		m_axis_data_tlast		;	
wire		m_axis_data_tvalid		;
wire[12	:0]	fft_index				;
wire[31	:0]	m_axis_data_tdata		;


wire[23:0]	peak_im_re_max     	;
wire[23:0]	peak_im_re_sec     	;
wire[23:0]	peak_im_re_thr     	;
wire[23:0]	peak_im_re_fou     	;
wire[23:0]	peak_im_re_fiv     	;
wire		fft_valid			;


//fft 计算
fft_module u_fft_module(
	.sys_clk					(sys_clk					),		
	.rst_n						(rst_n						),
	.adc_data_analog_s			(s_adc_data					),
	.adc_clk_analog				(adc_clk					),
	.peak_index_max				(peak_index_max				),
	.peak_index_sec				(peak_index_sec				),
	.peak_index_thr				(peak_index_thr				),
	.peak_index_fou				(peak_index_fou				),
	.peak_index_fiv				(peak_index_fiv				),
	.peak_im_re_max				(peak_im_re_max				),
	.peak_im_re_sec				(peak_im_re_sec				),
	.peak_im_re_thr				(peak_im_re_thr				),
	.peak_im_re_fou				(peak_im_re_fou				),
	.peak_im_re_fiv				(peak_im_re_fiv				),
	.m_axis_data_tlast			(m_axis_data_tlast			),
	.m_axis_data_tvalid			(m_axis_data_tvalid			),
	.fft_index					(fft_index					),
	.m_axis_data_tdata			(m_axis_data_tdata			)
    );
	
	
//ifft计算
ifft_module u_ifft_module(
	.sys_clk					(sys_clk					),
	.rst_n						(rst_n						),
	
	//fft siganl
	.s_axis_data_tlast			(m_axis_data_tlast			),
	.s_axis_data_tvalid			(m_axis_data_tvalid			),

	//input peak data -> index and mag
	.peak_index_max				(peak_index_max				),
	.peak_index_sec				(peak_index_sec				),
	.peak_index_thr				(peak_index_thr				),
	.peak_index_fou				(peak_index_fou				),
	.peak_index_fiv				(peak_index_fiv				),
	
	.peak_im_re_max     		(peak_im_re_max     		),
	.peak_im_re_sec     		(peak_im_re_sec     		),
	.peak_im_re_thr     		(peak_im_re_thr     		),
	.peak_im_re_fou     		(peak_im_re_fou     		),
	.peak_im_re_fiv     		(peak_im_re_fiv     		),
	
	//input amp and phase data 
	//改变后的相位与原始信号的相位差
	//相位计算的结果是为弧度值
	.phase_max					(phase_max					),
	.phase_sec					(phase_sec					),
	.phase_thr					(phase_thr					),
	.phase_fou					(phase_fou					),
	.phase_fiv					(phase_fiv					),
	
	//归一化后的幅度值
	.amp_max					(amp_max					),
	.amp_sec					(amp_sec					),
	.amp_thr					(amp_thr					),
	.amp_fou					(amp_fou					),
	.amp_fiv					(amp_fiv					),
	
	//output ifft signal
	.m_axis_data_tvalid_dly		(m_axis_data_tvalid_ifft	),
	.fft_index					(fft_index					),
	.ifft_re_data           	(ifft_re_data           	)
	
    );
	
	
//test ifft输出的信号是否正确
// wire[9	:0]			dac_data_max	;



// dds_fft_modulation u_dds_fft_modulation(
	// .sys_clk						(sys_clk						),//125mhz
	// .rst_n						(rst_n						),
	// .dac_clk					(adc_clk					),//4.096mhz
	// .ifft_data_re_max			(ifft_re_data           	),
	// .m_axis_data_tvalid			(m_axis_data_tvalid_ifft	),
	// .dac_data_max				(dac_data_max				)	
    // );
	
	
//////////////////////////测试信号/////////////////////////////


ila_index u_ila_index (
	.clk(sys_clk), // input wire clk


	.probe0(peak_index_max), // input wire [12:0]  probe0  
	.probe1(peak_index_sec), // input wire [12:0]  probe1 
	.probe2(peak_index_thr), // input wire [12:0]  probe2 
	.probe3(peak_index_fou), // input wire [12:0]  probe3 
	.probe4(peak_index_fiv) // input wire [12:0]  probe4
);




///////////////////////////////////////////////////////////////
	
	
	
endmodule
