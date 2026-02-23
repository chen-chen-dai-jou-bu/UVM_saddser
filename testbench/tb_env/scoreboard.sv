/*************************************************************************** 
  * Design Name     : Scoreboard for Sequential Adder (EX1)
  * Function        : Receive input(req) / output(rsp) transactions from
  *                   in_monitor/out_monitor, align them by FIFO, call
  *                   reference model to get expected value, then compare.
  *                   Also keep statistics and provide convert2string report.
  * File Name       : testbench/tb_env/scoreboard.sv
  ***************************************************************************/

// `uvm_analysis_imp_decl(_imon)
// `uvm_analysis_imp_decl(_omon)

class scoreboard_c extends uvm_scoreboard;
  `uvm_component_utils(scoreboard_c)

  // Two analysis imp ports to receive from input/output monitors
  uvm_analysis_imp_imon#(req_trans_c, scoreboard_c)  m_imp_imon;
  uvm_analysis_imp_omon#(rsp_trans_c, scoreboard_c)  m_imp_omon;

  // FIFO to store input transactions from input monitor
  uvm_tlm_fifo#(req_trans_c)  input_fifo;

  // Reference model
  ref_model_c  m_refmod;

  // Local handles
  req_trans_c  m_req;
  rsp_trans_c  m_rsp;

  // Variables for Convert2string / statistics report
  int total_trans;
  int total_match;
  int total_mismatch;

  function new(string name = "", uvm_component parent);
    super.new(name, parent);

    // Initialize variables during construction
    total_trans    = 0;
    total_match    = 0;
    total_mismatch = 0;
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // create local transaction handles
    m_req = req_trans_c::type_id::create("m_req", this);
    m_rsp = rsp_trans_c::type_id::create("m_rsp", this);

    // create ref model
    m_refmod = ref_model_c::type_id::create("m_refmod", this);

    // create input fifo (depth >= 2 because output is 1-cycle delayed)
    input_fifo = new("input_fifo", this, 2);

    // create analysis imps (suffix must match _imon/_omon)
    m_imp_imon = new("m_imp_imon", this);
    m_imp_omon = new("m_imp_omon", this);
  endfunction

  // ------------------------------------------------------------
  // write_imon: called when input monitor broadcasts req_trans_c
  // - store into input_fifo by try_put (non-blocking)
  // ------------------------------------------------------------
  virtual function void write_imon(req_trans_c tr_wr);
    `uvm_info("SCR",
              $sformatf("RCV from i_MON[%0d]: in1=%0d, in2=%0d",
                        tr_wr.index, tr_wr.in1, tr_wr.in2),
              UVM_NONE)

    // Put into FIFO (non-blocking; safe in function)
    if (!input_fifo.try_put(tr_wr)) begin
      `uvm_warning("SCR", "input_fifo is full, drop/overwrite may happen (consider bigger depth)")
    end
  endfunction

  // ------------------------------------------------------------
  // write_omon: called when output monitor broadcasts rsp_trans_c
  // - get matching input from input_fifo by try_get (non-blocking)
  // - call ref_model to compute expected output
  // - compare expected vs actual
  // - advance statistics counters (total_trans/match/mismatch)
  // ------------------------------------------------------------
virtual function void write_omon(rsp_trans_c tr_wr);
  req_trans_c  in_tr;
  rsp_trans_c  exp_tr;
  bit          got;

  `uvm_info("SCR",
            $sformatf("RCV from o_MON[%0d]: out=%0d",
                      tr_wr.index, tr_wr.out),
            UVM_NONE)

  got = input_fifo.try_get(in_tr);
  if (!got) begin
    `uvm_warning("SCR", "No input data in input_fifo when output arrives (FIFO empty)")
    return;
  end

  m_refmod.process_input(in_tr, exp_tr);
  total_trans++;

  if (tr_wr.out == exp_tr.out) begin
    `uvm_info("SCR",
              $sformatf("Pass: Trans#[%0d] Got=%0d, Exp=%0d",
                        tr_wr.index, tr_wr.out, exp_tr.out),
              UVM_NONE)
    total_match++;
  end
  else begin
    `uvm_info("SCR",
              $sformatf("Failed: Trans#[%0d] Got=%0d, Exp=%0d",
                        tr_wr.index, tr_wr.out, exp_tr.out),
              UVM_NONE)
    total_mismatch++;
  end
endfunction


  // ------------------------------------------------------------
  // Convert2String Implementation, used by report_phase
  // ------------------------------------------------------------
  virtual function string convert2string();
    real   match_rate;
    string s;

    // Rate Calculation
    match_rate = total_trans ? (total_match * 100.0 / total_trans) : 0;

    s = super.convert2string();
    s = {s, "\n"};
    s = {s, "============================================================\n"};
    s = {s, $sformatf("%0s Scoreboard Report\n", get_full_name())};
    s = {s, "============================================================\n"};
    s = {s, "Transaction Summary\n"};
    s = {s, $sformatf("Total      : %0d\n", total_trans)};
    s = {s, $sformatf("Match      : %0d(%0.2f%%)\n", total_match, match_rate)};
    s = {s, $sformatf("MisMatch   : %0d\n", total_mismatch)};
    s = {s, "------------------------------------------------------------\n"};

    return s;
  endfunction

endclass