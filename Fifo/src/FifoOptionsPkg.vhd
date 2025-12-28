--
--  File Name:         FifoOptionsPkg.vhd
--  Design Unit Name:  FifoOptionsPkg
--
--  Description:
--      Options abstraction for a simple ready/valid FIFO interface VC.
--
library ieee ;
  use ieee.std_logic_1164.all ;
  use ieee.numeric_std.all ;

library osvvm ;
  context osvvm.OsvvmContext ;

library osvvm_common ;
  context osvvm_common.OsvvmCommonContext ;

package FifoOptionsPkg is

  type FifoOptionsType is (
    WRITE_VALID_DELAY_CYCLES,    -- Integer
    WRITE_READY_TIME_OUT,        -- Integer (cycles, 0 = no timeout)
    READ_READY_BEFORE_VALID,     -- Boolean
    READ_READY_DELAY_CYCLES,     -- Integer
    READ_READY_WAIT_FOR_GET,     -- Boolean
    THE_END
  ) ;

  procedure SetFifoOptions (
    signal   TransRec    : InOut StreamRecType ;
    constant Option      : In    FifoOptionsType ;
    constant OptVal      : In    integer
  ) ;

  procedure SetFifoOptions (
    signal   TransRec    : InOut StreamRecType ;
    constant Option      : In    FifoOptionsType ;
    constant OptVal      : In    boolean
  ) ;

  procedure GetFifoOptions (
    signal   TransRec    : InOut StreamRecType ;
    constant Option      : In    FifoOptionsType ;
    variable OptVal      : Out   integer
  ) ;

  procedure GetFifoOptions (
    signal   TransRec    : InOut StreamRecType ;
    constant Option      : In    FifoOptionsType ;
    variable OptVal      : Out   boolean
  ) ;

end package FifoOptionsPkg ;

package body FifoOptionsPkg is

  procedure SetFifoOptions (
    signal   TransRec    : InOut StreamRecType ;
    constant Option      : In    FifoOptionsType ;
    constant OptVal      : In    integer
  ) is
  begin
    SetModelOptions(TransRec, FifoOptionsType'POS(Option), OptVal) ;
  end procedure SetFifoOptions ;

  procedure SetFifoOptions (
    signal   TransRec    : InOut StreamRecType ;
    constant Option      : In    FifoOptionsType ;
    constant OptVal      : In    boolean
  ) is
  begin
    SetModelOptions(TransRec, FifoOptionsType'POS(Option), OptVal) ;
  end procedure SetFifoOptions ;

  procedure GetFifoOptions (
    signal   TransRec    : InOut StreamRecType ;
    constant Option      : In    FifoOptionsType ;
    variable OptVal      : Out   integer
  ) is
  begin
    GetModelOptions(TransRec, FifoOptionsType'POS(Option), OptVal) ;
  end procedure GetFifoOptions ;

  procedure GetFifoOptions (
    signal   TransRec    : InOut StreamRecType ;
    constant Option      : In    FifoOptionsType ;
    variable OptVal      : Out   boolean
  ) is
  begin
    GetModelOptions(TransRec, FifoOptionsType'POS(Option), OptVal) ;
  end procedure GetFifoOptions ;

end package body FifoOptionsPkg ;
