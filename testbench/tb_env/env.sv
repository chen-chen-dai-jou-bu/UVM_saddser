class env_c extends uvm_env;

  `uvm_component_utils(env_c)

  agent_c        m_agt;
  scoreboard_c   m_sb;
  coverage_c     m_cov;

  function new(string name = "", uvm_component parent);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    m_agt = agent_c::type_id::create("m_agt", this);
    m_sb  = scoreboard_c::type_id::create("m_sb",  this);
    m_cov = coverage_c::type_id::create("m_cov", this);
  endfunction : build_phase

  // Connect phase: hook analysis ports between monitor, scoreboard, and coverage
  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // ----- Input Monitor connection
    // Feed input monitor's analysis port into the scoreboard's input imp
    m_agt.m_imon.m_ap.connect(m_sb.m_imp_imon);
    // Also feed the same monitor port into the coverage collector's imon
    m_agt.m_imon.m_ap.connect(m_cov.m_imp_imon);

    // ----- Output Monitor connection
    // Feed output monitor's analysis port into the scoreboard's imp port
    m_agt.m_omon.m_ap.connect(m_sb.m_imp_omon);
    // Also feed the same monitor port into the coverage collector's omon
    m_agt.m_omon.m_ap.connect(m_cov.m_imp_omon);
  endfunction : connect_phase

endclass