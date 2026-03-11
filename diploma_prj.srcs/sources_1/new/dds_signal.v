`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/20 11:43:14
// Design Name: 
// Module Name: dds_signal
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


module dds_signal(
	input				sys_clk,
	input				rst_n,
	
	input		[31:0]	FWORD_SIN,//频率控制字 控制输出信号的频率
	input		[12:0]	PWORD_SIN,//相位的偏移与 rom_addr有关系
	
	output		[11:0]	sin_wave_data
    );
    
wire[12:0]		rom_addr;
//reg define
reg	[31:0]		fword_r;
reg	[12:0]		pword_r;
reg	[31:0]		freq_acc;

assign rom_addr = freq_acc[31:19] + pword_r;

always @(posedge sys_clk) begin
	if(!rst_n)
		fword_r <= 0;
	else
		fword_r <= FWORD_SIN;
end

always @(posedge sys_clk) begin
	if(!rst_n)
		pword_r <= 0;
	else
		pword_r <= PWORD_SIN;
end
    
always @(posedge sys_clk) begin
	if(!rst_n)
		freq_acc <= 0;
	else
		freq_acc <= freq_acc + fword_r;
end
    
rom_sin u_rom_sin (
  .clka(sys_clk),    // input wire clka
  .addra(rom_addr),  // input wire [12 : 0] addra
  .douta(sin_wave_data)  // output wire [11 : 0] douta
);



    
endmodule
