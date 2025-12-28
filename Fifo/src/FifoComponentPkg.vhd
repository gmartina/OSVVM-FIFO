--
--  File Name:         FifoComponentPkg.vhd
--  Design Unit Name:  FifoComponentPkg
--
--  Description:
--      Component declarations for FIFO ready/valid verification components.
--
library ieee ;
  use ieee.std_logic_1164.all ;

library osvvm ;
  context osvvm.OsvvmContext ;

library osvvm_common ;
  context osvvm_common.OsvvmCommonContext ;

package FifoComponentPkg is

  component FifoWriter is
    generic (
      MODEL_ID_NAME   : string := "" ;
      tperiod_Clk     : time := 10 ns ;
      DEFAULT_DELAY   : time := 1 ns ;
      tpd_Clk_InValid : time := DEFAULT_DELAY ;
      tpd_Clk_InData  : time := DEFAULT_DELAY
    ) ;
    port (
      Clk      : in  std_logic ;
      nReset   : in  std_logic ;

      InValid  : out std_logic ;
      InReady  : in  std_logic ;
      InData   : out std_logic_vector ;

      TransRec : inout StreamRecType
    ) ;
  end component ;

  component FifoWriterVti is
    generic (
      MODEL_ID_NAME   : string := "" ;
      tperiod_Clk     : time := 10 ns ;
      DEFAULT_DELAY   : time := 1 ns ;
      tpd_Clk_InValid : time := DEFAULT_DELAY ;
      tpd_Clk_InData  : time := DEFAULT_DELAY
    ) ;
    port (
      Clk      : in  std_logic ;
      nReset   : in  std_logic ;

      InValid  : out std_logic ;
      InReady  : in  std_logic ;
      InData   : out std_logic_vector
    ) ;
  end component ;

  component FifoReader is
    generic (
      MODEL_ID_NAME    : string := "" ;
      tperiod_Clk      : time := 10 ns ;
      DEFAULT_DELAY    : time := 1 ns ;
      tpd_Clk_OutReady : time := DEFAULT_DELAY
    ) ;
    port (
      Clk      : in  std_logic ;
      nReset   : in  std_logic ;

      OutValid : in  std_logic ;
      OutReady : out std_logic ;
      OutData  : in  std_logic_vector ;

      TransRec : inout StreamRecType
    ) ;
  end component ;

  component FifoReaderVti is
    generic (
      MODEL_ID_NAME    : string := "" ;
      tperiod_Clk      : time := 10 ns ;
      DEFAULT_DELAY    : time := 1 ns ;
      tpd_Clk_OutReady : time := DEFAULT_DELAY
    ) ;
    port (
      Clk      : in  std_logic ;
      nReset   : in  std_logic ;

      OutValid : in  std_logic ;
      OutReady : out std_logic ;
      OutData  : in  std_logic_vector
    ) ;
  end component ;

  component FifoMonitor is
    generic (
      MODEL_ID_NAME : string := "" 
    ) ;
    port (
      Clk    : in std_logic ;
      nReset : in std_logic ;
      Valid  : in std_logic ;
      Ready  : in std_logic ;
      Data   : in std_logic_vector
    ) ;
  end component ;

end package FifoComponentPkg ;
