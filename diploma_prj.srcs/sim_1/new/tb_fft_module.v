`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/19 08:43:41
// Design Name: 
// Module Name: tb_fft_module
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


module tb_fft_module();


//wire define
//output fft signal
wire		m_axis_data_tlast	;
wire		m_axis_data_tvalid  ;
wire[12	:0]	fft_index           ;
wire[31	:0]	m_axis_data_tdata   ;

//output pingpong signal
wire[31	:0]	data_out			;

//output sin data
wire[11	:0]	adc_data_analog_s	;

//reg define
reg			adc_clk_analog		;//adc时钟
reg			clk					;
reg			rst_n				;



//初始化信号
initial begin
	rst_n		=	1'b1		;
	clk			=	1'b0		;
	adc_clk_analog	=	1'b0	;
	#100	rst_n	=	1'b0	;
	#300	rst_n	=	1'b1	;	


end 

always #10	clk	=	~clk		;//50Mhz
always #20	adc_clk_analog	=	~adc_clk_analog	;//1mhz

//测试fft 模块中的相关信号
fft_module u_fft_module(
	.clk					(clk					),
	.rst_n					(rst_n					),
	
	.adc_data_analog_s		(adc_data_analog_s		),
	.adc_clk_analog			(adc_clk_analog			),
	
	//output fft signal
	.m_axis_data_tlast		(m_axis_data_tlast		),
	.m_axis_data_tvalid		(m_axis_data_tvalid		),
	.fft_index				(fft_index				),
	.m_axis_data_tdata		(m_axis_data_tdata		)
    );

//输出的sin信号 测试输入一个10khz频率的正弦信号
dds_signal u_dds_signal(
	.clk				(clk				),//50Mhz
	.rst_n				(rst_n				),
	.FWORD_SIN			(32'd858993		),//频率控制字 控制输出信号的频率
	.PWORD_SIN			(13'd0				),//相位的偏移与 rom_addr有关系
	.sin_wave_data		(adc_data_analog_s	) //输出的sin data
    );	
	
//测试乒乓操作
pingpong_module u_pingpong_module(
	.clk				(clk				),//写/读ram时钟 fft/ifft 模块使用的是系统时钟50Mhz
	.rst_n				(rst_n				),
	
	.m_axis_data_tvalid	(m_axis_data_tvalid	),//fft的数据有效信号
	.m_axis_data_tdata	(m_axis_data_tdata	),//通过fft计算后得到的实部与虚部的值
	
	.data_out			(data_out			)//乒乓操作输出的数据
    );




endmodule
