/********************************************************************************* 
  * Design Name     : Sequential Adder Reference Model used in Scoreboard
  * Function        : Convert in1/in2 data into 8 bit Data 
	* 									by using data from input monitor
  * File Name       : testbench/tb_env/ref_model.sv
  * Author          : Michael Su
  * Version         : 1.00
  * Date            : 2025-10-12
  *********************************************************************************/


class ref_model_c extends uvm_component;
	`uvm_component_utils(ref_model_c)
	
	// This Class construction
	function new(string name = "", uvm_component parent);
		super.new(name, parent);
	endfunction
	
	// Construct components under this class
	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction

	// Process Input Data to generate expected Data
	// m_input	: pass from scoreboard
	// m_exp 		: local generated handle and pass to scoreboard
	// use function, because it will be called by write function
	function void process_input(input		req_trans_c	m_input,
						 									output	rsp_trans_c	m_exp
	);

		// !!! IMPORTANT: Generate handle to prevent data overwritten
		// handle is still link to data even put into FIFO
		m_exp = rsp_trans_c::type_id::create("m_exp", this);

		//---------------------------------------------------------------------
		// Expected Data Calculation and put it into expect_fifo
		//---------------------------------------------------------------------
		// Assign to expected transaction
		m_exp.out 	= m_input.in1 + m_input.in2 ;
		m_exp.index	= m_input.index ;

		// Display Expected Result Message after Calculation
		`uvm_info("REF_MOD", 
							$sformatf("Expect#[%0d] in1[%0d] + in2[%0d] = out[%0d]", 
							m_exp.index, m_input.in1, m_input.in2, m_exp.out), 
							UVM_MEDIUM)

	endfunction

endclass