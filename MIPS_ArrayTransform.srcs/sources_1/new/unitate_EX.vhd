library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.NUMERIC_STD.ALL;

entity unitate_EX is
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
        branchAddress  : out STD_LOGIC_VECTOR(31 downto 0);
        rt             : in STD_LOGIC_VECTOR(4 downto 0);
        rd             : in STD_LOGIC_VECTOR(4 downto 0);
        regDst         : in  STD_LOGIC;
        rWA            : out STD_LOGIC_VECTOR(4 downto 0)
    );
end unitate_EX;

architecture Behavioral of unitate_EX is
    signal a, b, c: STD_LOGIC_VECTOR(31 downto 0);
    signal ALUCtr          : STD_LOGIC_VECTOR(2 downto 0);
    signal inter : STD_LOGIC_VECTOR(31 downto 0);
    signal regDst_i : STD_LOGIC;
    signal rWa_i : STD_LOGIC_VECTOR(4 downto 0);
begin

   --mux ALUSrc selecteaza intre rd2 si ext_imm
   a <= rd1;
   b <= rd2 when ALUSrc = '0' else ext_imm;
   
   --control ALUControl
   process(ALUOp, func)
    begin
        case ALUOp is
            when "000" =>  -- R-type
                case func is
                    when "100000" => ALUCtr <= "000"; -- ADD
                    when "100010" => ALUCtr <= "001"; -- SUB
                    when "100100" => ALUCtr <= "010"; -- AND
                    when "000010" => ALUCtr <= "011"; --SRL
                    when "101010" => ALUCtr <= "110"; --SLT
                    when others   => ALUCtr <= (others => 'X');
                end case;
            when "001" => ALUCtr <= "000"; -- ADDI, LW, SW
            when "011" => ALUCtr <= "100"; --ANDI
            when "110" => ALUCtr <= "101"; -- ORI
            when "010" => ALUCtr <= "001"; --BEQ, BGEZ, BNE
            when others => ALUCtr <= (others => 'X');
        end case;
    end process;
    
    --alu
    process(A, B, ALUCtr, sa)
    begin
        case ALUCtr is
            when "000" => c <= A + B;
            when "011" => c <= to_stdlogicvector (to_bitvector(B) srl conv_integer(sa));
            when "001" => c <= A - B;
            when "010" => c <= A and B;
            when "110" =>  --SLT
                if signed(A) < signed(B) then
                    C <= X"00000001";
                else
                    C <= X"00000000";
                end if;
            when others => c <= (others => 'X');
        end case;
    end process;
    
    ALURes <= c;
    
    --semnal de zero
    zero <= '1' when c = X"00000000" else '0';
    branch_gz <= not c(31);
    -- branchAddress <= (PC+4) + (Ext_Imm << 2)
    inter <= ext_imm(29 downto 0) & "00";
    branchAddress <= PC_4 + inter;
    
    rWA_i <= rt when regDst = '0' else rd;
    rWA <= rWA_i;

end Behavioral;
