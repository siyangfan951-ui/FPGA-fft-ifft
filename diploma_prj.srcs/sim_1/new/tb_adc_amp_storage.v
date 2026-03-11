`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/11/02 13:40:31
// Design Name: 
// Module Name: tb_adc_amp_storage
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


module tb_adc_amp_storage();


wire			flag_key		;
wire			flag_stop		;
wire[31	:0]		cnt				;
wire[11	:0]		sin_wave_sweep	;
wire[11	:0]		sin_wave_data	;
reg	[11	:0]		chang_sin_data	;

//输出的幅度值
wire[11	:0]		amp_max			;
wire[11	:0]		amp_sec			;
wire[11	:0]		amp_thr			;
wire[11	:0]		amp_fou			;
wire[11	:0]		amp_fiv			;
wire[31	:0]		FWORD_SIN		;

reg	[9	:0]		u_dac_data_out	;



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
	u_dac_data_out		=	10'd0;
	#410	flag_start	=	1'b1;
	#20		flag_start	=	1'b0;


end

always #1 chang_sin_data =  (sin_wave_sweep >>> 1) + 12'd2048 ;
always #1 u_dac_data_out = chang_sin_data[11:2]	;


//产生sin正弦信号
dds_signal u_dds_signal(
	.sys_clk			(clk				),
	.rst_n				(rst_n				),
	.FWORD_SIN			(32'd85899			),//频率控制字 控制输出信号的频率
	.PWORD_SIN			(13'd0				),//相位的偏移与 rom_addr有关系
	.sin_wave_data		(sin_wave_data		)	
    );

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
