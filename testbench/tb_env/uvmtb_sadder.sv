//-----------------------------------------------------------------------------
// File Name : testbench/tb_env/uvmtb_sadder.sv
// Function  : Top-level UVM testbench for Sequential Adder (SADDER)
// Steps     :
//   1) Generate clk / rst_n
//   2) Instantiate sadder_intf sadder_if(clk, rst_n)
//   3) Instantiate DUT
//   4) Register interface into uvm_config_db
//   5) run_test()
//-----------------------------------------------------------------------------

`timescale 1ns/1ps

module uvmtb_sadder;

  // Clock / Reset
  logic clk;
  logic rst_n;

  // Drive clock: 50 MHz (period = 20ns, half-period = 10ns)
  initial begin
    clk = 0;
    forever #10 clk = ~clk;
  end

  // Drive reset: assert low for two 50 MHz clock cycles (40 ns)
  initial begin
    rst_n = 0;
    #40 rst_n = 1;
  end

  // Instantiate the sadder interface (add clk and reset signals)
  sadder_intf sadder_if(.clk(clk), .rst_n(rst_n));

  // --------------------------------------------------------------------------
  // Instantiate DUT
  // --------------------------------------------------------------------------
  sadder dut (
    .clk   (clk),
    .rst_n (rst_n),
    .in1   (sadder_if.in1),
    .in2   (sadder_if.in2),
    .out   (sadder_if.out)
  );

  // --------------------------------------------------------------------------
  // Register virtual interface into UVM config DB, then run test
  // --------------------------------------------------------------------------
  initial begin
    uvm_config_db#(virtual sadder_intf)::set(null, "*", "sadder_vif", sadder_if);
    run_test();
  end

endmodule