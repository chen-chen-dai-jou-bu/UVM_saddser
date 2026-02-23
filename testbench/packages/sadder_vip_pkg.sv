//-----------------------------------------------------------------------------
// File Name : testbench/packages/sadder_vip_pkg.sv
// Function  : Manage compile order for all TB SystemVerilog files
// NOTE      : DO NOT include test classes in this package
//-----------------------------------------------------------------------------

package sadder_vip_pkg;

  `include "uvm_macros.svh"     // Include Standard UVM macros
  import uvm_pkg::*;            // Import UVM base classes & macros

  // ---------- Common used for typedef (must put on top) ----------
  // N/A in this case

  // ---------- Common used (must put right after typedef) ----------
  // share uvm_analysis_imp_decl(_imon/_omon) etc.
  `include "packages/common.svh"
  `include "packages/packet_base_trans.sv"

  // ---------- Transactions and Sequence (must come first) ----------
  // put req transaction at the first
  `include "agent/transactions/req_trans.sv"
  `include "agent/transactions/rsp_trans.sv"
  `include "agent/sequences/sequence.sv"

  // ---------- agent ----------
  // interface is used by driver/monitors, include before them
  // `include "interfaces/sadder_intf.sv"

  // driver / monitors / agent
  `include "agent/driver.sv"
  `include "agent/in_monitor.sv"
  `include "agent/out_monitor.sv"
  `include "agent/agent.sv"

  // ---------- Scoreboard and Environment ----------
  // include reference model, scoreboard, coverage and env with proper order
  `include "tb_env/ref_model.sv"
  `include "tb_env/coverage.sv"
  `include "tb_env/scoreboard.sv"
  `include "tb_env/env.sv"

  // DO NOT include test.sv in package

endpackage : sadder_vip_pkg