`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/11/28 15:25:46
// Design Name: 
// Module Name: tb_sin_and_cos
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


module tb_sin_and_cos();

wire[11:0]	sin_data	;
wire[11:0]	cos_data	;


reg			clk			;
reg			rst_n		;

initial begin
	clk 	=	1'b0	;
	rst_n	=	1'b1	;
	#100	rst_n	=	1'b0	;
	#100	rst_n	=	1'b1	;
end 

always #10 clk = ~clk			;


dds_signal u_dds_signal_sin(
	.clk				(clk				),
	.rst_n				(rst_n				),
	.FWORD_SIN			(32'd8589934),//频率控制字 控制输出信号的频率
	.PWORD_SIN			(13'd0),//相位的偏移与 rom_addr有关系
	.sin_wave_data		(sin_data			)		
    );


dds_signal u_dds_signal_cos(
	.clk				(clk				),
	.rst_n				(rst_n				),
	.FWORD_SIN			(32'd8589934),//频率控制字 控制输出信号的频率
	.PWORD_SIN			(13'd2048),//相位的偏移与 rom_addr有关系
	.sin_wave_data		(cos_data)	
    );




endmodule
