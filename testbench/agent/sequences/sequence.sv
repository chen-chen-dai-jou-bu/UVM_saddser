class sequence_c extends uvm_sequence#(req_trans_c);
  `uvm_object_utils(sequence_c)   // Register this sequence with the UVM factory

  // Transaction object to hold item data
  req_trans_c m_req;

  // Constructor: pass name to base class
  function new(string name = "");
    super.new(name);
  endfunction

  // Main sequence body: generate and send multiple atomic transaction to
  // driver. Whole statements inside body() task will be executed
  virtual task body();
    // Generate 5 random transactions per sequence
    for (int i = 0; i < 5; i++) begin

      // Sequence is the owner of transaction life cycle
      // Every transaction has its own physical instance
      m_req = req_trans_c::type_id::create("m_req");

      m_req.randomize();   // Randomize the transaction fields (in1, in2)

      // ----- New for sequential adder
      m_req.cmd = req_trans_c::T_DATA;   // To inform driver this is DATA Type
      `uvm_info("SEQ",
                $sformatf("SEQ: in1 = %0d, in2 = %0d", m_req.in1, m_req.in2),
                UVM_NONE
      )
      start_item(m_req);   // Request a new item from the sequencer
      finish_item(m_req);  // Send the item to the driver
    end

    // ----- New for sequential adder
    m_req.cmd           = req_trans_c::T_TRANS_END; // inform driver end of transaction
    m_req.repeat_cycles = 10;                       // to repeat 10 cycles
    m_req.in1           = 0;                        // Put in1 as 0 after END
    m_req.in2           = 0;                        // Put in2 as 0 after END
    start_item(m_req);                              // Request a new item from the sequencer
    finish_item(m_req);                             // Send the item to the driver
  endtask

endclass