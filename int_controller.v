`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/22/2025 11:00:46 AM
// Design Name: 
// Module Name: int_controller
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
/*
module nvic_completo(
    input  clk,
    input  rst,
    
    // Interface com periféricos
    input  [7:0] int_req_vector,
    
    // para saber se é o 83
    input  [15:0] d_ad,
    input  [15:0] do,
    input         sw,
    
    // 
    input         int_en,
    input         insn_ce,
    input  [15:0] i_ad,
    input  [15:0] insn,
    
    // Saídas para CPU
    output  reg      int_req,
    output [15:0] insn_int,
    output        zero_insn,
    output [3:0]  int_handler
);

    // -----------------------------------------------------------------
    // 1. ARBITRAGEM (EXATAMENTE igual ao int_controller original)
    // -----------------------------------------------------------------
    reg [1:0] prio [7:0];
    wire nvic_sel = (d_ad[15:8] == 8'h83);
    reg int;
    
    always @(posedge clk) begin
        if (rst) begin
            prio[0] <= 2'b00;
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
    
    reg [3:0] int_req_id_reg;
    reg [1:0] winning_prio_reg;
    
    always @(*) begin
        int_req = 0;
        int_req_id_reg = 0;
        winning_prio_reg = 2'b11;
        
        if (int_req_vector[0] && prio[0] <= winning_prio_reg) begin
            winning_prio_reg = prio[0];
            int_req_id_reg = 0;
            int_req = 1;
        end
        if (int_req_vector[1] && prio[1] <= winning_prio_reg) begin
            winning_prio_reg = prio[1];
            int_req_id_reg = 1;
            int_req = 1;
        end
        if (int_req_vector[2] && prio[2] <= winning_prio_reg) begin
            winning_prio_reg = prio[2];
            int_req_id_reg = 2;
            int_req = 1;
        end
        if (int_req_vector[3] && prio[3] <= winning_prio_reg) begin
            winning_prio_reg = prio[3];
            int_req_id_reg = 3;
            int_req = 1;
        end
        if (int_req_vector[4] && prio[4] <= winning_prio_reg) begin
            winning_prio_reg = prio[4];
            int_req_id_reg = 4;
            int_req = 1;
        end
        if (int_req_vector[5] && prio[5] <= winning_prio_reg) begin
            winning_prio_reg = prio[5];
            int_req_id_reg = 5;
            int_req = 1;
        end
        if (int_req_vector[6] && prio[6] <= winning_prio_reg) begin
            winning_prio_reg = prio[6];
            int_req_id_reg = 6;
            int_req = 1;
        end
        if (int_req_vector[7] && prio[7] <= winning_prio_reg) begin
            winning_prio_reg = prio[7];
            int_req_id_reg = 7;
            int_req = 1;
        end
    end
    
   
    
    reg int_active;
    reg [1:0] current_exec_prio;
    reg [1:0] prio_stack [0:3];
    reg [2:0] stack_ptr;
    
    // Deteção de borda
    reg int_req_last, int_pend;
    always @(posedge clk) begin
        if (rst) int_req_last <= 0;
        else int_req_last <= int_req;
    end
    
    // Lógica de preempção
    wire preemption = int_active && (winning_prio_reg < current_exec_prio);
    
    always @(posedge clk) begin
        if (rst) int_pend <= 0;
        else if (int) int_pend <= 0;
        else if (int_req && (~int_req_last || preemption))
            int_pend <= 1;
    end
    
    // Aceitar interrupção
    wire int_nxt = int_pend && int_en && ~int && (~int_active || preemption);
    
    assign zero_insn = int_nxt;
 
    always @(posedge clk) begin
        if (rst) int <= 0;
        else if (insn_ce) int <= int_nxt;
    end
    
    
    assign int_handler = {4{int_nxt}} & int_req_id_reg;
    
    
    reg exiting;
    
    always @(posedge clk) begin
        if (rst) begin
            int_active <= 0;
            exiting <= 0;
            stack_ptr <= 0;
            current_exec_prio <= 2'b11;
            prio_stack[0] <= 2'b11;
            prio_stack[1] <= 2'b11;
            prio_stack[2] <= 2'b11;
            prio_stack[3] <= 2'b11;
        end else if (insn_ce) begin
            // Detetar retorno (endereço 0x0000)
            if (i_ad == 16'h0000 && int_active) 
                exiting <= 1;
            else 
                exiting <= 0;
            
            // POP da stack
            if (exiting) begin
                if (stack_ptr > 0) begin
                    stack_ptr <= stack_ptr - 1;
                    current_exec_prio <= prio_stack[stack_ptr - 1];
                    if (stack_ptr == 3'd1) int_active <= 0;
                end else begin
                    int_active <= 0;
                    current_exec_prio <= 2'b11;
                end
            end
            // PUSH na stack
            else if (int_nxt) begin
                if (stack_ptr < 3'd4) begin
                    prio_stack[stack_ptr] <= current_exec_prio;
                    stack_ptr <= stack_ptr + 1;
                    current_exec_prio <= winning_prio_reg;
                    int_active <= 1;
                end
            end
        end
    end
    
   assign insn_int = insn | {int, 1'b0};
    
endmodule
*/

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
    // Array de prioridades (8 periféricos, 2 bits cada)
    reg [1:0] prio [7:0];
    wire nvic_sel = (d_ad[15:8] == 8'h83);

    // Inicialização e configuração de prioridades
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

    // Lógica combinatória de arbitragem com preempção
    always @(*) begin
        int_req = 0;
        int_req_id = 0;
        winning_prio = 2'b11;
        // Verifica cada bit do vetor de interrupções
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


