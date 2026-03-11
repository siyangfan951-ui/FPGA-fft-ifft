`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/30 15:18:06
// Design Name: 
// Module Name: dds_fft_modulation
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


module dds_fft_modulation(
	input				sys_clk,
	input				rst_n,
	input				dac_clk,
	
	input		[11:0]	ifft_data_re_max,
	
	//ifft signal
	input				m_axis_data_tvalid,
	
	output	reg [9:0]	dac_data_max
    );
    
//parameter define
parameter			IDLE = 3'b000;
parameter			READ = 3'b001;
parameter			WRTE = 3'b011;

wire[11:0]			dac_max;
wire[11:0]			dac_max_u;

//fifo max define signal
wire				full_max;
wire				empty_max;
wire				almost_full_max;
wire				almost_empty_max;
wire[12:0]			rd_data_count_max;
wire[12:0]			wr_data_count_max; 
    
//reg define
reg					rd_en_max;  
reg					wr_en_max;

//read state_rd_max change
reg	[1:0]			state_rd_max;
reg	[1:0]			next_state_rd_max;
reg					flag;

reg	[1:0]			state_wr_max;
reg	[1:0]			next_state_wr_max;


assign dac_max_u = dac_max;

always @(posedge sys_clk) begin
	if(!rst_n) 
		dac_data_max <= 0;
	else
		dac_data_max <= dac_max_u[11:2];
end

//    ???   max read 
always @(posedge sys_clk) begin
	if(!rst_n)
		state_rd_max <= IDLE;
	else
		state_rd_max <= next_state_rd_max;
end

always @(*) begin
	case(state_rd_max)
		IDLE : begin
			if(empty_max || almost_empty_max) begin
				rd_en_max <= 1'b0;
				next_state_rd_max <= IDLE;
			end
			else if(!almost_empty_max) begin
				rd_en_max <= 1'b1;
				next_state_rd_max <= READ;
			end
		end
		READ : begin
			if(!almost_empty_max) begin
				rd_en_max <= 1'b1;
				next_state_rd_max <= READ;
			end
			else if(almost_empty_max) begin
				rd_en_max <= 1'b0;
				next_state_rd_max <= IDLE;
			end
		end
		default : next_state_rd_max <= IDLE;
	endcase
end

//    ???   max write
always @(posedge sys_clk) begin
	if(!rst_n) 
		state_wr_max <= IDLE;
	else
		state_wr_max <= next_state_wr_max;
end

always @(*) begin
	if(!rst_n)
		flag <= 1'b0;
	else begin
		case(state_wr_max) 
			IDLE : begin
				if(almost_full_max) begin
					wr_en_max <= 1'b0;
					next_state_wr_max <= IDLE;
					flag <= 1'b1;
				end
				if(flag) begin
					if(rd_data_count_max == 5000) begin
						flag <= 1'b0;
						next_state_wr_max <= WRTE;
					end
					else begin
						flag <= 1'b1;
						next_state_wr_max <= IDLE;
					end
				end
				else
					next_state_wr_max <= WRTE;
			end
			WRTE : begin
				if(almost_full_max || !m_axis_data_tvalid) begin
					wr_en_max <= 1'b0;
					next_state_wr_max <= IDLE;
				end
				else if(m_axis_data_tvalid) begin
					wr_en_max <= 1'b1;
					next_state_wr_max <= WRTE;
				end
			end
			default : next_state_wr_max <= IDLE;
		endcase
	end
end

//   dac1
fifo_phase u_fifo_dac_max (
  .wr_clk(sys_clk),                // input wire wr_clk
  .rd_clk(dac_clk),                // input wire rd_clk
  .din(ifft_data_re_max),                      // input wire [11 : 0] din
  .wr_en(wr_en_max),                  // input wire wr_en
  .rd_en(rd_en_max),                  // input wire rd_en
  .dout(dac_max),                    // output wire [11 : 0] dout
  .full(full_max),                    // output wire full
  .almost_full(almost_full_max),      // output wire almost_full
  .empty(empty_max),                  // output wire empty
  .almost_empty(almost_empty_max),    // output wire almost_empty
  .rd_data_count(rd_data_count_max),  // output wire [12 : 0] rd_data_count
  .wr_data_count(wr_data_count_max)  // output wire [12 : 0] wr_data_count
);
   
    
endmodule
