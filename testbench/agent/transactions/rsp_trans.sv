class rsp_trans_c extends packet_base_trans_c;

  function new (string name = "");
    super.new(name);
  endfunction

  // Data Declaration according to Design Interface
  rand bit [7:0] out;

  `uvm_object_utils_begin(rsp_trans_c)
    `uvm_field_int(out, UVM_DEFAULT)  
  `uvm_object_utils_end

endclass