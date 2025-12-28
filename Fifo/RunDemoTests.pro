TestSuite Fifo_Demo
library   osvvm_TbFifo

include ./testbench

# Make TestCases the frame of reference
set ::osvvm::CurrentWorkingDirectory [file join $::osvvm::CurrentWorkingDirectory TestCases]
RunTest  TbFifo_Basic1.vhd
