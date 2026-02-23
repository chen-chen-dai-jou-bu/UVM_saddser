/***************************************************************************
 * Design Name       : SADDER Interface
 * Function          : Interface for Sequential Adder, carries clock and reset
 * File Name         : testbench/interfaces/sadder_intf.sv
 ****************************************************************************/

`ifndef SADDER_INTF__SV
`define SADDER_INTF__SV

// Interface carrying clock/reset from TB
interface sadder_intf (
  input logic clk,       // Clock signal from testbench
  input logic rst_n       // Active-low reset from testbench
);

  // Data signals
  logic [5:0] in1;        // 1st operand
  logic [6:0] in2;        // 2nd operand
  logic [7:0] out;        // Sum result

  // DUT modport
  modport dut (
    input  clk,
    input  rst_n,
    input  in1,
    input  in2,
    output out
  );

  // TB/UVM modport (driver/monitor side)
  modport tb (
    input  clk,
    input  rst_n,
    input  out,
    output in1,
    output in2
  );

endinterface : sadder_intf

`endif  // SADDER_INTF__SV