`timescale 1ns / 1ps

module int_controller(
    input  clk,
    input  rst,
    input  [7:0] int_req_vector,
    input  [15:0] d_ad,
    input  [15:0] do,
    input         sw,
    output reg       int_req,
    output reg [3:0] int_req_id,
    output reg [1:0] winning_prio
);
// Priority array (8 peripherals, 2 bits each)
    reg [1:0] prio [7:0];
    wire nvic_sel = (d_ad[15:8] == 8'h83);

// Priority initialization and configuration
    always @(posedge clk) begin
        if (rst) begin
            prio[0] <= 2'b00;  // Máxima prioridade
            prio[1] <= 2'b01;
            prio[2] <= 2'b10;
            prio[3] <= 2'b11;
            prio[4] <= 2'b11;
            prio[5] <= 2'b11;
            prio[6] <= 2'b11;
            prio[7] <= 2'b11;
        end else if (sw && nvic_sel) begin
            prio[d_ad[3:1]] <= do[1:0];
        end
    end

// Combinational arbitration logic with preemption
    always @(*) begin
        int_req = 0;
        int_req_id = 0;
        winning_prio = 2'b11;
// Check each interrupt request bit
        if (int_req_vector[0] && prio[0] <= winning_prio) begin
            winning_prio = prio[0];
            int_req_id = 4'd0;
            int_req = 1;
        end
        if (int_req_vector[1] && prio[1] <= winning_prio) begin
            winning_prio = prio[1];
            int_req_id = 4'd1;
            int_req = 1;
        end
        if (int_req_vector[2] && prio[2] <= winning_prio) begin
            winning_prio = prio[2];
            int_req_id = 4'd2;
            int_req = 1;
        end
        if (int_req_vector[3] && prio[3] <= winning_prio) begin
            winning_prio = prio[3];
            int_req_id = 4'd3;
            int_req = 1;
        end
        if (int_req_vector[4] && prio[4] <= winning_prio) begin
            winning_prio = prio[4];
            int_req_id = 4'd4;
            int_req = 1;
        end
        if (int_req_vector[5] && prio[5] <= winning_prio) begin
            winning_prio = prio[5];
            int_req_id = 4'd5;
            int_req = 1;
        end
        if (int_req_vector[6] && prio[6] <= winning_prio) begin
            winning_prio = prio[6];
            int_req_id = 4'd6;
            int_req = 1;
        end
        if (int_req_vector[7] && prio[7] <= winning_prio) begin
            winning_prio = prio[7];
            int_req_id = 4'd7;
            int_req = 1;
        end
    end
endmodule


