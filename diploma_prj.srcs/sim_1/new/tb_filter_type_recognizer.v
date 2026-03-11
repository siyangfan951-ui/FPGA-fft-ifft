`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/05 14:32:28
// Design Name: 
// Module Name: tb_filter_type_recognizer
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


module tb_filter_type_recognizer();


wire			flag_key		;
wire			flag_stop		;
wire[31	:0]		cnt				;
wire[11	:0]		sin_wave_sweep	;
reg	[11	:0]		chang_sin_data	;

//输出的幅度值
wire[11	:0]		amp_max			;
wire[11	:0]		amp_sec			;
wire[11	:0]		amp_thr			;
wire[11	:0]		amp_fou			;
wire[11	:0]		amp_fiv			;
wire[31	:0]		FWORD_SIN		;



reg				clk				;
reg				rst_n			;
reg				flag_start		;

initial begin
	clk				=	1'b0;
	rst_n			=	1'b1;
	#100	rst_n	=	1'b0;
	#100	rst_n	=	1'b1;
end 

always #1	clk		=	!clk;

initial begin
	flag_start			=	1'b0;
	chang_sin_data 		= 	12'd0;  // 初始化为确定值
	#410	flag_start	=	1'b1;
	#20		flag_start	=	1'b0;


end

always #1 chang_sin_data =  (FWORD_SIN > 32'd944893 && FWORD_SIN < 32'd1803886) ? 12'd0 : sin_wave_sweep ;


//产生扫频信号
test_freq_sweep u_test_freq_sweep(
	.clk				(clk				),
	.rst_n				(rst_n				),
	.flag_start			(flag_start			),//输入的按键开始信号
	.flag_key			(flag_key			),//扫频开始信号
	.flag_stop			(flag_stop			),//扫频结束信号
	.cnt				(cnt				),//判断扫频信号的频率是多少
	.FWORD_SIN			(FWORD_SIN			),
	.sin_wave_sweep		(sin_wave_sweep		) //输出的扫频信号
    );
	
	
	
	
//得到对应频点的峰峰值
adc_amp_storage u_adc_amp_storage(
	.sys_clk			(clk				),
	.rst_n				(rst_n				),
	.flag_key			(flag_key			),
	.flag_stop			(flag_stop			),	
	.cnt				(cnt				),
	//fft得到的对应的频点
	.peak_index_max		(13'd10				),//用于知道这个信号频率
	.peak_index_sec		(13'd30				),
	.peak_index_thr		(13'd50				),
	.peak_index_fou		(13'd70				),
	.peak_index_fiv		(13'd90				),
	
	.s_adc_data	    	(chang_sin_data 	),
	.amp_max			(amp_max			),
	.amp_sec			(amp_sec			),
	.amp_thr			(amp_thr			),
	.amp_fou			(amp_fou			),
	.amp_fiv			(amp_fiv			)
    );











endmodule
