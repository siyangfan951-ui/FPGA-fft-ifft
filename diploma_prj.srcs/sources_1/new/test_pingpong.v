`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/20 11:29:47
// Design Name: 
// Module Name: test_pingpong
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


module test_pingpong(
	input					clk					,
	input					rst_n				,
	
	output	reg				m_axis_data_tlast	,
	output  reg				m_axis_data_tvalid	,
	output	reg	[31	:0]		m_axis_data_tdata
    );
	
	
// 参数定义
parameter DATA_MAX    = 32'd8192;  // 数据输出最大值
parameter IDLE_CNT_MAX = 32'd8191; // 空闲等待周期（0~8191共8192个周期）

// 状态定义（简化状态机，仅分有效输出和空闲等待）
localparam STATE_DATA_VALID = 1'b0; // 输出有效数据状态
localparam STATE_IDLE       = 1'b1; // 空闲等待状态

// 寄存器定义
reg                 state;              // 状态寄存器
reg [31:0]          cnt_data;           // 数据计数器（1~8192）
reg [31:0]          cnt_idle;           // 空闲等待计数器（0~8191）

// 第一步：状态机跳转逻辑（核心控制流程）
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        state <= STATE_DATA_VALID; // 复位后默认进入数据输出状态
    end else begin
        case(state)
            STATE_DATA_VALID: begin
                // 数据计数到8192时，切换到空闲等待状态
                if(cnt_data == DATA_MAX) begin
                    state <= STATE_IDLE;
                end else begin
                    state <= STATE_DATA_VALID;
                end
            end
            STATE_IDLE: begin
                // 空闲等待8192个周期后，切换回数据输出状态
                if(cnt_idle == IDLE_CNT_MAX) begin
                    state <= STATE_DATA_VALID;
                end else begin
                    state <= STATE_IDLE;
                end
            end
            default: state <= STATE_DATA_VALID;
        endcase
    end
end

// 第二步：数据计数器（输出有效数据时递增）
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        cnt_data <= 32'd1; // 复位后从1开始计数
    end else if(state == STATE_DATA_VALID) begin
        if(cnt_data == DATA_MAX) begin
            cnt_data <= 32'd1; // 计数到8192后，复位为1（等待下次状态切换后重新开始）
        end else begin
            cnt_data <= cnt_data + 32'd1; // 有效状态下，每个时钟+1
        end
    end else begin
        cnt_data <= 32'd1; // 空闲状态保持初始值1，为下次输出做准备
    end
end

// 第三步：空闲等待计数器（空闲状态时递增）
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        cnt_idle <= 32'd0; // 复位后从0开始计数
    end else if(state == STATE_IDLE) begin
        if(cnt_idle == IDLE_CNT_MAX) begin
            cnt_idle <= 32'd0; // 计数到8191后复位为0
        end else begin
            cnt_idle <= cnt_idle + 32'd1; // 空闲状态下，每个时钟+1
        end
    end else begin
        cnt_idle <= 32'd0; // 有效状态保持0，为下次空闲做准备
    end
end

// 第四步：输出信号赋值
// 1. 有效数据使能：仅在数据输出状态时拉高
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        m_axis_data_tvalid <= 1'b0;
    end else begin
        m_axis_data_tvalid <= (state == STATE_DATA_VALID) ? 1'b1 : 1'b0;
    end
end

// 2. 数据结束信号：仅当数据=8192时拉高（仅1个时钟周期）
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        m_axis_data_tlast <= 1'b0;
    end else begin
        m_axis_data_tlast <= (cnt_data == DATA_MAX) ? 1'b1 : 1'b0;
    end
end

// 3. 输出数据：等于数据计数器的值
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        m_axis_data_tdata <= 32'd0;
    end else begin
        m_axis_data_tdata <= cnt_data;
    end
end
	

	
	
	
	
	
	
endmodule
