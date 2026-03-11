`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/02/26 09:13:54
// Design Name: 
// Module Name: filter_type_recognizer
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

//识别滤波器的类型
module filter_type_recognizer(
	input					sys_clk				,
	input					rst_n				,
	
	input					flag_stop			,//扫频结束信号
	
	//存储amp值
	//amp 的ram信号
	input					wea_amp				,
	input		[11	:0]		addra_amp			,
	input		[11	:0]		amp_data			,
	
	output reg [2:0]    	filter_type    	 	 // 000:未知,001:低通,010:高通,011:带通,100:带阻					
	
    );
	

// 滤波器类型编码
localparam 	TYPE_UNKNOWN 	=	3'b000			;
localparam 	TYPE_LPF     	=	3'b001			;
localparam 	TYPE_HPF     	=	3'b010			;
localparam 	TYPE_BPF     	=	3'b011			;
localparam 	TYPE_BEF     	=	3'b100			;

//状态机状态定义
localparam	IDLE			=	3'b000			;
localparam	READ_DATA		=	3'b001			;
localparam	ANALYZE			=	3'b010			;

//ram参数的定义
localparam	ADDR_MAX		=	12'd2501		;

//频率分段：低/中/高频段
//任务书要求通带在1KHZ-10KHZ之间 
localparam  LOW_BAND_END 	= 	12'd10			;// 低频段：0~9
localparam  MID_BAND_END 	= 	12'd100			;// 中频段：10~99
localparam  HIGH_BAND_END	= 	12'd2501		;// 高频段：100~2500

//将amp乘以70% 70%的定点数
localparam AMP_THRESH_RATIO	=	12'd2867		;

//除数10与90 2401用定点数来表示
localparam	DIVOR_LOW		=	20'd104857		;
localparam	DIVOR_MID		=	20'd11651		;
localparam	DIVOR_HIG		=	20'd437			;

//ram读出信号定义
reg	[11	:0]			addrb_amp					;
wire[11	:0]			doutb_amp					;

//乘法器定义
wire[23	:0]			amp_max_0p7					;
wire[44	:0]			amp_div_low					;
wire[44	:0]			amp_div_mid					;
wire[44	:0]			amp_div_hig					;

//状态机定义
reg	[2	:0]			state						;
reg	[2	:0]			next_state					;

reg	[11	:0]			cnt_low						;//低频段有多少个数据
reg	[11	:0]			cnt_mid						;//中频段有多少个数据
reg	[11	:0]			cnt_hig						;//高频段有多少个数据
reg	[11	:0]			amp_threshold				;//幅度判决阈值 70%
reg	[24	:0]			amp_low_sum					;//低频段幅度和
reg	[24	:0]			amp_mid_sum					;//中频段幅度和
reg	[24	:0]			amp_hig_sum					;//高频段幅度和
reg	[11	:0]			amp_low_avg					;//低频段幅度均值
reg	[11	:0]			amp_mid_avg					;//中频段幅度均值
reg	[11	:0]			amp_hig_avg					;//高频段幅度均值
reg	[11	:0]			amp_max						;//所有频点的最大幅度值

//定义计数器 3个时钟后计算完结果后输出
reg	[3	:0]			flag_cnt			;


assign s_axis_divisor_tvalid 	= (state == ANALYZE) ? 1'b1 : 1'b0	;
assign s_axis_dividend_tvalid	= (state == ANALYZE) ? 1'b1 : 1'b0	;


//三段式状态机
//状态机时序逻辑
always @(posedge sys_clk) begin
	if(!rst_n)
		state	<=	IDLE			;
	else
		state	<=	next_state		;
end 

//状态机的转移
always @(*) begin
	next_state	=	IDLE					;//设置初始为默认状态
	case(state)
		IDLE : begin
			if(flag_stop)//扫频完成
				next_state	=	READ_DATA	;
			else
				next_state	=	IDLE		;
		end
		READ_DATA : begin
			if(addrb_amp == ADDR_MAX - 1'b1)//信号遍历完成的时候
				next_state	=	ANALYZE		;
			else
				next_state	=	READ_DATA	;
		end
		ANALYZE : begin
				next_state	=	ANALYZE		;
		end

		default : ;
	endcase
end

//状态的计算
always @(posedge sys_clk) begin
	if(!rst_n) begin
		amp_max			<=	12'd0			;
		addrb_amp		<=	12'd0			;
		cnt_low			<=	12'd0			;
		cnt_mid			<=	12'd0			;
		cnt_hig			<=	12'd0			;
		amp_low_sum		<=	25'd0			;
		amp_mid_sum		<=	25'd0			;
		amp_hig_sum		<=	25'd0			;
		amp_low_avg		<=	12'd0			;
		amp_mid_avg		<=	12'd0			;
		amp_hig_avg		<=	12'd0			;
		amp_threshold	<=	12'd0			;
		filter_type     <=	TYPE_UNKNOWN	;
		flag_cnt		<=	4'd0			;
	end
	else begin
		case(state)
			IDLE : begin//空闲状态 扫频为结束保持为初始状态
				amp_max			<=	12'd0			;
				addrb_amp		<=	12'd0			;
				cnt_low			<=	12'd0			;
				cnt_mid			<=	12'd0			;
				cnt_hig			<=	12'd0			;
				amp_low_sum		<=	25'd0			;
				amp_mid_sum		<=	25'd0			;
				amp_hig_sum		<=	25'd0			;
				amp_low_avg		<=	12'd0			;
				amp_mid_avg		<=	12'd0			;
				amp_hig_avg		<=	12'd0			;
				amp_threshold	<=	12'd0			;
				filter_type     <=	TYPE_UNKNOWN	;	
				flag_cnt		<=	4'd0			;
			end
			READ_DATA : begin
				//遍历地址
				if(addrb_amp < ADDR_MAX - 1'b1)
					addrb_amp	<=	addrb_amp + 1'b1	;
				else	
					addrb_amp	<=	addra_amp			;
					
				//得到最大的值
				if(doutb_amp > amp_max)//更新最大的值
					amp_max		<=	doutb_amp			;
				else
					amp_max		<=	amp_max				;
					
				//得到各个频段的幅度和
				if(addrb_amp <= LOW_BAND_END - 1'b1) begin
					amp_low_sum	<=	amp_low_sum	+ doutb_amp	;
					cnt_low		<=	cnt_low	+ 1'b1			;//cnt_low = 10
				end
				else if(addrb_amp <= MID_BAND_END - 1'b1) begin
					amp_mid_sum	<=	amp_mid_sum + doutb_amp	;
					cnt_mid		<=	cnt_mid + 1'b1			;//cnt_mid = 90
				end
				else begin
					amp_hig_sum	<=	amp_hig_sum + doutb_amp	;
					cnt_hig		<=	cnt_hig	+ 1'b1			;//cnt_hig = 2401
				end
			end
			ANALYZE : begin
				//计算各个频段的均值
				if(flag_cnt < 4'd4) begin//等待输出的结果有效
					amp_low_avg		<=	amp_div_low[31:20]				;
					amp_mid_avg		<=	amp_div_mid[31:20]				;
					amp_hig_avg		<=	amp_div_hig[31:20]				;
					flag_cnt		<=	flag_cnt + 1'b1					;
				end
				else begin
					amp_low_avg		<=	amp_low_avg						;	
					amp_mid_avg		<=	amp_mid_avg						;	
					amp_hig_avg		<=	amp_hig_avg						;
					flag_cnt		<=	flag_cnt						;
				end
				
				amp_threshold	<=	amp_max_0p7[23:12]					;
				
				if(flag_cnt == 4'd4) begin
					case(1'b1)
						// 低通（LPF）：低频≥阈值，高频≤阈值的1/2
						((amp_low_avg >= amp_threshold) && (amp_hig_avg <= amp_threshold >> 1)):
							filter_type <= TYPE_LPF							;
						// 高通（HPF）：高频≥阈值，低频≤阈值的1/2
						((amp_hig_avg >= amp_threshold) && (amp_low_avg <= amp_threshold >> 1)):
							filter_type <= TYPE_HPF							;
						// 带通（BPF）：中频≥阈值，低/高频≤阈值的1/2
						((amp_mid_avg >= amp_threshold) && (amp_low_avg <= amp_threshold >> 1) && (amp_hig_avg <= amp_threshold >> 1)):
							filter_type <= TYPE_BPF							;
						// 带阻（BEF）：中频≤阈值的1/2，低/高频≥阈值
						((amp_mid_avg <= amp_threshold >> 1) && (amp_low_avg >= amp_threshold) && (amp_hig_avg >= amp_threshold)):
							filter_type <= TYPE_BEF							;
						// 未知类型：无上述特征
						default:
							filter_type <= TYPE_UNKNOWN						;
					endcase
				end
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

//利用定点数乘法实现除法的功能
mult_fliter_div u_mult_fliter_div_low (
  .CLK						(sys_clk					),// input wire CLK
  .A						(amp_low_sum				),// input wire [24 : 0] A
  .B						(DIVOR_LOW					),// input wire [19 : 0] B
  .P						(amp_div_low				) // output wire [44 : 0] P
);

mult_fliter_div u_mult_fliter_div_mid (
  .CLK						(sys_clk					),// input wire CLK
  .A						(amp_mid_sum				),// input wire [24 : 0] A
  .B						(DIVOR_MID					),// input wire [19 : 0] B
  .P						(amp_div_mid				) // output wire [44 : 0] P
);

mult_fliter_div u_mult_fliter_div_hig (
  .CLK						(sys_clk					),// input wire CLK
  .A						(amp_hig_sum				),// input wire [24 : 0] A
  .B						(DIVOR_HIG					),// input wire [19 : 0] B
  .P						(amp_div_hig				) // output wire [44 : 0] P
);

	
endmodule
