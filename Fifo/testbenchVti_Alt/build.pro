# Compile FIFO VC testbench (VTI_Alt variant)

TestSuite FifoVti_Alt
library osvvm_TbFifoVti_Alt

analyze TestCtrl_e.vhd
analyze FifoDut.vhd
analyze TbFifo.vhd

include ../TestCases
