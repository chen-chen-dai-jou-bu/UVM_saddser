/*************************************************************************** 
  * Design Name     : Agent for Sequential Adder
  * Function        : Create sequencer/driver and split monitors (in/out)
  * File Name       : testbench/agent/agent.sv
  * Author          : (follow your project header style)
  * Version         : 1.00
  ***************************************************************************/
class agent_c extends uvm_agent;
  `uvm_component_utils(agent_c)

  driver_c                    m_drv;
  uvm_sequencer#(req_trans_c)  m_sqr;

  // Split original monitor_c into two monitors
  in_monitor_c                m_imon;
  out_monitor_c               m_omon;

  function new(string name = "", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create driver & sequencer
    m_drv  = driver_c::type_id::create("m_drv", this);
    m_sqr  = uvm_sequencer#(req_trans_c)::type_id::create("m_sqr", this);

    // Create input/output monitors here
    m_imon = in_monitor_c::type_id::create("m_imon", this);
    m_omon = out_monitor_c::type_id::create("m_omon", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // Connect Driver to Sequencer thru seq_item_port
    m_drv.seq_item_port.connect(m_sqr.seq_item_export);
  endfunction

endclass