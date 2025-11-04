library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.NUMERIC_STD.ALL;


entity unitate_ID is
   Port (
        clk       : in  STD_LOGIC;
        en        : in  STD_LOGIC;
        instr     : in  STD_LOGIC_VECTOR(25 downto 0);
        regWrite  : in  STD_LOGIC;
        --regDst    : in  STD_LOGIC;
        extOp     : in  STD_LOGIC;
        wd        : in  STD_LOGIC_VECTOR(31 downto 0); -- Write Data
        writeAddr        : in  STD_LOGIC_VECTOR(4 downto 0);
        rd1       : out STD_LOGIC_VECTOR(31 downto 0);
        rd2       : out STD_LOGIC_VECTOR(31 downto 0);
        ext_imm   : out STD_LOGIC_VECTOR(31 downto 0);
        func      : out STD_LOGIC_VECTOR(5 downto 0);
        sa        : out STD_LOGIC_VECTOR(4 downto 0);
        rt        : out STD_LOGIC_VECTOR(4 downto 0);
        rd        : out STD_LOGIC_VECTOR(4 downto 0)
    );
end unitate_ID;

architecture Behavioral of unitate_ID is

    type reg_file_type is array(0 to 31) of STD_LOGIC_VECTOR(31 downto 0);
    signal RF : reg_file_type := (others => (others => '0'));

    signal readAddr1, readAddr2: STD_LOGIC_VECTOR(4 downto 0);    --integer range 0 to 31;

begin

    readAddr1 <= instr(25 downto 21); 
    readAddr2 <= instr(20 downto 16);

    --writeAddr <= instr(15 downto 11) when regDst = '1' else
                 --instr(20 downto 16);

    rd1 <= RF(conv_integer(readAddr1));
    rd2 <= RF(conv_integer(readAddr2));

    process(clk)
    begin
        if falling_edge(clk) then
            if en = '1' and regWrite = '1' then
                RF(conv_integer(writeAddr)) <= wd;
            end if;
        end if;
    end process;

    Ext_Imm(15 downto 0) <= Instr(15 downto 0);
    Ext_Imm(31 downto 16) <= (others => Instr(15)) when ExtOp = '1' else
    (others => '0');
    
    func <= instr(5 downto 0);      -- func
    sa   <= instr(10 downto 6);     -- shift amount
    
    rd <= instr(15 downto 11);
    rt <= instr(20 downto 16);

end Behavioral;
