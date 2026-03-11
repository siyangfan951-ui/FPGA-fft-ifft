`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/12/01 11:28:20
// Design Name: 
// Module Name: tb_adc_phase_storage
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


module tb_adc_phase_storage();

reg					clk				;
reg					rst_n			;
reg					flag_key		;
reg	[31	:0]			cnt				;


wire[15	:0]			phase_diff		;
wire				adc_clk			;
wire 				dac_clk			;
wire[11	:0]			sin_wave_sweep	;
wire[11	:0]			s_adc_data		;
wire				locked_adc		;
wire				locked_dac		;
wire				sys_rst_n		;




initial begin
	clk			=	1'b0			;
	rst_n		=	1'b1			;
	flag_key	=	1'b0			;
	#8192	rst_n		=	1'b0	;
	#200	rst_n		=	1'b1	;
	#100	flag_key	=	1'b1	;
end 


always #10 clk 	=	~clk	;


// ======== 关键修改：在TB中实现计数器 ========
always @(posedge clk) begin
    if (!rst_n) begin  // 复位期间保持0
        cnt <= 32'd0;
    end
    else if (cnt < 32'd1500000) begin  // 未达到上限
        cnt <= cnt + 1;
    end
    else begin  // 达到上限后清零
        cnt <= 32'd0;
    end
end


 sync_rst u_sync_rst(
	.clk					(clk					),
	.rst_n					(rst_n					),
	.locked_adc				(locked_adc				),
	.locked_dac				(locked_dac				),
	.sys_rst_n				(sys_rst_n				) //输出的异步复位同步释放的复位信号
    );

clock_ctrl u_clock_ctrl(
	.clk					(clk					),
	.rst_n					(sys_rst_n				),
	.flag_key				(flag_key				),
	.flag_stop				(1'b0					),
	.locked_adc				(locked_adc				),
	.locked_dac				(locked_dac				),
	.adc_clk				(adc_clk				),//1.6385Mhz
	.dac_clk				(dac_clk				) //1.6385Mhz 和16.385Mhz
    );




adc_phase_storage u_adc_phase_storage(					 //使用正交扫频的方式来获得对应的相位值
	.clk				(clk				),	
	.adc_clk			(adc_clk			),//adc_clk adc采样的时钟信号
	.rst_n				(sys_rst_n			),
	.cnt				(cnt				),//扫频持续的时间 和所切换的扫频信号
	.flag_key			(flag_key			),//扫频开始信号
	.sin_wave_sweep		(sin_wave_sweep     ),//输入的扫频信号  
	.s_adc_data			(s_adc_data			),//adc采集的信号 有符号
	.FWORD_SIN			(32'd0				),//当前对应的扫频信号的频率
	.phase_diff  		(phase_diff  		) //输出当前的相位差
    );

	
dds_signal u_dds_signal_sin(
	.clk				(clk				),
	.rst_n				(sys_rst_n			),
	.FWORD_SIN			(32'd858993		    ),//频率控制字 控制输出信号的频率
	.PWORD_SIN			(13'd0				),//相位的偏移与 rom_addr有关系
	.sin_wave_data		(sin_wave_sweep		)		
    );


dds_signal u_dds_signal_cos(
	.clk				(clk				),
	.rst_n				(sys_rst_n			),
	.FWORD_SIN			(32'd858993  		),//频率控制字 控制输出信号的频率
	.PWORD_SIN			(13'd2048			),//相位的偏移与 rom_addr有关系
	.sin_wave_data		(s_adc_data			)	
    );

endmodule
