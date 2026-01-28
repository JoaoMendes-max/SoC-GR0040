`timescale 1ns / 1ps

`define AN   15
`define IN   15
`define N    15
`define AN   15
`define IN   15
`define N    15

module gr0041(
    input  clk,
    input  rst,
    input  [`AN:0] i_ad_rst,
    input  [7:0] int_req_vector,
    output insn_ce,
    output [`AN:0] i_ad,
    input  [`IN:0] insn,
    input  hit,
    output zero_insn,
    output [`AN:0] d_ad,
    input  rdy,
    output sw, sb,
    output [`N:0] do,
    output lw, lb,
    input  [`N:0] data
);
    wire int_en;
    reg int;
    reg int_active;
    reg exiting;
    wire int_req;
    wire [3:0] int_req_id;
    wire [1:0] winning_prio;

    // Priority stack
    reg [1:0] current_exec_prio;
    reg [1:0] prio_stack [0:3];
    reg [1:0] stack_ptr;

    // int_req edge detection
    reg int_req_last, int_pend;
    always @(posedge clk) begin
        if (rst) int_req_last <= 0;
        else int_req_last <= int_req;
    end

    // Preemption: pending if a higher-priority interrupt arrives
    wire preemption = int_active && (winning_prio < current_exec_prio);
    always @(posedge clk) begin
        if (rst) int_pend <= 0;
        else if (int) int_pend <= 0;
        else if (int_req && (~int_req_last || preemption))
            int_pend <= 1;
    end

    // Accept interrupt if none is active, or if preempting
    wire int_nxt = int_pend && int_en && ~int && (~int_active || preemption);
    assign zero_insn = int_nxt;
    wire [`N:0] insn_int = insn | {int, 1'b0};
    wire [3:0] int_handler = {4{int_nxt}} & int_req_id;

    always @(posedge clk) begin
        if (rst) int <= 0;
        else if (insn_ce) int <= int_nxt;
    end

    // Priority stack state: push on entry, pop on return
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
            // Detect interrupt return (address 0x0000)
            if (i_ad == 16'h0000 && int_active) exiting <= 1;
            else exiting <= 0;

            // Pop stack on return
            if (exiting) begin
                if (stack_ptr > 0) begin
                    stack_ptr <= stack_ptr - 1;
                    current_exec_prio <= prio_stack[stack_ptr - 1];
                    if (stack_ptr == 1) int_active <= 0;
                end else begin
                    int_active <= 0;
                    current_exec_prio <= 2'b11;
                end
            end
            // Push stack on new interrupt entry
            else if (int_nxt) begin
                if (stack_ptr < 4) begin
                    prio_stack[stack_ptr] <= current_exec_prio;
                    stack_ptr <= stack_ptr + 1;
                    current_exec_prio <= winning_prio;
                    int_active <= 1;
                end
            end
        end
    end

    // Instances
    int_controller NVIC (
        .clk(clk),
        .rst(rst),
        .int_req_vector(int_req_vector),
        .d_ad(d_ad),
        .do(do),
        .sw(sw),
        .int_req(int_req),
        .int_req_id(int_req_id),
        .winning_prio(winning_prio)
    );

    gr0040 p(
        .clk(clk), .rst(rst), .int_handler(int_handler),
        .i_ad_rst(i_ad_rst),
        .insn_ce(insn_ce), .i_ad(i_ad),
        .insn(insn_int), .hit(hit | int),
        .int_en(int_en),
        .d_ad(d_ad), .rdy(rdy),
        .sw(sw), .sb(sb), .do(do),
        .lw(lw), .lb(lb), .data(data)
    );
endmodule
