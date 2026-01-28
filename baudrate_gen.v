`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/29/2025 12:09:15 PM
// Design Name: 
// Module Name: baudrate_gen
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

module baudrate_gen(
    input clk,
    input rst,
    input [15:0] divisor,
    output reg tick
);

    reg [15:0] counter;
    // Generate single-cycle tick every 'divisor' clocks
    always @(posedge clk) begin
        if (rst) begin
            counter <= 0;
            tick <= 0;
        end else begin
            if (divisor == 0) begin
                tick <= 0;
                counter <= 0;
            end else if (counter >= (divisor - 1)) begin
                counter <= 0;
                tick <= 1;
            end else begin
                counter <= counter + 1;
                tick <= 0;
            end
        end
    end

endmodule