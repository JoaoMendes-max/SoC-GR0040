`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/12/2025 09:30:22 PM
// Design Name: 
// Module Name: timer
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

`define IO       // on-chip periphs enabled
`define CN   31  // ctrl bus MSB
`define CRAN 7   // control reg addr MSB
`define DN   15  // data bus MSB
`define SELN 7   // select bus MSB

module timer(
    ctrl, data, sel, rdy, int_req, i
);
 
    input  [`CN:0] ctrl;
    inout  [`DN:0] data;
    input  sel;
    output rdy, int_req;
    input  i;             
 
    wire clk, rst;
    wire [3:0] oe, we;
    wire [`CRAN:0] ad;
    
    ctrl_dec d(
        .ctrl(ctrl), 
        .sel(sel),
        .clk(clk), 
        .rst(rst), 
        .oe(oe),
        .we(we), 
        .ad(ad)
    );
    
    assign rdy = sel;
 
    // CR#0: CONTROL REGISTER (0x8000)
    // Bit 0: int_en  
    // Bit 1: timer  
    // Bit 2: enable  
    
    reg int_en, timer, enable;
    
    always @(posedge clk) begin
        if (rst)
            {enable, timer, int_en} <= 3'b011; 
        else if (we[0] && ad[3:1] == 3'b000) 
            {enable, timer, int_en} <= data[2:0];
    end
     
     // CR#2: RELOAD VALUE (0x8004)

     
    reg [15:0] reload_val;
    
    always @(posedge clk) begin
        if (rst)
            reload_val <= 16'h0000;
        else if (we[0] && ad[3:1] == 3'b010) begin // Offset 4
            reload_val[7:0] <= data[7:0];
            if (we[1]) reload_val[15:8] <= data[15:8];
        end
    end
 
     // CR#4: PRESCALER (0x8008)

    reg [15:0] prescaler_val;
    reg [15:0] prescaler_cnt;
    reg prescaler_tick;
    
    always @(posedge clk) begin
        if (rst)
            prescaler_val <= 16'd49999; 
        else if (we[0] && ad[3:1] == 3'b100) begin 
            prescaler_val[7:0] <= data[7:0];
            if (we[1]) prescaler_val[15:8] <= data[15:8];
        end
    end
    
    always @(posedge clk) begin
        if (rst || !enable) begin
            prescaler_cnt <= 0;
            prescaler_tick <= 0;
        end else if (prescaler_cnt >= prescaler_val) begin
            prescaler_cnt <= 0;        
            prescaler_tick <= 1;       
        end else begin
            prescaler_cnt <= prescaler_cnt + 1;
            prescaler_tick <= 0;
        end
    end
 
    
    reg i_last;
    always @(posedge clk) 
        i_last <= i;
    
    wire tick = enable & prescaler_tick & (timer & i | ~timer & i & ~i_last);
 
     // CR#3: COUNTER (0x8006)
    
    reg [15:0] cnt;
    wire [16:0] cnt_plus_1 = cnt + 1;       
    wire v = cnt_plus_1[16];                
    
    always @(posedge clk) begin
        if (rst)
            cnt <= 16'h0000;
        
        else if (we[0] && ad[3:1] == 3'b011) begin 
            cnt[7:0] <= data[7:0];
            if (we[1]) cnt[15:8] <= data[15:8];
        end
        
        else if (tick) begin
            if (v)  
                cnt <= reload_val;  
            else
                cnt <= cnt_plus_1[15:0];
        end
    end
    
     // CR#1: INTERRUPT REQUEST (0x8002)
 
     reg int_req;
    
    always @(posedge clk) begin
        if (rst)
            int_req <= 0;
        else if (we[0] && ad[3:1] == 3'b001) 
            int_req <= 0;
        else if (tick && v && int_en)        
            int_req <= 1;
    end
     
    //Registers reading 
     
    assign data[15:0] = (oe[0] && sel) ? (
        ad[3:1] == 3'b000 ? {13'b0, enable, timer, int_en} : // CR#0: CONTROL
        ad[3:1] == 3'b001 ? {15'b0, int_req} :               // CR#1: INT_REQ
        ad[3:1] == 3'b010 ? reload_val :                     // CR#2: RELOAD_VAL
        ad[3:1] == 3'b011 ? cnt :                            // CR#3: COUNTER
        ad[3:1] == 3'b100 ? prescaler_val :                  // CR#4: PRESCALER
        16'bz
    ) : 16'bz;
 
endmodule