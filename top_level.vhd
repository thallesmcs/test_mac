library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top_level is
    port (
        clock : in  std_logic;
        reset : in  std_logic;
        start : in  std_logic;
        a0    : in  signed(4 downto 0);
        a1    : in  signed(4 downto 0);
        a2    : in  signed(4 downto 0);
        b0    : in  signed(4 downto 0);
        b1    : in  signed(4 downto 0);
        b2    : in  signed(4 downto 0);
        result: out signed(31 downto 0);
        done  : out std_logic
    );
end entity top_level;

architecture rtl of top_level is
    type mac_state_t is (inicio, carrega0, carrega1, carrega2, acumula, fim);

    signal estado_atual : mac_state_t := inicio;
    signal proximo_estado    : mac_state_t := inicio;

    signal mac_a      : signed(4 downto 0) := (others => '0');
    signal mac_b      : signed(4 downto 0) := (others => '0');
    signal mac_reset  : std_logic := '1';
    signal done_reg   : std_logic := '0';
    signal result_reg : signed(31 downto 0) := (others => '0');
    signal mac_result : signed(31 downto 0);


    component mac_meu is
        port (
            clock  : in  std_logic := '0' ;
            reset  : in  std_logic := '0' ;
            A, B : in  signed(4 downto 0) := (others => '0');
            RESULT : out  signed(31 downto 0)
        ) ;
    end component;

begin
    mac : mac_meu
        port map (
            clock  => clock,
            reset  => mac_reset,
            A      => mac_a,
            B      => mac_b,
            RESULT => mac_result
        );

    state_reg : process (clock, reset)
    begin
        if reset = '1' then
            estado_atual <= inicio;
            result_reg    <= (others => '0');
            done_reg      <= '0';
        elsif rising_edge(clock) then
            estado_atual <= proximo_estado;
            if estado_atual = fim then
                result_reg <= mac_result;
                done_reg   <= '1';
            elsif proximo_estado = inicio then
                result_reg <= (others => '0');
                done_reg   <= '0';
            else
                done_reg <= '0';
            end if;
        end if;
    end process state_reg;

    fsm_comb : process (estado_atual, start, a0, a1, a2, b0, b1, b2)
    begin
        mac_a     <= (others => '0');
        mac_b     <= (others => '0');
        mac_reset <= '0';
        proximo_estado <= estado_atual;

        case estado_atual is
            when inicio =>
                mac_reset <= '1';
                if start = '1' then
                    proximo_estado <= carrega0;
                end if;

            when carrega0 =>
                mac_a     <= a0;
                mac_b     <= b0;
                proximo_estado <= carrega1;

            when carrega1 =>
                mac_a     <= a1;
                mac_b     <= b1;
                proximo_estado <= carrega2;

            when carrega2 =>
                mac_a     <= a2;
                mac_b     <= b2;
                proximo_estado <= acumula;

            when acumula =>
                mac_a     <= (others => '0');
                mac_b     <= (others => '0');
                proximo_estado <= fim;

            when fim =>
                mac_a     <= (others => '0');
                mac_b     <= (others => '0');
                if start = '0' then
                    proximo_estado <= inicio;
                end if;
        end case;
    end process fsm_comb;

    result <= result_reg;
    done   <= done_reg;

end architecture rtl;