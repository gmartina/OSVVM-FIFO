--
--  File Name:         FifoReader.vhd
--  Design Unit Name:  FifoReader
--
--  Description:
--      Ready/valid FIFO read-side (dequeue) verification component.
--
library ieee ;
  use ieee.std_logic_1164.all ;
  use ieee.numeric_std.all ;

library osvvm ;
  context osvvm.OsvvmContext ;
  use osvvm.ScoreboardPkg_slv.all ;

library osvvm_common ;
  context osvvm_common.OsvvmCommonContext ;

  use work.FifoOptionsPkg.all ;

entity FifoReader is
  generic (
    MODEL_ID_NAME   : string := "" ;
    tperiod_Clk     : time := 10 ns ;
    DEFAULT_DELAY   : time := maximum(tperiod_Clk/10, std.env.resolution_limit);
    tpd_Clk_OutReady: time := DEFAULT_DELAY
  ) ;
  port (
    -- Globals
    Clk      : in  std_logic ;
    nReset   : in  std_logic ;

    -- FIFO Dequeue Interface
    OutValid : in  std_logic ;
    OutReady : out std_logic ;
    OutData  : in  std_logic_vector ;

    -- Testbench Transaction Interface
    TransRec : inout StreamRecType
  ) ;

  constant MODEL_INSTANCE_NAME : string :=
    ifelse(MODEL_ID_NAME'length > 0, MODEL_ID_NAME,
      to_lower(PathTail(FifoReader'PATH_NAME))) ;

end entity FifoReader ;

architecture VcReader of FifoReader is
  signal ModelID, BusFailedID : AlertLogIDType ;
  signal RxFifo : osvvm.ScoreboardPkg_slv.ScoreboardIDType ;

  signal WordRequestCount : integer := 0 ;
  signal WordReceiveCount : integer := 0 ;

  -- Configuration
  signal ReadyBeforeValid : boolean := TRUE ;
  signal ReadyDelayCycles : integer := 0 ;
  signal WaitForGet       : boolean := TRUE ;
begin

  Initialize : process
    variable ID : AlertLogIDType ;
  begin
    ID          := NewID(MODEL_INSTANCE_NAME) ;
    ModelID     <= ID ;
    BusFailedID <= NewID("No response", ID) ;
    RxFifo      <= NewID("RxFifo", ID, ReportMode => DISABLED, Search => PRIVATE_NAME) ;
    wait ;
  end process Initialize ;


  TransactionDispatcher : process
    variable Data : std_logic_vector(OutData'range) ;
    variable Available : boolean ;
    variable NumWords : integer ;
    variable HaveWords : integer ;
  begin
    wait for 0 ns ;

    DispatchLoop : loop
      WaitForTransaction(
        Clk => Clk,
        Rdy => TransRec.Rdy,
        Ack => TransRec.Ack
      ) ;

      case TransRec.Operation is
        when WAIT_FOR_CLOCK =>
          WaitForClock(Clk, TransRec.IntToModel) ;

        when GET_ALERTLOG_ID =>
          TransRec.IntFromModel <= integer(ModelID) ;
          wait for 0 ns ;

        when GET_TRANSACTION_COUNT =>
          TransRec.IntFromModel <= WordReceiveCount ;
          wait for 0 ns ;

        when GET | GET_ASYNC =>
          Increment(WordRequestCount) ;

          if IsEmpty(RxFifo) then
            wait until not IsEmpty(RxFifo) ;
          end if ;

          Data := Pop(RxFifo) ;
          TransRec.DataFromModel <= SafeResize(ModelID, Data, TransRec.DataFromModel'length) ;
          wait for 0 ns ;

          if IsBlocking(TransRec.Operation) then
            -- By the time data is in RxFifo, the transfer already occurred.
            null ;
          end if ;

        when TRY_GET =>
          if IsEmpty(RxFifo) then
            Available := FALSE ;
            TransRec.BoolFromModel <= FALSE ;
            TransRec.DataFromModel <= (TransRec.DataFromModel'range => '0') ;
            TransRec.ParamFromModel <= (TransRec.ParamFromModel'range => '0') ;
            wait for 0 ns ;
          else
            Available := TRUE ;
            Data := Pop(RxFifo) ;
            TransRec.BoolFromModel <= TRUE ;
            TransRec.DataFromModel <= SafeResize(ModelID, Data, TransRec.DataFromModel'length) ;
            TransRec.ParamFromModel <= (TransRec.ParamFromModel'range => '0') ;
            wait for 0 ns ;
          end if ;

        when GOT_BURST =>
          -- Count-based bursting for interfaces without framing.
          -- IntToModel specifies how many words the caller wants.
          NumWords := TransRec.IntToModel ;
          HaveWords := GetFifoCount(RxFifo) ;
          TransRec.BoolFromModel <= (HaveWords >= NumWords) ;
          wait for 0 ns ;

        when GET_BURST =>
          -- Blocking: wait until requested number of words are available,
          -- then move them to TransRec.BurstFifo.
          NumWords := TransRec.IntToModel ;
          AlertIf(ModelID, NumWords <= 0, "GetBurst: NumFifoWords must be > 0", FAILURE) ;

          -- Enable receive-side collection when configured to wait-for-get.
          WordRequestCount <= WordRequestCount + NumWords ;
          wait for 0 ns ;

          if GetFifoCount(RxFifo) < NumWords then
            wait until GetFifoCount(RxFifo) >= NumWords ;
          end if ;

          for i in 1 to NumWords loop
            Data := Pop(RxFifo) ;
            Push(TransRec.BurstFifo, Data) ;
          end loop ;
          TransRec.BoolFromModel <= TRUE ;
          TransRec.IntFromModel  <= NumWords ;
          TransRec.DataFromModel <= SafeResize(ModelID, Data, TransRec.DataFromModel'length) ;
          TransRec.ParamFromModel <= (TransRec.ParamFromModel'range => '0') ;
          wait for 0 ns ;

        when TRY_GET_BURST =>
          NumWords := TransRec.IntToModel ;
          AlertIf(ModelID, NumWords <= 0, "TryGetBurst: NumFifoWords must be > 0", FAILURE) ;
          HaveWords := GetFifoCount(RxFifo) ;

          if HaveWords < NumWords then
            TransRec.BoolFromModel <= FALSE ;
            TransRec.IntFromModel  <= HaveWords ;
            TransRec.DataFromModel <= (TransRec.DataFromModel'range => '0') ;
            TransRec.ParamFromModel <= (TransRec.ParamFromModel'range => '0') ;
            wait for 0 ns ;
          else
            for i in 1 to NumWords loop
              Data := Pop(RxFifo) ;
              Push(TransRec.BurstFifo, Data) ;
            end loop ;
            TransRec.BoolFromModel <= TRUE ;
            TransRec.IntFromModel  <= NumWords ;
            TransRec.DataFromModel <= SafeResize(ModelID, Data, TransRec.DataFromModel'length) ;
            TransRec.ParamFromModel <= (TransRec.ParamFromModel'range => '0') ;
            wait for 0 ns ;
          end if ;

        when SET_MODEL_OPTIONS =>
          case FifoOptionsType'val(TransRec.Options) is
            when READ_READY_BEFORE_VALID =>
              ReadyBeforeValid <= TransRec.BoolToModel ;

            when READ_READY_DELAY_CYCLES =>
              ReadyDelayCycles <= TransRec.IntToModel ;

            when READ_READY_WAIT_FOR_GET =>
              WaitForGet <= TransRec.BoolToModel ;

            when others =>
              Alert(ModelID, "SetOptions, Unimplemented Option: " & to_string(FifoOptionsType'val(TransRec.Options)), FAILURE) ;
              wait for 0 ns ;
          end case ;

        when GET_MODEL_OPTIONS =>
          case FifoOptionsType'val(TransRec.Options) is
            when READ_READY_BEFORE_VALID =>
              TransRec.BoolFromModel <= ReadyBeforeValid ;

            when READ_READY_DELAY_CYCLES =>
              TransRec.IntFromModel <= ReadyDelayCycles ;

            when READ_READY_WAIT_FOR_GET =>
              TransRec.BoolFromModel <= WaitForGet ;

            when others =>
              Alert(ModelID, "GetOptions, Unimplemented Option: " & to_string(FifoOptionsType'val(TransRec.Options)), FAILURE) ;
          end case ;

        when others =>
          Alert(ModelID, ClassifyUnimplementedReceiverOperation(TransRec), FAILURE) ;
      end case ;

      wait for 0 ns ;
    end loop DispatchLoop ;
  end process TransactionDispatcher ;


  ReceiveInterface : process
    variable Data : std_logic_vector(OutData'range) ;
  begin
    OutReady <= '0' ;
    wait for 0 ns ;

    loop
      -- Only assert ready when we have an outstanding Get, if configured
      if WaitForGet then
        if WordRequestCount = WordReceiveCount then
          WaitForToggle(WordRequestCount) ;
        end if ;
      end if ;

      if ReadyBeforeValid then
        if ReadyDelayCycles > 0 then
          WaitForClock(Clk, ReadyDelayCycles) ;
        end if ;
        OutReady <= '1' after tpd_Clk_OutReady ;
      end if ;

      -- Wait for valid
      wait until rising_edge(Clk) and OutValid = '1' ;

      if not ReadyBeforeValid then
        if ReadyDelayCycles > 0 then
          WaitForClock(Clk, ReadyDelayCycles) ;
        end if ;
        OutReady <= '1' after tpd_Clk_OutReady ;
      end if ;

      -- Wait until transfer completes (valid && ready)
      if OutReady /= '1' then
        wait until rising_edge(Clk) and (OutReady = '1' or OutValid /= '1') ;
        AlertIf(BusFailedID, OutValid /= '1', "OutValid deasserted before OutReady asserted", FAILURE) ;
      end if ;

      -- Capture data on transfer
      if OutValid = '1' and OutReady = '1' then
        Data := OutData ;
        Push(RxFifo, Data) ;
        Increment(WordReceiveCount) ;
      end if ;

      OutReady <= '0' after tpd_Clk_OutReady ;
      wait until rising_edge(Clk) ;
    end loop ;
  end process ReceiveInterface ;

end architecture VcReader ;
