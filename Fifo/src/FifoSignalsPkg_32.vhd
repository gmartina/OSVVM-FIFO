--
--  File Name:         FifoSignalsPkg_32.vhd
--  Design Unit Name:  FifoSignalsPkg_32
--
--  Description:
--    Convenience signal package instance for 32-bit FIFO links.
--
package FifoSignalsPkg_32 is new work.FifoLinkSignalsGenericPkg
  generic map (
    DATA_WIDTH => 32
  );
