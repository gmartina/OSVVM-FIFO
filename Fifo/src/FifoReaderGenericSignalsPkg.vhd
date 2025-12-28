--
--  File Name:         FifoReaderGenericSignalsPkg.vhd
--  Design Unit Name:  FifoReaderGenericSignalsPkg
--
--  Description:
--    Generic-signal package instance support for FIFO Reader VC.
--    Groups the dequeue interface signals and a StreamRecType.
--
library ieee;
  use ieee.std_logic_1164.all;

library osvvm;
  context osvvm.OsvvmContext;

library osvvm_common;
  context osvvm_common.OsvvmCommonContext;

package FifoReaderGenericSignalsPkg is
  generic (
    constant DATA_WIDTH  : integer := 32;
    constant PARAM_WIDTH : integer := 1
  );

  signal OutValid : std_logic;
  signal OutReady : std_logic;
  signal OutData  : std_logic_vector(DATA_WIDTH-1 downto 0);

  signal TransRec : StreamRecType(
    DataToModel   (DATA_WIDTH-1 downto 0),
    DataFromModel (DATA_WIDTH-1 downto 0),
    ParamToModel  (PARAM_WIDTH-1 downto 0),
    ParamFromModel(PARAM_WIDTH-1 downto 0)
  );
end package FifoReaderGenericSignalsPkg;
