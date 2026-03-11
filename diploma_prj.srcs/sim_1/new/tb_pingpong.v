`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/20 11:27:15
// Design Name: 
// Module Name: tb_pingpong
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


module tb_pingpong();

//wire define
wire[33	:0]		data_out			;
wire			m_axis_data_tlast	;
wire			m_axis_data_tvalid	;
wire[31	:0]		m_axis_data_tdata	;

//reg define
reg				clk					;
reg				rst_n				;


initial begin
	clk	=	1'b0				;
	rst_n	=	1'b1			;
	#100	rst_n	=	1'b0	;
	#100	rst_n	=	1'b1	;
end 

always #10 clk = ~clk	;


pingpong_module u_pingpong_module(
	.clk					(clk					),//写/读ram时钟 fft/ifft 模块使用的是系统时钟50Mhz
	.rst_n					(rst_n					),
	.m_axis_data_tlast		(m_axis_data_tlast		),//fft的数据结束信号
	.m_axis_data_tvalid		(m_axis_data_tvalid		),//fft的数据有效信号
	.m_axis_data_tdata		(m_axis_data_tdata		),//通过fft计算后得到的实部与虚部的值
	.data_out				(data_out				) //乒乓操作输出的数据
    );

test_pingpong u_test_pingpong(
	.clk					(clk					),
	.rst_n					(rst_n					),
	.m_axis_data_tlast		(m_axis_data_tlast		),
	.m_axis_data_tvalid		(m_axis_data_tvalid		),
	.m_axis_data_tdata	    (m_axis_data_tdata	    )
    );



endmodule
