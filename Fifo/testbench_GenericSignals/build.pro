# Compile FIFO VC testbench (GenericSignals variant)

library osvvm_TbFifo_GenericSignals

analyze TestCtrl_e.vhd
analyze FifoDut.vhd
analyze TbFifo.vhd

include ../TestCases
