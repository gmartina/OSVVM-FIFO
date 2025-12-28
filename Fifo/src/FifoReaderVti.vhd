--
--  File Name:         FifoReaderVti.vhd
--  Design Unit Name:  FifoReaderVti
--
--  Description:
--    VTI-style wrapper for FifoReader.
--    Exposes the StreamRecType via an internal signal accessible by external names.
--
library ieee;
  use ieee.std_logic_1164.all;

library osvvm;
  context osvvm.OsvvmContext;

library osvvm_common;
  context osvvm_common.OsvvmCommonContext;

library osvvm_fifo;
  context osvvm_fifo.FifoContext;

entity FifoReaderVti is
  generic (
    MODEL_ID_NAME    : string := "" ;
    tperiod_Clk      : time := 10 ns ;
    DEFAULT_DELAY    : time := maximum(tperiod_Clk/10, std.env.resolution_limit);
    tpd_Clk_OutReady : time := DEFAULT_DELAY
  );
  port (
    -- Globals
    Clk      : in  std_logic;
    nReset   : in  std_logic;

    -- FIFO Dequeue Interface
    OutValid : in  std_logic;
    OutReady : out std_logic;
    OutData  : in  std_logic_vector
  );

  constant DATA_WIDTH  : integer := OutData'length;
  constant PARAM_WIDTH : integer := 1;

  -- Testbench Transaction Interface (external-name access)
  signal TransRec : StreamRecType(
    DataToModel   (DATA_WIDTH-1 downto 0),
    DataFromModel (DATA_WIDTH-1 downto 0),
    ParamToModel  (PARAM_WIDTH-1 downto 0),
    ParamFromModel(PARAM_WIDTH-1 downto 0)
  );
end entity FifoReaderVti;

architecture Wrapper of FifoReaderVti is
begin
  U_Reader : entity osvvm_fifo.FifoReader
    generic map (
      MODEL_ID_NAME    => MODEL_ID_NAME,
      tperiod_Clk      => tperiod_Clk,
      DEFAULT_DELAY    => DEFAULT_DELAY,
      tpd_Clk_OutReady => tpd_Clk_OutReady
    )
    port map (
      Clk      => Clk,
      nReset   => nReset,
      OutValid => OutValid,
      OutReady => OutReady,
      OutData  => OutData,
      TransRec => TransRec
    );
end architecture Wrapper;
