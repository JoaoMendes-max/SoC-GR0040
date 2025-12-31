`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/29/2025 12:11:09 PM
// Design Name: 
// Module Name: uart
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


`define IO
`define CN   31
`define CRAN 7
`define DN   15
`define SELN 7 

module uart(
    input  [`CN:0] ctrl,
    inout  [`DN:0] data,
    input  sel,
    output rdy,
    output int_req,
    input  rx,
    output tx
);

    wire clk, rst;
    wire [3:0] oe, we;
    wire [`CRAN:0] ad;
    
    ctrl_dec d(.ctrl(ctrl), .sel(sel),
               .clk(clk), .rst(rst), .oe(oe), .we(we), .ad(ad));
    
    assign rdy = sel;
    
    // Registos
    reg [7:0] tx_data_reg;
    reg [7:0] rx_data_reg;
    reg [15:0] baud_div_reg;
    
    reg rx_data_valid;
    reg rx_overrun;
    reg rx_frame_error;
    
    reg uart_en;
    reg tx_int_en;
    reg rx_int_en;
    
    // Baudrate Generator
    wire baud_tick;
    
    baudrate_gen baud_gen(
        .clk(clk),
        .rst(rst),
        .divisor(baud_div_reg),
        .tick(baud_tick)
    );
    
    // TX Engine
    wire tx_busy, tx_done;
    reg tx_start;
    
    uart_tx transmitter(
        .clk(clk),
        .rst(rst),
        .tick(baud_tick),
        .data_in(tx_data_reg),
        .start(tx_start),
        .tx(tx),
        .busy(tx_busy),
        .done(tx_done)
    );
    
    // RX Engine
    wire [7:0] rx_data_wire;
    wire rx_ready;
    wire rx_frame_err;
    
    uart_rx receiver(
        .clk(clk),
        .rst(rst),
        .tick(baud_tick),
        .rx(rx),
        .data_out(rx_data_wire),
        .ready(rx_ready),
        .frame_error(rx_frame_err)
    );
    
    // Lógica de Escrita (COM INICIALIZAÇÕES NO RESET)
    always @(posedge clk) begin
        if (rst) begin
            // INICIALIZAÇÕES AQUI (não em initial block)
            uart_en <= 1'b1;
            tx_int_en <= 1'b0;
            rx_int_en <= 1'b0;
            baud_div_reg <= 16'd325;  // 9600 baud @ 50MHz
            tx_start <= 1'b0;
            tx_data_reg <= 8'h00;
        end else begin
            tx_start <= 0;
            
            if (we[0] && sel) begin
                case (ad[3:1])
                    3'd0: begin  // 0x8400: TX_DATA
                        if (!tx_busy && uart_en) begin
                            tx_data_reg <= data[7:0];
                            tx_start <= 1;
                        end
                    end
                    
                    3'd3: begin  // 0x8406: CONTROL
                        uart_en   <= data[0];
                        tx_int_en <= data[1];
                        rx_int_en <= data[2];
                    end
                    
                    3'd4: begin  // 0x8408: BAUD_DIV (baixo)
                        baud_div_reg[7:0] <= data[7:0];
                    end
                endcase
            end
            
            if (we[1] && sel) begin
                case (ad[3:1])
                    3'd4: begin  // 0x8408: BAUD_DIV (alto)
                        baud_div_reg[15:8] <= data[15:8];
                    end
                endcase
            end
        end
    end
    
    // Lógica de Recepção (COM INICIALIZAÇÕES NO RESET)
    always @(posedge clk) begin
        if (rst) begin
            // INICIALIZAÇÕES AQUI
            rx_data_valid <= 1'b0;
            rx_overrun <= 1'b0;
            rx_frame_error <= 1'b0;
            rx_data_reg <= 8'h00;
        end else begin
            // Byte recebido
            if (rx_ready && uart_en) begin
                if (rx_data_valid) begin
                    // Overrun: CPU não leu a tempo
                    rx_overrun <= 1;
                end else begin
                    rx_data_reg <= rx_data_wire;
                    rx_data_valid <= 1;
                    rx_frame_error <= rx_frame_err;
                end
            end
            
            // Leitura limpa flags
            if (oe[0] && sel && ad[3:1] == 3'd1) begin
                rx_data_valid <= 0;
                rx_overrun <= 0;
                rx_frame_error <= 0;
            end
        end
    end
    
    // Lógica de Leitura
    wire [7:0] status_reg = {
        4'b0,
        rx_frame_error,  // Bit 3
        rx_overrun,      // Bit 2
        rx_data_valid,   // Bit 1: RX_READY
        tx_busy          // Bit 0: TX_BUSY
    };
    
    assign data[7:0] = (oe[0] && sel) ? 
                       (ad[3:1] == 3'd1 ? rx_data_reg :
                        ad[3:1] == 3'd2 ? status_reg :
                        ad[3:1] == 3'd3 ? {5'b0, rx_int_en, tx_int_en, uart_en} :
                        ad[3:1] == 3'd4 ? baud_div_reg[7:0] :
                        8'h00) : 8'bz;
    
    assign data[15:8] = (oe[1] && sel) ?
                        (ad[3:1] == 3'd4 ? baud_div_reg[15:8] : 8'h00)
                        : 8'bz;
    
    // Interrupções
    assign int_req = (tx_done && tx_int_en) || (rx_data_valid && rx_int_en);

endmodule
