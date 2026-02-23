class req_trans_c extends packet_base_trans_c;
	
	function new (string name = "");
		super.new(name);
	endfunction

	// Data Declaration according to Design Interface
	rand bit[5:0] in1;
	rand bit[6:0] in2;

	// Flow Contronl Flag
	typedef enum {T_DATA, T_TRANS_END} cmd_t;
	
	rand cmd_t cmd;
	rand int repeat_cycles;

	`uvm_object_utils_begin (req_trans_c)
		`uvm_field_int(in1, UVM_DEFAULT);
		`uvm_field_int(in2, UVM_DEFAULT);
	`uvm_object_utils_end
endclass