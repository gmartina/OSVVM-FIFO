--
--  File Name:         TbFifo.vhd
--  Design Unit Name:  TbFifo
--
--  Description:
--    GenericSignals test harness for the OSVVM-FIFO verification components.
--    Uses package instances to group interface signals and TransRec.
--
library ieee;
  use ieee.std_logic_1164.all;

library osvvm;
  context osvvm.OsvvmContext;

library osvvm_common;
  context osvvm_common.OsvvmCommonContext;

library osvvm_fifo;
  context osvvm_fifo.FifoContext;

entity TbFifo is
end entity TbFifo;

architecture TestHarness of TbFifo is
  constant DATA_WIDTH : natural := 32;

  signal Clk    : std_logic := '0';
  signal nReset : std_logic := '0';

  package TX is new osvvm_fifo.FifoWriterGenericSignalsPkg
    generic map (
      DATA_WIDTH  => DATA_WIDTH,
      PARAM_WIDTH => 1
    );

  package RX is new osvvm_fifo.FifoReaderGenericSignalsPkg
    generic map (
      DATA_WIDTH  => DATA_WIDTH,
      PARAM_WIDTH => 1
    );
begin
  -- Clock / Reset
  Osvvm.ClockResetPkg.CreateClock(Clk => Clk, Period => 10 ns);
  Osvvm.ClockResetPkg.CreateReset(Reset => nReset, ResetActive => '0', Clk => Clk, Period => 7 * 10 ns);

  -- FIFO VC instances
  Writer_1 : entity osvvm_fifo.FifoWriter
    port map (
      Clk      => Clk,
      nReset   => nReset,
      InValid  => TX.InValid,
      InReady  => TX.InReady,
      InData   => TX.InData,
      TransRec => TX.TransRec
    );

  Reader_1 : entity osvvm_fifo.FifoReader
    port map (
      Clk      => Clk,
      nReset   => nReset,
      OutValid => RX.OutValid,
      OutReady => RX.OutReady,
      OutData  => RX.OutData,
      TransRec => RX.TransRec
    );

  Monitor_1 : entity osvvm_fifo.FifoMonitor
    port map (
      Clk    => Clk,
      nReset => nReset,
      Valid  => RX.OutValid,
      Ready  => RX.OutReady,
      Data   => RX.OutData
    );

  -- Minimal DUT
  Dut_1 : entity work.FifoDut
    generic map (
      DATA_WIDTH => DATA_WIDTH
    )
    port map (
      Clk      => Clk,
      nReset   => nReset,
      InValid  => TX.InValid,
      InReady  => TX.InReady,
      InData   => TX.InData,
      OutValid => RX.OutValid,
      OutReady => RX.OutReady,
      OutData  => RX.OutData
    );

  -- Test sequencer
  TestCtrl_1 : entity work.TestCtrl
    port map (
      nReset    => nReset,
      FifoTxRec => TX.TransRec,
      FifoRxRec => RX.TransRec
    );
end architecture TestHarness;
