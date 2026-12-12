// FPGA wrapper for the Si-32 gate netlist (ECP5 / ULX3S).
// The netlist is single-cycle with combinational memory reads; FPGA block RAM
// has registered reads. So this wrapper runs each instruction in 5 clocks:
//   F0 address RAM with pc        F1 latch instruction
//   F2 address RAM with addr      F3 latch load data (0 when re=0, CYCLES port)
//   F4 commit: RAM/UART write, core flip-flops clock-enabled (ce=1)
// RAM: 128 KiB (32K x 32, byte-writable) = the same map as web/si32-core.js.
// UART byte port 0x1F000 and decimal PRINT port 0x1F004 go out on a serial
// TX line; the core stalls in F4 while the transmitter is busy.
`include "si32_nff.vh"
`default_nettype none
module si32_fpga_soc #(
  parameter CLK_HZ = 25000000,
  parameter BAUD   = 115200,
  parameter INIT   = "build/fpga/hello.hex32"
)(
  input  wire clk,
  input  wire rst,
  output wire tx,
  output wire halted,
  output wire [31:0] pc_out
);
  localparam WORDS = 32768;
  reg [31:0] ram [0:WORDS-1];
  initial $readmemh(INIT, ram);

  reg  [2:0]  ph;
  reg  [31:0] instr_r, rdata_r, cycles, q;
  reg         halt_r;
  wire [31:0] pc, addr, wdata;
  wire [3:0]  mask;
  wire        we, re, halt;
  wire [`SI32_NFF-1:0] state_unused;
  wire        stall;
  wire        commit;

  si32_core core (.clk(clk), .rst(rst), .ce(commit), .instr(instr_r), .mem_rdata(rdata_r),
                  .pc(pc), .addr(addr), .wdata(wdata), .mask(mask), .we(we), .re(re), .halt(halt), .stall(stall),
                  .state(state_unused));

  // ---- block RAM: one port, registered read, byte-enable write ----
  wire [31:0] wa = {addr[31:2], 2'b00};
  wire        to_ram = we && !(wa + 32'd3 >= 32'h20000 || wa >= 32'h1F000);
  wire [14:0] ra = (ph == 3'd0) ? pc[16:2] : addr[16:2];
  wire        ram_we = commit && to_ram;
  always @(posedge clk) begin
    if (ram_we) begin
      if (mask[0]) ram[addr[16:2]][7:0]   <= wdata[7:0];
      if (mask[1]) ram[addr[16:2]][15:8]  <= wdata[15:8];
      if (mask[2]) ram[addr[16:2]][23:16] <= wdata[23:16];
      if (mask[3]) ram[addr[16:2]][31:24] <= wdata[31:24];
    end
    q <= ram[ra];
  end
  // address checks mirror Bus.read32: CYCLES port, out-of-range reads return 0
  function [31:0] fixup(input [31:0] a_in, input [31:0] word);
    reg [31:0] a;
    begin
      a = {a_in[31:2], 2'b00};
      if (a == 32'h1F008) fixup = cycles;
      else if (a + 32'd3 >= 32'h20000) fixup = 32'h0;
      else fixup = word;
    end
  endfunction
  reg [31:0] pc_l, addr_l;

  // ---- serial output: byte port and decimal print ----
  wire is_uart  = we && wa == 32'h1F000;
  wire is_print = we && wa == 32'h1F004 && mask == 4'hF;
  reg  [7:0] ubyte;
  always @* begin
    if (mask[0]) ubyte = wdata[7:0];
    else if (mask[1]) ubyte = wdata[15:8];
    else if (mask[2]) ubyte = wdata[23:16];
    else ubyte = wdata[31:24];
  end
  wire       tx_busy;
  reg        tx_go; reg [7:0] tx_byte;
  si32_uart_tx #(.DIV(CLK_HZ / BAUD)) utx (.clk(clk), .rst(rst), .go(tx_go), .data(tx_byte), .busy(tx_busy), .tx(tx));
  // decimal printer: sign, then repeated subtraction of powers of ten
  reg        pr_act, pr_sig;
  reg [31:0] pr_val; reg [3:0] pr_k, pr_digit;
  function [31:0] pow10(input [3:0] k);
    case (k)
      4'd9: pow10 = 32'd1000000000; 4'd8: pow10 = 32'd100000000; 4'd7: pow10 = 32'd10000000;
      4'd6: pow10 = 32'd1000000;    4'd5: pow10 = 32'd100000;    4'd4: pow10 = 32'd10000;
      4'd3: pow10 = 32'd1000;       4'd2: pow10 = 32'd100;       4'd1: pow10 = 32'd10;
      default: pow10 = 32'd1;
    endcase
  endfunction
  wire io_idle = !tx_busy && !tx_go && !pr_act;
  assign commit = (ph == 3'd4) && !halt_r && io_idle;

  always @(posedge clk) begin
    tx_go <= 1'b0;
    if (rst) begin
      ph <= 0; cycles <= 0; halt_r <= 0; pr_act <= 0; instr_r <= 0; rdata_r <= 0;
    end else begin
      case (ph)
        3'd0: begin pc_l <= pc; ph <= 3'd1; end
        3'd1: begin instr_r <= fixup(pc_l, q); ph <= 3'd2; end
        3'd2: begin addr_l <= addr; ph <= 3'd3; end
        3'd3: begin rdata_r <= re ? fixup(addr_l, q) : 32'h0; ph <= 3'd4; end
        default: if (commit) begin
          if (!stall) cycles <= cycles + 1;
          if (halt) halt_r <= 1'b1;
          if (is_uart) begin tx_byte <= ubyte; tx_go <= 1'b1; end
          if (is_print) begin
            pr_act <= 1'b1; pr_k <= 4'd9; pr_digit <= 0; pr_sig <= 1'b0;
            if (wdata[31]) begin pr_val <= -wdata; tx_byte <= "-"; tx_go <= 1'b1; end
            else pr_val <= wdata;
          end
          ph <= 3'd0;
        end
      endcase
      // decimal printer runs while the core waits in F4
      if (pr_act && !tx_busy && !tx_go) begin
        if (pr_val >= pow10(pr_k)) begin pr_val <= pr_val - pow10(pr_k); pr_digit <= pr_digit + 1; end
        else begin
          if (pr_digit != 0 || pr_sig || pr_k == 0) begin tx_byte <= "0" + {4'd0, pr_digit}; tx_go <= 1'b1; pr_sig <= 1'b1; end
          pr_digit <= 0;
          if (pr_k == 0) pr_act <= 1'b0; else pr_k <= pr_k - 1;
        end
      end
    end
  end
  assign halted = halt_r;
  assign pc_out = pc;
endmodule

// 8N1 serial transmitter
module si32_uart_tx #(parameter DIV = 217)(
  input wire clk, input wire rst, input wire go, input wire [7:0] data, output wire busy, output reg tx);
  localparam integer LASTI = DIV - 1;
  localparam [15:0] LAST = LASTI[15:0];
  reg [9:0] sh; reg [3:0] n; reg [15:0] cnt;
  assign busy = n != 0;
  initial tx = 1'b1;
  always @(posedge clk) begin
    if (rst) begin n <= 0; tx <= 1'b1; cnt <= 0; end
    else if (n == 0) begin
      tx <= 1'b1;
      if (go) begin sh <= {1'b1, data, 1'b0}; n <= 4'd10; cnt <= 0; end
    end else if (cnt == LAST) begin cnt <= 0; sh <= {1'b1, sh[9:1]}; n <= n - 1; end
    else cnt <= cnt + 1;
    if (n != 0) tx <= sh[0];
  end
endmodule
`default_nettype wire
