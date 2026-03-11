`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/17 10:45:41
// Design Name: 
// Module Name: led_ctrl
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


module led_ctrl(
	input				sys_clk		,
	input				rst_n		,
	
	input				flag_key	,
	input				flag_stop	,
	
	output	reg			led_study	
    );
	
	
always @(posedge sys_clk) begin
	if(!rst_n)
		led_study	<=	1'b0		;
	else if(flag_key)	//扫频进行中
		led_study	<=	1'b0		;
	else if(flag_stop)	//扫频结束
		led_study	<=	1'b1		;
	else
		led_study	<=	led_study	;
end 
	
	
	
	
endmodule
