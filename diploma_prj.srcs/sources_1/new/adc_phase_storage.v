`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/11/02 18:59:49
// Design Name: 
// Module Name: adc_phase_storage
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


module adc_phase_storage(					 //使用fft的方式来获得对应的相位值
	input					sys_clk			,	
	input					adc_clk			,//adc_clk adc采样的时钟信号
	input					rst_n			,

	input			[31	:0]	cnt				,//扫频持续的时间 和所切换的扫频信号
	input					flag_key		,//扫频开始信号
	input					flag_stop		,//扫频结束信号
	input			[11	:0]	sin_wave_sweep	,//输入的扫频信号  
	input			[11	:0]	s_adc_data		,//adc采集的信号 有符号
	input			[31	:0]	FWORD_SIN		,//当前对应的扫频信号的频率
	
	//fft得到的对应的频点
	input			[12	:0]	peak_index_max	,//用于知道信号的频率
	input			[12	:0]	peak_index_sec	,
	input			[12	:0]	peak_index_thr	,
	input			[12	:0]	peak_index_fou	,
	input			[12	:0]	peak_index_fiv	,
	        
	
	output	reg		[11	:0]	phase_max		,
	output	reg		[11	:0]	phase_sec		,
	output	reg		[11	:0]	phase_thr		,
	output	reg		[11	:0]	phase_fou		,
	output	reg		[11	:0]	phase_fiv
	
    );
	
	
	
//fifo signal define
//缓存adc信号的定义 
reg				wr_en_adc					;
reg				rd_en_adc					;
wire			full_adc					;
wire			almost_full_adc				;
wire			empty_adc					;
wire			almost_empty_adc			;
wire[12	:0]		rd_data_count_adc			;
wire[12	:0]		wr_data_count_adc			;
wire[11	:0]		fifo_adc_data				;

//缓存dac信号的定义
reg				wr_en_dac					;
reg				rd_en_dac					;
wire			full_dac					;
wire			almost_full_dac				;
wire			empty_dac					;
wire			almost_empty_dac			;
wire[12	:0]		rd_data_count_dac			;
wire[12	:0]		wr_data_count_dac			;
wire[11	:0]		fifo_dac_data				;

//汉宁窗信号定义
//adc signal
wire			window_valid_adc			;//加窗有效信号
wire[11	:0]		s_windows_data_adc			;//加窗后的数据

//dac signal
wire			window_valid_dac			;//加窗有效信号
wire[11	:0]		s_windows_data_dac			;//加窗后的数据


//fft signal define
//fft dac define
reg				s_axis_data_tvalid_dac		;
reg				s_axis_data_tlast_dac		;
reg	[13	:0]		cnt_dac						;
reg	[24	:0]		fft_data_sum_dac			;//fft的平方和
reg	[12	:0]		fft_index_dac				;//dac的索引值
reg				traversal_flag_dac			;//dac遍历信号
reg	[12	:0]		max_index_dac				;//找到最大的索引
reg	[24	:0]		max_mag_dac					;//找到最大的索引对应的值
reg	[23	:0]		max_im_re_dac				;//找到最大的值所对应的实部与虚部
reg	[23	:0]		peak_im_re_dac				;//寄存稳定的时候的实部与虚部的值
reg				mid_point_stored_dac		;//确保在一个频率只保存一次数据
wire			m_axis_dout_tvalid_dac		;//相位计算完成信号
wire[15	:0]		m_axis_dout_tdata_dac		;//相位计算结果
reg	signed	[11	:0]		phase_dac			;//dac的相位值
wire[11	:0]		cordic_im_re_adc_im			;//修改后的虚部的值
wire[11	:0]		cordic_im_re_adc_re			;//修改后的实部的值
wire			s_axis_config_tready_dac	;
wire			s_axis_data_tready_dac		;
wire[31	:0]		m_axis_data_tdata_dac		;
wire[23	:0]		m_axis_data_tuser_dac		;
wire			m_axis_data_tvalid_dac		;
wire			m_axis_data_tlast_dac		;
wire[11	:0]		fft_data_dac_re				;//dac实部的数据
wire[11	:0]		fft_data_dac_im				;//dac虚部的数据
reg	[11	:0]		fft_data_dac_re_dly			;//dac实部延迟第一拍信号
reg	[11	:0]		fft_data_dac_re_dly1		;//dac实部延迟第二拍信号
reg	[11	:0]		fft_data_dac_im_dly			;//dac虚部延迟第一拍信号
reg	[11	:0]		fft_data_dac_im_dly1		;//dac虚部延迟第二拍信号
wire[23	:0]		fft_data_dac_re_square		;//dac实部的平方
wire[23	:0]		fft_data_dac_im_square		;//dac虚部的平方	



//fft adc define
reg				s_axis_data_tvalid_adc		;
reg				s_axis_data_tlast_adc		;
reg	[13	:0]		cnt_adc						;
reg	[24	:0]		fft_data_sum_adc			;//fft的平方和
reg	[12	:0]		fft_index_adc				;//adc的索引值
reg				traversal_flag_adc			;//遍历adc信号
reg	[12	:0]		max_index_adc				;//找到adc对应最大的索引
reg	[24	:0]		max_mag_adc					;//找到adc对应最大的索引的对应的值
reg	[23	:0]		max_im_re_adc				;//找到dac对应最大值的实部与虚部
reg	[23	:0]		peak_im_re_adc				;//寄存稳定的时候的实部与虚部的值
reg				mid_point_stored_adc		;//确保在一个频率只保存一次数据
wire			m_axis_dout_tvalid_adc		;//相位计算完成信号
wire[15	:0]		m_axis_dout_tdata_adc		;//相位计算结果
reg	signed	[11	:0]		phase_adc			;//adc的相位值
wire[11	:0]		cordic_im_re_dac_im			;//修改后的虚部的值
wire[11	:0]		cordic_im_re_dac_re			;//修改后的实部的值
wire			s_axis_config_tready_adc	;
wire			s_axis_data_tready_adc		;
wire[31	:0]		m_axis_data_tdata_adc		;
wire[23	:0]		m_axis_data_tuser_adc		;
wire			m_axis_data_tvalid_adc		;
wire			m_axis_data_tlast_adc		;
wire[11	:0]		fft_data_adc_re				;//adc实部的数据
wire[11	:0]		fft_data_adc_im				;//adc虚部的数据
reg	[11	:0]		fft_data_adc_re_dly			;//adc实部延迟第一拍信号
reg	[11	:0]		fft_data_adc_re_dly1		;//adc实部延迟第二拍信号
reg	[11	:0]		fft_data_adc_im_dly			;//adc虚部延迟第一拍信号
reg	[11	:0]		fft_data_adc_im_dly1		;//adc虚部延迟第二拍信号
wire[23	:0]		fft_data_adc_re_square		;//adc实部的平方
wire[23	:0]		fft_data_adc_im_square		;//adc虚部的平方		

//计算得到相位差
reg	signed  [11	:0]		phase_diff_temp		;
reg				phase_valid					;//相位计算完成信号
reg	signed  [11	:0]		phase_diff_out		;//相位差修正后的结果

//ram signal define
reg	[11	:0]		addra						;//写入ram的地址
reg	[11	:0]		addrb						;//读取ram的地址
reg				wea							;//写入数据的有效信号  
reg				wea_dly						;//写入数据有效信号打一拍
wire[11	:0]		doutb_phase_diff			;//从ram中取出的相位差

//读出数据所用的信号
reg	[3	:0]		cnt_turn					;//用于计数 什么时候切换频点
reg	[3	:0]     cnt_turn_dly				;//延迟一拍 等地址改变后
reg	[3	:0]     cnt_turn_dly1				;//延迟第二拍 地址给到ram要晚一拍出数据 再控制进行赋值
reg	[3	:0]     cnt_turn_dly2				;//延迟第三拍

	
/////////////////////////////fifo 缓存数据///////////////////////////////////////
//缓存adc采集到的信号数据
always @(posedge sys_clk) begin
	if(!rst_n)
		wr_en_adc 	<= 	1'b0	;
	else if(almost_full_adc)
		wr_en_adc 	<= 	1'b0	;
	else if(flag_key && window_valid_adc)//当扫频信号产生进行写入数据 加窗有效信号
		wr_en_adc 	<= 	1'b1	;
	else 
		wr_en_adc	<=	1'b0	;
end
   
fifo_phase u_fifo_phase_adc_data (
  .wr_clk				(adc_clk			), // input wire wr_clk
  .rd_clk				(sys_clk			), // input wire rd_clk
  .din					(s_windows_data_adc	), // input wire [11 : 0] din
  .wr_en				(wr_en_adc			), // input wire wr_en
  .rd_en				(rd_en_adc			), // input wire rd_en
  .dout					(fifo_adc_data		), // output wire [11 : 0] dout
  .full					(full_adc			), // output wire full
  .almost_full			(almost_full_adc	), // output wire almost_full
  .empty				(empty_adc			), // output wire empty
  .almost_empty			(almost_empty_adc	), // output wire almost_empty
  .rd_data_count		(rd_data_count_adc	), // output wire [12 : 0] rd_data_count
  .wr_data_count		(wr_data_count_adc	)  // output wire [12 : 0] wr_data_count
);


//缓存dac采集到的信号数据
always @(posedge sys_clk) begin
	if(!rst_n)
		wr_en_dac	<=	1'b0	;
	else if(almost_full_dac)
		wr_en_dac	<=	1'b0	;
	else if(flag_key && window_valid_dac)//当扫频信号产生进行写入数据 加窗有效信号
		wr_en_dac	<=	1'b1	;
	else
		wr_en_dac	<=	1'b0	;
end

fifo_phase u_fifo_phase_dac_data (
  .wr_clk				(adc_clk			), // input wire wr_clk
  .rd_clk				(sys_clk			), // input wire rd_clk
  .din					(s_windows_data_dac ), // input wire [11 : 0] din
  .wr_en				(wr_en_dac			), // input wire wr_en
  .rd_en				(rd_en_dac			), // input wire rd_en
  .dout					(fifo_dac_data		), // output wire [11 : 0] dout
  .full					(full_dac			), // output wire full
  .almost_full			(almost_full_dac	), // output wire almost_full
  .empty				(empty_dac			), // output wire empty
  .almost_empty			(almost_empty_dac	), // output wire almost_empty
  .rd_data_count		(rd_data_count_dac	), // output wire [12 : 0] rd_data_count
  .wr_data_count		(wr_data_count_dac	)  // output wire [12 : 0] wr_data_count
);
    
//////////////////////////////////////////////////////////////////////////
	
	
	
/////////////////////////////fft 计算数据///////////////////////////////////////
assign	{fft_data_adc_im,fft_data_adc_re}	=	{m_axis_data_tdata_adc[27:16],m_axis_data_tdata_adc[11:0]}	;	
assign	{fft_data_dac_im,fft_data_dac_re}	=	{m_axis_data_tdata_dac[27:16],m_axis_data_tdata_dac[11:0]}	;


//将Q1.11修改为Q2.10 实现算术右移
assign	cordic_im_re_adc_im	=	{max_im_re_adc[23],max_im_re_adc[23:13]}	;
assign	cordic_im_re_adc_re	=	{max_im_re_adc[11],max_im_re_adc[11:1]}		;
assign	cordic_im_re_dac_im	=	{max_im_re_dac[23],max_im_re_dac[23:13]}	;
assign	cordic_im_re_dac_re	=	{max_im_re_dac[11],max_im_re_dac[11:1]}		;

//计算fft的平方和与索引值
always @(posedge sys_clk) begin
	if(!rst_n)	begin
		fft_index_adc		<=	13'd0				;
		fft_index_dac		<=	13'd0				;
		fft_data_sum_adc	<=	25'd0				;
		fft_data_sum_dac	<=	25'd0				;
	end
	else begin
		fft_index_adc		<=	m_axis_data_tuser_adc[12:0]						;
		fft_index_dac		<=	m_axis_data_tuser_dac[12:0]						;
		fft_data_sum_adc	<=	fft_data_adc_im_square + fft_data_adc_re_square	;
		fft_data_sum_dac	<=	fft_data_dac_im_square + fft_data_dac_re_square	;
	end
end

//找到fft的谱线
//开始遍历的信号判断
always @(posedge sys_clk) begin
	if(!rst_n)	begin
		traversal_flag_adc	<=	1'b0	;
		traversal_flag_dac	<=	1'b0	;
	end
	else if((fft_index_adc == 13'd0) && (fft_index_dac == 13'd0)) begin
		traversal_flag_adc	<=	1'b1	;
		traversal_flag_dac	<=	1'b1	;
	end
	else if((fft_index_adc == 13'd4095) && (fft_index_dac == 13'd4095)) begin
		traversal_flag_adc	<=	1'b0	;
		traversal_flag_dac	<=	1'b0	;
	end
	else begin
		traversal_flag_adc	<=	traversal_flag_adc	;
		traversal_flag_dac	<=	traversal_flag_dac	;	
	end
end

//因为是单频信号只要找到一个谱线就可以了
//寻找adc对应的谱线
always @(posedge sys_clk) begin
	if(!rst_n || !traversal_flag_adc) begin
		max_index_adc	<=	13'd0					;
		max_mag_adc		<=	25'd0					;
	end
	else if(traversal_flag_adc && fft_index_adc <= 13'd4095) begin
		if(fft_data_sum_adc > max_mag_adc) begin
			max_mag_adc		<=	fft_data_sum_adc	;
			max_index_adc	<=	fft_index_adc		;
		end
		else begin
			max_mag_adc		<=	max_mag_adc			;
			max_index_adc	<=	max_index_adc		;
		end
	end
	else begin
		max_mag_adc			<=	max_mag_adc			;
		max_index_adc		<=	max_index_adc		;
	end	
end

//寻找dac对应的谱线
always @(posedge sys_clk) begin
	if(!rst_n || !traversal_flag_dac) begin
		max_index_dac		<=	13'd0				;
		max_mag_dac			<=	25'd0				;
	end
	else if(traversal_flag_dac && fft_index_dac <= 13'd4095) begin
		if(fft_data_sum_dac > max_mag_dac) begin
			max_mag_dac		<=	fft_data_sum_dac	;
			max_index_dac	<=	fft_index_dac		;
		end
		else begin
			max_mag_dac		<=	max_mag_dac			;
			max_index_dac	<=	max_index_dac		;
		end
	end
	else begin
		max_mag_dac			<=	max_mag_dac			;
		max_index_dac		<=	max_index_dac		;
	end
end

//信号打拍 进行同步信号
//adc信号进行同步
always @(posedge sys_clk) begin
	if(!rst_n) begin
		fft_data_adc_re_dly		<=	12'd0				;
		fft_data_adc_re_dly1	<=	12'd0				;
		fft_data_adc_im_dly		<=	12'd0				;
		fft_data_adc_im_dly1	<=	12'd0				;
	end
	else begin 
		fft_data_adc_re_dly		<=	fft_data_adc_re		;
		fft_data_adc_re_dly1	<=	fft_data_adc_re_dly	;
	
		fft_data_adc_im_dly		<=	fft_data_adc_im		;
		fft_data_adc_im_dly1	<=	fft_data_adc_im_dly	;
	end
end

//dac信号进行同步
always @(posedge sys_clk) begin
	if(!rst_n) begin
		fft_data_dac_re_dly		<=	12'd0				;
		fft_data_dac_re_dly1	<=	12'd0				;
		fft_data_dac_im_dly		<=	12'd0				;
		fft_data_dac_im_dly1	<=	12'd0				;
	end
	else begin
		fft_data_dac_re_dly		<=	fft_data_dac_re		;
		fft_data_dac_re_dly1	<=	fft_data_dac_re_dly	;
		
		fft_data_dac_im_dly		<=	fft_data_dac_im		;
		fft_data_dac_im_dly1	<=	fft_data_dac_im_dly	;
	end
end


//求取adc对应谱线的实部与虚部的值
always @(posedge sys_clk) begin
	if(!rst_n || !traversal_flag_adc)
		max_im_re_adc		<=	24'd0					;
	else if(traversal_flag_adc && fft_index_adc <= 13'd4095) begin
		if(fft_data_sum_adc > max_mag_adc)
			max_im_re_adc	<=	{fft_data_adc_im_dly1,fft_data_adc_re_dly1}	;
		else
			max_im_re_adc	<=	max_im_re_adc			;
	end	
	else
		max_im_re_adc		<=	max_im_re_adc			;
end

//求取dac对应谱线的实部与虚部的值
always @(posedge sys_clk) begin
	if(!rst_n || !traversal_flag_dac)
		max_im_re_dac		<=	24'd0					;
	else if(traversal_flag_dac && fft_index_dac <= 13'd4095) begin
		if(fft_data_sum_dac > max_mag_dac)
			max_im_re_dac	<=	{fft_data_dac_im_dly1,fft_data_dac_re_dly1}	;
		else
			max_im_re_dac	<=	max_im_re_dac			;
	end
	else
		max_im_re_dac		<=	max_im_re_dac			;
end

//等到数据稳定的时候寄存实部与虚部的值用与计算相位值 
//寄存adc的实部与虚部
always @(posedge sys_clk) begin
	if(!rst_n) begin
		peak_im_re_adc			<=	24'd0			;
		mid_point_stored_adc	<=	1'b0			;
	end
	else if(/*!mid_point_stored_adc && */traversal_flag_adc && fft_index_adc == 13'd4095 && 32'd200088 < cnt) begin//将信号约束稳定的fft计算结果
		peak_im_re_adc			<=	{cordic_im_re_adc_im,cordic_im_re_adc_re}	;//满足cordic数据输入格式
		mid_point_stored_adc	<=	1'b1			;
	end
	else if(cnt == 32'd0)
		mid_point_stored_adc	<=	1'b0			;
end

//寄存dac的实部与虚部
always @(posedge sys_clk) begin
	if(!rst_n) begin
		peak_im_re_dac			<=	24'd0			;
		mid_point_stored_dac	<=	1'b0			;
	end
	else if(/*!mid_point_stored_dac && */traversal_flag_dac && fft_index_dac == 13'd4095 && 32'd200088 < cnt) begin//将信号约束稳定的fft计算结果
		peak_im_re_dac			<=	{cordic_im_re_dac_im,cordic_im_re_dac_re}	;//满足cordic数据输入格式
		mid_point_stored_dac	<=	1'b1			;
	end
	else if(cnt == 32'd0)
		mid_point_stored_dac	<=	1'b0			;
end

//计算adc采集的信号相位与扫频信号产生的相位
//得到两个信号之间的相位差
always @(posedge sys_clk) begin
	if(!rst_n) begin 
		phase_adc	<=	12'd0						;
		phase_dac	<=	12'd0						;
		phase_valid	<=	1'b0						;
	end 
	else if(m_axis_dout_tvalid_adc && m_axis_dout_tvalid_dac) begin
		phase_adc	<=	m_axis_dout_tdata_adc[11:0]	;
		phase_dac	<=	m_axis_dout_tdata_dac[11:0]	;
		phase_valid	<=	1'b1						;
	end
	else begin
		phase_adc	<=	phase_adc					;
		phase_dac	<=	phase_dac					;
		phase_valid	<=	1'b0						;
	end
end

//采集到的adc的相位 减去dac输出信号的相位
always @(posedge sys_clk) begin
	if(!rst_n)
		phase_diff_temp	<=	12'd0					;
	else if(phase_valid)
		phase_diff_temp	<=	phase_adc - phase_dac	;
	else
		phase_diff_temp	<=	phase_diff_temp			;
end

//不用进行相位折叠 选择了coarse rotation输出为-π到π
always @(posedge sys_clk) begin  
	if(!rst_n) 
		phase_diff_out			<=	12'd0									;
	else if(cnt == 32'd800000)
		phase_diff_out			<=	phase_diff_temp							;
	else
		phase_diff_out			<=	phase_diff_out							;
end

//将数据存入ram中
//判断什么时候写入数据是有效的
always @(posedge sys_clk) begin
	if(!rst_n)
		wea		<=	1'b0			;
	else if(!flag_key || flag_stop)//没有进行扫频信号 扫频结束
		wea		<=	1'b0			;
	else if(flag_key ) begin//扫频启动后
		if(cnt == 32'd1410000)//与amp写入数据相同
			wea		<=	1'b1		;
		else
			wea		<=	1'b0		;
	end
	else
		wea		<=	wea				;
end

//进行写入数据 改变地址之前先对wea信号打一拍 确保写入数据没有问题
always @(posedge sys_clk) begin
	if(!rst_n)
		wea_dly	<=	1'd0			;
	else
		wea_dly	<=	wea				;
end


always @(posedge sys_clk) begin
	if(!rst_n)
		addra	<=	12'd0			;
	else if(!flag_key)//扫频信号没有开始
		addra	<=	12'd0			;
	else if(wea_dly)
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
		if(cnt_turn == 4'd4)//并且超过4的时候清零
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
		addrb	<=	12'd0					;
	else if(flag_key)
		addrb	<=	12'd0					;
	else if(flag_stop) begin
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

//对读出的结果进行赋值
always @(posedge sys_clk) begin
	if(!rst_n) begin
		phase_max	<=	12'd0						;
		phase_sec	<=	12'd0						;
		phase_thr	<=	12'd0						;
		phase_fou	<=	12'd0						;
		phase_fiv	<=	12'd0						;
	end
	else if(flag_stop) begin
		case(cnt_turn_dly2)
			3'd0 : begin
				phase_max	<=	doutb_phase_diff	;
			end
			3'd1 : begin
				phase_sec	<=	doutb_phase_diff	;
			end
			3'd2 : begin
				phase_thr	<=	doutb_phase_diff	;
			end
			3'd3 : begin	
				phase_fou	<=	doutb_phase_diff	;
			end
			3'd4 : begin			
				phase_fiv	<=	doutb_phase_diff	;
			end	
			default	: ;
		endcase
	end
	else begin
		phase_max	<=	phase_max			;
		phase_sec	<=	phase_sec			;
		phase_thr	<=	phase_thr			;
		phase_fou	<=	phase_fou			;
	    phase_fiv	<=	phase_fiv			;
	end
end

//进行adc fft的数据的输入进行计算
always @(posedge sys_clk) begin
	if(!rst_n)
		rd_en_adc 		<= 1'b0		;
	else if(almost_full_adc)
		rd_en_adc 		<= 1'b1		;
	else if(rd_en_adc) begin
		if(cnt_adc == 14'd8191)
			rd_en_adc 	<= 1'b0		;
		else
			rd_en_adc 	<= 1'b1		;
	end
end

always @(posedge sys_clk) begin
	if(!rst_n) begin
		s_axis_data_tlast_adc 	<= 1'b0		;
		cnt_adc 				<= 14'd0	;
	end
	else if(s_axis_data_tready_adc && rd_en_adc) begin
		s_axis_data_tvalid_adc 	<= 1'b1		;
		if(cnt_adc == 14'd8191)
			cnt_adc 			<= 14'd0	;
		else
			cnt_adc 			<= cnt_adc + 1'b1	;
	end
	else
		s_axis_data_tvalid_adc 	<= 1'b0		;
end


//进行dac fft数据的输入进行计算
always @(posedge sys_clk) begin
	if(!rst_n)
		rd_en_dac 		<= 1'b0		;
	else if(almost_full_dac)
		rd_en_dac 		<= 1'b1		;
	else if(rd_en_dac) begin
		if(cnt_dac == 14'd8191)
			rd_en_dac 	<= 1'b0		;
		else
			rd_en_dac 	<= 1'b1		;
	end
end

always @(posedge sys_clk) begin
	if(!rst_n) begin
		s_axis_data_tlast_dac 	<= 1'b0		;
		cnt_dac 				<= 14'd0	;
	end
	else if(s_axis_data_tready_dac && rd_en_dac) begin
		s_axis_data_tvalid_dac 	<= 1'b1		;
		if(cnt_dac == 14'd8191)
			cnt_dac 			<= 14'd0	;
		else
			cnt_dac 			<= cnt_dac + 1'b1	;
	end
	else
		s_axis_data_tvalid_dac 	<= 1'b0		;
end

//加汉明窗adc
fft_hanning_window u_fft_hanning_window_adc(
	.sys_clk					(adc_clk					),
	.rst_n						(rst_n						),
	.s_adc_data					(s_adc_data					),
	.flag_key					(flag_key					),//来判断什么时候进行加窗操作
	.window_valid				(window_valid_adc			),//加窗有效信号
	.s_windows_data				(s_windows_data_adc			)	
    );
	
//加汉明窗dac
fft_hanning_window u_fft_hanning_window_dac(
	.sys_clk					(adc_clk					),
	.rst_n						(rst_n						),
	.s_adc_data					(sin_wave_sweep				),
	.flag_key					(flag_key					),//来判断什么时候进行加窗操作
	.window_valid				(window_valid_dac			),//加窗有效信号
	.s_windows_data				(s_windows_data_dac			)	
    );


//adc fft计算 
fft_phase u_fft_phase_adc (
  .aclk							(sys_clk					),// input wire aclk
  .s_axis_config_tdata			(8'b1						),// input wire [7 : 0] s_axis_config_tdata
  .s_axis_config_tvalid			(1'b1						),// input wire s_axis_config_tvalid
  .s_axis_config_tready			(s_axis_config_tready_adc	),// output wire s_axis_config_tready
  .s_axis_data_tdata			({20'd0,fifo_adc_data}		),// input wire [31 : 0] s_axis_data_tdata
  .s_axis_data_tvalid			(s_axis_data_tvalid_adc		),// input wire s_axis_data_tvalid
  .s_axis_data_tready			(s_axis_data_tready_adc		),// output wire s_axis_data_tready
  .s_axis_data_tlast			(s_axis_data_tlast_adc		),// input wire s_axis_data_tlast
  
  .m_axis_data_tdata			(m_axis_data_tdata_adc		),// output wire [31 : 0] m_axis_data_tdata
  .m_axis_data_tuser			(m_axis_data_tuser_adc		),// output wire [23 : 0] m_axis_data_tuser
  .m_axis_data_tvalid			(m_axis_data_tvalid_adc		),// output wire m_axis_data_tvalid
  .m_axis_data_tready			(1'b1						),// input wire m_axis_data_tready
  .m_axis_data_tlast			(m_axis_data_tlast_adc		),// output wire m_axis_data_tlast
  .m_axis_status_tdata			(),// output wire [7 : 0] m_axis_status_tdata
  .m_axis_status_tvalid			(),// output wire m_axis_status_tvalid
  .m_axis_status_tready			(1'b1						),// input wire m_axis_status_tready
  
  .event_frame_started			(),// output wire event_frame_started
  .event_tlast_unexpected		(),// output wire event_tlast_unexpected
  .event_tlast_missing			(),// output wire event_tlast_missing
  .event_status_channel_halt	(),// output wire event_status_channel_halt
  .event_data_in_channel_halt	(),// output wire event_data_in_channel_halt
  .event_data_out_channel_halt	() // output wire event_data_out_channel_halt
);	
	
//dac fft计算	
fft_phase u_fft_phase_dac (
  .aclk							(sys_clk					),// input wire aclk
  .s_axis_config_tdata			(8'b1						),// input wire [7 : 0] s_axis_config_tdata
  .s_axis_config_tvalid			(1'b1						),// input wire s_axis_config_tvalid
  .s_axis_config_tready			(s_axis_config_tready_dac	),// output wire s_axis_config_tready
  .s_axis_data_tdata			({20'd0,fifo_dac_data}		),// input wire [31 : 0] s_axis_data_tdata
  .s_axis_data_tvalid			(s_axis_data_tvalid_dac		),// input wire s_axis_data_tvalid
  .s_axis_data_tready			(s_axis_data_tready_dac		),// output wire s_axis_data_tready
  .s_axis_data_tlast			(s_axis_data_tlast_dac		),// input wire s_axis_data_tlast
  
  .m_axis_data_tdata			(m_axis_data_tdata_dac		),// output wire [31 : 0] m_axis_data_tdata
  .m_axis_data_tuser			(m_axis_data_tuser_dac		),// output wire [23 : 0] m_axis_data_tuser
  .m_axis_data_tvalid			(m_axis_data_tvalid_dac		),// output wire m_axis_data_tvalid
  .m_axis_data_tready			(1'b1						),// input wire m_axis_data_tready
  .m_axis_data_tlast			(m_axis_data_tlast_dac		),// output wire m_axis_data_tlast
  .m_axis_status_tdata			(),// output wire [7 : 0] m_axis_status_tdata
  .m_axis_status_tvalid			(),// output wire m_axis_status_tvalid
  .m_axis_status_tready			(1'b1						),// input wire m_axis_status_tready
  
  .event_frame_started			(),// output wire event_frame_started
  .event_tlast_unexpected		(),// output wire event_tlast_unexpected
  .event_tlast_missing			(),// output wire event_tlast_missing
  .event_status_channel_halt	(),// output wire event_status_channel_halt
  .event_data_in_channel_halt	(),// output wire event_data_in_channel_halt
  .event_data_out_channel_halt	() // output wire event_data_out_channel_halt
);


//求adc fft的功率谱
mult_gen0 u_mult_gen_adc_im (
  .CLK			(sys_clk				),// input wire CLK
  .A			(fft_data_adc_im		),// input wire [11 : 0] A
  .B			(fft_data_adc_im		),// input wire [11 : 0] B
  .P			(fft_data_adc_im_square	) // output wire [23 : 0] P
);

mult_gen0 u_mult_gen_adc_re (
  .CLK			(sys_clk				),// input wire CLK
  .A			(fft_data_adc_re		),// input wire [11 : 0] A
  .B			(fft_data_adc_re		),// input wire [11 : 0] B
  .P			(fft_data_adc_re_square	) // output wire [23 : 0] P
);

//求dac fft的功率谱
mult_gen0 u_mult_gen_dac_im (
  .CLK			(sys_clk				),// input wire CLK
  .A			(fft_data_dac_im		),// input wire [11 : 0] A
  .B			(fft_data_dac_im		),// input wire [11 : 0] B
  .P			(fft_data_dac_im_square	) // output wire [23 : 0] P
);

mult_gen0 u_mult_gen_dac_re (
  .CLK			(sys_clk				),// input wire CLK
  .A			(fft_data_dac_re		),// input wire [11 : 0] A
  .B			(fft_data_dac_re		),// input wire [11 : 0] B
  .P			(fft_data_dac_re_square	) // output wire [23 : 0] P
);
	
//调用cordic ip计算相位值
//计算adc采集到信号的相位
cordic_phase u_cordic_phase_adc (
  .aclk						(sys_clk					),// input wire aclk
  .s_axis_cartesian_tvalid	(1'b1						),// input wire s_axis_cartesian_tvalid
  .s_axis_cartesian_tdata	({4'd0,peak_im_re_adc[23:12],4'd0,peak_im_re_adc[11:0]}),// input wire [31 : 0] s_axis_cartesian_tdata
  .m_axis_dout_tvalid		(m_axis_dout_tvalid_adc		),// output wire m_axis_dout_tvalid
  .m_axis_dout_tdata		(m_axis_dout_tdata_adc		) // output wire [15 : 0] m_axis_dout_tdata
);	

//计算dac输出的信号的相位
cordic_phase u_cordic_phase_dac (
  .aclk						(sys_clk					),// input wire aclk
  .s_axis_cartesian_tvalid	(1'b1						),// input wire s_axis_cartesian_tvalid
  .s_axis_cartesian_tdata	({4'd0,peak_im_re_dac[23:12],4'd0,peak_im_re_dac[11:0]}),// input wire [31 : 0] s_axis_cartesian_tdata
  .m_axis_dout_tvalid		(m_axis_dout_tvalid_dac		),// output wire m_axis_dout_tvalid
  .m_axis_dout_tdata		(m_axis_dout_tdata_dac		) // output wire [15 : 0] m_axis_dout_tdata
);	


//将计算好的相位存入ram中
ram_amp u_ram_phase (
  .clka						(sys_clk					),// input wire clka
  .wea						(wea						),// input wire [0 : 0] wea
  .addra					(addra						),// input wire [11 : 0] addra
  .dina						(phase_diff_out				),// input wire [11 : 0] dina
  .clkb						(sys_clk					),// input wire clkb
  .addrb					(addrb						),// input wire [11 : 0] addrb
  .doutb					(doutb_phase_diff			) // output wire [11 : 0] doutb
);

	
//////////////////////////////////////////////////////////////////////////	

endmodule
