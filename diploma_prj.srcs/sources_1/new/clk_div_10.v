`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/30 15:56:15
// Design Name: 
// Module Name: clk_div_10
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


module clk_div_10(
	input					sys_clk		,//系统时钟
	input					rst_n		,
	
	output		reg			clk_out		
    );
    
reg	[9:0]		cnt;

reg				rst_n_dly	;
reg				rst_n_dly1	;

always @(posedge sys_clk) begin
	rst_n_dly	<=	rst_n		;
	rst_n_dly1	<=	rst_n_dly	;
end


always @(posedge sys_clk) begin
	if(!rst_n_dly1) begin
		cnt <= 0;
		clk_out <= 0;
	end
	else if(cnt == 10'd4) begin//缩小10倍为1.6385mhz
		cnt <= 0;
		clk_out <= ~clk_out;
	end
	else begin
		cnt <= cnt + 1'b1;
		clk_out <= clk_out;
	end
end
    
    
endmodule
