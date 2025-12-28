--
--  File Name:         TestCtrl_e.vhd
--  Design Unit Name:  TestCtrl
--
--  Description:
--    VTI-style TestCtrl for FIFO VC testbench.
--    Connects transaction interfaces using external names.
--
library ieee;
  use ieee.std_logic_1164.all;

library osvvm;
  context osvvm.OsvvmContext;

library osvvm_common;
  context osvvm_common.OsvvmCommonContext;

entity TestCtrl is
  port (
    nReset : in std_logic
  );

  -- Connect transaction interfaces using external names
  alias FifoTxRec is <<signal ^.Writer_1.TransRec : StreamRecType>>;
  alias FifoRxRec is <<signal ^.Reader_1.TransRec : StreamRecType>>;

  constant DATA_WIDTH : integer := FifoTxRec.DataToModel'length;

  alias TxBurstFifo : ScoreboardIdType is FifoTxRec.BurstFifo;
  alias RxBurstFifo : ScoreboardIdType is FifoRxRec.BurstFifo;
end entity TestCtrl;
