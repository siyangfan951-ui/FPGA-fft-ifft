`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/10/29 21:51:36
// Design Name: 
// Module Name: sync_rst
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


module sync_rst(
	input			sys_clk		,
	input			rst_n		,
	
	input			locked_adc	,
	input			locked_dac	,
	
	output			sys_rst_n	//输出的异步复位同步释放的复位信号
    );
	
//reg define
//延迟两拍信号
reg			sync_rst_dly	;
reg			sync_rst_dly1	;
	
assign	sys_rst_n = sync_rst_dly1;
	
always @(posedge sys_clk or negedge rst_n) begin
	if(!rst_n) begin
		sync_rst_dly 	<= 1'b0			;
		sync_rst_dly1	<= 1'b0			;
	end
	else begin
		sync_rst_dly	<= 1'b1			;
		sync_rst_dly1 	<= sync_rst_dly	;
	end
end
	
	
	
	
	
	
	
endmodule
