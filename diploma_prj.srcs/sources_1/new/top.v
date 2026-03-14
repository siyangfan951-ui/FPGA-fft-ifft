`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/10/29 21:31:55
// Design Name: 
// Module Name: top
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


module top(
	//sys signal define
	input				sys_clk		,//系统时钟50Mhz
	input				rst_n		,//复位信号
	
	//key signal define
	input				key_start	,//一键开始按键 产生扫频信号 并且进行学习建模
	
	//led signal define
	output				led_study	,//学习是否完成信号 完成学习亮灯
	
	//uart signal define
	input				uart_rxd	,//串口输入信号
	output				uart_txd	,//串口输出信号
	
	//adc signal define
	input		[11:0]	adc_data	,//adc采集的十二位数据 无符号
	output				adc_clk		,//adc采集时钟
	
	//dac signal define	
	output		[9:0]	dac_data	,//dac输出的十位数据 无符号
	output				dac_clk		 //dac输出的时钟
    );
	
	
//wire define
wire			sys_rst_n		;//复位信号
wire[11:0]		s_adc_data		;//有符号的adc数据
wire			locked_adc		;//信号稳定
wire			locked_dac		;//信号稳定


//扫频开始与结束信号
wire			flag_key		;//扫频开始信号
wire			flag_stop		;//扫频结束信号

//输出的扫频信号与ifft复原信号
wire[11	:0]		sin_wave_sweep	;
wire[11	:0]		ifft_re_data	;
wire			m_axis_data_tvalid_ifft	;

//滤波器的类型
wire[2	:0]		filter_type		;// 000:未知,001:低通,010:高通,011:带通,100:带阻

	
//异步复位同步释放
sync_rst u_sync_rst(
	.sys_clk			(sys_clk			),
	.rst_n				(rst_n				),
	.locked_adc			(locked_adc			),
	.locked_dac			(locked_dac			),
	.sys_rst_n			(sys_rst_n			) //输出的异步复位同步释放的复位信号
    );
	
//adc 采集模块
adc_sample u_adc_sample(
	.sys_clk			(sys_clk			),
	.rst_n				(sys_rst_n			),
	.adc_data			(adc_data			),
	.adc_data_s			(s_adc_data			)
    );
	
//时钟管理模块	
clock_ctrl u_clock_ctrl(
	.sys_clk			(sys_clk			),
	.rst_n				(sys_rst_n			),
	
	.flag_key			(flag_key			),//扫频信号开始信号
	.flag_stop			(flag_stop			),//扫频信号结束信号
	
	.locked_adc			(locked_adc			),
	.locked_dac			(locked_dac			),
	.adc_clk			(adc_clk			),//1.6385Mhz
	.dac_clk			(dac_clk			) //1.6385Mhz 和16.385Mhz
    );  
	
//利用led来观察什么时候扫频学习结束
led_ctrl u_led_ctrl(
	.sys_clk			(sys_clk			),
	.rst_n				(sys_rst_n			),
	.flag_key			(flag_key			),
	.flag_stop			(flag_stop			),
	.led_study			(led_study			)
    );
	
//实现建模学习与信号复原
top_sec u_top_sec(   //小顶层
	.sys_clk			(sys_clk			),
	.rst_n				(sys_rst_n			),
	.adc_clk			(adc_clk			),//adc_clk 采样时钟

	//输入的按键信号
	.key_start			(key_start			),
	
	//扫频信号通过未知模型采集进来的数据
	.s_adc_data			(s_adc_data			),		
	
	//滤波器的类型
	.filter_type		(filter_type		),

	//输出扫频信号 和ifft的数据  
	.flag_stop			(flag_stop			),
	.flag_key			(flag_key			),
	.sin_wave_sweep		(sin_wave_sweep		),
	.m_axis_data_tvalid_ifft	(m_axis_data_tvalid_ifft),
	.ifft_re_data		(ifft_re_data		)
    );
	
	


//dac数据输出 实现有符号数据变为无符号数据
dac_data_out u_dac_data_out_module(
	.sys_clk			(sys_clk			),
	.dac_clk			(dac_clk			),//dac输出信号的频率
	.rst_n				(sys_rst_n			),
	
	//输入的扫频信号与ifft复原的信号
	.sin_wave_sweep		(sin_wave_sweep		),
	.ifft_re_data		(ifft_re_data		),
	.m_axis_data_tvalid_ifft	(m_axis_data_tvalid_ifft),
	
	//扫频开始与结束的信号
	.flag_stop			(flag_stop			),
	.flag_key			(flag_key			),
	
	.u_dac_data_out		(dac_data			)
    );
	
//串口通信 控制串口屏
top_uart_send u_top_uart_send(
    .clk             	(sys_clk           	),
    .rst_n           	(sys_rst_n         	),
    
    // 输入的滤波器的类型// 000:未知,001:低通,010:高通,011:带通,100:带阻    
    .filter_type     	(filter_type     	),
    
    // 扫频结束信号 判断什么时候输出滤波器的类型
    .flag_stop       	(flag_stop			),
    
    // uart端口
    .uart_rxd        	(uart_rxd        	),//串口接受数据
    .uart_txd        	(uart_txd        	) //串口发送数据
    );
	
	
	
	
////////////////////////////////ILA抓取信号////////////////////////////////////////
	
	
	
ila_0 u_ila_0 (
	.clk(sys_clk), // input wire clk


	.probe0(adc_data), // input wire [11:0]  probe0  
	.probe1(dac_data), // input wire [9:0]  probe1 
	.probe2(sin_wave_sweep), // input wire [11:0]  probe2 
	.probe3(flag_key), // input wire [0:0]  probe3 
	.probe4(flag_stop), // input wire [0:0]  probe4 
	.probe5(key_start), // input wire [0:0]  probe5
	.probe6(filter_type) // input wire [2:0]  probe6
);

	
	
//////////////////////////////////////////////////////////////////////////////////
	
endmodule
