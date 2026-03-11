`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/02/02 22:09:48
// Design Name: 
// Module Name: tb_test_cordic_sin_cos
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


module tb_test_cordic_sin_cos();

wire			m_axis_dout_tvalid	;	
wire[31	:0]		m_axis_dout_tdata	;

reg				clk					;
reg	[11	:0]		sin_data			;
reg	[11	:0]		cos_data			;



initial begin
	clk		=	1'd0		;
end 

always #10 clk = !clk		;

always @(posedge clk) begin
	cos_data	<=	m_axis_dout_tdata[11:0]		;
	sin_data	<=	m_axis_dout_tdata[27:16]	;
end


cordic_sin_cos your_instance_name (
  .aclk(clk),                                // input wire aclk
  .s_axis_phase_tvalid(1'b1),  // input wire s_axis_phase_tvalid
  .s_axis_phase_tdata({4'd0,12'd805}),    // input wire [15 : 0] s_axis_phase_tdata
  .m_axis_dout_tvalid(m_axis_dout_tvalid),    // output wire m_axis_dout_tvalid
  .m_axis_dout_tdata(m_axis_dout_tdata)      // output wire [31 : 0] m_axis_dout_tdata
);







endmodule
