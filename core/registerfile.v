`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/08/2025 02:58:21 PM
// Design Name: 
// Module Name: registerfile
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


module registerfile(
    input  clk,          // write clock
    input  we,           // write enable
    input  [3:0] wr_ad,  // write port addr
    input  [3:0] ad,     // read port addr
    input  [15:0] d,     // write data in
    output [15:0] wr_o,  // write port data out
    output [15:0] o    // read port data out
    );
   
     dist_mem_gen_0 regfile(
    .clk(clk),   // Clock
    .we(we),     // Write enable
    .a(wr_ad),   // Write address (4-bit)
    .d(d),       // Write data (16-bit)
    .dpra(ad),   // Read address (4-bit)
    .spo(wr_o),  // Data at write address
    .dpo(o)      // Data at read address
    );
    
endmodule
