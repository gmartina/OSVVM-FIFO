--
--  File Name:         FifoDut.vhd
--  Design Unit Name:  FifoDut
--
--  Description:
--    Minimal 1-deep FWFT FIFO DUT used to demonstrate VC connections.
--
library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

entity FifoDut is
  generic (
    DATA_WIDTH : natural := 32
  );
  port (
    Clk      : in  std_logic;
    nReset   : in  std_logic;

    InValid  : in  std_logic;
    InReady  : out std_logic;
    InData   : in  std_logic_vector(DATA_WIDTH-1 downto 0);

    OutValid : out std_logic;
    OutReady : in  std_logic;
    OutData  : out std_logic_vector(DATA_WIDTH-1 downto 0)
  );
end entity FifoDut;

architecture FWFT_1Deep of FifoDut is
  signal HaveData : std_logic := '0';
  signal DataReg  : std_logic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
begin
  -- FWFT: output valid whenever HaveData=1
  OutValid <= HaveData;
  OutData  <= DataReg;

  -- Ready when empty OR will be popped this cycle
  InReady <= '1' when (HaveData = '0') or (OutReady = '1' and HaveData = '1') else '0';

  process (Clk)
    variable DoPop  : boolean;
    variable DoPush : boolean;
  begin
    if rising_edge(Clk) then
      if nReset = '0' then
        HaveData <= '0';
        DataReg  <= (others => '0');
      else
        DoPop  := (HaveData = '1') and (OutReady = '1');
        DoPush := (InValid = '1') and (InReady = '1');

        case std_logic'val(boolean'pos(DoPop)) & std_logic'val(boolean'pos(DoPush)) is
          when "00" =>
            null;
          when "01" =>
            HaveData <= '1';
            DataReg  <= InData;
          when "10" =>
            HaveData <= '0';
          when others =>
            -- pop+push: replace data (FWFT)
            HaveData <= '1';
            DataReg  <= InData;
        end case;
      end if;
    end if;
  end process;
end architecture FWFT_1Deep;
