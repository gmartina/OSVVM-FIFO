--
--  File Name:         FifoDut.vhd
--  Design Unit Name:  FifoDut
--
--  Description:
--    Minimal 1-deep FWFT ready/valid FIFO DUT for exercising the VC.
--    This is a testbench-only helper.
--
library ieee;
  use ieee.std_logic_1164.all;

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

architecture rtl of FifoDut is
  signal vld_r  : std_logic := '0';
  signal data_r : std_logic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
begin
  -- 1-deep FWFT behavior
  InReady  <= (not vld_r) or OutReady;
  OutValid <= vld_r;
  OutData  <= data_r;

  process (Clk)
  begin
    if rising_edge(Clk) then
      if nReset = '0' then
        vld_r  <= '0';
        data_r <= (others => '0');
      else
        -- capture new word when accepted
        if InValid = '1' and InReady = '1' then
          data_r <= InData;
          vld_r  <= '1';
        elsif OutValid = '1' and OutReady = '1' then
          vld_r <= '0';
        end if;
      end if;
    end if;
  end process;
end architecture rtl;
