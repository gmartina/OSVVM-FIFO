# Run a single OSVVM-FIFO test case
# Usage (in OSVVM scripts):
#   source OSVVM-Scripts/StartUp.tcl
#   build OSVVM/osvvm.pro
#   build OSVVM-Common/build.pro
#   build OSVVM-FIFO/build.pro
#   simulate TbFifo_Basic1

TestSuite Fifo
library   osvvm_TbFifo

include ./testbench

# Make TestCases the frame of reference
set ::osvvm::CurrentWorkingDirectory [file join $::osvvm::CurrentWorkingDirectory TestCases]
RunTest  TbFifo_Basic1.vhd
