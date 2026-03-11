`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/12/03 10:25:15
// Design Name: 
// Module Name: tb_cordic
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


module tb_cordic();
	
wire		m_axis_dout_tvalid_adc	;
wire		m_axis_dout_tvalid_dac	;
wire[15	:0]	m_axis_dout_tdata_adc	;
wire[15	:0]	m_axis_dout_tdata_dac	;


reg			clk						;
reg	[11	:0]	phase_adc				;
reg	[11	:0]	phase_dac				;

initial begin
	clk 	=	1'b0		;
	phase_adc	=	12'd0	;
	phase_dac	=	12'd0	;

end

always #10 clk = ~clk	;

// ✅ 在每次时钟上升沿检查并更新
always @(posedge clk) begin
    if (m_axis_dout_tvalid_adc) begin  // 等待数据有效
        phase_adc <= m_axis_dout_tdata_adc[11:0];
        phase_dac <= m_axis_dout_tdata_dac[11:0];
    end
end


//调用cordic ip计算相位值
//计算adc采集到信号的相位
cordic_phase u_cordic_phase_adc (
  .aclk						(clk						),// input wire aclk
  .s_axis_cartesian_tvalid	(1'b1						),// input wire s_axis_cartesian_tvalid
  .s_axis_cartesian_tdata	({4'd0,12'h1AB,4'd0,12'h3A1}),// input wire [31 : 0] s_axis_cartesian_tdata
  .m_axis_dout_tvalid		(m_axis_dout_tvalid_adc		),// output wire m_axis_dout_tvalid
  .m_axis_dout_tdata		(m_axis_dout_tdata_adc		) // output wire [15 : 0] m_axis_dout_tdata
);	

//计算dac输出的信号的相位
cordic_phase u_cordic_phase_dac (
  .aclk						(clk						),// input wire aclk
  .s_axis_cartesian_tvalid	(1'b1						),// input wire s_axis_cartesian_tvalid
  .s_axis_cartesian_tdata	({4'd0,12'h45E,4'd0,12'h1AB}),// input wire [31 : 0] s_axis_cartesian_tdata
  .m_axis_dout_tvalid		(m_axis_dout_tvalid_dac		),// output wire m_axis_dout_tvalid
  .m_axis_dout_tdata		(m_axis_dout_tdata_dac		) // output wire [15 : 0] m_axis_dout_tdata
);	











endmodule
