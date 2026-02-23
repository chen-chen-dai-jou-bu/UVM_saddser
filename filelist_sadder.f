# ==============================
# Exercise1 ??filelist.f
# TB + RTL compile order
# ==============================

# ---- Include dirs (TB) ----
+incdir+testbench
+incdir+testbench/packages
+incdir+testbench/agent/transactions
+incdir+testbench/agent/sequences
+incdir+testbench/agent
+incdir+testbench/tb_env
#+incdir+testbench/tests
+incdir+testbench/interfaces

# ---- Include dirs (RTL) ----
+incdir+rtl

# ---- TB interfaces & package ----
testbench/interfaces/sadder_intf.sv

# Central TB package (includes all TB classes)
# First file to be compiled
testbench/packages/sadder_vip_pkg.sv

# Test classes (compiled as standalone; they import soc_uvm_pkg inside)
testbench/tests/test.sv

# TB top (module): clocks/resets, VIF publish, DUT instance
# Top Testbench is specified in Makefile
testbench/tb_env/uvmtb_sadder.sv

# ---- RTL (submodules first, top last) ----
# Macro/model blocks (utility modules)
# Functional blocks
rtl/sadder.v

# SoC top (must be last among RTL)