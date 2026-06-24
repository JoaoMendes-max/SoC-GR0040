`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/29/2025 12:10:28 PM
// Design Name: 
// Module Name: uart_rx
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


module uart_rx(
    input clk,
    input rst,
    input tick,
    input rx,
    output reg [7:0] data_out,
    output reg ready,
    output reg frame_error
);
// RX FSM states
    localparam IDLE  = 3'd0;
    localparam START = 3'd1;
    localparam DATA  = 3'd2;
    localparam STOP  = 3'd3;
    
    reg [2:0] state;
    reg [7:0] shift_reg;
    reg [2:0] bit_count;
    reg [3:0] tick_count;
    
// RX input synchronization (3-FF synchronizer)
    reg [2:0] rx_sync;
    wire rx_synced = rx_sync[2];
    
    always @(posedge clk) begin
        if (rst) begin
            rx_sync <= 3'b111;
        end else begin
            rx_sync <= {rx_sync[1:0], rx};
        end
    end
    
    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            ready <= 0;
            frame_error <= 0;
            bit_count <= 0;
            tick_count <= 0;
            data_out <= 0;
            shift_reg <= 0;
        end else begin
            ready <= 0;  
            
            case (state)
                IDLE: begin
                    frame_error <= 0;
                    if (rx_synced == 1'b0) begin
                        state <= START;
                        tick_count <= 0;
                    end
                end
                
                START: begin
                    if (tick) begin
// Validate start bit (noise filter at mid-bit)
                        if (tick_count == 8) begin
                            if (rx_synced == 1'b1) begin
                                state <= IDLE;       
                                tick_count <= 0;
                            end else begin
                                tick_count <= tick_count + 1;
                            end
                        end 
                        
                        else if (tick_count == 15) begin
                             state <= DATA;          
                             tick_count <= 0;        
                             bit_count <= 0;
                        end 
                        
                        else begin
                            tick_count <= tick_count + 1;
                        end
                    end
                end 
                   
                
                DATA: begin
                    if (tick) begin
                        if (tick_count == 8) begin
                            shift_reg <= {rx_synced, shift_reg[7:1]};
                        end
                        
                        if (tick_count == 15) begin
                            tick_count <= 0;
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
                    if (tick) begin
                        if (tick_count == 8) begin
                            if (rx_synced == 1'b1) begin
                                data_out <= shift_reg;
                                frame_error <= 0;
                                ready <= 1;
                            end else begin
                                data_out <= shift_reg;
                                frame_error <= 1;
                                ready <= 1;
                            end
                        end
                        
                        if (tick_count == 15) begin
                            tick_count <= 0;
                            state <= IDLE;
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