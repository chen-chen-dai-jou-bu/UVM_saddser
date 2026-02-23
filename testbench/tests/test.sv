//-----------------------------------------------------------------------------
// File Name : testbench/tests/test.sv
// Function  : UVM test for Sequential Adder (EX1)
// NOTE      : test class is NOT included in sadder_vip_pkg, so we must
//             include/import here.
//-----------------------------------------------------------------------------

`include "uvm_macros.svh"        // Include Standard UVM macros
import uvm_pkg::*;               // Import UVM base classes & macros
import sadder_vip_pkg::*;        // Import sadder relative classes and macros

class test extends uvm_test;
  `uvm_component_utils(test)     // Register this test with the UVM factory

  // Environment and sequence handles
  env_c       m_env;
  sequence_c  m_seq;

  int  covered_bins, total_bins;
  real coverage_percent = 0.00;

  function new(string name = "", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    m_env = env_c::type_id::create("m_env", this);
    m_seq = sequence_c::type_id::create("m_seq");
  endfunction

  virtual task main_phase(uvm_phase phase);
    phase.raise_objection(this);

    // loop until overall coverage == 100%
    while (m_env.m_cov.covgrp.get_coverage() < 100.0) begin
      `uvm_info("MAIN",
                $sformatf("Coverage = %0.2f %%",
                          m_env.m_cov.covgrp.get_coverage()),
                UVM_NONE)

      m_seq.start(m_env.m_agt.m_sqr);
      #10;
    end

    phase.drop_objection(this);
  endtask

  // Shutdown phase: collect and report final coverage statistics
  virtual task shutdown_phase(uvm_phase phase);

    // Retrieve covered bins, total bins, and overall coverage percent
    coverage_percent =
      m_env.m_cov.covgrp.get_inst_coverage(covered_bins, total_bins);

    // IMPORTANT: use keywords for grading purposes (ALL UPPERCASE)
    `uvm_info("TEST",
              $sformatf("INST Coverage = %0.2f %% --> Covered = %0d, Total = %0d",
                        coverage_percent, covered_bins, total_bins),
              UVM_NONE)

    // Report coverage of each coverpoint group (ALL UPPERCASE)
    `uvm_info("TEST",
              $sformatf("COV_P1 Coverage = %0.2f %%",
                        m_env.m_cov.covgrp.cov_p1.get_coverage()),
              UVM_NONE)

    `uvm_info("TEST",
              $sformatf("COV_P2 Coverage = %0.2f %%",
                        m_env.m_cov.covgrp.cov_p2.get_coverage()),
              UVM_NONE)

    `uvm_info("TEST",
              $sformatf("COV_P3 Coverage = %0.2f %%",
                        m_env.m_cov.covgrp.cov_p3.get_coverage()),
              UVM_NONE)

    `uvm_info("TEST",
              $sformatf("P1XP2_Coverage = %0.2f %%",
                        m_env.m_cov.covgrp.p1Xp2.get_coverage()),
              UVM_NONE)

  endtask

  // Report phase: print scoreboard statistics (convert2string)
  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("TEST", m_env.m_sb.convert2string(), UVM_NONE)
  endfunction

endclass


XXXXXXXXXXXXXXXXXXXXXX