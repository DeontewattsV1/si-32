// ULX3S (ECP5 LFE5U-85F) top level: 25 MHz oscillator, FTDI serial TX at
// 115200 8N1 (core at 12.5 MHz from the PLL), LEDs show halt and a slice of the PC. btn[1] (F1) resets.
`default_nettype none
module top_ulx3s #(parameter INIT = "build/fpga/hello.hex32") (
  input  wire       clk_25mhz,
  input  wire [6:0] btn,
  output wire [7:0] led,
  output wire       ftdi_rxd,   // FPGA -> host serial
  output wire       wifi_gpio0  // keep the ESP32 from resetting the board
);
  assign wifi_gpio0 = 1'b1;
  // 25 MHz in -> 12.5 MHz core clock. nextpnr's best result for the 5-phase
  // wrapper was below 25 MHz (see results/fpga-ulx3s.txt), so the PLL halves it.
  localparam CLK_HZ = 12500000;
  wire clk, locked;
  si32_pll pll (.clkin(clk_25mhz), .clkout0(clk), .locked(locked));
  reg [7:0] por = 8'd0;
  always @(posedge clk) if (!por[7]) por <= por + 1'b1;
  wire rst = !por[7] || !locked || btn[1];
  wire halted; wire [31:0] pc;
  si32_fpga_soc #(.CLK_HZ(CLK_HZ), .BAUD(115200), .INIT(INIT)) soc (
    .clk(clk), .rst(rst), .tx(ftdi_rxd), .halted(halted), .pc_out(pc));
  assign led = {pc[7:2], !halted, halted};
endmodule
`default_nettype wire
