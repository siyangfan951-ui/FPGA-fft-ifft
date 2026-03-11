`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/10/29 23:41:04
// Design Name: 
// Module Name: change_sin_amp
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


module change_sin_amp(
	input				clk				,
	input				rst_n			,
	
	input				flag_amp		,//幅度增加
	input				flag_amp_freq	,//频率增加
	
	output	reg	[3	:0]	cnt_amp_change	,//输出当前的幅度值是多少
	output	reg	[11	:0]	amp_sin_wave
    );
	
	
//parameter define
parameter		STEP_100HZ 	= 32'd8590		;//100hz
parameter		FWORD_30KHZ = 32'd2576980	;//30khz

//输出的sin data的值
wire[11	:0]		sin_wave_data		;

//mult deifne
wire[23	:0]		temp_2p0			;
wire[23	:0]		temp_1p9			;
wire[23	:0]		temp_1p8			;
wire[23	:0]		temp_1p7			;
wire[23	:0]		temp_1p6			;
wire[23	:0]		temp_1p5			;
wire[23	:0]		temp_1p4			;
wire[23	:0]		temp_1p3			;
wire[23	:0]		temp_1p2			;
wire[23	:0]		temp_1p1			;
wire[23	:0]		temp_1p0			;

//输出补偿的幅度值
wire[23	:0]		temp_0				;
wire[23	:0]		temp_1				;
wire[23	:0]		temp_2				;
wire[23	:0]		temp_3				;
wire[23	:0]		temp_4				;
wire[23	:0]		temp_5				;
wire[23	:0]		temp_6				;
wire[23	:0]		temp_7				;
wire[23	:0]		temp_8				;
wire[23	:0]		temp_9				;
wire[23	:0]		temp_10				;

//信号缩小 >> 8
reg	[11	:0]		test_signal_2p0		;
reg	[11	:0]		test_signal_1p9		;
reg	[11	:0]		test_signal_1p8		;
reg	[11	:0]		test_signal_1p7		;
reg	[11	:0]		test_signal_1p6		;
reg	[11	:0]		test_signal_1p5		;
reg	[11	:0]		test_signal_1p4		;
reg	[11	:0]		test_signal_1p3		;
reg	[11	:0]		test_signal_1p2		;
reg	[11	:0]		test_signal_1p1		;
reg	[11	:0]		test_signal_1p0		;




	
//reg dds define
reg	[31	:0]		FWORD_SIN			;
reg	[12	:0]		PWORD_SIN			;

//记录当前对应的频率值
reg	[4	:0]		cnt					;

//存储的增益的倍数
reg	[11	:0]		ampti[29:0]			;
	

//改变输出信号的频率
always @(posedge clk) begin
	if(!rst_n) begin
		FWORD_SIN	<=	32'd0		;
		PWORD_SIN	<= 	13'd0		;
		cnt 		<= 	4'd0		;
	end	
	else if(FWORD_SIN >= FWORD_30KHZ + STEP_100HZ) begin
		cnt			<= 	4'd0		;
		FWORD_SIN	<=	32'd0		;
	end
	else if(flag_amp_freq) begin
		cnt			<=	cnt + 1'b1	;
		FWORD_SIN	<=	FWORD_SIN + STEP_100HZ	;
	end
	else begin
		cnt			<=	cnt			;
		FWORD_SIN	<= 	FWORD_SIN	;
	end
end 

//改变输出的幅度值步进为0.1V
always @(posedge clk) begin
	if(!rst_n)
		cnt_amp_change 	<= 	4'd0			;
	else if(cnt_amp_change == 4'd11)
		cnt_amp_change 	<= 	4'd0			;
	else if(flag_amp)
		cnt_amp_change 	<= 	cnt_amp_change + 1'b1;
	else
		cnt_amp_change	<=	cnt_amp_change	;
end


//得到改变幅度后的波形
always @(*) begin
	if(cnt_amp_change == 4'd10) begin
		test_signal_2p0 = 	temp_10[19:8]	;
		amp_sin_wave 	= 	temp_2p0[23:12]	;
	end
	else if(cnt_amp_change == 4'd9) begin
		test_signal_1p9 = 	temp_9[19:8]	;
		amp_sin_wave 	= 	temp_1p9[23:12]	;
	end
	else if(cnt_amp_change == 4'd8) begin
		test_signal_1p8 = 	temp_8[19:8]	;
		amp_sin_wave 	= 	temp_1p8[23:12]	;
	end
	else if(cnt_amp_change == 4'd7) begin
		test_signal_1p7 = 	temp_7[19:8]	;
		amp_sin_wave 	= 	temp_1p7[23:12]	;
	end
	else if(cnt_amp_change == 4'd6) begin
		test_signal_1p6 = 	temp_6[19:8]	;
		amp_sin_wave 	= 	temp_1p6[23:12]	;
	end
	else if(cnt_amp_change == 4'd5) begin
		test_signal_1p5 = 	temp_5[19:8]	;
		amp_sin_wave 	= 	temp_1p5[23:12]	;
	end
	else if(cnt_amp_change == 4'd4) begin
		test_signal_1p4 = 	temp_4[19:8]	;
		amp_sin_wave	= 	temp_1p4[23:12]	;
	end
	else if(cnt_amp_change == 4'd3) begin
		test_signal_1p3 = 	temp_3[19:8]	;
		amp_sin_wave 	= 	temp_1p3[23:12]	;
	end
	else if(cnt_amp_change == 4'd2) begin
		test_signal_1p2 = 	temp_2[19:8]	;
		amp_sin_wave	= 	temp_1p2[23:12]	;
	end
	else if(cnt_amp_change == 4'd1) begin
		test_signal_1p1 = 	temp_1[19:8]	;
		amp_sin_wave 	= 	temp_1p1[23:12]	;
	end
	else if(cnt_amp_change == 4'd0) begin
		test_signal_1p0	=	temp_0[19:8]	;
		amp_sin_wave 	= 	temp_1p0[23:12]	;
	end
	else begin
		test_signal_2p0	=	test_signal_2p0	;
	    test_signal_1p9	=	test_signal_1p9	;
	    test_signal_1p8	=	test_signal_1p8	;
	    test_signal_1p7	=	test_signal_1p7	;
	    test_signal_1p6	=	test_signal_1p6	;  
	    test_signal_1p5	=	test_signal_1p5	;
	    test_signal_1p4	=	test_signal_1p4	;
	    test_signal_1p3	=	test_signal_1p3	;
	    test_signal_1p2	=	test_signal_1p2	;
	    test_signal_1p1	=	test_signal_1p1	;
	    test_signal_1p0	=	test_signal_1p0	;
		amp_sin_wave	=	amp_sin_wave	;
	end
end

	
//存储的增益的倍数的值
//是扩大了255倍将小数
always @(posedge clk) begin
	ampti[0]	<=	12'd52		;
	ampti[1]	<=	12'd54		;
	ampti[2]	<=	12'd57		;
	ampti[3]	<=	12'd61		;
	ampti[4]	<=	12'd67		;
	ampti[5]	<=	12'd72		;
	ampti[6]	<=	12'd79		;
	ampti[7]	<=	12'd86		;
	ampti[8]	<=	12'd93		;
	ampti[9]	<=	12'd101		;
	ampti[10]	<=	12'd109		;
	ampti[11]	<=	12'd117		;
	ampti[12]	<=	12'd126		;
	ampti[13]	<=	12'd135		;
	ampti[14]	<=	12'd144		;
	ampti[15]	<=	12'd154		;
	ampti[16]	<=	12'd164		;
	ampti[17]	<=	12'd174		;
	ampti[18]	<=	12'd184		;
	ampti[19]	<=	12'd194		;
	ampti[20]	<=	12'd205		;
	ampti[21]	<=	12'd216		;
	ampti[22]	<=	12'd228		;
	ampti[23]	<=	12'd240		;
	ampti[24]	<=	12'd252		;
	ampti[25]	<=	12'd264		;
	ampti[26]	<=	12'd276		;
	ampti[27]	<=	12'd290		;
	ampti[28]	<=	12'd303		;
	ampti[29]	<=	12'd317		;
end


//得到补偿后期望输出的幅度的值
mult_gen u_mlt_gen_2p0 (
  .CLK(clk				),  // input wire CLK
  .A( ampti[cnt - 1'b1] ),      // input wire [11 : 0] A
  .B(12'd1667			),      // input wire [11 : 0] B
  .P(temp_10			)      // output wire [23 : 0] P
);

mult_gen u_mlt_gen_1p9 (
  .CLK(clk				),  // input wire CLK
  .A( ampti[cnt - 1'b1] ),      // input wire [11 : 0] A
  .B(12'd1587			),      // input wire [11 : 0] B
  .P(temp_9				)      // output wire [23 : 0] P
);

mult_gen u_mlt_gen_1p8 (
  .CLK(clk				),  // input wire CLK
  .A( ampti[cnt - 1'b1] ),      // input wire [11 : 0] A
  .B(12'd1506			),      // input wire [11 : 0] B
  .P(temp_8				)      // output wire [23 : 0] P
);

mult_gen u_mlt_gen_1p7 (
  .CLK(clk				),  // input wire CLK
  .A( ampti[cnt - 1'b1] ),      // input wire [11 : 0] A
  .B(12'd1425			),      // input wire [11 : 0] B
  .P(temp_7				)      // output wire [23 : 0] P
);

mult_gen u_mlt_gen_1p6 (
  .CLK(clk				),  // input wire CLK
  .A( ampti[cnt - 1'b1] ),      // input wire [11 : 0] A
  .B(12'd1344			),      // input wire [11 : 0] B
  .P(temp_6				)      // output wire [23 : 0] P
);

mult_gen u_mlt_gen_1p5 (
  .CLK(clk				),  // input wire CLK
  .A( ampti[cnt - 1'b1] ),      // input wire [11 : 0] A
  .B(12'd1263			),      // input wire [11 : 0] B
  .P(temp_5				)      // output wire [23 : 0] P
);

mult_gen u_mlt_gen_1p4 (
  .CLK(clk				),  // input wire CLK
  .A( ampti[cnt - 1'b1] ),      // input wire [11 : 0] A
  .B(12'd1182			),      // input wire [11 : 0] B
  .P(temp_4				)      // output wire [23 : 0] P
);

mult_gen u_mlt_gen_1p3 (
  .CLK(clk				),  // input wire CLK
  .A( ampti[cnt - 1'b1] ),      // input wire [11 : 0] A
  .B(12'd1101			),      // input wire [11 : 0] B
  .P(temp_3				)      // output wire [23 : 0] P
);

mult_gen u_mlt_gen_1p2 (
  .CLK(clk				),  // input wire CLK
  .A( ampti[cnt - 1'b1] ),      // input wire [11 : 0] A
  .B(12'd1020			),      // input wire [11 : 0] B
  .P(temp_2				)      // output wire [23 : 0] P
);

mult_gen u_mlt_gen_1p1 (
  .CLK(clk				),  // input wire CLK
  .A( ampti[cnt - 1'b1] ),      // input wire [11 : 0] A
  .B(12'd939			),      // input wire [11 : 0] B
  .P(temp_1				)      // output wire [23 : 0] P
);

mult_gen u_mlt_gen_1p0 (
  .CLK(clk				),  // input wire CLK
  .A( ampti[cnt - 1'b1] ),      // input wire [11 : 0] A
  .B(12'd859			),      // input wire [11 : 0] B
  .P(temp_0				)      // output wire [23 : 0] P
);



//改变输出信号的幅度值
mult_sin u_mult_sin_2p0 (
  .CLK(clk),  // input wire CLK
  .A(test_signal_2p0),      // input wire [11: 0] A
  .B(sin_wave_data),      // input wire [11 : 0] B
  .P(temp_2p0)      // output wire [24 : 0] P
);

mult_sin u_mult_sin_1p9 (
  .CLK(clk),  // input wire CLK
  .A(test_signal_1p9),      // input wire [11: 0] A
  .B(sin_wave_data),      // input wire [11 : 0] B
  .P(temp_1p9)      // output wire [24 : 0] P
);

mult_sin u_mult_sin_1p8 (
  .CLK(clk),  // input wire CLK
  .A(test_signal_1p8),      // input wire [11: 0] A
  .B(sin_wave_data),      // input wire [11 : 0] B
  .P(temp_1p8)      // output wire [24 : 0] P
);

mult_sin u_mult_sin_1p7 (
  .CLK(clk),  // input wire CLK
  .A(test_signal_1p7),      // input wire [11: 0] A
  .B(sin_wave_data),      // input wire [11 : 0] B
  .P(temp_1p7)      // output wire [24 : 0] P
);

mult_sin u_mult_sin_1p6 (
  .CLK(clk),  // input wire CLK
  .A(test_signal_1p6),      // input wire [11: 0] A
  .B(sin_wave_data),      // input wire [11 : 0] B
  .P(temp_1p6)      // output wire [24 : 0] P
);

mult_sin u_mult_sin_1p5 (
  .CLK(clk),  // input wire CLK
  .A(test_signal_1p5),      // input wire [11: 0] A
  .B(sin_wave_data),      // input wire [11 : 0] B
  .P(temp_1p5)      // output wire [24 : 0] P
);

mult_sin u_mult_sin_1p4 (
  .CLK(clk),  // input wire CLK
  .A(test_signal_1p4),      // input wire [11: 0] A
  .B(sin_wave_data),      // input wire [11 : 0] B
  .P(temp_1p4)      // output wire [24 : 0] P
);

mult_sin u_mult_sin_1p3 (
  .CLK(clk),  // input wire CLK
  .A(test_signal_1p3),      // input wire [11: 0] A
  .B(sin_wave_data),      // input wire [11 : 0] B
  .P(temp_1p3)      // output wire [24 : 0] P
);

mult_sin u_mult_sin_1p2 (
  .CLK(clk),  // input wire CLK
  .A(test_signal_1p2),      // input wire [11: 0] A
  .B(sin_wave_data),      // input wire [11 : 0] B
  .P(temp_1p2)      // output wire [24 : 0] P
);

mult_sin u_mult_sin_1p1 (
  .CLK(clk),  // input wire CLK
  .A(test_signal_1p1),      // input wire [11: 0] A
  .B(sin_wave_data),      // input wire [11 : 0] B
  .P(temp_1p1)      // output wire [24 : 0] P
);

mult_sin u_mult_sin_1p0 (
  .CLK(clk),  // input wire CLK
  .A(test_signal_1p0),      // input wire [11: 0] A
  .B(sin_wave_data),      // input wire [11 : 0] B
  .P(temp_1p0)      // output wire [24 : 0] P
);


//输出的sin信号的值
dds_signal u_dds_signal(
	.clk				(clk			),//50mhz
	.rst_n				(rst_n			),
	.FWORD_SIN			(FWORD_SIN		),//频率控制字 控制输出信号的频率
	.PWORD_SIN			(PWORD_SIN		),//相位的偏移与 rom_addr有关系
	.sin_wave_data		(sin_wave_data	)	
    );	
	
	
endmodule
