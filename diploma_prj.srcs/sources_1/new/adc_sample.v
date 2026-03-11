`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/23 10:31:35
// Design Name: 
// Module Name: adc_sample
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


module adc_sample(
	input				sys_clk		,
	input				rst_n		,
	
	input		[11:0]	adc_data	,
	
	output	reg	[11:0]	adc_data_s		
    );
	
//reg define
reg	[11:0]		adc_data_temp;
    
//无符号数据转为有符号数据
always @(posedge sys_clk) begin
   	if(!rst_n)
   		adc_data_temp 		<= 0;
   	else begin
   		adc_data_temp[11] 	<= !adc_data[11]; 
   		adc_data_temp[10:0] <= adc_data[10:0];
   	end 
end

//打一拍再进行输出
always @(posedge sys_clk) begin
	if(!rst_n)
		adc_data_s <= 12'd0;
	else
		adc_data_s <= adc_data_temp;
end


    
endmodule
