--
--  File Name:         FifoMonitor.vhd
--  Design Unit Name:  FifoMonitor
--
--  Description:
--      Simple monitor for ready/valid FIFO interface.
--      Checks that Data remains stable while Valid='1' and Ready='0'.
--
library ieee ;
  use ieee.std_logic_1164.all ;

library osvvm ;
  context osvvm.OsvvmContext ;

entity FifoMonitor is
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

  constant MODEL_INSTANCE_NAME : string :=
    ifelse(MODEL_ID_NAME'length > 0, MODEL_ID_NAME,
      to_lower(PathTail(FifoMonitor'PATH_NAME))) ;

end entity FifoMonitor ;

architecture MonitorVC of FifoMonitor is
  signal ModelID : AlertLogIDType ;
  signal DataPrev : Data'subtype ;
  signal HoldActive : boolean := FALSE ;
begin

  Initialize : process
    variable ID : AlertLogIDType ;
  begin
    ID      := NewID(MODEL_INSTANCE_NAME) ;
    ModelID <= ID ;
    wait ;
  end process Initialize ;

  MonitorProc : process
  begin
    wait for 0 ns ;

    loop
      wait until rising_edge(Clk) ;

      if nReset = '0' then
        HoldActive <= FALSE ;
      else
        if Valid = '1' and Ready = '0' then
          if HoldActive then
            AlertIf(ModelID, Data /= DataPrev, "Data changed while Valid=1 and Ready=0", ERROR) ;
          else
            HoldActive <= TRUE ;
          end if ;
          DataPrev <= Data ;
        else
          HoldActive <= FALSE ;
        end if ;
      end if ;
    end loop ;
  end process MonitorProc ;

end architecture MonitorVC ;
