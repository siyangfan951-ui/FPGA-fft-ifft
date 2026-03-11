`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/23 15:57:08
// Design Name: 
// Module Name: fft_module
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


module fft_module(
	input				sys_clk					,
	input				rst_n					,
	
	input		[11:0]	adc_data_analog_s		,
	input				adc_clk_analog			,
	
	//output peak data -> index
	output	reg	[12	:0]	peak_index_max			,//用于知道这个信号的谱线
	output	reg	[12	:0]	peak_index_sec			,
	output	reg	[12	:0]	peak_index_thr			,
	output	reg	[12	:0]	peak_index_fou			,
	output	reg	[12	:0]	peak_index_fiv			,
	
	output	reg	[23	:0]	peak_im_re_max			,
	output	reg	[23	:0]	peak_im_re_sec			,
	output	reg	[23	:0]	peak_im_re_thr			,
	output	reg	[23	:0]	peak_im_re_fou			,
	output	reg	[23	:0]	peak_im_re_fiv			,
	
	
	//output fft signal
	output	reg			m_axis_data_tlast		,
	output	reg			m_axis_data_tvalid		,
	output	reg	[12	:0]	fft_index				,
	output		[31	:0]	m_axis_data_tdata
    );
  
  
//wire define
//fifo signal define
wire			full					;
wire			empty					;
wire			almost_full				;
wire			almost_empty			;
wire[12	:0]		rd_data_count			;
wire[12	:0]		wr_data_count			;
wire[11	:0]		adc_data_fifo			;

//fft signal define
wire			s_axis_config_tready	;
wire			s_axis_data_tready		;
wire[23	:0]		m_axis_data_tuser		;
wire[15	:0]		m_axis_data_tuser_fft	;
wire[11	:0]		fft_data_re				;
wire[11	:0]		fft_data_im				;
wire[23	:0]		fft_data_re_square		;
wire[23	:0]		fft_data_im_square		;
reg	[12	:0]		fft_index_dly			;//延迟一拍与fft_data信号同步
wire			m_axis_data_tlast_dly	;//延迟一拍 
reg				m_axis_data_tlast_dly1	;//延迟二拍
wire			m_axis_data_tvalid_dly	;//延迟一拍
reg				m_axis_data_tvalid_dly1	;//延迟二拍
wire[4	:0]		blk_exp					;//缩放的倍数是多少

//reg define
//fifo signal define
reg				wr_en					;
  
//fft signal define
reg				s_axis_data_tvalid		;
reg				s_axis_data_tlast		;
reg	[13	:0]		cnt						;
reg				flag					;//判断什么时候fft开始读取数据
reg	[24	:0]		fft_data				;


   
/////////////////////////////fifo 缓存数据///////////////////////////////////////
always @(posedge sys_clk) begin
	if(!rst_n)
		wr_en <= 1'b0	;
	else if(almost_full)
		wr_en <= 1'b0	;
	else
		wr_en <= 1'b1	;
end
   
fifo_phase u_fifo_adc_fft (  
  .wr_clk				(adc_clk_analog			),// input wire wr_clk
  .rd_clk				(sys_clk				),// input wire rd_clk
  .din					(adc_data_analog_s		),// input wire [11 : 0] din
  .wr_en				(wr_en					),// input wire wr_en
  .rd_en				(flag					),// input wire rd_en
  .dout					(adc_data_fifo			),// output wire [11 : 0] dout
  .full					(full					),// output wire full
  .almost_full			(almost_full			),// output wire almost_full
  .empty				(empty					),// output wire empty
  .almost_empty			(almost_empty			),// output wire almost_empty
  .rd_data_count		(rd_data_count			),// output wire [12 : 0] rd_data_count
  .wr_data_count		(wr_data_count			) // output wire [12 : 0] wr_data_count
);
    
//////////////////////////////////////////////////////////////////////////
   
   
/////////////////////////fft 得到频谱数据////////////////////////////////////////// 
//得到实部与虚部的值
assign {fft_data_im,fft_data_re} = {m_axis_data_tdata[27:16],m_axis_data_tdata[11:0]};

//得到缩放的倍数
assign	blk_exp	=	m_axis_data_tuser[20:16]	;

//求取fft data的值与index的值
always @(posedge sys_clk) begin
	if(!rst_n) begin
		fft_data 	<= 	0		;
		fft_index 	<= 	0		;
	end
	else begin
		fft_data 	<= 	fft_data_re_square + fft_data_im_square		;
		fft_index 	<= 	fft_index_dly								;
	end
end

//index信号打拍
always @(posedge sys_clk) begin
	if(!rst_n)
		fft_index_dly	<=	13'd0					;
	else
		fft_index_dly	<=	m_axis_data_tuser_fft[12:0]	;
end

//m_axis_data_tvalid 信号打拍
always @(posedge sys_clk) begin
	if(!rst_n) begin
		m_axis_data_tvalid		<=	1'b0					;
		m_axis_data_tvalid_dly1	<=	1'b0					;
	end
	else begin
		m_axis_data_tvalid_dly1	<=	m_axis_data_tvalid_dly	;
		m_axis_data_tvalid		<=	m_axis_data_tvalid_dly1	;
	end
end

//m_axis_data_tlast 信号打拍
always @(posedge sys_clk) begin
	if(!rst_n) begin
		m_axis_data_tlast		<=	1'b0					;
		m_axis_data_tlast_dly1	<=	1'b0					;
	end
	else begin
		m_axis_data_tlast_dly1	<=	m_axis_data_tlast_dly	;
		m_axis_data_tlast		<=	m_axis_data_tlast_dly1	;
	end
end



//进行fft的数据的输入进行计算
always @(posedge sys_clk) begin
	if(!rst_n)
		flag 	<= 	1'b0		;
	else if(almost_full)
		flag 	<= 	1'b1		;
	else if(flag) begin
		if(cnt == 14'd8191)
			flag 	<= 	1'b0	;
		else
			flag 	<= 	1'b1	;
	end
end

always @(posedge sys_clk) begin
	if(!rst_n) begin
		s_axis_data_tlast 	<= 	1'b0	;
		cnt 				<= 	0		;
		s_axis_data_tvalid	<=	1'b0	;
	end
	else if(s_axis_data_tready && flag) begin
		s_axis_data_tvalid 	<= 	1'b1	;
		if(cnt == 14'd8191) begin
			cnt	<= 	14'd0				;
			s_axis_data_tlast	<=	1'b1;
		end
		else begin
			cnt <= 	cnt + 1'b1			;
			s_axis_data_tlast	<=	1'b0;
		end
	end
	else begin
		s_axis_data_tvalid 	<= 	1'b0	;
		s_axis_data_tlast	<=	1'b0	;
	end	
end

//采用的是快浮点模式
// fft_phase u_fft (
  // .aclk							(sys_clk						),// input wire aclk
  // .s_axis_config_tdata			(8'b1							),// input wire [7 : 0] s_axis_config_tdata
  // .s_axis_config_tvalid			(1'b1							),// input wire s_axis_config_tvalid
  // .s_axis_config_tready			(s_axis_config_tready			),// output wire s_axis_config_tready
  // .s_axis_data_tdata			({20'd0,adc_data_fifo}			),// input wire [31 : 0] s_axis_data_tdata
  // .s_axis_data_tvalid			(s_axis_data_tvalid				),// input wire s_axis_data_tvalid
  // .s_axis_data_tready			(s_axis_data_tready				),// output wire s_axis_data_tready
  // .s_axis_data_tlast			(s_axis_data_tlast				),// input wire s_axis_data_tlast
		
  // .m_axis_data_tdata			(m_axis_data_tdata				),// output wire [31 : 0] m_axis_data_tdata
  // .m_axis_data_tuser			(m_axis_data_tuser				),// output wire [23 : 0] m_axis_data_tuser
  // .m_axis_data_tvalid			(m_axis_data_tvalid_dly			),// output wire m_axis_data_tvalid
  // .m_axis_data_tready			(1'b1							),// input wire m_axis_data_tready
  // .m_axis_data_tlast			(m_axis_data_tlast_dly			),// output wire m_axis_data_tlast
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


//采用直接截断的模式
ifft_scaled u_fft_scaled (
  .aclk								(sys_clk						),// input wire aclk
  .s_axis_config_tdata				(16'b0001_0101_0101_0101		),// input wire [15 : 0] s_axis_config_tdata ifft模式缩放为1/2
  .s_axis_config_tvalid				(1'b1							),// input wire s_axis_config_tvalid
  .s_axis_config_tready				(s_axis_config_tready			),// output wire s_axis_config_tready
  .s_axis_data_tdata				({20'd0,adc_data_fifo}			),// input wire [31 : 0] s_axis_data_tdata
  .s_axis_data_tvalid				(s_axis_data_tvalid				),// input wire s_axis_data_tvalid
  .s_axis_data_tready				(s_axis_data_tready				),// output wire s_axis_data_tready
  .s_axis_data_tlast				(s_axis_data_tlast				),// input wire s_axis_data_tlast
  
  .m_axis_data_tdata				(m_axis_data_tdata				),// output wire [31 : 0] m_axis_data_tdata
  .m_axis_data_tuser				(m_axis_data_tuser_fft			),// output wire [15 : 0] m_axis_data_tuser
  .m_axis_data_tvalid				(m_axis_data_tvalid_dly			),// output wire m_axis_data_tvalid
  .m_axis_data_tready				(1'b1							),// input wire m_axis_data_tready
  .m_axis_data_tlast				(m_axis_data_tlast_dly			),// output wire m_axis_data_tlast
  
  .event_frame_started				(),// output wire event_frame_started
  .event_tlast_unexpected			(),// output wire event_tlast_unexpected
  .event_tlast_missing				(),// output wire event_tlast_missing
  .event_status_channel_halt		(),// output wire event_status_channel_halt
  .event_data_in_channel_halt		(),// output wire event_data_in_channel_halt
  .event_data_out_channel_halt		() // output wire event_data_out_channel_halt
);
	


//求fft的功率谱
mult_gen0 u_mult_square_re(
  .CLK				(sys_clk			),// input wire CLK
  .A				(fft_data_re		),// input wire [11 : 0] A
  .B				(fft_data_re		),// input wire [11 : 0] B
  .P				(fft_data_re_square	) // output wire [23 : 0] P
);

mult_gen0 u_mult_square_im(
  .CLK				(sys_clk			),// input wire CLK
  .A				(fft_data_im		),// input wire [11 : 0] A
  .B				(fft_data_im		),// input wire [11 : 0] B
  .P				(fft_data_im_square	) // output wire [23 : 0] P
);

//////////////////////////////////////////////////////////////////////////



///////////////////////////找到最大的谱线得到这个信号的频率是多少///////////////////////////
reg				flag_start;

//reg index and amp max define
reg	[12:0]		index_max1;
reg	[12:0]		index_max2;
reg	[12:0]		index_max3;
reg	[12:0]		index_max4;
reg	[12:0]		index_max5;
reg	[24:0]		max_mag1;
reg	[24:0]		max_mag2;
reg	[24:0]		max_mag3;
reg	[24:0]		max_mag4;
reg	[24:0]		max_mag5;
//最大值的实部与虚部的值
reg	[23:0]		max_re_im;
reg	[23:0]		sec_re_im;
reg	[23:0]		thr_re_im;
reg	[23:0]		fou_re_im;
reg	[23:0]		fiv_re_im;

reg	[11:0]		fft_data_re_dly;//delay 1 sys_clk
reg	[11:0]		fft_data_re_dly1;//delay 1 sys_clk
reg	[11:0]		fft_data_im_dly;//delay 1 sys_clk
reg	[11:0]		fft_data_im_dly1;//delay 1 sys_clk




//找到fft的谱线
//开始遍历的信号判断
always @(posedge sys_clk) begin
	if(!rst_n)
		flag_start <= 1'b0;
	else if(fft_index == 13'd0)
		flag_start <= 1'b1;
	else if(fft_index == 13'd4095)
		 flag_start <= 1'b0;
end

//achieve find max freq
always @(posedge sys_clk) begin
	if(!rst_n || !flag_start) begin
        index_max1 <= 0;
        index_max2 <= 0;
        index_max3 <= 0;
        index_max4 <= 0;
        index_max5 <= 0;
		
        max_mag1   <= 0;
        max_mag2   <= 0;
        max_mag3   <= 0;
        max_mag4   <= 0;
        max_mag5   <= 0;
	end
	else if(flag_start && fft_index <= 13'd4095) begin
        if(fft_data > max_mag1) begin
        	max_mag5 <= max_mag4;
        	index_max5 <= index_max4;
        	max_mag4 <= max_mag3;
        	index_max4 <= index_max3; 
        	max_mag3 <= max_mag2;
        	index_max3 <= index_max2;
        	max_mag2 <= max_mag1;
        	index_max2 <= index_max1;
        
            max_mag1   <= fft_data;
            index_max1 <= fft_index;
        end
        else if(fft_data > max_mag2) begin
        	max_mag5 <= max_mag4;
        	index_max5 <= index_max4;
        	max_mag4 <= max_mag3;
        	index_max4 <= index_max3; 
        	max_mag3 <= max_mag2;
        	index_max3 <= index_max2;
        	
            max_mag2   <= fft_data;
            index_max2 <= fft_index;
        end 
        else if(fft_data > max_mag3) begin
        	max_mag5 <= max_mag4;
        	index_max5 <= index_max4;
        	max_mag4 <= max_mag3;
        	index_max4 <= index_max3; 
        
        	max_mag3 <= fft_data;
        	index_max3 <= fft_index;
        end
		else if(fft_data > max_mag4) begin
        	max_mag5 <= max_mag4;
        	index_max5 <= index_max4;
			
			max_mag4 <= fft_data;
			index_max4 <= fft_index;
		end
		else if(fft_data > max_mag5) begin
			max_mag5 <= fft_data;
			index_max5 <= fft_index;
		end
	end
end


//delay fft_data
always @(posedge sys_clk) begin
	if(!rst_n) begin
		fft_data_re_dly <= 0;
		fft_data_im_dly <= 0;
	end
	else begin
		fft_data_re_dly <= fft_data_re;
		fft_data_re_dly1 <= fft_data_re_dly;
		
		fft_data_im_dly <= fft_data_im;
		fft_data_im_dly1 <= fft_data_im_dly;
	end
end

always @(posedge sys_clk) begin
	if(!rst_n || !flag_start) begin
		sec_re_im <= 0;
		max_re_im <= 0;
		thr_re_im <= 0;
		fou_re_im <= 0;
		fiv_re_im <= 0;
	end
	else if(flag_start && fft_index < 13'd4095) begin
		if(fft_data > max_mag1) begin
			fiv_re_im <= fou_re_im;
			fou_re_im <= thr_re_im;
			thr_re_im <= sec_re_im;
			sec_re_im <= max_re_im;
			max_re_im <= {fft_data_im_dly1,fft_data_re_dly1};
		end
		else if(fft_data > max_mag2) begin
			fiv_re_im <= fou_re_im;
			fou_re_im <= thr_re_im;
			thr_re_im <= sec_re_im;
			sec_re_im <= {fft_data_im_dly1,fft_data_re_dly1};
		end
		else if(fft_data > max_mag3) begin
			fiv_re_im <= fou_re_im;
			fou_re_im <= thr_re_im;
			thr_re_im <= {fft_data_im_dly1,fft_data_re_dly1};
		end
		else if(fft_data > max_mag4) begin
			fiv_re_im <= fou_re_im;
			fou_re_im <= {fft_data_im_dly1,fft_data_re_dly1};
		end
		else if(fft_data > max_mag5) begin
			fiv_re_im <= {fft_data_im_dly1,fft_data_re_dly1};
		end
	end
end






//output data -> peak_index peak_max 
always @(posedge sys_clk) begin
	if(!rst_n) begin
		peak_index_max 	<= 	13'd0					;
		peak_index_sec 	<= 	13'd0					;
		peak_index_thr 	<= 	13'd0					;
		peak_index_fou 	<= 	13'd0					;
		peak_index_fiv 	<= 	13'd0					;
		
		
		peak_im_re_max 	<= 	24'd0					;
		peak_im_re_sec 	<= 	24'd0					;		
		peak_im_re_thr 	<= 	24'd0					;		
		peak_im_re_fou 	<= 	24'd0					;		
		peak_im_re_fiv 	<= 	24'd0					;			
	end 
	else if(flag_start && fft_index == 13'd4095) begin
		//index signal
		peak_index_max <= index_max1 				;
		peak_index_sec <= index_max2 				;
		peak_index_thr <= index_max3 				;
		peak_index_fou <= index_max4 				;
		peak_index_fiv <= index_max5 				;
		
		//amp signal
		peak_im_re_max <= max_re_im					;
		peak_im_re_sec <= sec_re_im					;
		peak_im_re_thr <= thr_re_im					;
		peak_im_re_fou <= fou_re_im					;
		peak_im_re_fiv <= fiv_re_im					;
		
	end
	else begin
		peak_index_max 	<=	peak_index_max			;
		peak_index_sec 	<=	peak_index_sec			;
	    peak_index_thr 	<=	peak_index_thr			;
	    peak_index_fou 	<=	peak_index_fou			;
	    peak_index_fiv 	<=	peak_index_fiv			;
	end
end


/////////////////////////////////////////////////////////////////////////////////////////////



endmodule
