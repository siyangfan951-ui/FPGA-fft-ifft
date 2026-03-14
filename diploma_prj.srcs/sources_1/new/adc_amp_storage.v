`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/11/02 11:40:27
// Design Name: 
// Module Name: adc_amp_storage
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


module adc_amp_storage(
	input					sys_clk			,
	input					rst_n			,
	
	//扫频模块得到的数据
	input					flag_key		,//按键按下信号
	input					flag_stop		,//扫频完成信号
	input		[31	:0]		cnt				,
	
	//fft得到的对应的频点
	input		[12	:0]		peak_index_max	,//用于知道这个信号频率
	input		[12	:0]		peak_index_sec	,
	input		[12	:0]		peak_index_thr	,
	input		[12	:0]		peak_index_fou	,
	input		[12	:0]		peak_index_fiv	,
	
	//采集到的adc的数据
	input		[11	:0]		s_adc_data		,
	
	//output 滤波器的类型
	output		[2	:0]		filter_type		,
	
	//output 对应的幅度的值
	output	reg	[11	:0]		amp_max			,
	output	reg	[11	:0]		amp_sec			,
	output	reg	[11	:0]		amp_thr			,
	output	reg	[11	:0]		amp_fou			,
	output	reg	[11	:0]		amp_fiv			
	
    );
	
	
//parameter define
//计算幅度的时间
//真实的时间
parameter	TIME_CALCULATE	=	32'd1400000	;//原来是32'd1400000 测试缩小100倍
parameter	TIME_WRITE		=	32'd1410000	;//原来是32'd1410000 测试缩小100倍
//测试使用的
// parameter	TIME_CALCULATE	=	32'd14000	;//原来是32'd1400000 测试缩小100倍
// parameter	TIME_WRITE		=	32'd14100	;//原来是32'd1410000 测试缩小100倍
	
wire[11	:0]			doutb			;//读出的数据
	
reg	[11	:0]			u_adc_data		;//无符号的adc data数据

reg	[11	:0]			max_data		;//最大的数据
reg	[11	:0]			min_data		;//最小的数据

reg [11:0] 			prev_adc_data	;// 用于检测变化
reg 				data_changed	;// 数据变化标志

reg	[11	:0]			u_max_min_data	;//求得的峰峰值

//ram signal define
reg					wea				;//写使能信号
reg					wea_dly			;//写使能信号延迟一拍
reg	[11	:0]			addra			;//写数据的地址
reg	[11	:0]			addrb			;//读数据的地址

//读出数据所用的信号
reg	[3	:0]			cnt_turn		;//用于计数 什么时候切换频点
reg	[3	:0]			cnt_turn_dly	;//延迟一拍 等地址改变后
reg	[3	:0]			cnt_turn_dly1	;//延迟第二拍 地址给到ram要晚一拍出数据 再控制进行赋值
reg	[3	:0]			cnt_turn_dly2	;//延迟第三拍


//有符号数据变为无符号数据
always @(posedge sys_clk) begin
	if(!rst_n)
		u_adc_data	<=	12'd0					;
	else
		u_adc_data	<=	s_adc_data + 12'd2048	;
end 

//检测ADC数据变化
always @(posedge sys_clk) begin
    if (!rst_n) begin
        prev_adc_data 	<= 	12'd0				;
        data_changed 	<= 	1'b0				;
    end else begin
        prev_adc_data 	<= 	u_adc_data		;
        data_changed 	<= 	(u_adc_data != prev_adc_data)	;
    end
end
	
//得到采集到的波形的最大值与最小值
always @(posedge sys_clk) begin
	if(!rst_n)
		max_data	<=	12'd0					;
	else if(!flag_key)//扫频未开始
		max_data	<=	12'd0					;//扫频结束进行复位
	else if(cnt == 32'd0) //新的频率点到来
		max_data	<=	u_adc_data			;//初始化为第一个频率点
	else if(data_changed && (u_adc_data > max_data))//数据发生了变化并且大于当前的最大值
		max_data	<=	u_adc_data			;
	else
		max_data	<=	max_data				;
end
	
	
always @(posedge sys_clk) begin
	if(!rst_n)
		min_data	<=	12'd4095				;
	else if(!flag_key)//扫频未开始
		min_data	<=	12'd4095				;//扫频结束进行复位
	else if(cnt == 32'd0)//新的频率点到来
		min_data	<=	u_adc_data			;//初始化为第一个频率点
	else if(data_changed && (u_adc_data < min_data))//数据发生了变化并且小于当前的最小值
		min_data	<=	u_adc_data			;
	else
		min_data	<=	min_data				;
end
	
	
//计算当前频率点的峰峰值
always @(posedge sys_clk) begin
	if(!rst_n) 
		u_max_min_data		<=	12'd0					;
	else if(!flag_key)
		u_max_min_data		<=	12'd0					;
	else if(cnt == TIME_CALCULATE) begin//提前计算峰峰值是多少
		if(max_data >= min_data)
			u_max_min_data	<=	max_data - min_data;//求得的峰峰值
		else//异常处理
			u_max_min_data	<=	12'd0				;
	end
	else
		u_max_min_data		<=	u_max_min_data		;
end
	

//判断什么时候写入数据是有效的
always @(posedge sys_clk) begin
	if(!rst_n)
		wea		<=	1'b0			;
	else if(!flag_key || flag_stop)//扫频结束之后 
		wea		<=	1'b0			;
	else if(flag_key)//扫频启动了
		if(cnt == TIME_WRITE)//等待计算峰峰值完成
			wea	<=	1'b1			;
		else
			wea	<=	1'b0			;
	else
		wea		<=	wea				;
end

//写入地址的改变 改变前先对wea信号线打一拍
always @(posedge sys_clk) begin
	if(!rst_n)
		wea_dly	<=	1'b0			;
	else
		wea_dly	<=	wea				;
end


always @(posedge sys_clk) begin
	if(!rst_n)
		addra	<=	12'd0			;
	else if(!flag_key)
		addra	<=	12'd0			;
	else if(wea_dly)//写数据有效信号 先写入再切换地址
		addra	<=	addra + 1'b1	;
	else
		addra	<=	addra			;
end

//利用cnt_turn来控制addrb的地址的改变
always @(posedge sys_clk) begin
	if(!rst_n)
		cnt_turn	<=	4'd0				;
	else if(flag_key)//当扫频没有结束的时候 
		cnt_turn	<=	4'd0				;
	else if(flag_stop) begin//扫频信号结束
		if(cnt_turn == 4'd4)//并且超过10的时候清零
			cnt_turn	<=	4'd0			;
		else 
			cnt_turn	<=	cnt_turn + 1'b1	;
	end
	else
		cnt_turn	<=	cnt_turn			;
end

//cnt_turn信号进行打拍
always @(posedge sys_clk) begin
	if(!rst_n) begin
		cnt_turn_dly	<=	4'd0			;
		cnt_turn_dly1	<=	4'd0			;
		cnt_turn_dly2	<=	4'd0			;
	end
	else begin
		cnt_turn_dly	<=	cnt_turn		;
		cnt_turn_dly1	<=	cnt_turn_dly	;
		cnt_turn_dly2	<=	cnt_turn_dly1	;
	end
end

//读出对应频点的数据
always @(posedge sys_clk) begin
	if(!rst_n) 
		addrb	<=	12'd0							;
	else if(flag_key)
		addrb	<=	12'd0							;
	else if(flag_stop)	begin
		case(cnt_turn) 
			3'd0 : begin
				addrb	<=	peak_index_max[11:0]	;
			end
			3'd1 : begin
				addrb	<=	peak_index_sec[11:0]	;
			end
			3'd2 : begin
				addrb	<=	peak_index_thr[11:0]	;
			end
			3'd3 : begin
				addrb	<=	peak_index_fou[11:0]	;
			end
			3'd4 : begin
				addrb	<=	peak_index_fiv[11:0]	;
			end
		default : ;
		endcase
	end
	else
		addrb	<=	addrb							;
end

//将读出的结果进行赋值
always @(posedge sys_clk) begin
	if(!rst_n) begin
		amp_max	<=	12'd0			;
		amp_sec	<=	12'd0			;
		amp_thr	<=	12'd0			;
		amp_fou	<=	12'd0			;
		amp_fiv	<=	12'd0			;
	end
	else if(flag_stop) begin
		case(cnt_turn_dly2)
			3'd0 : begin
				amp_max	<=	doutb	;
			end
			3'd1 : begin
				amp_sec	<=	doutb	;
			end
			3'd2 : begin
				amp_thr	<=	doutb	;
			end
			3'd3 : begin
				amp_fou	<=	doutb	;
			end
			3'd4 : begin
				amp_fiv	<=	doutb	;
			end
		default	: ;
		endcase
	end
	else begin
		amp_max	<=	amp_max			;
		amp_sec	<=	amp_sec			;	
		amp_thr	<=	amp_thr			;	
		amp_fou	<=	amp_fou			;	
		amp_fiv	<=	amp_fiv			;	
	end
end


/////////////////////////////////////////////////
// test 是否写入了数据
// always @(posedge sys_clk) begin
	// if(!rst_n)
		// addrb	<=	12'd0			;
	// else if(!flag_key)
		// addrb	<=	12'd0			;
	// else if(cnt == 32'd1420000)
		// addrb	<=	addrb + 1'b1	;
	// else
		// addrb	<= addrb 			;
// end

////////////////////////////////////////////////
	
//将频点对应的幅度值存入ram中
ram_amp u_ram_amp (
	.clka				(sys_clk			),// input wire clka
	.wea				(wea				),// input wire [0 : 0] wea
	.addra				(addra				),// input wire [11 : 0] addra
	.dina				(u_max_min_data		),// input wire [11 : 0] dina
	.clkb				(sys_clk			),// input wire clkb
	.addrb				(addrb				),// input wire [11 : 0] addrb
	.doutb				(doutb				) // output wire [11 : 0] doutb
);

//滤波器识别模块
// filter_type_recognizer u_filter_type_recognizer(
	// .sys_clk			(sys_clk			),
	// .rst_n				(rst_n				),
	// .flag_stop			(flag_stop			),//扫频结束信号
	// .wea_amp			(wea				),
	// .addra_amp			(addra				),
	// .amp_data			(u_max_min_data		),
	// .filter_type    	(filter_type    	) // 000:未知,001:低通,010:高通,011:带通,100:带阻					
    // );
	
	
	
//滤波器识别 pro
filter_type_recognizer_pro u_filter_type_recognizer_pro(
	.sys_clk			(sys_clk			),
	.rst_n				(rst_n				),
	.flag_stop			(flag_stop			),//扫频结束信号
	.wea_amp			(wea				),
	.addra_amp			(addra				),
	.amp_data			(u_max_min_data		),
	.filter_type    	(filter_type    	) // 000:未知,001:低通,010:高通,011:带通,100:带阻					
    );
	
	
////////////////////test data////////////////////////////
// wire[11	:0]			test_data1;
// wire[11	:0]			test_data2;
// wire[11	:0]			test_data3;
// wire[11	:0]			test_data4;
// wire[11	:0]			test_data5;





// ram_amp u_test_ram_amp1 (
  // .clka				(sys_clk				),// input wire clka
  // .wea				(wea				),// input wire [0 : 0] wea
  // .addra			(addra				),// input wire [11 : 0] addra
  // .dina				(u_max_min_data		),// input wire [11 : 0] dina
  // .clkb				(sys_clk				),// input wire clkb
  // .addrb			(12'd10				),// input wire [11 : 0] addrb
  // .doutb			(test_data1				) // output wire [11 : 0] doutb
// );


// ram_amp u_test_ram_amp2 (
  // .clka				(sys_clk				),// input wire clka
  // .wea				(wea				),// input wire [0 : 0] wea
  // .addra			(addra				),// input wire [11 : 0] addra
  // .dina				(u_max_min_data		),// input wire [11 : 0] dina
  // .clkb				(sys_clk				),// input wire clkb
  // .addrb			(12'd30				),// input wire [11 : 0] addrb
  // .doutb			(test_data2				) // output wire [11 : 0] doutb
// );


// ram_amp u_test_ram_amp3 (
  // .clka				(sys_clk				),// input wire clka
  // .wea				(wea				),// input wire [0 : 0] wea
  // .addra			(addra				),// input wire [11 : 0] addra
  // .dina				(u_max_min_data		),// input wire [11 : 0] dina
  // .clkb				(sys_clk				),// input wire clkb
  // .addrb			(12'd50				),// input wire [11 : 0] addrb
  // .doutb			(test_data3				) // output wire [11 : 0] doutb
// );


// ram_amp u_test_ram_amp4 (
  // .clka				(sys_clk				),// input wire clka
  // .wea				(wea				),// input wire [0 : 0] wea
  // .addra			(addra				),// input wire [11 : 0] addra
  // .dina				(u_max_min_data		),// input wire [11 : 0] dina
  // .clkb				(sys_clk				),// input wire clkb
  // .addrb			(12'd70				),// input wire [11 : 0] addrb
  // .doutb			(test_data4				) // output wire [11 : 0] doutb
// );

// ram_amp u_test_ram_amp5 (
  // .clka				(sys_clk				),// input wire clka
  // .wea				(wea				),// input wire [0 : 0] wea
  // .addra			(addra				),// input wire [11 : 0] addra
  // .dina				(u_max_min_data		),// input wire [11 : 0] dina
  // .clkb				(sys_clk				),// input wire clkb
  // .addrb			(12'd90				),// input wire [11 : 0] addrb
  // .doutb			(test_data5				) // output wire [11 : 0] doutb
// );


/////////////////////////////////////////////////////////
	



	

	
	
endmodule
