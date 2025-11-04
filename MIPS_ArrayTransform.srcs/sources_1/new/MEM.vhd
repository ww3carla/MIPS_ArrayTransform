
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.NUMERIC_STD.ALL;

entity MEM is
    Port (
        clk        : in  STD_LOGIC;
        en         : in  STD_LOGIC;
        memWrite   : in  STD_LOGIC;
        ALUResIn   : in  STD_LOGIC_VECTOR(31 downto 0);
        rd2        : in  STD_LOGIC_VECTOR(31 downto 0);
        memData    : out STD_LOGIC_VECTOR(31 downto 0);
        ALUResOut  : out STD_LOGIC_VECTOR(31 downto 0)
    );
end MEM;

architecture Behavioral of MEM is

    type ram_type is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);
    signal ram : ram_type := (
        0 => x"00000005",  -- A = 5
        1 => x"00000003",  -- N = 3
        2 => x"00000002",  -- X = 2
        5 => x"00000002",
        6 => x"00000005",
        7 => x"00000001",
        others => (others => '0')
    );

begin

    process(clk)
    begin
        if rising_edge(clk) then
            if en = '1' and memWrite = '1' then
                ram(conv_integer(ALUResIn(7 downto 2))) <= rd2;
            end if;
        end if;
    end process;
    
    memData <= ram(conv_integer(ALUResIn(7 downto 2)));
    
    ALUResOut <= ALUResIn;

end Behavioral;
