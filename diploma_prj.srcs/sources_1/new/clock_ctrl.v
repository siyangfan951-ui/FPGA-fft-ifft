`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/10/29 22:45:08
// Design Name: 
// Module Name: clock_ctrl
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


module clock_ctrl(
	input					sys_clk			,
	input					rst_n			,
	
	//输入的扫频信号什么时候开始什么时候结束的信号
	input					flag_key		,//扫频信号开始信号
	input					flag_stop		,//扫频信号结束信号
	
	//信号输出是否稳定
	output					locked_adc		,
	output					locked_dac		,
	
	//输出的信号频率
	output					adc_clk			,//8.192Mhz 和0.8192Mhz
	output					dac_clk			 //8.192Mhz 和0.8192Mhz
    );
	

wire		r_dac_clk		;//寄存当前的dac信号
wire		r_adc_clk		;//寄存当前的adc信号

wire		r_dac_clk_div	;//除以10倍 频率为1.6384Mhz
wire		r_adc_clk_div	;//除以10倍 频率为1.6384Mhz

wire		bufg_dac_clk_div;//bufg全局时钟
wire		bufg_adc_clk_div;//bufg全局时钟


wire		clk_out_50m		;
wire		clk_out_100m	;

reg			clk_choose		;//clk信号输出判断

//对信号进行打两拍处理 跨时钟域
reg			dac_clk_dly		;
reg			dac_clk_dly1	;
reg			adc_clk_dly		;
reg			adc_clk_dly1	;

reg			dac_clk_div_dly	;
reg			dac_clk_div_dly1;
reg			adc_clk_div_dly	;
reg			adc_clk_div_dly1;

wire		locked			;




always @(posedge sys_clk) begin
	if(!rst_n)
		clk_choose	<=	1'b0		;
	else if(flag_key)	//扫频信号开始
		clk_choose	<=	1'b0		;
	else if(flag_stop)	//扫频信号结束
		clk_choose	<=	1'b1		;
	else
		clk_choose	<=	clk_choose	;
end

//打两拍
// always @(posedge sys_clk) begin
	// if(!rst_n) begin
		// dac_clk_dly		<=	1'b0				;
		// dac_clk_dly1	<=	1'b0				;
	// end
	// else begin
		// dac_clk_dly		<=	r_dac_clk			;
		// dac_clk_dly1	<=	dac_clk_dly			;
	// end
// end

// always @(posedge sys_clk) begin
	// if(!rst_n) begin
		// adc_clk_dly		<=	1'b0				;
		// adc_clk_dly1	<=	1'b0				;
	// end
	// else begin
		// adc_clk_dly		<=	r_adc_clk			;
		// adc_clk_dly1	<=	adc_clk_dly			;
	// end
// end

// always @(posedge sys_clk) begin
	// if(!rst_n) begin
		// dac_clk_div_dly		<=	1'b0			;
		// dac_clk_div_dly1	<=	1'b0			;
	// end
	// else begin
		// dac_clk_div_dly		<=	r_dac_clk_div	;
		// dac_clk_div_dly1	<=	dac_clk_div_dly	;
	// end
// end

// always @(posedge sys_clk) begin
	// if(!rst_n) begin
		// adc_clk_div_dly		<=	1'b0			;
		// adc_clk_div_dly1	<=	1'b0			;
	// end
	// else begin
		// adc_clk_div_dly		<=	r_adc_clk_div	;
		// adc_clk_div_dly1	<=	adc_clk_div_dly	;
	// end
// end


//dac clk输出的判断 与输出adc sys_clk
// always @(posedge sys_clk) begin
	// if(!rst_n) begin
		// dac_clk		<=	1'b0			;
		// adc_clk		<=	1'b0			;
	// end
	// else begin	
		// if(clk_choose) begin//扫频结束信号
			// dac_clk	<=	dac_clk_div_dly1;
			// adc_clk	<=	adc_clk_div_dly1;
		// end
		// else if(!clk_choose) begin//扫频开始信号
			// dac_clk	<=	clk_out_50m		;
			// adc_clk	<=	clk_out_50m		;
		// end
		// else begin
			// dac_clk	<=	clk_out_50m		;
			// adc_clk	<=	clk_out_50m		;
		// end
	// end
// end 

assign dac_clk = dac_clk_inst	;
assign adc_clk = adc_clk_inst	;

wire	dac_clk_inst	;
wire	adc_clk_inst	;

   BUFG BUFG_inst_dac (
      .O(bufg_dac_clk_div), // 1-bit output: Clock output
      .I(r_dac_clk_div)  // 1-bit input: Clock input
   );
   
   BUFG BUFG_inst_adc (
      .O(bufg_adc_clk_div), // 1-bit output: Clock output
      .I(r_adc_clk_div)  // 1-bit input: Clock input
   );

   BUFGMUX #(
      .CLK_SEL_TYPE("SYNC")  // ASYNC, SYNC
   )
   BUFGMUX_inst_dac (
      .O(dac_clk_inst),   // 1-bit output: Clock output
      .I0(clk_out_100m), // 1-bit input: Clock input (S=0)
      .I1(bufg_dac_clk_div), // 1-bit input: Clock input (S=1)
      .S(clk_choose)    // 1-bit input: Clock select
   );
   
   BUFGMUX #(
      .CLK_SEL_TYPE("SYNC")  // ASYNC, SYNC
   )
   BUFGMUX_inst_adc (
      .O(adc_clk_inst),   // 1-bit output: Clock output
      .I0(clk_out_50m), // 1-bit input: Clock input (S=0)
      .I1(bufg_adc_clk_div), // 1-bit input: Clock input (S=1)
      .S(clk_choose)    // 1-bit input: Clock select
   );

//频率缩小十倍
clk_div_10 u_clk_div_10_dac(//0.8192Mhz
	.sys_clk		(r_dac_clk		),
	.rst_n			(rst_n			),
	.clk_out		(r_dac_clk_div	)	
    );

clk_div_10 u_clk_div_10_adc(//0.8192Mhz
	.sys_clk		(r_adc_clk		),
	.rst_n			(rst_n			),
	.clk_out		(r_adc_clk_div	)	
    );
	
	
  clk_50m u_clk_50m
   (
    // Clock out ports
    .clk_out1(clk_out_100m),     // output clk_out1
    .clk_out2(clk_out_50m),     // output clk_out2
    // Status and control signals
    .reset(!rst_n), // input reset
    .locked(locked),       // output locked
   // Clock in ports
    .clk_in1(sys_clk));      // input clk_in1
	
  clk_dac u_clk_dac//8.192Mhz
   (
    // Clock out ports
    .clk_out1(r_dac_clk),     // output clk_out1
    // Status and control signals
    .reset(!rst_n), // input reset
    .locked(locked_dac),       // output locked
   // Clock in ports
    .clk_in1(sys_clk));      // input clk_in1
	
  clk_adc u_clk_adc//8.192Mhz
   (
    // Clock out ports
    .clk_out1(r_adc_clk),     // output clk_out1
    // Status and control signals
    .reset(!rst_n), // input reset
    .locked(locked_adc),       // output locked
   // Clock in ports
    .clk_in1(sys_clk));      // input clk_in1
	
	
	
endmodule
