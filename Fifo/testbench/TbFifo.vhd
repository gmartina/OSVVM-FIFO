--
--  File Name:         TbFifo.vhd
--  Design Unit Name:  TbFifo
--
--  Description:
--    Test harness for the OSVVM-FIFO verification component.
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

  signal InValid : std_logic;
  signal InReady : std_logic;
  signal InData  : std_logic_vector(DATA_WIDTH-1 downto 0);

  signal OutValid : std_logic;
  signal OutReady : std_logic;
  signal OutData  : std_logic_vector(DATA_WIDTH-1 downto 0);

  signal FifoTxRec : StreamRecType(
    DataToModel(DATA_WIDTH-1 downto 0),
    ParamToModel(NULL_RANGE_TYPE),
    DataFromModel(DATA_WIDTH-1 downto 0),
    ParamFromModel(NULL_RANGE_TYPE)
  );

  signal FifoRxRec : StreamRecType(
    DataToModel(DATA_WIDTH-1 downto 0),
    ParamToModel(NULL_RANGE_TYPE),
    DataFromModel(DATA_WIDTH-1 downto 0),
    ParamFromModel(NULL_RANGE_TYPE)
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
      InValid  => InValid,
      InReady  => InReady,
      InData   => InData,
      TransRec => FifoTxRec
    );

  Reader_1 : entity osvvm_fifo.FifoReader
    port map (
      Clk      => Clk,
      nReset   => nReset,
      OutValid => OutValid,
      OutReady => OutReady,
      OutData  => OutData,
      TransRec => FifoRxRec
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
      DATA_WIDTH => DATA_WIDTH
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

  -- Test sequencer (architectures are selected by per-test configuration)
  TestCtrl_1 : entity work.TestCtrl
    port map (
      nReset    => nReset,
      FifoTxRec => FifoTxRec,
      FifoRxRec => FifoRxRec
    );
end architecture TestHarness;
