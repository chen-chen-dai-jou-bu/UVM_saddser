class driver_c extends uvm_driver#(req_trans_c);
  `uvm_component_utils(driver_c)   // Register this driver with the UVM factory

  // Transaction object and virtual interface handle
  req_trans_c m_req;
  // Virtual interface handle to the full sadder_intf instance.
  // Even though modports only expose in1/in2/out, the agent still
  // Obtains the entire interface object (clk, in1, in2, out).
  // This lets us do @(posedge sadder_vif.clk) directly.
  virtual sadder_intf vif;

  // constructor: pass name and parent to base class
  function new(string name = "", uvm_component parent);
    super.new(name, parent);
  endfunction

  // Build phase: create transaction object and fetch the virtual interface
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    // Create a local transaction to hold item data
    // m_req = req_trans_c::type_id::create("m_req", this);
    // Retrieve the sadder_intf (including clk) from the config DB
    if (!uvm_config_db#(virtual sadder_intf)::get(this, "", "sadder_vif", vif)) begin
      `uvm_error("DRV", "Unable to get sadder_vif from config_db")
    end
  endfunction

  // Run phase: get stimulus items and drive DUT via the interface
  virtual task run_phase(uvm_phase phase);
    int index = 0;  // Local Variable for transaction serial number

    // Wait until reset de-asserts to drive data
    wait (vif.rst_n === 1);

    forever begin
      // Driver should not create local transaction, m_req is the handle pass from
      // sequencer
      // Wait for the next sequence item
      seq_item_port.get_next_item(m_req);

      // Drive Data According to Command From Sequence
      // by using non-blocking assignments
      case (m_req.cmd)
        // Data to Drive
        req_trans_c::T_DATA : begin
          vif.in1 <= m_req.in1;
          vif.in2 <= m_req.in2;
          // Wait exactly one 50 MHz clock cycle for next transfer
          @(posedge vif.clk);
        end

        req_trans_c::T_TRANS_END : begin
          vif.in1 <= m_req.in1;
          vif.in2 <= m_req.in2;
          // Repeat cycles specified in Sequence
          repeat (m_req.repeat_cycles) @(posedge vif.clk);
        end
      endcase

      m_req.index = index;

      // Inform the sequencer that the item has been consumed
      seq_item_port.item_done();

      `uvm_info("DRV",
                $sformatf("Drive to DUT#[%0d]: in1 = %0d, in2 = %0d",
                          m_req.index, m_req.in1, m_req.in2),
                UVM_NONE)

      // Introduce convert2string function
      `uvm_info("DRV",
                $sformatf("Convert2String Drive to DUT:%0s",
                          m_req.convert2string()),
                UVM_NONE)

      index++;
    end
  endtask

endclass