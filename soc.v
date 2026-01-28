`timescale 1ns / 1ps

// on-chip peripheral bus defines
`define IO       // on-chip periphs enabled
`define CN   31  // ctrl bus MSB
`define CRAN 7   // control reg addr MSB
`define DN   15  // data bus MSB
`define SELN 7   // select bus MSB
 
`define AN 15
`define N  15

module soc(clk, rst, par_i,par_o,pwm_o,uart_tx,uart_rx);
  input  clk;         // clock
  input  rst;  
  input  [7:0] par_i; // parallel inputs
  output [7:0] par_o; // parallel outputs
  output pwm_o;
  output uart_tx;   
  input  uart_rx;   

  wire [`AN:0] i_ad;
  wire [`AN:0] d_ad;
 wire [`N:0]  insn, do;
  wire [`N:0]  ramdata;
  wire [`N:0] periphdata;
  wire  [`N:0]  data;
  wire  zero_insn;
  wire rdy, sw, sb, lw, lb;
  wire insn_ce;
  
   
  wire [7:0] int_req_vector;

 assign int_req_vector[7:5] = 3'b000;  // Bits 5,6,7 = 0
 assign int_req_vector[3:1] = 3'b000;  // Bits 1,2,3 = 0
 
  gr0041 p(
   .clk(clk), .rst(rst),
   .i_ad_rst(16'h0020),
   .insn_ce(insn_ce), .i_ad(i_ad),
   .insn(insn), .hit(~rst),
   .zero_insn(zero_insn),
   .d_ad(d_ad), .rdy(rdy),
   .sw(sw), .sb(sb), .do(do),
   .lw(lw), .lb(lb), .data(data),
   .int_req_vector(int_req_vector)
   );
 
  // rdy (wait state) control
  reg loaded; // load data in bram out regs
  always @(posedge clk)
    if (rst)
      loaded <= 0;
    else if (insn_ce)
      loaded <= 0;
    else
      loaded <= (lw|lb);

  wire io_nxt = d_ad[`AN];
  reg io; 
  always @(posedge clk)
    if (rst)
      io <= 0;
    else if (insn_ce)
      io <= 0;
    else
      io <= io_nxt;
  wire io_rdy;
  
  wire nvic_access = (d_ad[15:8] == 8'h83);
  
  assign rdy = ~io_nxt&~((lw|lb)&~loaded) | 
               io&io_rdy |
               nvic_access
               | rst;
  
  wire h_we = ~rst& ~io_nxt & (sw|sb&~d_ad[0]);
  wire l_we = ~rst& ~io_nxt & (sw|sb&d_ad[0]);
  wire [7:0] do_h = sw ? do[15:8] : do[7:0];
  wire [`N:0] di;
  
 
  ramh RAMH(
   .RSTA(zero_insn), .WEA(1'b0),
   .ENA(insn_ce), .CLK(clk),
   .ADDRA(i_ad[9:1]), .DIA(8'b0),
   .DOA(insn[15:8]),
   .RSTB(rst), .WEB(h_we),
   .ENB(1'b1),
   .ADDRB(d_ad[9:1]), .DIB(do_h),
   .DOB(di[15:8]));
 
  raml RAML(
   .RSTA(zero_insn), .WEA(1'b0),
   .ENA(insn_ce), .CLK(clk),
   .ADDRA(i_ad[9:1]), .DIA(8'b0),
   .DOA(insn[7:0]),
   .RSTB(rst), .WEB(l_we),
   .ENB(1'b1),
   .ADDRB(d_ad[9:1]), .DIB(do[7:0]),
   .DOB(di[7:0]));

 assign ramdata[15:8] = lw ? di[15:8] : 8'b0;
 assign ramdata[7:0]  = lw ? di[7:0] : 
                           (lb & d_ad[0])  ? di[7:0]  :
                           (lb & ~d_ad[0]) ? di[15:8] : 8'b0;
                           
wire swsb = sw | sb;
assign periphdata[7:0]  = swsb ? do[7:0] : 8'bz;
assign periphdata[15:8] = sb ? do[7:0]  :
                    sw ? do[15:8] : 
                    8'bz;
 
assign data= d_ad[`AN]? periphdata : ramdata;
                  
 reg [`AN:0] io_ad;
 always @(posedge clk) io_ad <= d_ad;
 wire [`CN:0] ctrl;
 wire [`SELN:0] sel;
  
 ctrl_enc enc(
    .clk(clk), .rst(rst), .io(io),
    .io_ad(io_ad), .lw(lw), .lb(lb), .sw(sw),
    .sb(sb), .ctrl(ctrl), .sel(sel));
	
 wire [`SELN:0] per_rdy;
 assign io_rdy  = | (sel & per_rdy);

 timer timer(
    .ctrl(ctrl), 
    .data(periphdata),
    .sel(sel[0]), 
    .rdy(per_rdy[0]),
    .int_req(int_req_vector[2]), 
    .i(1'b1)  
);
 
 pario par(
    .ctrl(ctrl), .data(periphdata),
    .sel(sel[1]), .rdy(per_rdy[1]),
    .i(par_i), .o(par_o));
 
 pwm pwm(
    .ctrl(ctrl), .data(periphdata),
    .sel(sel[2]), .rdy(per_rdy[2]),.pwm_o(pwm_o));
    
 uart uart_inst(
    .ctrl(ctrl),
    .data(periphdata),
    .sel(sel[4]),              // 0x8400-0x84FF
    .rdy(per_rdy[4]),
    .int_req(int_req_vector[0] ),
    .rx(uart_rx),
    .tx(uart_tx)
);

endmodule

 