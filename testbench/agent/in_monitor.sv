/*************************************************************************** 
  * Design Name     : input Monitor for Sequential Adder
  * Function        : Capture input Signal of SADDER and Broadcast
  * File Name       : testbench/agent/in_monitor.sv
  * Author          : Michael Su, Senior Consultant, SiCADA
  * Version         : 1.00
  * Date            : 2025-10-10
  ***************************************************************************/

//---------------------------------------------------------------------
// input Monitor class definition:
// - Samples DUT inputs at the rising edge of clock
// - Broadcasts the response transaction via analysis port 
// 	 every transaction 
//---------------------------------------------------------------------
class in_monitor_c extends uvm_monitor;
  `uvm_component_utils(in_monitor_c)  // Register this monitor with the UVM factory

  // Transaction object to store sampled signal values
  req_trans_c													m_req;

  // Virtual interface handle to the full sadder_intf instance.
  // Even though modports only expose in1/in2/out, the agent still
  // obtains the entire interface object (clk, in1, in2, out).
  // This lets us do @(posedge sadder_vif.clk) directly.
  virtual sadder_intf     						vif;

  // Analysis port for broadcasting transactions to scoreboard/coverage
  uvm_analysis_port#(req_trans_c)     m_ap;

  // Constructor: name and parent passed to base class
  function new(string name = "", uvm_component parent);
    super.new(name, parent);
  endfunction

  // Build phase: create transaction object
	// retrieve virtual interface, create analysis port
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    // Retrieve the sadder_intf (including clk) from the config DB
    if (!uvm_config_db#(virtual sadder_intf)::get(this, "", "sadder_vif", vif)) begin
      `uvm_error("i_MON", "Failed to get sadder_vif from config_db")
    end
    // Create the analysis port for this monitor
    m_ap  = new("m_ap", this);
  endfunction

  // Run phase: continuously sample DUT signals and publish transactions
  virtual task run_phase(uvm_phase phase);
		// Declare a local variable
		int			index = 0 ; 

		// Wait until reset signal de-asserts to monitor input
		wait (vif.rst_n === 1) ;

    forever begin
      // Sample on each rising edge of the 50 MHz clock
      @(posedge vif.clk);
    	// Instantiate a local req_trans_c object for sampling
			// input monitor control the life cycle of transaction
    	m_req     = req_trans_c::type_id::create("m_req", this);

      // Blocking assignments sample the current interface values
      m_req.in1 = vif.in1;
      m_req.in2 = vif.in2;

			// Use the member in packet_base_trans_c
			m_req.index	= index ;

      `uvm_info("i_MON",
        				$sformatf("DUT input#[%0d]: in1=%0d, in2=%0d", 
								m_req.index, m_req.in1, m_req.in2),
        				UVM_NONE)

      // Send the sampled transaction downstream
      m_ap.write(m_req);
			index++ ;
    end
  endtask

endclass