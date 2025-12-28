--
--  File Name:         FifoContext.vhd
--  Design Unit Name:  FifoContext
--
--  Description:
--      Context declaration for OSVVM-FIFO ready/valid FIFO verification components.
--
context FifoContext is
  library osvvm_common ;
    context osvvm_common.OsvvmCommonContext ;

  library osvvm_fifo ;
    use osvvm_fifo.FifoOptionsPkg.all ;
    use osvvm_fifo.FifoComponentPkg.all ;
end context FifoContext ;
