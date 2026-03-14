`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/03/11 19:56:03
// Design Name: 
// Module Name: top_uart_send
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments: 加入0.5s定时发送逻辑
// 
//////////////////////////////////////////////////////////////////////////////////

module top_uart_send(
    input               clk             ,
    input               rst_n           ,
    
    // 输入的滤波器的类型// 000:未知,001:低通,010:高通,011:带通,100:带阻    
    input       [2  :0] filter_type     ,
    
    // 扫频结束信号 判断什么时候输出滤波器的类型
    input               flag_stop       ,
    
    //uart端口
    input               uart_rxd        ,//串口接受数据
    output              uart_txd         //串口发送数据
    );
    
parameter CLK_FREQ = 50000000                   ; //定义系统时钟频率
parameter UART_BPS = 115200                     ; //定义串口波特率
parameter TIME_0_5S = 25_000_000                ; // 0.5s对应的时钟周期数 (50MHz * 0.5)
    
// 滤波器类型编码
localparam  TYPE_UNKNOWN    =   3'b000          ;
localparam  TYPE_LPF        =   3'b001          ;
localparam  TYPE_HPF        =   3'b010          ;
localparam  TYPE_BPF        =   3'b011          ;
localparam  TYPE_BEF        =   3'b100          ;

// 定义状态机的三个状态
localparam  S_IDLE          =   2'd0            ; // 空闲等待状态
localparam  S_SEND          =   2'd1            ; // 发送使能状态
localparam  S_WAIT          =   2'd2            ; // 等待发送完成状态

//wire define
wire            uart_rx_done                    ;
wire[7  :0]     uart_rx_data                    ;
wire            uart_tx_busy                    ;

//reg define
reg [7  :0]     uart_tx_data                    ;
reg [1  :0]     tx_state                        ; // 发送状态机
reg             tx_en_pulse                     ; // 产生给串口的单脉冲使能

// 新增：0.5s定时器寄存器
reg [24 :0]     delay_cnt                       ;
reg             time_en                         ; // 0.5s到达标志位

// =========================================================
// 1. 数据准备逻辑：实时跟进 filter_type 的变化
// =========================================================
always @(posedge clk) begin
    if(!rst_n)
        uart_tx_data    <=  8'h30               ;
    else if(flag_stop) begin
        case(filter_type)
            TYPE_UNKNOWN : uart_tx_data <= 8'h30    ;
            TYPE_LPF     : uart_tx_data <= 8'h31    ;
            TYPE_HPF     : uart_tx_data <= 8'h32    ;
            TYPE_BPF     : uart_tx_data <= 8'h33    ;
            TYPE_BEF     : uart_tx_data <= 8'h34    ;
            default      : uart_tx_data <= 8'h30    ;
        endcase
    end
end 
    
// =========================================================
// 2. 0.5秒定时器逻辑 (当 flag_stop 拉高时开始循环计时)
// =========================================================
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        delay_cnt <= 25'd0;
        time_en   <= 1'b0;
    end
    else if(flag_stop) begin
        if(delay_cnt == TIME_0_5S - 1'b1) begin
            delay_cnt <= 25'd0;
            time_en   <= 1'b1;   // 计时满0.5s，产生一个时钟周期的使能脉冲
        end
        else begin
            delay_cnt <= delay_cnt + 1'b1;
            time_en   <= 1'b0;
        end
    end
    else begin
        delay_cnt <= 25'd0; // 如果扫频没结束，计数器清零
        time_en   <= 1'b0;
    end
end

// =========================================================
// 3. 发送控制状态机：每隔 0.5s 触发一次发送
// =========================================================
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        tx_state    <= S_IDLE;
        tx_en_pulse <= 1'b0;
    end
    else begin
        case(tx_state)
            S_IDLE: begin
                // 修改点：加入了 time_en 条件。只有0.5s时间到了，才进行发送
                if(flag_stop && time_en && !uart_tx_busy) begin
                    tx_en_pulse <= 1'b1; // 拉高使能信号（单脉冲开始）
                    tx_state    <= S_SEND;
                end
            end
            
            S_SEND: begin
                tx_en_pulse <= 1'b0; // 立刻拉低使能信号，保证只有1个时钟周期的脉冲
                tx_state    <= S_WAIT;
            end
            
            S_WAIT: begin
                // 等待底层 uart_tx 模块把一整帧数据发完（busy信号变回0）
                if(!uart_tx_busy) begin
                    tx_state <= S_IDLE; 
                end
            end
            
            default: tx_state <= S_IDLE;
        endcase
    end
end
    
// =========================================================
// 4. 例化底层模块
// =========================================================
//串口发送模块
uart_tx #(
        .CLK_FREQ (CLK_FREQ), 
        .UART_BPS (UART_BPS)
        )
    u_uart_tx(
        .clk            (clk            ), 
        .rst_n          (rst_n          ), 
        .uart_tx_en     (tx_en_pulse    ), // <-- 改为状态机产生的单脉冲
        .uart_tx_data   (uart_tx_data   ), 
        .uart_txd       (uart_txd       ), 
        .uart_tx_busy   (uart_tx_busy   )  // <-- 输出 busy 信号供状态机使用
    );
    
//串口接受模块
uart_rx #(
        .CLK_FREQ (CLK_FREQ), 
        .UART_BPS (UART_BPS)
        ) 
    u_uart_rx(
        .clk            (clk            ),  
        .rst_n          (rst_n          ),  
        .uart_rxd       (uart_rxd       ),  
        .uart_rx_done   (uart_rx_done   ),  
        .uart_rx_data   (uart_rx_data   )   
    );

endmodule