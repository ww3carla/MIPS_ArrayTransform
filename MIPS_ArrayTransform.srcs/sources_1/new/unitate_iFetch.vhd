library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.NUMERIC_STD.ALL;

entity unitate_iFetch is
    Port (jump: in std_logic;
          jumpAddress: in std_logic_vector(31 downto 0);
          PCSrc: in std_logic;
          branchAddress: in std_logic_vector(31 downto 0);
          en: in std_logic;
          rst: in std_logic;
          clk: in std_logic;
          instruction: out std_logic_vector(31 downto 0);
          PCRez: out std_logic_vector(31 downto 0));
end unitate_iFetch;

architecture Behavioral of unitate_iFetch is

signal q: std_logic_vector(31 downto 0):= (others => '0');
signal pcaux: std_logic_vector(31 downto 0);
signal s1: std_logic_vector(31 downto 0);
signal d: std_logic_vector(31 downto 0);

type ROM_type is array (0 to 63) of std_logic_vector (31 downto 0);
signal ROM: ROM_type := (
  B"100011_00000_00001_0000000000000000", -- LW   $1, 0($0) (citesc A)                   X"8C010000"
  B"100011_00000_00010_0000000000000100", -- LW   $2, 4($0) (citesc N)                   X"8C020004"
  B"100011_00000_00011_0000000000001000", -- LW   $3, 8($0) (citesc X)                   X"8C030008"
  B"001000_00000_00100_0000000000000000", -- ADDI $4, $0, 0 (initializare i cu 0)        X"20040000"
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  
  --bucla
  B"000100_00100_00010_0000000000011011", -- BEQ  $4, $2, FINAL (daca i==N sar la final) X"10820008" / dupa hazard: BEQ  $4, $2, 27(34-6-1)  X"1082001B"
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  B"100011_00001_00101_0000000000000000", -- LW   $5, 0($1) (citesc array[i])            X"8C250000"  
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  B"000000_00011_00101_00110_00000_101010", -- SLT $6, $3, $5 (X < array[i])             X"10820008"  
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp   
  B"100100_00110_00110_0000000000000000",   -- ANDI $6, $6, 1 (asigurare binara curata)  X"10820008"
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  B"000100_00110_00000_0000000000000101", -- BEQ $6, $0, ELSE  daca e 0 sar la else      X"0065302A" / dupa hazard: BEQ  $4, $2, 5(24-18-1)  X"10C00005"
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  
  --triplul
  B"000000_00101_00101_00111_00000_100000", -- ADD $7, $5, $5 (2 * array[i])             X"00A53820"
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  B"000000_00111_00101_00101_00000_100000", -- ADD $5, $7, $5 (3 * array[i])             X"00E52820"
  B"000010_00000000000000000000001100",     -- J STORE sar peste ELSE direct la STORE    X"0800000C"
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  
  --else jumatate
  B"000000_00101_00000_00101_00001_000010", -- SRL $5, $5, 1 impartirea intreaga la 2    X"00A05082"
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  
  --store
  B"101011_00001_00101_0000000000000000", -- SW $5, 0($1) -> array[i] = noua valoare     X"AC250000"
  B"001000_00100_00100_0000000000000001", -- ADDI $4, $4, 1 (i++)                        X"20210001"
  B"001000_00001_00001_0000000000000100", -- ADDI $1, $1, 4 (avanseaza in sir)           X"20210004"
  B"000010_00000000000000000000000100",  -- J LOOP                                       X"08000004"
  B"000000_00000_00000_00000_00000_100000", -- ADD $0, $0, $0  NoOp
  others => X"00000000"
);

begin

process(clk,rst)
begin
if rst = '1' then
 q <= (others => '0');
 elsif(rising_edge(clk)) then
 if en = '1' then
  q <= d;
  end if;
end if;
end process;

instruction <= ROM(conv_integer(q(7 downto 2)));

pcaux <= q + 4;
PCRez <= pcaux;

s1 <= branchAddress when PCSrc='1' else pcaux;
d <= jumpAddress when jump='1' else s1;

end Behavioral;