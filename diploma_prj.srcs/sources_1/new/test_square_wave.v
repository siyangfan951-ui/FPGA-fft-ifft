`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/03 14:06:44
// Design Name: 
// Module Name: test_square_wave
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


module test_square_wave(
	input           sys_clk      , // 50MHz系统时钟（和你的tb一致）
    input           rst_n        , // 低电平复位
    output reg [11:0] square_data  // 12位有符号方波输出
);

// 参数定义：50MHz时钟下，10kHz方波的半周期时钟数（可灵活修改频率）
parameter HALF_PERIOD_CNT = 2500; // 50us / 20ns = 2500

// 内部计数器：计数半周期
reg [11:0] cnt;

// 步骤1：半周期计数器
always @(posedge sys_clk or negedge rst_n) begin
    if(!rst_n) begin
        cnt <= 12'd0;
    end else if(cnt == HALF_PERIOD_CNT - 1'b1) begin // 计数到2499时清零
        cnt <= 12'd0;
    end else begin
        cnt <= cnt + 12'd1;
    end
end

// 步骤2：生成12位有符号方波
always @(posedge sys_clk or negedge rst_n) begin
    if(!rst_n) begin
        square_data <= 12'h800; // 复位后初始电平：-2048（低电平）
    end else if(cnt == HALF_PERIOD_CNT - 1'b1) begin // 半周期到，翻转电平
        square_data <= (square_data == 12'h800) ? 12'h7FF : 12'h800;
    end
end
endmodule
