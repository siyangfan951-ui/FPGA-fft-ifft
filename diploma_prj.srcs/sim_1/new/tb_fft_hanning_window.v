`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/12/03 14:18:24
// Design Name: 
// Module Name: tb_fft_hanning_window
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


module tb_fft_hanning_window();


wire[11	:0]			sin_wave_sweep	;
wire				window_valid	;
wire[11	:0]			s_windows_data	;	


reg					clk				;
reg					rst_n			;
reg					flag_key		;

initial begin
	clk		=	1'b0	;
	rst_n	=	1'b1	;
	flag_key		=	1'b0	;
	#100	rst_n	=	1'b0	;
	#100	rst_n	=	1'b1	;
	#200	flag_key	=	1'b1	;

end 

always #10 clk = !clk	;


fft_hanning_window u_fft_hanning_window(
	.clk				(clk				),
	.rst_n				(rst_n				),
	.s_adc_data			(sin_wave_sweep		),
	.flag_key			(flag_key			),//来判断什么时候进行加窗操作
	.window_valid		(window_valid		),//加窗有效信号
	.s_windows_data		(s_windows_data		)
    );


dds_signal u_dds_signal_sin(
	.clk				(clk				),
	.rst_n				(rst_n				),
	.FWORD_SIN			(32'd858993		    ),//频率控制字 控制输出信号的频率
	.PWORD_SIN			(13'd0				),//相位的偏移与 rom_addr有关系
	.sin_wave_data		(sin_wave_sweep		)		
    );




endmodule
