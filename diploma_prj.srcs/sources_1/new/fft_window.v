`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/12/03 13:35:33
// Design Name: 
// Module Name: fft_hanning_window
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


module fft_hanning_window(
	input					sys_clk			,
	input					rst_n			,
	
	input		[11	:0]		s_adc_data		,
	input					flag_key		,//来判断什么时候进行加窗操作
	
	output	reg				window_valid	,//加窗有效信号
	output	reg	[11	:0]		s_windows_data
	
    );
	
//rom_hanning_window signal define
reg	[12	:0]				addr_window		= 	13'd0	;//汉宁窗的地址 进行初始化
wire[11	:0]				data_window					;//汉宁窗的数据

wire[23	:0]				hanning_data 				;//得到了加窗后的数据

//进行地址的读取
always @(posedge sys_clk) begin
	if(!rst_n)
		addr_window	<=	12'd0				;
	else if(!flag_key && addr_window == 13'd8191)
		addr_window	<=	12'd0				;
	else if(flag_key)
		addr_window	<=	addr_window	+ 1'b1	;
	else
		addr_window	<=	addr_window			;
end 
	
always @(posedge sys_clk) begin
	if(!rst_n) begin
		s_windows_data	<=	12'd0				;
		window_valid	<=	1'b0				;
	end
	else if(flag_key) begin
		s_windows_data	<=	hanning_data[23:12]	;
		window_valid	<=	1'b1				;
	end
	else if(!flag_key) begin
		s_windows_data	<=	12'd0				;
		window_valid	<=	1'b0				;
	end
	else begin
		s_windows_data	<=	s_windows_data		;
		window_valid	<=	window_valid		;
	end
end
	
rom_hanning_window u_rom_hanning_window (
  .clka			(sys_clk		),// input wire clka
  .addra		(addr_window	),// input wire [12 : 0] addra
  .douta		(data_window	) // output wire [11 : 0] douta
);
	
mult_hanning_window u_mult_hanning_window (
  .CLK			(sys_clk		),// input wire CLK
  .A			(s_adc_data		),// input wire [11 : 0] A 有符号数据
  .B			(data_window	),// input wire [11 : 0] B 无符号数据
  .P			(hanning_data	) // output wire [23 : 0] P
);
	
	
endmodule
