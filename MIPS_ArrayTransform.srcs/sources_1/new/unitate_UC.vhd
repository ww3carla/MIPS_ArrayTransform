library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity unitate_UC is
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
end unitate_UC;

architecture Behavioral of unitate_UC is
    signal opcode : STD_LOGIC_VECTOR(5 downto 0);
begin

    opcode <= instr;
    process(opcode)
    begin
        regDst    <= '0';
        extOp     <= '0';
        aluSrc    <= '0';
        branch    <= '0';
        jump      <= '0';
        memWrite  <= '0';
        memtoReg  <= '0';
        regWrite  <= '0';
        branch_ge <= '0';
        branch_bn <= '0';
        aluOp     <= "000";

        case opcode is
            when "000000" =>
                regDst   <= '1';
                regWrite <= '1';
                aluOp    <= "000";
            
            -- ADDI
            when "001000" =>
                extOp     <= '1';
                aluSrc    <= '1';
                regWrite  <= '1';
                aluOp     <= "001";

            -- LW
            when "100011" =>
                extOp     <= '1';
                aluSrc    <= '1';
                memtoReg  <= '1';
                regWrite  <= '1';
                aluOp     <= "001";

            -- SW
            when "101011" =>
                extOp     <= '1';
                aluSrc    <= '1';
                memWrite  <= '1';
                aluOp     <= "001";

            -- BEQ
            when "000100" =>
                branch <= '1';
                extOp <= '1';
                aluOp     <= "010";
            
            --BNE
            when "000101" =>
                branch_bn <= '1';
                extOp <= '1';
                aluOp  <= "010";

            -- ANDI
            when "001100" =>
                extOp     <= '1';
                aluSrc    <= '1';
                regWrite  <= '1';
                aluOp     <= "011"; -- AND

            -- ORI
            when "001101" =>
                extOp     <= '1';
                aluSrc    <= '1';
                regWrite  <= '1';
                aluOp     <= "110"; -- OR

            -- JUMP
            when "000010" =>
                jump <= '1';

            -- BGEZ (rt = 00001)
            when "000001" =>
                branch_ge <= '1';
                extOp <= '1';
                aluOp  <= "010";

            when others =>
                null;
        end case;
    end process;
end Behavioral;
