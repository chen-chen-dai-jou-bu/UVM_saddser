# Sequential Adder (SADDER) + UVM Testbench

This repository contains:
- A **Sequential Adder (SADDER)** RTL design (`sadder.v`)
- A **UVM verification environment** (agent/driver/monitors/scoreboard/coverage/ref model)
- A top-level UVM testbench that generates clock/reset, instantiates DUT + interface, and runs the UVM test

---

## Block Diagrams

![SADDER Block Diagrams (dark theme)](images/sadder_block.png)

### 1) DUT: Sequential Adder (Registered Output, 1-cycle latency)

*(See diagram image below.)*


**Behavior**
- On each **posedge `clk`**, `out <= {1'b0, in1} + in2`
- **Asynchronous reset**: when `rst_n == 0`, `out <= 0`

---

### 2) UVM Testbench Architecture

*(See diagram image below.)*


Key idea: **scoreboard uses a FIFO** to align input transactions with output transactions because the DUT output is **1-cycle delayed**.

---

## Signal Specification (Interface / DUT Ports)

The `sadder_intf` bundles clock/reset + I/O signals:

| Signal | Width | Dir (DUT) | Description |
|---|---:|---|---|
| `clk`   | 1 | input  | 50 MHz clock from TB |
| `rst_n` | 1 | input  | **Active-low async reset** |
| `in1`   | 6 | input  | Operand A |
| `in2`   | 7 | input  | Operand B |
| `out`   | 8 | output | Registered sum result |

**Timing / Latency**
- Inputs are applied for a cycle; output updates on the next rising edge (registered).

---

## What’s Included (UVM Components)

### Transactions
- `req_trans_c`: randomized `in1`, `in2`, plus a command:
  - `T_DATA`: normal drive for one cycle
  - `T_TRANS_END`: end marker; driver holds values and waits `repeat_cycles`
- `rsp_trans_c`: output `out`

### Agent
- `driver_c`: drives `in1/in2` via `sadder_intf`
- `in_monitor_c`: samples `in1/in2` on `posedge clk`, publishes `req_trans_c`
- `out_monitor_c`: samples `out` on `posedge clk`, publishes `rsp_trans_c`

### Scoreboard + Reference Model
- `ref_model_c`: computes expected `out = in1 + in2`
- `scoreboard_c`:
  - queues input transactions in a FIFO
  - aligns with output transactions (handles 1-cycle latency)
  - compares expected vs actual; reports match/mismatch statistics

### Coverage
- `coverage_c`: covergroup samples `in1`, `in2`, and `out` with bins (including min/max for `in1` and ranges for `out`).

---

## Reset/Clock Setup (Top TB)

`uvmtb_sadder.sv` generates:
- **Clock**: 50 MHz (`#10` toggle → 20ns period)
- **Reset**: `rst_n=0` for 40ns then deassert to `1`

It instantiates:
- `sadder_intf sadder_if(.clk(clk), .rst_n(rst_n));`
- `sadder dut(...)`
- Registers the interface into `uvm_config_db` as `"sadder_vif"` and calls `run_test()`.

---

## Suggested Repo Structure

This matches the include paths used in the package comments:

```
.
├── rtl/
│   └── sadder.v
└── testbench/
    ├── interfaces/
    │   └── sadder_intf.sv
    ├── packages/
    │   ├── common.svh
    │   ├── packet_base_trans.sv
    │   └── sadder_vip_pkg.sv
    ├── agent/
    │   ├── agent.sv
    │   ├── driver.sv
    │   ├── in_monitor.sv
    │   ├── out_monitor.sv
    │   ├── sequences/
    │   │   └── sequence.sv
    │   └── transactions/
    │       ├── req_trans.sv
    │       └── rsp_trans.sv
    ├── tb_env/
    │   ├── coverage.sv
    │   ├── env.sv
    │   ├── ref_model.sv
    │   ├── scoreboard.sv
    │   └── uvmtb_sadder.sv
    └── tests/
        └── test.sv
```

---

## Test Behavior

- `test.sv` repeatedly runs `sequence_c` until **coverage reaches 100%**
- Each `sequence_c` run:
  - sends **5 randomized** `T_DATA` transactions
  - then sends a `T_TRANS_END` transaction with `repeat_cycles = 10` and drives inputs to zero

---

## Notes / Tips

- The DUT uses **async active-low reset** (`negedge rst_n`).
- Output is **registered**, so the scoreboard must account for **1-cycle delay** (handled via FIFO depth >= 2).
- If you change signal widths in RTL, update:
  - `sadder_intf.sv`
  - `req_trans.sv` / `rsp_trans.sv`
  - coverage bins (if needed)

