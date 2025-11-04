library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.NUMERIC_STD.ALL;

entity test_env3 is
Port ( clk : in STD_LOGIC;
       btn : in STD_LOGIC_VECTOR (4 downto 0);
       sw : in STD_LOGIC_VECTOR (15 downto 0);
       led : out STD_LOGIC_VECTOR (15 downto 0);
       an : out STD_LOGIC_VECTOR (7 downto 0);
       cat : out STD_LOGIC_VECTOR (6 downto 0));
end test_env3;

architecture Behavioral of test_env3 is

    signal instr_full : STD_LOGIC_VECTOR(31 downto 0);
    signal rd1, rd2, ext_imm, wd : STD_LOGIC_VECTOR(31 downto 0);
    signal pc4 : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal func_ext : STD_LOGIC_VECTOR(31 downto 0);
    signal sa_ext   : STD_LOGIC_VECTOR(31 downto 0);
    signal regDst, extOp, aluSrc, branch, jump, jmpR, memWrite, memtoReg, regWrite : STD_LOGIC;
    signal aluOp : STD_LOGIC_VECTOR(2 downto 0);
    signal aluRes, aluResOut, memData : STD_LOGIC_VECTOR(31 downto 0);
    signal branchAddr : STD_LOGIC_VECTOR(31 downto 0);
    signal zero, pcSrc, en, branch_gt, branch_ne : STD_LOGIC;
    signal mux_out : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal sw_mux : STD_LOGIC_VECTOR(2 downto 0);
    signal instr_28: STD_LOGIC_VECTOR(27 downto 0);
    signal jumpAddr: STD_LOGIC_VECTOR(31 downto 0);
    signal poarta2, poarta3, poarta_f : STD_LOGIC;
        
    component unitate_iFetch
    Port (jump: in std_logic;
       jumpAddress: in std_logic_vector(31 downto 0);
       PCSrc: in std_logic;
       branchAddress: in std_logic_vector(31 downto 0);
       en: in std_logic;
       rst: in std_logic;
       clk: in std_logic;
       instruction: out std_logic_vector(31 downto 0);
       PCRez: out std_logic_vector(31 downto 0));
    end component; 
    component unitate_UC is
    Port (
        instr      : in  STD_LOGIC_VECTOR(5 downto 0);

        regDst     : out STD_LOGIC;
        extOp      : out STD_LOGIC;
        aluSrc     : out STD_LOGIC;
        branch     : out STD_LOGIC;
        branch_ge     : out STD_LOGIC;
        branch_bn     :out STD_LOGIC;
        jump       : out STD_LOGIC;
        memWrite   : out STD_LOGIC;
        memtoReg   : out STD_LOGIC;
        regWrite   : out STD_LOGIC;
        aluOp      : out STD_LOGIC_VECTOR(2 downto 0)
    );
end component;
 
    
    component unitate_ID is
   Port (
        clk       : in  STD_LOGIC;
        en        : in  STD_LOGIC;
        instr     : in  STD_LOGIC_VECTOR(25 downto 0);
        regWrite  : in  STD_LOGIC;
        regDst    : in  STD_LOGIC;
        extOp     : in  STD_LOGIC;
        wd        : in  STD_LOGIC_VECTOR(31 downto 0); -- Write Data
        
        rd1       : out STD_LOGIC_VECTOR(31 downto 0);
        rd2       : out STD_LOGIC_VECTOR(31 downto 0);
        ext_imm   : out STD_LOGIC_VECTOR(31 downto 0);
        func      : out STD_LOGIC_VECTOR(5 downto 0);
        sa        : out STD_LOGIC_VECTOR(4 downto 0)
    );
