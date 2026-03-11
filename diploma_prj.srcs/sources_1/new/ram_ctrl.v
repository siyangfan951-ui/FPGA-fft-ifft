`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/19 09:55:45
// Design Name: 
// Module Name: ram_ctrl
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


module ram_ctrl(
	input				clk					,//写/读ram时钟 fft/ifft 模块使用的是系统时钟50Mhz
	input				rst_n				,
	
	
	input		[33	:0]	ram1_rd_data		,//ram1读数据
	input		[33	:0]	ram2_rd_data		,//ram2读数据
	input				m_axis_data_tvalid	,//fft的数据有效信号
	input		[33	:0]	concatenation_data	,//通过fft计算后得到的实部与虚部的值  并且包括 m_axis_data_tvalid 和 m_axis_data_tlast
	
	output	reg			ram1_wr_en			,//ram1写使能
	output	reg			ram1_rd_en			,//ram1读使能
	output	reg	[12	:0]	ram1_wr_addr		,//ram1写地址
	output	reg	[12	:0]	ram1_rd_addr		,//ram1读地址
	output		[33	:0]	ram1_wr_data		,//ram1写数据
	
	output	reg			ram2_wr_en			,//ram2写使能
	output	reg			ram2_rd_en			,//ram2读使能
	output	reg	[12	:0]	ram2_wr_addr		,//ram2写地址
	output	reg	[12	:0]	ram2_rd_addr		,//ram2读地址
	output		[33	:0]	ram2_wr_data		,//ram2写数据
	output	reg	[33	:0]	data_out			 //输出乒乓操作数据
    );
	
//parameter define
//定义状态机
parameter	IDLE		=	4'b0001		;//初始状态
parameter	WRAM1		=	4'b0010		;//写ram1状态
parameter	WRAM2_RRAM1	=	4'b0100		;//写ram2读ram1状态
parameter	WRAM1_RRAM2	=	4'b1000		;//写ram1读ram2状态

//ram的深度
parameter	RAM1_DEEP	=	13'd8191	;
parameter	RAM2_DEEP	=	13'd8191	;


//reg define
reg	[3	:0]	state					;//状态机状态
reg	[33	:0]	r_concatenation_data	;//寄存数据
	
//使用组合逻辑 使能和数据地址对应
assign	ram1_wr_data	=	(ram1_wr_en == 1'b1) ? r_concatenation_data : 34'd0	;
assign	ram2_wr_data	=	(ram2_wr_en == 1'b1) ? r_concatenation_data : 34'd0	;
	
//使用写数据时钟下降沿寄存数据 数据存储是上升沿
always @(negedge clk) begin
	if(!rst_n)
		r_concatenation_data	<=	32'd0				;
	else
		r_concatenation_data	<=	concatenation_data	;
end 	
	
//状态机的状态跳转
always @(negedge clk) begin
	if(!rst_n)
		state 	<=	IDLE		;
	else begin
		case(state)
			IDLE : begin
				if(m_axis_data_tvalid)//输入的数据有效
					state	<=	WRAM1		;
				else
					state	<=	state		;
			end
			WRAM1 : begin
				if(ram1_wr_addr == RAM1_DEEP)//ram1中数据写完跳转
					state	<=	WRAM2_RRAM1	;
				else
					state 	<=	state		;
			end
			WRAM2_RRAM1	: begin
				if(ram2_wr_addr == RAM2_DEEP)//ram2数据写完，跳转到写ram1读ram2状态
					state	<=	WRAM1_RRAM2	;
				else
					state	<=	state		;
			end
			WRAM1_RRAM2 : begin
				if(ram1_wr_addr == RAM1_DEEP)//ram1数据写完，跳转到写ram2读ram1状态
					state	<=	WRAM2_RRAM1	;
				else
					state	<=	state		;
			end
			default : state <=	IDLE		;
		endcase
	end
end

//ram1,ram2写使能赋值
always @(*) begin
	case(state)
		IDLE : begin
			ram1_wr_en	<=	1'b0		;
			ram2_wr_en	<=	1'b0		;
		end
		WRAM1 : begin
			ram1_wr_en	<=	1'b1		;
			ram2_wr_en	<=	1'b0		;
		end
		WRAM2_RRAM1	: begin
			ram1_wr_en	<=	1'b0		;
			ram2_wr_en	<=	1'b1		;
		end
		WRAM1_RRAM2 : begin
			ram1_wr_en	<=	1'b1 		;
			ram2_wr_en	<=	1'b0 		;
		end
		default	: ;
	endcase
end	
	
	
//ram1 读使能 使用读时钟赋值
always @(negedge clk) begin
	if(!rst_n)
		ram1_rd_en	<=	1'b0		;
	else if(state == WRAM2_RRAM1)
		ram1_rd_en	<=	1'b1		;
	else
		ram1_rd_en	<=	1'b0		;
end
	
//ram2读使能，使用读时钟赋值
always @(negedge clk) begin
	if(!rst_n)
		ram2_rd_en	<= 1'b0			;
	else if(state == WRAM1_RRAM2)
		ram2_rd_en	<=	1'b1		;
	else
		ram2_rd_en	<=	1'b0		;
end
	
//ram1写地址
always @(negedge clk) begin
	if(!rst_n)
		ram1_wr_addr	<=	13'd0				;
	else if(ram1_wr_addr == RAM1_DEEP)
		ram1_wr_addr	<=	13'd0				;
	else if(ram1_wr_en)
		ram1_wr_addr	<=	ram1_wr_addr + 1'b1	;
	else
		ram1_wr_addr	<=	ram1_wr_addr		;
end
	
//ram2写地址
always @(negedge clk) begin
	if(!rst_n)
		ram2_wr_addr	<=	13'd0				;
	else if(ram2_wr_addr == RAM2_DEEP)
		ram2_wr_addr	<=	13'd0				;
	else if(ram2_wr_en)
		ram2_wr_addr	<=	ram2_wr_addr + 1'b1	;
	else
		ram2_wr_addr	<=	ram2_wr_addr		;
end
	
	
//ram1读地址
always @(negedge clk) begin
	if(!rst_n)
		ram1_rd_addr	<=	13'd0				;
	else if(ram1_rd_addr == RAM1_DEEP)
		ram1_rd_addr	<=	13'd0				;
	else if(ram1_rd_en)	
		ram1_rd_addr	<=	ram1_rd_addr + 1'b1 ;
	else
		ram1_rd_addr	<=	ram1_rd_addr		;
end

//ram2读地址	
always @(negedge clk) begin
	if(!rst_n)
		ram2_rd_addr	<=	13'd0				;
	else if(ram2_rd_addr == RAM2_DEEP)
		ram2_rd_addr	<=	13'd0				;
	else if(ram2_rd_en)
		ram2_rd_addr	<=	ram2_rd_addr + 1'b1	;
	else
		ram2_rd_addr	<=	ram2_rd_addr		;
end
	
//乒乓操作将读出的数据进行选择
always @(negedge clk) begin
	if(!rst_n)
		data_out	<=	34'd0			;
	else if(ram1_rd_en)
		data_out	<=	ram1_rd_data	;
	else if(ram2_rd_en)
		data_out	<=	ram2_rd_data	;
	else
		data_out	<=	34'd0			;
end
	
	
	
	
endmodule
