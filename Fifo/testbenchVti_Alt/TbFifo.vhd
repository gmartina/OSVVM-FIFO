--
--  File Name:         TbFifo.vhd
--  Design Unit Name:  TbFifo
--
--  Description:
--    VTI_Alt test harness for the OSVVM-FIFO verification components.
--    Implements external names in TbFifo (TestHarness) rather than in TestCtrl.
--
library ieee;
  use ieee.std_logic_1164.all;

library osvvm;
  context osvvm.OsvvmContext;

library osvvm_fifo;
  context osvvm_fifo.FifoContext;
  use osvvm_fifo.FifoSignalsPkg_32.all;

entity TbFifo is
end entity TbFifo;

architecture TestHarness of TbFifo is
  signal Clk    : std_logic := '0';
  signal nReset : std_logic := '0';

  signal FifoTxRec : StreamRecType(
    DataToModel(InData'range),
    ParamToModel(NULL_RANGE_TYPE),
    DataFromModel(InData'range),
    ParamFromModel(NULL_RANGE_TYPE)
  );

  signal FifoRxRec : StreamRecType(
    DataToModel(OutData'range),
    ParamToModel(NULL_RANGE_TYPE),
    DataFromModel(OutData'range),
    ParamFromModel(NULL_RANGE_TYPE)
  );
begin
  -- Clock / Reset
  Osvvm.ClockResetPkg.CreateClock(Clk => Clk, Period => 10 ns);
  Osvvm.ClockResetPkg.CreateReset(Reset => nReset, ResetActive => '0', Clk => Clk, Period => 7 * 10 ns);

  -- FIFO VC instances (VTI wrappers)
  Writer_1 : entity osvvm_fifo.FifoWriterVti
    port map (
      Clk     => Clk,
      nReset  => nReset,
      InValid => InValid,
      InReady => InReady,
      InData  => InData
    );

  Reader_1 : entity osvvm_fifo.FifoReaderVti
    port map (
      Clk      => Clk,
      nReset   => nReset,
      OutValid => OutValid,
      OutReady => OutReady,
      OutData  => OutData
    );

  Monitor_1 : entity osvvm_fifo.FifoMonitor
    port map (
      Clk    => Clk,
      nReset => nReset,
      Valid  => OutValid,
      Ready  => OutReady,
      Data   => OutData
    );

  -- Minimal DUT
  Dut_1 : entity work.FifoDut
    generic map (
      DATA_WIDTH => InData'length
    )
    port map (
      Clk      => Clk,
      nReset   => nReset,
      InValid  => InValid,
      InReady  => InReady,
      InData   => InData,
      OutValid => OutValid,
      OutReady => OutReady,
      OutData  => OutData
    );

  -- Test sequencer
  TestCtrl_1 : entity work.TestCtrl
    port map (
      nReset    => nReset,
      FifoTxRec => <<signal .TbFifo.Writer_1.TransRec : StreamRecType>>,
      FifoRxRec => <<signal .TbFifo.Reader_1.TransRec : StreamRecType>>
    );
end architecture TestHarness;