end component;
    
    component SSD is
    Port ( clk : in STD_LOGIC;
           digits : in STD_LOGIC_VECTOR(31 downto 0);
           an : out STD_LOGIC_VECTOR(7 downto 0);
           cat : out STD_LOGIC_VECTOR(6 downto 0));
    end component;
    
    component MPG
    Port(
       enable: out STD_LOGIC;
       btn: in STD_LOGIC;
       clk:in STD_LOGIC);
    end component;
    
    component unitate_EX is
    Port (
        rd1, rd2       : in  STD_LOGIC_VECTOR(31 downto 0);
        ext_imm        : in  STD_LOGIC_VECTOR(31 downto 0);
        sa             : in  STD_LOGIC_VECTOR(4 downto 0);
        func           : in  STD_LOGIC_VECTOR(5 downto 0);
        ALUOp          : in  STD_LOGIC_VECTOR(2 downto 0);
        ALUSrc         : in  STD_LOGIC;
        PC_4           : in  STD_LOGIC_VECTOR(31 downto 0);
        ALURes         : out STD_LOGIC_VECTOR(31 downto 0);
        zero           : out STD_LOGIC;
        branch_gz      : out STD_LOGIC;
        branchAddress  : out STD_LOGIC_VECTOR(31 downto 0)
    );
    end component;
    
    component MEM is
    Port (
        clk        : in  STD_LOGIC;
        en         : in  STD_LOGIC;
        memWrite   : in  STD_LOGIC;
        ALUResIn   : in  STD_LOGIC_VECTOR(31 downto 0);
        rd2        : in  STD_LOGIC_VECTOR(31 downto 0);
        memData    : out STD_LOGIC_VECTOR(31 downto 0);
        ALUResOut  : out STD_LOGIC_VECTOR(31 downto 0)
    );
    end component;
  

begin

    sw_mux <= sw(7 downto 5);
    
    poarta2 <= branch_ne and not(zero);
    poarta3 <= branch and zero;
    poarta_f <= poarta2 or poarta3;
    pcSrc <= poarta_f;
    
    u1: MPG port map(en, btn(0), clk);
    instr_28 <= instr_full(25 downto 0) & "00";
    jumpAddr <= pc4(31 downto 28) & instr_28;
    
    iFetch: unitate_iFetch port map (jump, jumpAddr, pcSrc, branchAddr, en, btn(1), clk, instr_full, pc4);
    uc: unitate_UC port map (instr_full(31 downto 26), regDst, extOp, aluSrc, branch, branch_gt, branch_ne, jump, memWrite, memtoReg, regWrite, aluOp);
    id: unitate_ID port map (clk, en, instr_full(25 downto 0), regWrite, regDst, extOp, wd, rd1, rd2, ext_imm, func_ext(5 downto 0), sa_ext(4 downto 0));

    func_ext(31 downto 6) <= (others => '0');
    sa_ext(31 downto 5) <= (others => '0');
    
    ex: unitate_EX port map (rd1, rd2, ext_imm, sa_ext(4 downto 0), func_ext(5 downto 0), aluOp, aluSrc, pc4, aluRes, zero, branch_gt, branchAddr);
    memory: MEM port map (clk, en, memWrite, aluRes, rd2, memData, aluResOut);
    
    wd <= memData when memtoReg = '1' else aluResOut;
    
    led(0) <= regWrite;
    led(1) <= memtoReg;
    led(3) <= jump;
    led(4) <= branch;
    led(5) <= aluSrc;
    led(6) <= extOp;
    led(7) <= regDst;
    --led(8) <= branch_gt;
    --led(9) <= branch_ne;
    led(12 downto 10) <= aluOp;
    
    process(sw_mux, instr_full, pc4, rd1, rd2, wd, aluRes, memData, ext_imm)
    begin
        case sw_mux is
            when "000" => mux_out <= instr_full;
            when "001" => mux_out <= pc4;
            when "010" => mux_out <= rd1;
            when "011" => mux_out <= rd2;
            when "100" => mux_out <= ext_imm;
            when "101" => mux_out <= ALURes;
            when "110" => mux_out <= memData;
            when "111" => mux_out <= wd;
            when others => mux_out <= (others => '0');
        end case;
    end process;
    
    SSD_i: SSD port map (clk, mux_out, an, cat);
end Behavioral;
