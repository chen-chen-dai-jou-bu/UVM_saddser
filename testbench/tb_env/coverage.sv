/*************************************************************************** 
  * Design Name     : Coverage Collector for Sequential Adder (EX1)
  * Function        : Receive transactions from both input/output monitors
  *                   and sample covergroup
  * File Name       : testbench/tb_env/coverage.sv
  * Author          : (follow your project header style)
  * Version         : 1.00
  ***************************************************************************/

//---------------------------------------------------------------------
// Declare suffix for both input and output monitor write function
// NOTE: suffix name must match the imp port name suffix exactly
//---------------------------------------------------------------------
// `uvm_analysis_imp_decl(_imon)
// `uvm_analysis_imp_decl(_omon)

//---------------------------------------------------------------------
// coverage class definition (extends uvm_component)
// - Receives req_trans_c from input monitor via write_imon()
// - Receives rsp_trans_c from output monitor via write_omon()
// - Samples covergroup (covgrp) on each received transaction
//---------------------------------------------------------------------
class coverage_c extends uvm_component;
  `uvm_component_utils(coverage_c)  // Register this component with the UVM factory

  // Declare two imp ports with suffix to receive data from both monitors
  // for input monitor
  uvm_analysis_imp_imon#(req_trans_c, coverage_c)  m_imp_imon;
  // for output monitor
  uvm_analysis_imp_omon#(rsp_trans_c, coverage_c)  m_imp_omon;

  // Change Single Transaction to 2 transaction types
  req_trans_c  m_req;
  rsp_trans_c  m_rsp;

  // transaction counters (optional but shown in lecture)
  int req_trans_cnt = 0;
  int rsp_trans_cnt = 0;

  // Define Coverage Group with a parameterizable number of bins
  covergroup covgrp (int bin_num);
    option.per_instance = 1;   // get_inst_coverage / per-instance reporting
    option.auto_bin_max = bin_num;

    // Use m_req for cov_p1 and cov_p2
    // Coverpoint for the first operand 'in1'
    cov_p1 : coverpoint m_req.in1 {
      bins in1_min      = {0};
      bins in1_max      = {63};
      bins in1_low      = {[1:31]};
      bins in1_others[] = {[32:62]};
    }

    // Coverpoint for the second operand 'in2'
    cov_p2 : coverpoint m_req.in2;

    // Use m_rsp for cov_p3
    // Coverpoint for the result 'out'
    cov_p3 : coverpoint m_rsp.out {
      bins low              = {[0:127]};
      bins high             = {[128:190]};
      ignore_bins reserve   = {[224:255]};   // Just Ignore
      illegal_bins error    = {[191:223]};   // Error if Hit
    }

    // Cross coverage between in1 and in2
    p1Xp2 : cross cov_p1, cov_p2;
  endgroup

  function new(string name = "", uvm_component parent);
    super.new(name, parent);
    covgrp = new(32);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create analysis imp ports (suffix names must match _imon/_omon)
    m_imp_imon = new("m_imp_imon", this);
    m_imp_omon = new("m_imp_omon", this);

    // Create local transaction handles (optional; we overwrite by assignment in write)
    m_req = req_trans_c::type_id::create("m_req", this);
    m_rsp = rsp_trans_c::type_id::create("m_rsp", this);
  endfunction

  // Input Monitor Write callback: automatically invoked on each req transaction
  virtual function void write_imon(req_trans_c t);
    m_req = t;            // Store the incoming transaction
    req_trans_cnt++;      // Increment transaction counter
    `uvm_info("COV",
              $sformatf("Input Transaction Count %0d", req_trans_cnt),
              UVM_MEDIUM)
    covgrp.sample();      // Sample all defined coverpoints
  endfunction

  // Output Monitor Write callback: automatically invoked on each rsp transaction
  virtual function void write_omon(rsp_trans_c t);
    m_rsp = t;            // Store the incoming transaction
    rsp_trans_cnt++;      // Increment transaction counter
    `uvm_info("COV",
              $sformatf("Output Transaction Count %0d", rsp_trans_cnt),
              UVM_MEDIUM)
    covgrp.sample();      // Sample all defined coverpoints
  endfunction

endclass