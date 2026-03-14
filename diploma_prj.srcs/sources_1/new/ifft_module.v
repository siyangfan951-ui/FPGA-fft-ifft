`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/01/19 16:17:12
// Design Name: 
// Module Name: ifft_module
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


module ifft_module(
	input				sys_clk					,
	input				rst_n					,

	//test siganl
	input				s_axis_data_tlast		,
	input				s_axis_data_tvalid		,

	//input peak data -> index and mag
	input		[12	:0]	peak_index_max			,
	input		[12	:0]	peak_index_sec			,
	input		[12	:0]	peak_index_thr			,
	input		[12	:0]	peak_index_fou			,
	input		[12	:0]	peak_index_fiv			,
	
	input		[23	:0]	peak_im_re_max     		,
	input		[23	:0]	peak_im_re_sec     		,
	input		[23	:0]	peak_im_re_thr     		,
	input		[23	:0]	peak_im_re_fou     		,
	input		[23	:0]	peak_im_re_fiv     		,
	
	//input amp and phase data 
	//改变后的相位与原始信号的相位差
	//相位计算的结果是为弧度值
	input		[11	:0]	phase_max				,
	input		[11	:0]	phase_sec				,
	input		[11	:0]	phase_thr				,
	input		[11	:0]	phase_fou				,
	input		[11	:0]	phase_fiv				,
	
	//归一化后的幅度值
	input		[11	:0]	amp_max					,//因为我现在修改了我输出信号的幅度值为5v
	input		[11	:0]	amp_sec					,//所以最大为2048不是4095了在开始乘的时候
	input		[11	:0]	amp_thr					,//先进行限幅 再输出结果
	input		[11	:0]	amp_fou					,
	input		[11	:0]	amp_fiv					,
	
	//output ifft signal
	output	reg			m_axis_data_tvalid_dly	,//后续同步信号的时候也要打一拍后输出 ifft_re_data打过一拍
	input		[12	:0]	fft_index				,
	output	reg	signed	[11	:0]	ifft_re_data
	
    );
	

	
//wire define
//ifft siganl define
wire			s_axis_config_tready	;
wire			s_axis_data_tready		;
wire[31	:0]		m_axis_data_tdata		;
wire[15	:0]		m_axis_data_tuser_ifft	;
// wire[23	:0]		m_axis_data_tuser		;
wire[11	:0]		ifft_data_im			;//ifft虚部的数据
wire signed	[11	:0]		ifft_data_re	;//ifft实部的数据
// wire[4	:0]		blk_exp					;//缩放因子是多少
wire			m_axis_data_tvalid_ifft	;

//fft signal define
wire[11	:0]		peak_re_max				;
wire[11	:0]		peak_im_max				;
wire[11	:0]		peak_re_sec				;
wire[11	:0]		peak_im_sec				;
wire[11	:0]		peak_re_thr				;
wire[11	:0]		peak_im_thr				;
wire[11	:0]		peak_re_fou				;
wire[11	:0]		peak_im_fou				;
wire[11	:0]		peak_re_fiv				;
wire[11	:0]		peak_im_fiv				;

//流水线乘法
//实部与归一化幅度相乘的值
wire[23	:0]		re_amp_max				;
wire[23	:0]		re_amp_sec				;
wire[23	:0]		re_amp_thr				;
wire[23	:0]		re_amp_fou				;
wire[23	:0]		re_amp_fiv				;

//虚部与归一化幅度相乘的值 是无符号数据
wire[23	:0]		im_amp_max				;
wire[23	:0]		im_amp_sec				;
wire[23	:0]		im_amp_thr				;
wire[23	:0]		im_amp_fou				;
wire[23	:0]		im_amp_fiv				;

//cordic signal define
wire			m_axis_dout_tvalid_max	;
wire			m_axis_dout_tvalid_sec	;
wire			m_axis_dout_tvalid_thr	;
wire			m_axis_dout_tvalid_fou	;
wire			m_axis_dout_tvalid_fiv	;
wire[31	:0]		m_axis_dout_tdata_max	;
wire[31	:0]		m_axis_dout_tdata_sec	;
wire[31	:0]		m_axis_dout_tdata_thr	;
wire[31	:0]		m_axis_dout_tdata_fou	;
wire[31	:0]		m_axis_dout_tdata_fiv	;


//矫正后的实部与虚部的值
reg	[11	:0]		rectify_re_max			;
reg	[11	:0]		rectify_re_sec			;
reg	[11	:0]		rectify_re_thr			;
reg	[11	:0]		rectify_re_fou			;
reg	[11	:0]		rectify_re_fiv			;
reg	[11	:0]		rectify_im_max			;
reg	[11	:0]		rectify_im_sec			;
reg [11	:0]		rectify_im_thr			;
reg [11	:0]		rectify_im_fou			;
reg [11	:0]		rectify_im_fiv			;

//通过ifft计算的实部与虚部的值
reg	[23	:0]		target_ifft_im_re		;

//计算的乘项
wire signed [23	:0]		s_poly_1_max	;			
wire signed [23	:0]		s_poly_2_max	;			
wire signed [23	:0]		s_poly_3_max	;			
wire signed [23	:0]		s_poly_4_max	;	
wire signed [23	:0]		s_poly_1_sec	;			
wire signed [23	:0]		s_poly_2_sec	;			
wire signed [23	:0]		s_poly_3_sec	;			
wire signed [23	:0]		s_poly_4_sec	;	
wire signed [23	:0]		s_poly_1_thr	;			
wire signed [23	:0]		s_poly_2_thr	;			
wire signed [23	:0]		s_poly_3_thr	;			
wire signed [23	:0]		s_poly_4_thr	;	
wire signed [23	:0]		s_poly_1_fou	;			
wire signed [23	:0]		s_poly_2_fou	;			
wire signed [23	:0]		s_poly_3_fou	;			
wire signed [23	:0]		s_poly_4_fou	;	
wire signed [23	:0]		s_poly_1_fiv	;			
wire signed [23	:0]		s_poly_2_fiv	;			
wire signed [23	:0]		s_poly_3_fiv	;			
wire signed [23	:0]		s_poly_4_fiv	;

//改变后的实部与虚部的值
wire signed [24	:0]		s_sum_poly_max	;//相加符号位可能会溢出
wire signed [23	:0]		s_dec_poly_max	;	
wire signed [24	:0]		s_sum_poly_sec	;//相加符号位可能会溢出
wire signed [23	:0]		s_dec_poly_sec	;	
wire signed [24	:0]		s_sum_poly_thr	;//相加符号位可能会溢出
wire signed [23	:0]		s_dec_poly_thr	;	
wire signed [24	:0]		s_sum_poly_fou	;//相加符号位可能会溢出
wire signed [23	:0]		s_dec_poly_fou	;	
wire signed [24	:0]		s_sum_poly_fiv	;//相加符号位可能会溢出
wire signed [23	:0]		s_dec_poly_fiv	;	

//最大为2048后的归一化的幅度值
wire[11:0] 			final_amp_max		;
wire[11:0] 			final_amp_sec		;
wire[11:0] 			final_amp_thr		;
wire[11:0] 			final_amp_fou		;
wire[11:0] 			final_amp_fiv		;


//进行限幅操作
assign	final_amp_max = (amp_max > 12'd2047) ? 12'd4095 : (amp_max << 1);
assign	final_amp_sec = (amp_sec > 12'd2047) ? 12'd4095 : (amp_sec << 1);
assign	final_amp_thr = (amp_thr > 12'd2047) ? 12'd4095 : (amp_thr << 1);
assign	final_amp_fou = (amp_fou > 12'd2047) ? 12'd4095 : (amp_fou << 1);
assign	final_amp_fiv = (amp_fiv > 12'd2047) ? 12'd4095 : (amp_fiv << 1);



//test siganl
// wire signed	[11	:0]		s_sin_data		;
// wire signed	[11	:0]		s_cos_data		;
// wire signed [11	:0]		test_fft_re_max	;
// wire signed [11	:0]		test_fft_im_max	;
// wire signed [11	:0]		test_fft_re_sec	;
// wire signed [11	:0]		test_fft_im_sec	;
// wire signed [11	:0]		test_fft_re_thr	;
// wire signed [11	:0]		test_fft_im_thr	;
// wire signed [11	:0]		test_fft_re_fou	;
// wire signed [11	:0]		test_fft_im_fou	;
// wire signed [11	:0]		test_fft_re_fiv	;
// wire signed [11	:0]		test_fft_im_fiv	;


//将通过ifft的数据进行数据拆分
assign	{ifft_data_im,ifft_data_re}	=	{m_axis_data_tdata[27:16],m_axis_data_tdata[11:0]};

//test data
// assign	test_fft_re_max	=	re_amp_max[23:12]				;
// assign	test_fft_im_max	=	im_amp_max[23:12]				;
// assign	test_fft_re_sec	=	re_amp_sec[23:12]				;
// assign	test_fft_im_sec	=	im_amp_sec[23:12]				;
// assign	test_fft_re_thr	=	re_amp_thr[23:12]				;
// assign	test_fft_im_thr	=	im_amp_thr[23:12]				;
// assign	test_fft_re_fou	=	re_amp_fou[23:12]				;
// assign	test_fft_im_fou	=	im_amp_fou[23:12]				;
// assign	test_fft_re_fiv	=	re_amp_fiv[23:12]				;
// assign	test_fft_im_fiv	=	im_amp_fiv[23:12]				;

// assign	peak_re_max		=	peak_im_re_max[11:0]			;
// assign	peak_im_max		=	peak_im_re_max[23:12]			;
// assign	peak_re_sec		=	peak_im_re_sec[11:0]			;
// assign	peak_im_sec		=	peak_im_re_sec[23:12]			;
// assign	peak_re_thr		=	peak_im_re_thr[11:0]			;
// assign	peak_im_thr		=	peak_im_re_thr[23:12]			;
// assign	peak_re_fou		=	peak_im_re_fou[11:0]			;
// assign	peak_im_fou		=	peak_im_re_fou[23:12]			;
// assign	peak_re_fiv		=	peak_im_re_fiv[11:0]			;
// assign	peak_im_fiv		=	peak_im_re_fiv[23:12]			;

// assign	blk_exp			=	m_axis_data_tuser[20:16]		;


// assign	s_sin_data		=	m_axis_dout_tdata_max[27:16]	;
// assign	s_cos_data		=	m_axis_dout_tdata_max[11:0]		;


//流水线实现
assign	s_dec_poly_max	=	s_poly_1_max - s_poly_2_max	;
assign	s_sum_poly_max	=	s_poly_3_max + s_poly_4_max	;
assign	s_dec_poly_sec	=	s_poly_1_sec - s_poly_2_sec	;
assign	s_sum_poly_sec	=	s_poly_3_sec + s_poly_4_sec	;
assign	s_dec_poly_thr	=	s_poly_1_thr - s_poly_2_thr	;
assign	s_sum_poly_thr	=	s_poly_3_thr + s_poly_4_thr	;
assign	s_dec_poly_fou	=	s_poly_1_fou - s_poly_2_fou	;
assign	s_sum_poly_fou	=	s_poly_3_fou + s_poly_4_fou	;
assign	s_dec_poly_fiv	=	s_poly_1_fiv - s_poly_2_fiv	;
assign	s_sum_poly_fiv	=	s_poly_3_fiv + s_poly_4_fiv	;




//建模算法实现 改变实部与虚部的值
//RE = Re(k) x |amp|cos(phase) - Im(k) x |amp|sin(phase)
//IM = Re(k) x |amp|sin(phase) + Im(k) x |amp|cos(phase)
//注意sin与cos的结果是Q2.10的格式 因此右移10位
always @(posedge sys_clk) begin
	if(!rst_n) begin
		rectify_re_max	<=	12'd0			;
		rectify_im_max	<=	12'd0			;
	end
	else if(m_axis_dout_tvalid_max) begin
		rectify_re_max	<=	{s_dec_poly_max[23],s_dec_poly_max[20:10]}	;
		rectify_im_max	<=	{s_sum_poly_max[24],s_sum_poly_max[20:10]}	;
	end  
	else begin
		rectify_re_max	<=	rectify_re_max	;
		rectify_im_max	<=	rectify_im_max	;
	end
end 

always @(posedge sys_clk) begin
	if(!rst_n) begin
		rectify_re_sec	<=	12'd0			;
		rectify_im_sec	<=	12'd0			;
	end
	else if(m_axis_dout_tvalid_sec) begin
		rectify_re_sec	<=	{s_dec_poly_sec[23],s_dec_poly_sec[20:10]}	;
		rectify_im_sec	<=	{s_sum_poly_sec[24],s_sum_poly_sec[20:10]}	;
	end
	else begin
		rectify_re_sec	<=	rectify_re_sec	;
		rectify_im_sec	<=	rectify_im_sec	;
	end
end

always @(posedge sys_clk) begin
	if(!rst_n) begin
		rectify_re_thr	<=	12'd0			;
		rectify_im_thr	<=	12'd0			;
	end
	else if(m_axis_dout_tvalid_thr) begin
		rectify_re_thr	<=	{s_dec_poly_thr[23],s_dec_poly_thr[20:10]}	;
	    rectify_im_thr	<=	{s_sum_poly_thr[24],s_sum_poly_thr[20:10]}	;
	end
	else begin
		rectify_re_thr	<=	rectify_re_thr	;
		rectify_im_thr	<=	rectify_im_thr	;
	end
end

always @(posedge sys_clk) begin
	if(!rst_n) begin
		rectify_re_fou	<=	12'd0			;
		rectify_im_fou	<=	12'd0			;
	end
	else if(m_axis_dout_tvalid_fou) begin
		rectify_re_fou	<=	{s_dec_poly_fou[23],s_dec_poly_fou[20:10]}	;
		rectify_im_fou	<=	{s_sum_poly_fou[24],s_sum_poly_fou[20:10]}	;
	end
	else begin
		rectify_re_fou	<=	rectify_re_fou	;
	    rectify_im_fou	<=	rectify_im_fou	;
	end
end

always @(posedge sys_clk) begin
	if(!rst_n) begin
		rectify_re_fiv	<=	12'd0			;
		rectify_im_fiv	<=	12'd0			;
	end
	else if(m_axis_dout_tvalid_fiv) begin
		rectify_re_fiv	<=	{s_dec_poly_fiv[23],s_dec_poly_fiv[20:10]}	;
	    rectify_im_fiv	<=	{s_sum_poly_fiv[24],s_sum_poly_fiv[20:10]}	;
	end
	else begin
		rectify_re_fiv	<=	rectify_re_fiv	;
	    rectify_im_fiv	<=	rectify_im_fiv	;
	end
end


//重建后的频谱的数据
always @(posedge sys_clk) begin
	if(!rst_n)
		target_ifft_im_re	<=	24'd0		;
	else if(fft_index == peak_index_max - 1'b1)
		target_ifft_im_re	<=	{rectify_im_max,rectify_re_max}	;
	else if(fft_index == peak_index_sec - 1'b1)
		target_ifft_im_re	<=	{rectify_im_sec,rectify_re_sec}	;
	else if(fft_index == peak_index_thr - 1'b1)
		target_ifft_im_re	<=	{rectify_im_thr,rectify_re_thr}	;
	else if(fft_index == peak_index_fou - 1'b1)
		target_ifft_im_re	<=	{rectify_im_fou,rectify_re_fou}	;
	else if(fft_index == peak_index_fiv - 1'b1)
		target_ifft_im_re	<=	{rectify_im_fiv,rectify_re_fiv}	;
	else
		target_ifft_im_re	<=	24'd0		;
end 

//打一拍后输出信号 
always @(posedge sys_clk) begin
	if(!rst_n)
		ifft_re_data	<=	12'd0					;
	else if(ifft_data_re >= 12'sd1024)	
		ifft_re_data	<=	12'sd2047				;
	else if(ifft_data_re <= -12'sd1024)
		ifft_re_data	<=	-12'sd2048				;
	else 
		ifft_re_data	<=	ifft_data_re <<< 1'b1	;
end

//将信号打一拍后输出
always @(posedge sys_clk) begin
	if(!rst_n)
		m_axis_data_tvalid_dly	<=	1'd0					;
	else 
		m_axis_data_tvalid_dly	<=	m_axis_data_tvalid_ifft	;
end

//amp乘以实部的值 
mult_sig_x_unsig u_re_amp_max(
  .CLK					(sys_clk				),// input wire CLK
  .A					(peak_im_re_max[11:0]	),// input wire [11 : 0] A
  .B					(final_amp_max				),// input wire [11 : 0] B
  .P					(re_amp_max				) // output wire [23 : 0] P
);

mult_sig_x_unsig u_re_amp_sec(
  .CLK					(sys_clk				),// input wire CLK
  .A					(peak_im_re_sec[11:0]	),// input wire [11 : 0] A
  .B					(final_amp_sec				),// input wire [11 : 0] B
  .P					(re_amp_sec				) // output wire [23 : 0] P
);

mult_sig_x_unsig u_re_amp_thr(
  .CLK					(sys_clk				),// input wire CLK
  .A					(peak_im_re_thr[11:0]	),// input wire [11 : 0] A
  .B					(final_amp_thr				),// input wire [11 : 0] B
  .P					(re_amp_thr				) // output wire [23 : 0] P
);

mult_sig_x_unsig u_re_amp_fou(
  .CLK					(sys_clk				),// input wire CLK
  .A					(peak_im_re_fou[11:0]	),// input wire [11 : 0] A
  .B					(final_amp_fou				),// input wire [11 : 0] B
  .P					(re_amp_fou				) // output wire [23 : 0] P
);

mult_sig_x_unsig u_re_amp_fiv(
  .CLK					(sys_clk				),// input wire CLK
  .A					(peak_im_re_fiv[11:0]	),// input wire [11 : 0] A
  .B					(final_amp_fiv				),// input wire [11 : 0] B
  .P					(re_amp_fiv				) // output wire [23 : 0] P
);

//amp乘以虚部的值
mult_sig_x_unsig u_im_amp_max(
  .CLK					(sys_clk				),// input wire CLK
  .A					(peak_im_re_max[23:12]	),// input wire [11 : 0] A
  .B					(final_amp_max				),// input wire [11 : 0] B
  .P					(im_amp_max				) // output wire [23 : 0] P
);

mult_sig_x_unsig u_im_amp_sec(
  .CLK					(sys_clk				),// input wire CLK
  .A					(peak_im_re_sec[23:12]	),// input wire [11 : 0] A
  .B					(final_amp_sec				),// input wire [11 : 0] B
  .P					(im_amp_sec				) // output wire [23 : 0] P
);

mult_sig_x_unsig u_im_amp_thr(
  .CLK					(sys_clk				),// input wire CLK
  .A					(peak_im_re_thr[23:12]	),// input wire [11 : 0] A
  .B					(final_amp_thr				),// input wire [11 : 0] B
  .P					(im_amp_thr				) // output wire [23 : 0] P
);

mult_sig_x_unsig u_im_amp_fou(
  .CLK					(sys_clk				),// input wire CLK
  .A					(peak_im_re_fou[23:12]	),// input wire [11 : 0] A
  .B					(final_amp_fou				),// input wire [11 : 0] B
  .P					(im_amp_fou				) // output wire [23 : 0] P
);

mult_sig_x_unsig u_im_amp_fiv(
  .CLK					(sys_clk				),// input wire CLK
  .A					(peak_im_re_fiv[23:12]	),// input wire [11 : 0] A
  .B					(final_amp_fiv				),// input wire [11 : 0] B
  .P					(im_amp_fiv				) // output wire [23 : 0] P
);

//计算相位改变的正弦值与余弦值
cordic_sin_cos u_cordic_sin_cos_max (
  .aclk					(sys_clk				),                                // input wire aclk
  .s_axis_phase_tvalid	(1'b1					),  // input wire s_axis_phase_tvalid
  .s_axis_phase_tdata	({4'd0,phase_max}		),    // input wire [15 : 0] s_axis_phase_tdata
  .m_axis_dout_tvalid	(m_axis_dout_tvalid_max	),    // output wire m_axis_dout_tvalid
  .m_axis_dout_tdata	(m_axis_dout_tdata_max	)      // output wire [31 : 0] m_axis_dout_tdata
);

cordic_sin_cos u_cordic_sin_cos_sec (
  .aclk					(sys_clk				),                                // input wire aclk
  .s_axis_phase_tvalid	(1'b1					),  // input wire s_axis_phase_tvalid
  .s_axis_phase_tdata	({4'd0,phase_sec}		),    // input wire [15 : 0] s_axis_phase_tdata
  .m_axis_dout_tvalid	(m_axis_dout_tvalid_sec	),    // output wire m_axis_dout_tvalid
  .m_axis_dout_tdata	(m_axis_dout_tdata_sec	)      // output wire [31 : 0] m_axis_dout_tdata
);

cordic_sin_cos u_cordic_sin_cos_thr (
  .aclk					(sys_clk				),                                // input wire aclk
  .s_axis_phase_tvalid	(1'b1					),  // input wire s_axis_phase_tvalid
  .s_axis_phase_tdata	({4'd0,phase_thr}		),    // input wire [15 : 0] s_axis_phase_tdata
  .m_axis_dout_tvalid	(m_axis_dout_tvalid_thr	),    // output wire m_axis_dout_tvalid
  .m_axis_dout_tdata	(m_axis_dout_tdata_thr	)      // output wire [31 : 0] m_axis_dout_tdata
);

cordic_sin_cos u_cordic_sin_cos_fou (
  .aclk					(sys_clk				),                                // input wire aclk
  .s_axis_phase_tvalid	(1'b1					),  // input wire s_axis_phase_tvalid
  .s_axis_phase_tdata	({4'd0,phase_fou}		),    // input wire [15 : 0] s_axis_phase_tdata
  .m_axis_dout_tvalid	(m_axis_dout_tvalid_fou	),    // output wire m_axis_dout_tvalid
  .m_axis_dout_tdata	(m_axis_dout_tdata_fou	)      // output wire [31 : 0] m_axis_dout_tdata
);

cordic_sin_cos u_cordic_sin_cos_fiv (
  .aclk					(sys_clk				),                                // input wire aclk
  .s_axis_phase_tvalid	(1'b1					),  // input wire s_axis_phase_tvalid
  .s_axis_phase_tdata	({4'd0,phase_fiv}		),    // input wire [15 : 0] s_axis_phase_tdata
  .m_axis_dout_tvalid	(m_axis_dout_tvalid_fiv	),    // output wire m_axis_dout_tvalid
  .m_axis_dout_tdata	(m_axis_dout_tdata_fiv	)      // output wire [31 : 0] m_axis_dout_tdata
);

//计算乘项的值
//计算的max项
mult_sin mult_sin_poly_1_max (
  .CLK					(sys_clk					),// input wire CLK
  .A					(re_amp_max[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_max[11:0]),// input wire [11 : 0] B
  .P					(s_poly_1_max				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_2_max (
  .CLK					(sys_clk					),// input wire CLK
  .A					(im_amp_max[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_max[27:16]),// input wire [11 : 0] B
  .P					(s_poly_2_max				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_3_max (
  .CLK					(sys_clk					),// input wire CLK
  .A					(re_amp_max[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_max[27:16]),// input wire [11 : 0] B
  .P					(s_poly_3_max				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_4_max (
  .CLK					(sys_clk					),// input wire CLK
  .A					(im_amp_max[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_max[11:0]),// input wire [11 : 0] B
  .P					(s_poly_4_max				) // output wire [23 : 0] P
);

//计算的sec的项
mult_sin mult_sin_poly_1_sec (
  .CLK					(sys_clk					),// input wire CLK
  .A					(re_amp_sec[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_sec[11:0]),// input wire [11 : 0] B
  .P					(s_poly_1_sec				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_2_sec (
  .CLK					(sys_clk					),// input wire CLK
  .A					(im_amp_sec[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_sec[27:16]),// input wire [11 : 0] B
  .P					(s_poly_2_sec				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_3_sec (
  .CLK					(sys_clk					),// input wire CLK
  .A					(re_amp_sec[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_sec[27:16]),// input wire [11 : 0] B
  .P					(s_poly_3_sec				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_4_sec (
  .CLK					(sys_clk					),// input wire CLK
  .A					(im_amp_sec[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_sec[11:0]),// input wire [11 : 0] B
  .P					(s_poly_4_sec				) // output wire [23 : 0] P
);

//计算thr的项
mult_sin mult_sin_poly_1_thr (
  .CLK					(sys_clk					),// input wire CLK
  .A					(re_amp_thr[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_thr[11:0]),// input wire [11 : 0] B
  .P					(s_poly_1_thr				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_2_thr (
  .CLK					(sys_clk					),// input wire CLK
  .A					(im_amp_thr[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_thr[27:16]),// input wire [11 : 0] B
  .P					(s_poly_2_thr				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_3_thr (
  .CLK					(sys_clk					),// input wire CLK
  .A					(re_amp_thr[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_thr[27:16]),// input wire [11 : 0] B
  .P					(s_poly_3_thr				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_4_thr (
  .CLK					(sys_clk					),// input wire CLK
  .A					(im_amp_thr[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_thr[11:0]),// input wire [11 : 0] B
  .P					(s_poly_4_thr				) // output wire [23 : 0] P
);

//计算fou的项
mult_sin mult_sin_poly_1_fou (
  .CLK					(sys_clk					),// input wire CLK
  .A					(re_amp_fou[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_fou[11:0]),// input wire [11 : 0] B
  .P					(s_poly_1_fou				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_2_fou (
  .CLK					(sys_clk					),// input wire CLK
  .A					(im_amp_fou[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_fou[27:16]),// input wire [11 : 0] B
  .P					(s_poly_2_fou				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_3_fou (
  .CLK					(sys_clk					),// input wire CLK
  .A					(re_amp_fou[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_fou[27:16]),// input wire [11 : 0] B
  .P					(s_poly_3_fou				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_4_fou (
  .CLK					(sys_clk					),// input wire CLK
  .A					(im_amp_fou[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_fou[11:0]),// input wire [11 : 0] B
  .P					(s_poly_4_fou				) // output wire [23 : 0] P
);

//计算fiv的项
mult_sin mult_sin_poly_1_fiv (
  .CLK					(sys_clk					),// input wire CLK
  .A					(re_amp_fiv[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_fiv[11:0]),// input wire [11 : 0] B
  .P					(s_poly_1_fiv				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_2_fiv (
  .CLK					(sys_clk					),// input wire CLK
  .A					(im_amp_fiv[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_fiv[27:16]),// input wire [11 : 0] B
  .P					(s_poly_2_fiv				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_3_fiv (
  .CLK					(sys_clk					),// input wire CLK
  .A					(re_amp_fiv[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_fiv[27:16]),// input wire [11 : 0] B
  .P					(s_poly_3_fiv				) // output wire [23 : 0] P
);

mult_sin mult_sin_poly_4_fiv (
  .CLK					(sys_clk					),// input wire CLK
  .A					(im_amp_fiv[23:12] 			),// input wire [11 : 0] A
  .B					(m_axis_dout_tdata_fiv[11:0]),// input wire [11 : 0] B
  .P					(s_poly_4_fiv				) // output wire [23 : 0] P
);





	
	
//实现IFFT算法
// fft_phase u_ifft (
  // .aclk							(sys_clk							),// input wire aclk
  // .s_axis_config_tdata			(8'b0							),// input wire [7 : 0] s_axis_config_tdata 0:ifft模式 1:fft模式
  // .s_axis_config_tvalid			(1'b1							),// input wire s_axis_config_tvalid
  // .s_axis_config_tready			(s_axis_config_tready			),// output wire s_axis_config_tready
  // .s_axis_data_tdata			({4'd0,target_ifft_im_re[23:12],4'd0,target_ifft_im_re[11:0]}),// input wire [31 : 0] s_axis_data_tdata
  // .s_axis_data_tvalid			(s_axis_data_tvalid				),// input wire s_axis_data_tvalid
  // .s_axis_data_tready			(s_axis_data_tready				),// output wire s_axis_data_tready
  // .s_axis_data_tlast			(s_axis_data_tlast				),// input wire s_axis_data_tlast
		
  // .m_axis_data_tdata			(m_axis_data_tdata				),// output wire [31 : 0] m_axis_data_tdata
  // .m_axis_data_tuser			(m_axis_data_tuser				),// output wire [23 : 0] m_axis_data_tuser
  // .m_axis_data_tvalid			(m_axis_data_tvalid_ifft		),// output wire m_axis_data_tvalid
  // .m_axis_data_tready			(1'b1							),// input wire m_axis_data_tready
  // .m_axis_data_tlast			(m_axis_data_tlast				),// output wire m_axis_data_tlast
  // .m_axis_status_tdata			(),// output wire [7 : 0] m_axis_status_tdata
  // .m_axis_status_tvalid			(),// output wire m_axis_status_tvalid
  // .m_axis_status_tready			(1'b1							),// input wire m_axis_status_tready
		
  // .event_frame_started			(),// output wire event_frame_started
  // .event_tlast_unexpected		(),// output wire event_tlast_unexpected
  // .event_tlast_missing			(),// output wire event_tlast_missing
  // .event_status_channel_halt	(),// output wire event_status_channel_halt
  // .event_data_in_channel_halt	(),// output wire event_data_in_channel_halt
  // .event_data_out_channel_halt	() // output wire event_data_out_channel_halt
// );  
	
ifft_scaled u_ifft_scaled (
  .aclk								(sys_clk						),// input wire aclk
  .s_axis_config_tdata				(16'b0000_0000_0000_0010		),// input wire [15 : 0] s_axis_config_tdata ifft模式缩放为1/2
  .s_axis_config_tvalid				(1'b1							),// input wire s_axis_config_tvalid
  .s_axis_config_tready				(s_axis_config_tready			),// output wire s_axis_config_tready
  .s_axis_data_tdata				({4'd0,target_ifft_im_re[23:12],4'd0,target_ifft_im_re[11:0]}),// input wire [31 : 0] s_axis_data_tdata
  .s_axis_data_tvalid				(s_axis_data_tvalid				),// input wire s_axis_data_tvalid
  .s_axis_data_tready				(s_axis_data_tready				),// output wire s_axis_data_tready
  .s_axis_data_tlast				(s_axis_data_tlast				),// input wire s_axis_data_tlast
  
  .m_axis_data_tdata				(m_axis_data_tdata				),// output wire [31 : 0] m_axis_data_tdata
  .m_axis_data_tuser				(m_axis_data_tuser_ifft			),// output wire [15 : 0] m_axis_data_tuser
  .m_axis_data_tvalid				(m_axis_data_tvalid_ifft		),// output wire m_axis_data_tvalid
  .m_axis_data_tready				(1'b1							),// input wire m_axis_data_tready
  .m_axis_data_tlast				(m_axis_data_tlast				),// output wire m_axis_data_tlast
  
  .event_frame_started				(),// output wire event_frame_started
  .event_tlast_unexpected			(),// output wire event_tlast_unexpected
  .event_tlast_missing				(),// output wire event_tlast_missing
  .event_status_channel_halt		(),// output wire event_status_channel_halt
  .event_data_in_channel_halt		(),// output wire event_data_in_channel_halt
  .event_data_out_channel_halt		() // output wire event_data_out_channel_halt
);
	
	
	
	
	
	
endmodule
