`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/11/02 22:17:35
// Design Name: 
// Module Name: tb_clock_ctrl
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


module tb_clock_ctrl();

wire			adc_clk			;
wire			dac_clk			;

reg				clk				;
reg				rst_n			;

//不同按键按下信号
reg				flag_key		;
reg				flag_stop		;


initial begin
	clk				<=	1'b0	;
	rst_n			<=	1'b1	;
	#100	rst_n	<=	1'b0	;
	#100	rst_n	<=	1'b1	;
end


always #10	clk	=	!clk		;


initial begin
	flag_key			<=	1'b0;
	flag_stop			<=	1'b0;
	#50		flag_key		<=	1'b1;
	#50000	flag_key		<=	1'b0;
			flag_stop		<=	1'b1;
	#50000	flag_stop		<=	1'b0;
end

clock_ctrl u_clock_ctrl(
	.clk				(clk				),
	.rst_n				(rst_n				),
	
	.flag_key			(flag_key			),//扫频信号开始信号
	.flag_stop			(flag_stop			),//扫频信号结束信号
	
	.locked_adc			(locked_adc			),
	.locked_dac			(locked_dac			),
	.adc_clk			(adc_clk			),//1.6385Mhz
	.dac_clk			(dac_clk			) //1.6385Mhz 和16.385Mhz
    );  








endmodule
