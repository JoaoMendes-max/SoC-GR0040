`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/29/2025 12:09:44 PM
// Design Name: 
// Module Name: uart_tx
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


module uart_tx(
    input clk,
    input rst,
    input tick,
    input [7:0] data_in,
    input start,
    output reg tx,
    output reg busy,
    output reg done
);

// TX FSM states
    localparam IDLE  = 3'd0;
    localparam START = 3'd1;
    localparam DATA  = 3'd2;
    localparam STOP  = 3'd3;
    
    reg [2:0] state;
    reg [7:0] shift_reg;
    reg [2:0] bit_count;
    reg [3:0] tick_count;
    
    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            tx <= 1'b1;
            busy <= 0;
            done <= 0;
            bit_count <= 0;
            tick_count <= 0;
            shift_reg <= 0;
        end else begin
            done <= 0;
            
            case (state)
                IDLE: begin
               // Wait for start; load data and begin start bit
                    tx <= 1'b1;
                    busy <= 0;
                    if (start) begin
                        shift_reg <= data_in;
                        state <= START;
                        busy <= 1;
                        tick_count <= 0;
                    end
                end
                START: begin
                  // Transmit start bit (0) for 16 ticks
                    tx <= 1'b0;
                    if (tick) begin
                        if (tick_count == 15) begin
                            tick_count <= 0;
                            bit_count <= 0;
                            state <= DATA;
                        end else begin
                            tick_count <= tick_count + 1;
                        end
                    end
                end
                
                DATA: begin
                // Transmit 8 data bits, LSB first (16 ticks per bit)
                    tx <= shift_reg[0];
                    if (tick) begin
                        if (tick_count == 15) begin
                            tick_count <= 0;
                            shift_reg <= {1'b0, shift_reg[7:1]}; // Shift right to next bit
                            if (bit_count == 7) begin
                                state <= STOP;
                            end else begin
                                bit_count <= bit_count + 1;
                            end
                        end else begin
                            tick_count <= tick_count + 1;
                        end
                    end
                end
                
                STOP: begin
                // Transmit stop bit (1) for 16 ticks, then finish
                    tx <= 1'b1;
                    if (tick) begin
                        if (tick_count == 15) begin
                            tick_count <= 0;
                            state <= IDLE;
                            done <= 1;
                        end else begin
                            tick_count <= tick_count + 1;
                        end
                    end
                end
                
                default: state <= IDLE;
            endcase
        end
    end

endmodule