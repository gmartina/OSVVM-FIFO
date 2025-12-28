--
--  File Name:         FifoLinkSignalsGenericPkg.vhd
--  Design Unit Name:  FifoLinkSignalsGenericPkg
--
--  Description:
--    Generic-signal package instance support for FIFO interface signals.
--    Provides a ready/valid/data link for both enqueue and dequeue sides.
--
library ieee;
  use ieee.std_logic_1164.all;

package FifoLinkSignalsGenericPkg is
  generic (
    constant DATA_WIDTH : integer := 32
  );

  signal InValid  : std_logic;
  signal InReady  : std_logic;
  signal InData   : std_logic_vector(DATA_WIDTH-1 downto 0);

  signal OutValid : std_logic;
  signal OutReady : std_logic;
  signal OutData  : std_logic_vector(DATA_WIDTH-1 downto 0);
end package FifoLinkSignalsGenericPkg;
