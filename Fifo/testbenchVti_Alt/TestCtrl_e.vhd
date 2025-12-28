--
--  File Name:         TestCtrl_e.vhd
--  Design Unit Name:  TestCtrl
--
--  Description:
--    VTI_Alt-style TestCtrl for FIFO VC testbench.
--    Transaction interfaces are passed in as ports (external names connected in TbFifo).
--
library ieee;
  use ieee.std_logic_1164.all;

library osvvm;
  context osvvm.OsvvmContext;

library osvvm_common;
  context osvvm_common.OsvvmCommonContext;

entity TestCtrl is
  port (
    nReset    : in    std_logic;
    FifoTxRec : inout StreamRecType;
    FifoRxRec : inout StreamRecType
  );

  constant DATA_WIDTH : integer := FifoTxRec.DataToModel'length;

  alias TxBurstFifo : ScoreboardIdType is FifoTxRec.BurstFifo;
  alias RxBurstFifo : ScoreboardIdType is FifoRxRec.BurstFifo;
end entity TestCtrl;
