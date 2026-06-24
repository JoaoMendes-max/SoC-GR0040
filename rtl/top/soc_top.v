`timescale 1ns / 1ps

module soc_top(
    input        sysclk,    // Clock de 125MHz da board
    input  [3:0] sw,        // Switches
    input  [3:0] btn,       // Buttons
    output [3:0] led,       // LEDs
    output       pwm_o,     // Saída PWM
    output       uart_tx,   // UART TX
    input        uart_rx    // UART RX
);

    wire clk_50M;
    wire locked;
    wire rst;

    assign rst = btn[0] | ~locked;


    // Input: 125.000 MHz
    // Output: 50.000 MHz
    clk_wiz_0 clk_gen (
        .clk_out1(clk_50M),
        .reset(1'b0),       
        .locked(locked),    
        .clk_in1(sysclk)
    );

    wire [7:0] soc_par_o;
    
    soc u_soc (
        .clk(clk_50M),
        .rst(rst),
        .par_i({btn[3:0], sw[3:0]}), 
        .par_o(soc_par_o),
        .pwm_o(pwm_o),
        .uart_tx(uart_tx),
        .uart_rx(uart_rx)
    );

    assign led = soc_par_o[3:0];

endmodule