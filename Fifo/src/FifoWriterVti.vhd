--
--  File Name:         FifoWriterVti.vhd
--  Design Unit Name:  FifoWriterVti
--
--  Description:
--    VTI-style wrapper for FifoWriter.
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

entity FifoWriterVti is
  generic (
    MODEL_ID_NAME   : string := "" ;
    tperiod_Clk     : time := 10 ns ;
    DEFAULT_DELAY   : time := maximum(tperiod_Clk/10, std.env.resolution_limit);
    tpd_Clk_InValid : time := DEFAULT_DELAY ;
    tpd_Clk_InData  : time := DEFAULT_DELAY
  );
  port (
    -- Globals
    Clk      : in  std_logic;
    nReset   : in  std_logic;

    -- FIFO Enqueue Interface
    InValid  : out std_logic;
    InReady  : in  std_logic;
    InData   : out std_logic_vector
  );

  constant DATA_WIDTH  : integer := InData'length;
  constant PARAM_WIDTH : integer := 1;

  -- Testbench Transaction Interface (external-name access)
  signal TransRec : StreamRecType(
    DataToModel   (DATA_WIDTH-1 downto 0),
    DataFromModel (DATA_WIDTH-1 downto 0),
    ParamToModel  (PARAM_WIDTH-1 downto 0),
    ParamFromModel(PARAM_WIDTH-1 downto 0)
  );
end entity FifoWriterVti;

architecture Wrapper of FifoWriterVti is
begin
  U_Writer : entity osvvm_fifo.FifoWriter
    generic map (
      MODEL_ID_NAME   => MODEL_ID_NAME,
      tperiod_Clk     => tperiod_Clk,
      DEFAULT_DELAY   => DEFAULT_DELAY,
      tpd_Clk_InValid => tpd_Clk_InValid,
      tpd_Clk_InData  => tpd_Clk_InData
    )
    port map (
      Clk      => Clk,
      nReset   => nReset,
      InValid  => InValid,
      InReady  => InReady,
      InData   => InData,
      TransRec => TransRec
    );
end architecture Wrapper;
