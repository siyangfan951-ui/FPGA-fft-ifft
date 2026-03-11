`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/12/04 16:04:32
// Design Name: 
// Module Name: test_data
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


module test_data(
	input				clk				,
	input				rst_n			,
	
	output reg	[11	:0]		phase_diff_out	
    );
	
	
//parameter define
//预定义常量：Q4.9格式下的2π、π量化值
localparam	signed	[12	:0]	TWO_PI_FIX12_9 = 13'd3216; // 2π对应的量化值
localparam 	signed	[12	:0]	PI_FIX12_9     = 13'd1608; // π对应的量化值

wire signed[13	:0]			temp				;

reg	signed	[12	:0]			phase_diff_temp_4p9	;
reg	signed  [12	:0]			phase_diff_ext_4p9	;
reg signed	[5	:0]			cnt					;

assign	temp	=	-PI_FIX12_9		;

always @(posedge clk) begin
	if(!rst_n)
		cnt		<=	6'd0		;
	else if(cnt == 6'd6)
		cnt		<=	6'd0		;
	else
		cnt		<=	cnt	+ 1'b1	;
end


always @(posedge clk) begin
	if(!rst_n) begin
		phase_diff_out			<=	12'd0									;
		phase_diff_temp_4p9		<=	13'd0									;
		phase_diff_ext_4p9		<=	13'd0									;
	end
	else if(cnt == 6'd3) 
		phase_diff_ext_4p9		<=	{1'b0,12'd806}	;
	else if(cnt == 6'd4) begin
		if(phase_diff_ext_4p9 > PI_FIX12_9) begin//如果大于pi
			phase_diff_temp_4p9	<=	phase_diff_ext_4p9 - TWO_PI_FIX12_9		;
		end
		else if(phase_diff_ext_4p9 < -PI_FIX12_9) begin//如果小于-pi
			phase_diff_temp_4p9	<=	phase_diff_ext_4p9 + TWO_PI_FIX12_9		;
		end
		else begin
			phase_diff_temp_4p9	<=	phase_diff_ext_4p9						;
		end
	end
	else if(cnt == 6'd5)
		// 转换回 Q3.9：左移1位（乘以2）
		phase_diff_out			<=	phase_diff_temp_4p9[11:0]				;

end





	
	
endmodule
