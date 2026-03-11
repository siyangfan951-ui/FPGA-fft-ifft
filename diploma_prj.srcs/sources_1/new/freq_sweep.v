`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/30 11:04:46
// Design Name: 
// Module Name: freq_sweep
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


module freq_sweep(
	input					sys_clk			,
	input					rst_n			,
	
	
	input					flag_start		,//输入的按键开始信号
	
	output		reg			flag_key		,//扫频开始信号
	output		reg			flag_stop		,//扫频结束信号
	output		reg	[31	:0]	cnt				,//判断扫频信号的频率是多少
	output		reg	[31	:0]	FWORD_SIN		,//输出当前对应的频率是多少
	
	output			[11	:0]	sin_wave_sweep	//输出的扫频信号
    );
   
//parameter define
parameter		STEP_100HZ 		=	32'd8590		;//100hz
// parameter		FWORD_1MHZ 		=	32'd85899345	;//1MHZ
//修改扫频为250khz
parameter		FWORD_1MHZ		=	32'd21474836	;
parameter		TIME_30MS 		=	32'd1500000		;//扫频30ms 
    
//reg define
//reg dds define
reg	[12:0]		PWORD_SIN;

//判断扫频信号的开始
always @(posedge sys_clk) begin
	if(!rst_n)
		flag_key 	<=	1'b0		;
	else if(flag_start)
		flag_key 	<=	1'b1		;
	else if(flag_stop)
		flag_key 	<=	1'b0		;
end

//cnt计数到0.03s
always @(posedge sys_clk) begin
	if(!rst_n)
		cnt 		<=	32'd0		;
	else if(!flag_key) 
		cnt 		<=	32'd0		;
	else if(flag_key) begin
		if(cnt == TIME_30MS - 1'b1)
			cnt 	<=	32'd0		;
		else
			cnt 	<=	cnt + 1'b1	;
	end
end

//进行扫频信号的输出    
always @(posedge sys_clk) begin
	if(!rst_n) begin
		FWORD_SIN		<= 	32'd0		;
		PWORD_SIN		<= 	13'd0		;
		flag_stop		<= 	1'b0		;
	end
	else if(flag_key) begin//开始按键按下后
		//初始化停止信号
		flag_stop 		<=	1'b0		;
		if(FWORD_SIN > FWORD_1MHZ) begin	//扫频结束后
			flag_stop	<=	1'b1		;		//拉高flag_stop信号
			FWORD_SIN	<=	32'd0		;
		end
		else if(cnt == TIME_30MS - 1'b1) begin
			FWORD_SIN	<=	FWORD_SIN + STEP_100HZ	;
			flag_stop	<=	1'b0		;
		end
		else begin
			FWORD_SIN	<=	FWORD_SIN	;
			flag_stop	<=	flag_stop	;
		end
	end
	else begin
		FWORD_SIN		<=	FWORD_SIN	;
		flag_stop		<=	flag_stop	;
	end
end

    
dds_signal u_dds_signal(
	.sys_clk			(sys_clk),//50mhz
	.rst_n				(rst_n),
	.FWORD_SIN			(FWORD_SIN),//频率控制字 控制输出信号的频率
	.PWORD_SIN			(PWORD_SIN),//相位的偏移与 rom_addr有关系
	.sin_wave_data		(sin_wave_sweep)	
    );
    

    
endmodule
