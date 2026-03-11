`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/20 15:42:01
// Design Name: 
// Module Name: tb_ifft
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


module tb_ifft();

reg			clk								;
reg			rst_n							;

//fft siganl define
wire		fft_s_axis_config_tready		;
wire		fft_s_axis_data_tready			;
wire[31	:0]	fft_m_axis_data_tdata			;
wire[23	:0]	fft_m_axis_data_tuser			;
wire		fft_m_axis_data_tlast			;


//ifft signal define
wire		iff_s_axis_config_tready		;
wire		ifft_s_axis_data_tready			;
wire[31	:0]	ifft_m_axis_data_tdata			;
wire[23	:0]	ifft_m_axis_data_tuser			;
wire		ifft_m_axis_data_tvalid_ifft	;
wire		ifft_m_axis_data_tlast			;

// 自定义：提取IFFT输出的高12位（虚部）和低12位（实部）
wire[11:0]  ifft_data_im;  // IFFT输出虚部（高12位）
wire[11:0]  ifft_data_re;  // IFFT输出实部（低12位）


wire[11	:0]	adc_data_fifo					;

initial begin
	clk = 1'b0;
	rst_n	=	1'b1	;
	#100	rst_n	=	1'b0	;
	#100	rst_n	=	1'b1	;

end 

always #10 clk = ~clk;

// 核心：提取ifft_m_axis_data_tdata的高12位和低12位
// 高12位：虚部（Im）→ [31:16]中的低12位 → [27:16]
assign ifft_data_im = ifft_m_axis_data_tdata[27:16];
// 低12位：实部（Re）→ [15:0]中的低12位 → [11:0]
assign ifft_data_re = ifft_m_axis_data_tdata[11:0];


//输出的sin信号 测试输入一个30.517khz频率的正弦信号
dds_signal u_dds_signal(
	.clk				(clk				),//50Mhz
	.rst_n				(rst_n				),
	.FWORD_SIN			(32'd2621390		),//频率控制字 控制输出信号的频率
	.PWORD_SIN			(13'd0				),//相位的偏移与 rom_addr有关系
	.sin_wave_data		(adc_data_fifo	) //输出的sin data
    );	


fft_phase u_fft (
  .aclk							(clk							),// input wire aclk
  .s_axis_config_tdata			(8'b1							),// input wire [7 : 0] s_axis_config_tdata
  .s_axis_config_tvalid			(1'b1							),// input wire s_axis_config_tvalid
  .s_axis_config_tready			(fft_s_axis_config_tready			),// output wire s_axis_config_tready
  .s_axis_data_tdata			({20'd0,adc_data_fifo}			),// input wire [31 : 0] s_axis_data_tdata
  .s_axis_data_tvalid			(1'b1				),// input wire s_axis_data_tvalid
  .s_axis_data_tready			(fft_s_axis_data_tready				),// output wire s_axis_data_tready
  .s_axis_data_tlast			(1'b0				),// input wire s_axis_data_tlast
		
  .m_axis_data_tdata			(fft_m_axis_data_tdata				),// output wire [31 : 0] m_axis_data_tdata
  .m_axis_data_tuser			(fft_m_axis_data_tuser				),// output wire [23 : 0] m_axis_data_tuser
  .m_axis_data_tvalid			(fft_m_axis_data_tvalid				),// output wire m_axis_data_tvalid
  .m_axis_data_tready			(1'b1							),// input wire m_axis_data_tready
  .m_axis_data_tlast			(fft_m_axis_data_tlast				),// output wire m_axis_data_tlast
  .m_axis_status_tdata			(),// output wire [7 : 0] m_axis_status_tdata
  .m_axis_status_tvalid			(),// output wire m_axis_status_tvalid
  .m_axis_status_tready			(1'b1							),// input wire m_axis_status_tready
		
  .event_frame_started			(),// output wire event_frame_started
  .event_tlast_unexpected		(),// output wire event_tlast_unexpected
  .event_tlast_missing			(),// output wire event_tlast_missing
  .event_status_channel_halt	(),// output wire event_status_channel_halt
  .event_data_in_channel_halt	(),// output wire event_data_in_channel_halt
  .event_data_out_channel_halt	() // output wire event_data_out_channel_halt
);  



fft_phase u_ifft (
  .aclk							(clk							),// input wire aclk
  .s_axis_config_tdata			(8'b0							),// input wire [7 : 0] s_axis_config_tdata 0:ifft模式 1:fft模式
  .s_axis_config_tvalid			(1'b1							),// input wire s_axis_config_tvalid
  .s_axis_config_tready			(iff_s_axis_config_tready			),// output wire s_axis_config_tready
  .s_axis_data_tdata			(fft_m_axis_data_tdata),// input wire [31 : 0] s_axis_data_tdata
  .s_axis_data_tvalid			(fft_m_axis_data_tvalid		),// input wire s_axis_data_tvalid
  .s_axis_data_tready			(ifft_s_axis_data_tready				),// output wire s_axis_data_tready
  .s_axis_data_tlast			(fft_m_axis_data_tlast			),// input wire s_axis_data_tlast
		
  .m_axis_data_tdata			(ifft_m_axis_data_tdata				),// output wire [31 : 0] m_axis_data_tdata
  .m_axis_data_tuser			(ifft_m_axis_data_tuser				),// output wire [23 : 0] m_axis_data_tuser
  .m_axis_data_tvalid			(ifft_m_axis_data_tvalid_ifft		),// output wire m_axis_data_tvalid
  .m_axis_data_tready			(1'b1							),// input wire m_axis_data_tready
  .m_axis_data_tlast			(ifft_m_axis_data_tlast				),// output wire m_axis_data_tlast
  .m_axis_status_tdata			(),// output wire [7 : 0] m_axis_status_tdata
  .m_axis_status_tvalid			(),// output wire m_axis_status_tvalid
  .m_axis_status_tready			(1'b1							),// input wire m_axis_status_tready
		
  .event_frame_started			(),// output wire event_frame_started
  .event_tlast_unexpected		(),// output wire event_tlast_unexpected
  .event_tlast_missing			(),// output wire event_tlast_missing
  .event_status_channel_halt	(),// output wire event_status_channel_halt
  .event_data_in_channel_halt	(),// output wire event_data_in_channel_halt
  .event_data_out_channel_halt	() // output wire event_data_out_channel_halt
);  
	




endmodule
