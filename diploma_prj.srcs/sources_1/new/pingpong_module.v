`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/19 13:43:50
// Design Name: 
// Module Name: pingpong_module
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


module pingpong_module(
	input					clk					,//写/读ram时钟 fft/ifft 模块使用的是系统时钟50Mhz
	input					rst_n				,
	
	input					m_axis_data_tlast	,//fft的数据结束信号
	input					m_axis_data_tvalid	,//fft的数据有效信号
	input		[31	:0]		m_axis_data_tdata	,//通过fft计算后得到的实部与虚部的值
	
	output		[33	:0]		data_out			 //乒乓操作输出的数据
    );
	
	
//wire define
//ram 控制信号定义
wire[33	:0]	ram1_rd_data		;
wire[33	:0]	ram2_rd_data		;

wire		ram1_wr_en			;
wire		ram1_rd_en			;
wire[12	:0]	ram1_wr_addr		;
wire[12	:0]	ram1_rd_addr		;
wire[33	:0]	ram1_wr_data		;

wire		ram2_wr_en			;
wire		ram2_rd_en			;
wire[12	:0]	ram2_wr_addr		;
wire[12	:0]	ram2_rd_addr		;
wire[33	:0]	ram2_wr_data		;

//wire concatenation signal define
wire[33	:0]	concatenation_data	;
	
//将控制信号拼接到数据信号的后面（32位数据 + 1位tvalid + 1位tlast = 34位）
assign	concatenation_data	=	{m_axis_data_tdata,m_axis_data_tvalid,m_axis_data_tlast};
	
	
	
//例化ram控制模块
ram_ctrl u_ram_ctrl(
	.clk					(clk					),//写/读ram时钟 fft/ifft 模块使用的是系统时钟50Mhz
	.rst_n					(rst_n					),
	
	.ram1_rd_data			(ram1_rd_data			),//ram1读数据
	.ram2_rd_data			(ram2_rd_data			),//ram2读数据
	.m_axis_data_tvalid		(m_axis_data_tvalid		),//fft的数据有效信号
	.concatenation_data		(concatenation_data		),//通过fft计算后得到的实部与虚部的值
	
	.ram1_wr_en				(ram1_wr_en				),//ram1写使能
	.ram1_rd_en				(ram1_rd_en				),//ram1读使能
	.ram1_wr_addr			(ram1_wr_addr			),//ram1写地址
	.ram1_rd_addr			(ram1_rd_addr			),//ram1读地址
	.ram1_wr_data			(ram1_wr_data			),//ram1写数据
	
	.ram2_wr_en				(ram2_wr_en				),//ram2写使能
	.ram2_rd_en				(ram2_rd_en				),//ram2读使能
	.ram2_wr_addr			(ram2_wr_addr			),//ram2写地址
	.ram2_rd_addr			(ram2_rd_addr			),//ram2读地址
	.ram2_wr_data			(ram2_wr_data			),//ram2写数据
	.data_out				(data_out				) //输出乒乓操作数据
    );
	
//ram1
ram_pingpong u_ram_pingpong_ram1 (
  .clka						(clk					),// input wire clka
  .ena						(ram1_wr_en				),// input wire ena
  .wea						(1'b1					),// input wire [0 : 0] wea
  .addra					(ram1_wr_addr			),// input wire [12 : 0] addra
  .dina						(ram1_wr_data			),// input wire [33 : 0] dina
  .clkb						(clk					),// input wire clkb
  .enb						(ram1_rd_en				),// input wire enb
  .addrb					(ram1_rd_addr			),// input wire [12 : 0] addrb
  .doutb					(ram1_rd_data			) // output wire [33 : 0] doutb
);	

ram_pingpong u_ram_pingpong_ram2 (
  .clka						(clk					),// input wire clka
  .ena						(ram2_wr_en				),// input wire ena
  .wea						(1'b1					),// input wire [0 : 0] wea
  .addra					(ram2_wr_addr			),// input wire [12 : 0] addra
  .dina						(ram2_wr_data			),// input wire [33 : 0] dina
  .clkb						(clk					),// input wire clkb
  .enb						(ram2_rd_en				),// input wire enb
  .addrb					(ram2_rd_addr			),// input wire [12 : 0] addrb
  .doutb					(ram2_rd_data			) // output wire [33 : 0] doutb
);		
	

	

endmodule
