--
--  File Name:         FifoWriterGenericSignalsPkg.vhd
--  Design Unit Name:  FifoWriterGenericSignalsPkg
--
--  Description:
--    Generic-signal package instance support for FIFO Writer VC.
--    Groups the enqueue interface signals and a StreamRecType.
--
library ieee;
  use ieee.std_logic_1164.all;

library osvvm;
  context osvvm.OsvvmContext;

library osvvm_common;
  context osvvm_common.OsvvmCommonContext;

package FifoWriterGenericSignalsPkg is
  generic (
    constant DATA_WIDTH  : integer := 32;
    constant PARAM_WIDTH : integer := 1
  );

  signal InValid : std_logic;
  signal InReady : std_logic;
  signal InData  : std_logic_vector(DATA_WIDTH-1 downto 0);

  signal TransRec : StreamRecType(
    DataToModel   (DATA_WIDTH-1 downto 0),
    DataFromModel (DATA_WIDTH-1 downto 0),
    ParamToModel  (PARAM_WIDTH-1 downto 0),
    ParamFromModel(PARAM_WIDTH-1 downto 0)
  );
end package FifoWriterGenericSignalsPkg;
