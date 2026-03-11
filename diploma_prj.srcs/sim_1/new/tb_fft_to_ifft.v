`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/19 15:08:05
// Design Name: 
// Module Name: tb_fft_to_ifft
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


module tb_fft_to_ifft();

//wire define
wire[11	:0]	ifft_re_data		;

//output sin data
wire[11	:0]	adc_data_analog_s	;

//output square data
wire[11	:0]	square_data			;

//output peak index data
wire[12	:0]		peak_index_max	;//用于知道这个信号的谱线
wire[12	:0]		peak_index_sec	;
wire[12	:0]		peak_index_thr	;
wire[12	:0]		peak_index_fou	;
wire[12	:0]		peak_index_fiv	;
wire[23	:0]		test_adc_data_p2;


//reg define
reg			adc_clk_analog		;//adc时钟
reg			clk					;
reg			rst_n				;
reg	[11	:0]	test_adc			;


//初始化信号
initial begin
	rst_n		=	1'b0		;
	clk			=	1'b0		;
	adc_clk_analog	=	1'b0	;
	test_adc	=	12'd0		;
	#100	rst_n	=	1'b0	;
	#400	rst_n	=	1'b1	;	


end 

always #10	clk	=	~clk		;//50Mhz
// always #24.4140625	adc_clk_analog	=	~adc_clk_analog	;//20.48mhz
always #24.4140625	adc_clk_analog	=	~adc_clk_analog	;
always #1 test_adc	=	 test_adc_data_p2[23:12]	;


fft_to_ifft u_fft_to_ifft( //实现fft 通过乒乓操作再到 ifft
	.sys_clk			(clk				),//系统时钟50Mhz 
	.adc_clk			(adc_clk_analog		),//ADC采集时钟0.8192Mhz
	.rst_n				(rst_n				),//复位信号
	
	.s_adc_data			(test_adc	),//ADC采集的数据
	
	//output peak data -> index
	.peak_index_max		(peak_index_max		),//用于知道这个信号的谱线
	.peak_index_sec		(peak_index_sec		),
	.peak_index_thr		(peak_index_thr		),
	.peak_index_fou		(peak_index_fou		),
	.peak_index_fiv		(peak_index_fiv		),
	
	//输入的相位与幅度值
	.phase_max			(12'd0			),
	.phase_sec			(12'd0			),
	.phase_thr			(12'd0			),
	.phase_fou			(12'd0			),
	.phase_fiv			(12'd0			),
	
	.amp_max			(12'd4095			),
	.amp_sec			(12'd4095			),
	.amp_thr			(12'd4095			),
	.amp_fou			(12'd4095			),
	.amp_fiv			(12'd4095			),
	
	.ifft_re_data		(ifft_re_data		)//输出的ifft的实部的数据 为重建后的信号
    );


//输出的sin信号 测试输入一个10khz频率的正弦信号
dds_signal u_dds_signal(
	.sys_clk			(clk				),//50Mhz
	.rst_n				(rst_n				),
	.FWORD_SIN			(32'd858993			),//频率控制字 控制输出信号的频率
	.PWORD_SIN			(13'd0				),//相位的偏移与 rom_addr有关系
	.sin_wave_data		(adc_data_analog_s	) //输出的sin data
    );	
	
	
mult_gen0 u_test_mult_gen_0 (
  .CLK			(clk					),// input wire CLK
  .A			(square_data			),// input wire [11 : 0] A
  .B			(12'd1638				),// input wire [11 : 0] B
  .P			(test_adc_data_p2		) // output wire [23 : 0] P
);

//输出的tri信号 测试输入一个100khz频率的三角信号
// tri_signal u_tri_signal(
	// .clk					(clk				),
	// .rst_n					(rst_n				),
	// .FWORD_SIN				(32'd8589934		),//频率控制字 控制输出信号的频率
	// .PWORD_SIN				(13'd0				),//相位的偏移与 rom_addr有关系
	// .tri_wave_data          (adc_data_analog_s	)
    // );
	
//输出方波信号 10khz
test_square_wave u_test_square_wave(
	.sys_clk     (clk			), // 50MHz系统时钟（和你的tb一致）
    .rst_n       (rst_n			), // 低电平复位
    .square_data (square_data	)// 12位有符号方波输出
);
	
	


endmodule
