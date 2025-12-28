# Compile FIFO VC testbench

library osvvm_TbFifo

# If you later add ValidatedResults support, you can add:
# analyze [CreateTestCaseCommonPkg OsvvmTestCommonPkg ../ValidatedResults]

analyze TestCtrl_e.vhd
analyze FifoDut.vhd
analyze TbFifo.vhd
