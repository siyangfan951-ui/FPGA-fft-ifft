`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/11/15 14:45:26
// Design Name: 
// Module Name: dac_data_out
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


module dac_data_out(
	input					sys_clk			,
	input					dac_clk			,//dac输出信号的频率
	input					rst_n			,
	
	//输入的扫频信号与ifft复原的信号
	input		[11	:0]		sin_wave_sweep	,
	input		[11	:0]		ifft_re_data	,
	input					m_axis_data_tvalid_ifft	,
	
	//扫频开始与结束的信号
	input					flag_stop		,
	input					flag_key		,
	
	output	reg	[9	:0]		u_dac_data_out	
    );
	
//fifo中取出的数据
wire[9	:0]		u_dac_data_ifft_fifo	;
	
reg	[11	:0]		u_dac_data_temp_sweep	;
reg	[11	:0]		u_dac_data_temp_ifft	;
	
	
//有符号数据变为无符号数据
always @(posedge sys_clk) begin
	if(!rst_n) begin
		u_dac_data_temp_sweep	<=	12'd0						;
		u_dac_data_temp_ifft	<=	12'd0						;
	end
	else begin
		u_dac_data_temp_sweep	<=	{sin_wave_sweep[11],sin_wave_sweep[11:1]} + 12'd2048	;//信号取12位 并且要除以2 因为外部的跟随器不能到10v
		// u_dac_data_temp_sweep	<=	sin_wave_sweep + 12'd2048	;
		u_dac_data_temp_ifft	<=	ifft_re_data + 12'd2048		;
	end
end 

//通过判断是输出扫频信号还是输出ifft复原的信号
always @(posedge sys_clk) begin
	if(!rst_n) 
		u_dac_data_out	<=	10'd0							;
	else if(flag_key)//开始进行扫频 输出扫频信号
		u_dac_data_out	<=	u_dac_data_temp_sweep[11:2]		;
		// u_dac_data_out	<=	u_dac_data_temp_sweep[11:2]		;
	else if(flag_stop)//扫频结束 输出ifft复原信号
		u_dac_data_out	<=	u_dac_data_ifft_fifo			;
	else
		u_dac_data_out	<=	u_dac_data_out					;
end

//缓存ifft的数据
dds_fft_modulation u_dds_fft_modulation(
	.sys_clk					(sys_clk				),//50mhz
	.rst_n						(rst_n					),
	.dac_clk					(dac_clk				),
	.ifft_data_re_max			(u_dac_data_temp_ifft	),
	.m_axis_data_tvalid			(m_axis_data_tvalid_ifft),
	.dac_data_max				(u_dac_data_ifft_fifo	)	
    );

	
endmodule
