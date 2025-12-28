--
--  File Name:         TbFifo_Basic1.vhd
--  Design Unit Name:  Architecture of TestCtrl
--
--  Description:
--    Minimal sanity test for FIFO VC:
--      - Send/Get single words
--      - SendBurstVector + GetBurst
--
library ieee;
  use ieee.std_logic_1164.all;

library osvvm;
  context osvvm.OsvvmContext;

library osvvm_common;
  context osvvm_common.OsvvmCommonContext;

architecture Basic1 of TestCtrl is
  signal TestDone : integer_barrier := 1;

  constant DW : integer := DATA_WIDTH;
  variable RxData : std_logic_vector(DW-1 downto 0);
  variable Num : integer;
  variable Available : boolean;
  constant BurstLen : integer := 4;
  variable BurstVec : slv_vector(1 to BurstLen)(DW-1 downto 0);

begin
  ControlProc : process
  begin
    SetTestName("TbFifo_Basic1");
    SetLogEnable(PASSED, TRUE);
    SetLogEnable(INFO, TRUE);

    wait for 0 ns; wait for 0 ns;
    TranscriptOpen;
    SetTranscriptMirror(TRUE);

    wait until nReset = '1';
    ClearAlerts;

    WaitForBarrier(TestDone, 5 ms);

    TranscriptClose;
    EndOfTestReports;
    std.env.stop;
    wait;
  end process;

  MainProc : process
    variable TxData : std_logic_vector(DW-1 downto 0);
  begin
    wait until nReset = '1';
    WaitForClock(FifoTxRec, 2);

    -- Single word
    TxData := (others => '0');
    TxData(7 downto 0) := x"A5";
    Send(FifoTxRec, TxData);
    Get(FifoRxRec, RxData);
    AffirmIfEqual(RxData, TxData, "Single word loopback");

    -- Burst
    for i in 1 to BurstLen loop
      BurstVec(i) := std_logic_vector(to_unsigned(i, DW));
    end loop;
    SendBurstVector(FifoTxRec, BurstVec);

    Num := BurstLen;
    GotBurst(FifoRxRec, BurstLen, Available);
    AffirmIf(Available, "GotBurst true before GetBurst");

    GetBurst(FifoRxRec, Num);
    AffirmIfEqual(Num, BurstLen, "GetBurst returned length");

    for i in 1 to BurstLen loop
      TxData := Pop(RxBurstFifo);
      AffirmIfEqual(TxData, BurstVec(i), "Burst word " & to_string(i));
    end loop;

    WaitForClock(FifoTxRec, 2);
    WaitForBarrier(TestDone);
    wait;
  end process;
end architecture Basic1;

configuration TbFifo_Basic1 of TbFifo is
  for TestHarness
    for TestCtrl_1 : TestCtrl
      use entity work.TestCtrl(Basic1);
    end for;
  end for;
end configuration TbFifo_Basic1;
