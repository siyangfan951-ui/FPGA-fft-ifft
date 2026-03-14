`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/13 12:11:58
// Design Name: 
// Module Name: filter_type_recognizer_pro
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


module filter_type_recognizer_pro(
	input                   sys_clk             ,
    input                   rst_n               ,
    
    input                   flag_stop           , // 扫频结束信号
    
    // amp 的 ram 信号
    input                   wea_amp             ,
    input       [11:0]      addra_amp           ,
    input       [11:0]      amp_data            ,
    
    output reg  [2:0]       filter_type           // 000:未知, 001:低通, 010:高通, 011:带通, 100:带阻                   
);


// 滤波器类型编码
localparam 	TYPE_UNKNOWN 	=	3'b000			;
localparam 	TYPE_LPF     	=	3'b001			;
localparam 	TYPE_HPF     	=	3'b010			;
localparam 	TYPE_BPF     	=	3'b011			;
localparam 	TYPE_BEF     	=	3'b100			;

// 状态机状态定义
localparam  IDLE         	= 	3'd0			;
localparam  FIND_MAX     	= 	3'd1			; // 第一遍：遍历寻找全局最大幅度值
localparam  WAIT_MULT    	= 	3'd2			; // 等待乘法器算出 70% 阈值
localparam  FIND_CROSS   	= 	3'd3			; // 第二遍：防抖判断穿越阈值的次数
localparam  ANALYZE      	= 	3'd4			; // 根据形态特征输出结果

localparam  DEBOUNCE_MAX    = 	5'd3			;    // 防抖宽度

// RAM 参数定义
localparam  ADDR_MAX        = 	12'd2501		;

//将amp乘以70% 70%的定点数
localparam AMP_THRESH_RATIO	=	12'd2867		;



//ram读出信号定义
reg	[11	:0]			addrb_amp					;
wire[11	:0]			doutb_amp					;

// 乘法器输出
wire[23	:0]      	amp_max_0p7					;

//读取当前的幅度值是否大于阈值
wire				current_point_above			;

// 内部寄存器定义
reg	[2	:0]       	state						;//状态机状态
reg	[2	:0]			next_state					;//下个状态
reg	[11	:0]      	amp_max						;//最大的幅度值
reg	[11	:0]      	amp_threshold				;//70% amp_max

// 穿越判定相关寄存器
reg            		start_is_high				;// 起点状态：1代表高于阈值，0代表低于阈值
reg           		current_is_high				;// 当前跟踪的状态
reg	[4	:0]       	debounce_cnt				;// 防抖计数器
reg	[3	:0]       	cross_cnt					;// 穿越次数计数器
reg            		is_first_point				;// 第一点标记
reg	[3	:0]       	delay_cnt					;// 用于等待RAM读取延迟或乘法器计算延迟
reg	[3	:0]			delay_trans					;//转态机转移


//是否大于阈值 大于1 小于0
assign current_point_above = (doutb_amp >= amp_threshold)	;

//状态机转移
//三段式状态机
always @(posedge sys_clk) begin
	if(!rst_n)
		state		<=	IDLE	;
	else
		state		<=	next_state	;
end 


always @(*) begin
	next_state	=	IDLE					;//设置初始为默认状态
	case(state)
		IDLE   		: begin   
			if(flag_stop) //扫频结束跳转
				next_state	=	FIND_MAX	;
			else
				next_state	=	IDLE		;
		end
		FIND_MAX    : begin
			if(addrb_amp == ADDR_MAX - 1'b1)//信号遍历完成的时候
				next_state	=	WAIT_MULT	;
			else
				next_state	=	FIND_MAX	;
		end
		WAIT_MULT   : begin
			if(delay_cnt == 4'd3)
				next_state	= FIND_CROSS	;
			else
				next_state 	= WAIT_MULT		;
		end
		FIND_CROSS  : begin
			// 当地址遍历完且最后一个数据也处理完后，进入分析状态
            if ((addrb_amp == ADDR_MAX - 1'b1) && (delay_trans == 4'd2))
                // 额外等一个周期确保最后一个点处理完毕
                next_state	= ANALYZE		;
			else
				next_state	= FIND_CROSS	;
		end
		ANALYZE     : begin
			//等到重新复位才会回去
			next_state	=	ANALYZE			;
		end
		default : next_state	=	IDLE	;	
	endcase
end



always @(posedge sys_clk) begin
	if(!rst_n) begin
        filter_type     <=	TYPE_UNKNOWN	;
        addrb_amp       <=	12'd0			;
        amp_max         <=	12'd0			;
        amp_threshold   <=	12'd0			;
        start_is_high   <=	1'b0			;
        current_is_high <=	1'b0			;
        debounce_cnt    <=	5'd0			;
        cross_cnt       <=	4'd0			;
        is_first_point  <=	1'b1			;
        delay_cnt       <=	4'd0			;	
		delay_trans		<=	4'd0			;
	end
	else begin
		case(state)
			IDLE      	: begin
				filter_type     <=	TYPE_UNKNOWN	;
                addrb_amp       <=	12'd0			;
                amp_max         <=	12'd0			;
                cross_cnt       <=	4'd0			;
                debounce_cnt    <=	5'd0			;
                is_first_point  <=	1'b1			;
                delay_cnt       <=	4'd0			;			
			end
		    FIND_MAX  	: begin
				// 第一遍遍历：找出所有频点中的最大幅度值
                if (addrb_amp < ADDR_MAX - 1'b1) 
                    addrb_amp 	<=	addrb_amp + 1'b1	;
				else 
					addrb_amp	<=	addrb_amp			;
			
			
				if (doutb_amp > amp_max) 
                    amp_max	<=	doutb_amp				;
				else
					amp_max	<=	amp_max					;
			
			end
		    WAIT_MULT 	: begin
				addrb_amp	<=	12'd0					;
				if (delay_cnt < 4'd3) begin
                    delay_cnt <= delay_cnt + 1'b1;
                end 
				else begin
                    delay_cnt     	<=	4'd0;
                    // 截取定点数高位，获取 70% 阈值
                    amp_threshold 	<=	amp_max_0p7[23:12]; 
                end
			end
		    FIND_CROSS	: begin
				// 控制RAM地址递增
                if (addrb_amp < ADDR_MAX - 1'b1) 
                    addrb_amp 	<= 	addrb_amp + 1'b1	;
				else begin
					addrb_amp	<=	addrb_amp			;
					delay_trans	<=	delay_cnt + 1'b1   	;
				end
			
				// RAM读取通常有1个周期的延迟，这里用 delay_cnt 滤除最初的无效读取数据
                if (delay_cnt < 4'd1) begin
                    delay_cnt <= delay_cnt + 1'b1;
                end 
				else begin
                    // ---- 核心抗噪防抖判定逻辑 ----
                    if (is_first_point && addrb_amp == 12'd3) begin
                        // 锁定初始状态 (第0个点的状态)
                        start_is_high   <= current_point_above;
                        current_is_high <= current_point_above;
                        is_first_point  <= 1'b0;
                    end 
					else begin
                        // 如果当前点的状态和我们跟踪的 current_is_high 不一样，说明可能发生穿越
                        if (current_point_above != current_is_high) begin
                            if (debounce_cnt < DEBOUNCE_MAX) begin
                                debounce_cnt <= debounce_cnt + 1'b1; // 继续积累防抖
                            end 
							else begin
                                // 连续多个点都变了，确认是真实穿越，而非毛刺！
                                current_is_high <= current_point_above; // 更新跟踪状态
                                debounce_cnt    <= 5'd0;                // 清零计数器
                                cross_cnt       <= cross_cnt + 1'b1;    // 穿越次数 +1
                            end
                        end 
						else begin
                            // 如果状态没变，或者毛刺抖回去了，立马清零防抖计数器
                            debounce_cnt <= 5'd0;
                        end
                    end
                end
			end
		    ANALYZE   	: begin
				// 根据 起始状态 和 穿越次数，直接得出滤波器类型！
                case ({start_is_high, cross_cnt})
                    {1'b1, 4'd1}: filter_type <= TYPE_LPF; // 起点高，穿过阈值1次下降 -> 低通
                    {1'b0, 4'd1}: filter_type <= TYPE_HPF; // 起点低，穿过阈值1次上升 -> 高通
                    {1'b0, 4'd2}: filter_type <= TYPE_BPF; // 起点低，先升后降共2次 -> 带通
                    {1'b1, 4'd2}: filter_type <= TYPE_BEF; // 起点高，先降后升共2次 -> 带阻
                    default:      filter_type <= TYPE_UNKNOWN; 
                endcase
			end
			default : ;
		endcase
	end
end

ram_amp u_ram_amp_filter (
  .clka						(sys_clk					),// input wire clka
  .wea						(wea_amp					),// input wire [0 : 0] wea
  .addra					(addra_amp					),// input wire [11 : 0] addra
  .dina						(amp_data					),// input wire [11 : 0] dina
  .clkb						(sys_clk					),// input wire clkb
  .addrb					(addrb_amp					),// input wire [11 : 0] addrb
  .doutb					(doutb_amp					) // output wire [11 : 0] doutb
);

//amp_max乘以0.7
mult_fliter_usig u_mult_fliter_usig (
  .CLK						(sys_clk					),// input wire CLK
  .A						(amp_max					),// input wire [11 : 0] A
  .B						(AMP_THRESH_RATIO			),// input wire [11 : 0] B
  .P						(amp_max_0p7				) // output wire [23 : 0] P
);




endmodule
