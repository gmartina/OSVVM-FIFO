--
--  File Name:         FifoWriter.vhd
--  Design Unit Name:  FifoWriter
--
--  Description:
--      Ready/valid FIFO write-side (enqueue) verification component.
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

entity FifoWriter is
  generic (
    MODEL_ID_NAME   : string := "" ;
    tperiod_Clk     : time := 10 ns ;
    DEFAULT_DELAY   : time := maximum(tperiod_Clk/10, std.env.resolution_limit);
    tpd_Clk_InValid : time := DEFAULT_DELAY ;
    tpd_Clk_InData  : time := DEFAULT_DELAY
  ) ;
  port (
    -- Globals
    Clk      : in  std_logic ;
    nReset   : in  std_logic ;

    -- FIFO Enqueue Interface
    InValid  : out std_logic ;
    InReady  : in  std_logic ;
    InData   : out std_logic_vector ;

    -- Testbench Transaction Interface
    TransRec : inout StreamRecType
  ) ;

  constant MODEL_INSTANCE_NAME : string :=
    ifelse(MODEL_ID_NAME'length > 0, MODEL_ID_NAME,
      to_lower(PathTail(FifoWriter'PATH_NAME))) ;

end entity FifoWriter ;

architecture VcWriter of FifoWriter is
  signal ModelID, BusFailedID : AlertLogIDType ;
  signal TxFifo : osvvm.ScoreboardPkg_slv.ScoreboardIDType ;

  signal TxRequestCount : integer := 0 ;
  signal TxDoneCount    : integer := 0 ;

  -- Configuration
  signal ValidDelayCycles  : integer := 0 ;
  signal ReadyTimeOutCycles: integer := 0 ;  -- 0 = no timeout
begin

  Initialize : process
    variable ID : AlertLogIDType ;
  begin
    ID         := NewID(MODEL_INSTANCE_NAME) ;
    ModelID    <= ID ;
    BusFailedID<= NewID("No response", ID) ;
    TxFifo     <= NewID("TxFifo", ID, ReportMode => DISABLED, Search => PRIVATE_NAME) ;
    wait ;
  end process Initialize ;


  TransactionDispatcher : process
    variable Data : std_logic_vector(InData'range) ;
    variable BurstData : std_logic_vector(InData'range) ;
    variable NumWords : integer ;
    variable NumPushed : integer ;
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

        when WAIT_FOR_TRANSACTION =>
          if TxRequestCount /= TxDoneCount then
            wait until TxRequestCount = TxDoneCount ;
          end if ;

        when GET_TRANSACTION_COUNT =>
          TransRec.IntFromModel <= TxDoneCount ;
          wait for 0 ns ;

        when GET_ALERTLOG_ID =>
          TransRec.IntFromModel <= integer(ModelID) ;
          wait for 0 ns ;

        when SEND | SEND_ASYNC =>
          Data := SafeResize(ModelID, TransRec.DataToModel, Data'length) ;
          Push(TxFifo, Data) ;
          Increment(TxRequestCount) ;
          wait for 0 ns ;
          if IsBlocking(TransRec.Operation) then
            wait until TxRequestCount = TxDoneCount ;
          end if ;

        when SEND_BURST | SEND_BURST_ASYNC =>
          -- Count-based bursting for interfaces without framing.
          -- Testbench preloads TransRec.BurstFifo; IntToModel specifies how many words to send.
          NumWords := TransRec.IntToModel ;
          AlertIf(ModelID, NumWords <= 0, "SendBurst: NumFifoWords must be > 0", FAILURE) ;

          NumPushed := 0 ;
          for i in 1 to NumWords loop
            if IsEmpty(TransRec.BurstFifo) then
              Alert(ModelID, "SendBurst: BurstFifo empty before all words popped", FAILURE) ;
              exit ;
            end if ;
            BurstData := SafeResize(ModelID, Pop(TransRec.BurstFifo), BurstData'length) ;
            Push(TxFifo, BurstData) ;
            NumPushed := NumPushed + 1 ;
          end loop ;

          TxRequestCount <= TxRequestCount + NumPushed ;
          wait for 0 ns ;
          if IsBlocking(TransRec.Operation) then
            wait until TxRequestCount = TxDoneCount ;
          end if ;

        when SET_MODEL_OPTIONS =>
          case FifoOptionsType'val(TransRec.Options) is
            when WRITE_VALID_DELAY_CYCLES =>
              ValidDelayCycles <= TransRec.IntToModel ;

            when WRITE_READY_TIME_OUT =>
              ReadyTimeOutCycles <= TransRec.IntToModel ;

            when others =>
              Alert(ModelID, "SetOptions, Unimplemented Option: " & to_string(FifoOptionsType'val(TransRec.Options)), FAILURE) ;
              wait for 0 ns ;
          end case ;

        when GET_MODEL_OPTIONS =>
          case FifoOptionsType'val(TransRec.Options) is
            when WRITE_VALID_DELAY_CYCLES =>
              TransRec.IntFromModel <= ValidDelayCycles ;

            when WRITE_READY_TIME_OUT =>
              TransRec.IntFromModel <= ReadyTimeOutCycles ;

            when others =>
              Alert(ModelID, "GetOptions, Unimplemented Option: " & to_string(FifoOptionsType'val(TransRec.Options)), FAILURE) ;
          end case ;

        when others =>
          Alert(ModelID, ClassifyUnimplementedTransmitterOperation(TransRec), FAILURE) ;
      end case ;

      wait for 0 ns ;
    end loop DispatchLoop ;
  end process TransactionDispatcher ;


  DriveInterface : process
    variable Data : std_logic_vector(InData'range) ;
    variable timed_out : boolean ;
  begin
    InValid <= '0' ;
    InData  <= (InData'range => 'X') ;
    wait for 0 ns ;

    loop
      if IsEmpty(TxFifo) then
        WaitForToggle(TxRequestCount) ;
      end if ;

      Data := Pop(TxFifo) ;

      if ValidDelayCycles > 0 then
        WaitForClock(Clk, ValidDelayCycles) ;
      end if ;

      InData  <= Data after tpd_Clk_InData ;
      InValid <= '1'  after tpd_Clk_InValid ;

      timed_out := FALSE ;
      if ReadyTimeOutCycles > 0 then
        for i in 1 to ReadyTimeOutCycles loop
          wait until rising_edge(Clk) ;
          exit when InReady = '1' ;
        end loop ;
        if InReady /= '1' then
          timed_out := TRUE ;
        end if ;
      else
        wait until rising_edge(Clk) and InReady = '1' ;
      end if ;

      if timed_out then
        Alert(BusFailedID, "Timeout waiting for InReady") ;
        wait until rising_edge(Clk) ;
      end if ;

      InValid <= '0' after tpd_Clk_InValid ;
      InData  <= (InData'range => 'X') after tpd_Clk_InData ;

      Increment(TxDoneCount) ;
      wait until rising_edge(Clk) ;
    end loop ;
  end process DriveInterface ;

end architecture VcWriter ;
