library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top_level_tb is
end entity top_level_tb;

architecture sim of top_level_tb is
    constant clk_period : time := 10 ns;

    signal clock : std_logic := '0';
    signal reset : std_logic := '0';
    signal start : std_logic := '0';

    signal a0, a1, a2 : signed(4 downto 0) := (others => '0');
    signal b0, b1, b2 : signed(4 downto 0) := (others => '0');

    signal result : signed(31 downto 0);
    signal done   : std_logic;

    signal C11, C12, C13 : signed(31 downto 0) := (others => '0');
    signal C21, C22, C23 : signed(31 downto 0) := (others => '0');
    signal C31, C32, C33 : signed(31 downto 0) := (others => '0');

    type int_matrix is array (0 to 2, 0 to 2) of integer;

    constant A_mat : int_matrix := (
        (1, 2, 3),
        (4, 5, 6),
        (7, 8, 9)
    );

    constant B_mat : int_matrix := (
        (9, 8, 7),
        (6, 5, 4),
        (3, 2, 1)
    );

    constant C_exp : int_matrix := (
        (30, 24, 18),
        (84, 69, 54),
        (138, 114, 90)
    );

begin
    -- Free-running clock
    clock <= not clock after clk_period / 2;

    uut : entity work.top_level
        port map (
            clock  => clock,
            reset  => reset,
            start  => start,
            a0     => a0,
            a1     => a1,
            a2     => a2,
            b0     => b0,
            b1     => b1,
            b2     => b2,
            result => result,
            done   => done
        );

    stim_proc : process
    begin
        -- Inicialização
        reset <= '1';
        wait for 2 * clk_period;
        reset <= '0';
        wait for clk_period;

        for i in 0 to 2 loop
            for j in 0 to 2 loop
                -- Configura operandos para a linha de A e coluna de B
                a0 <= to_signed(A_mat(i, 0), a0'length);
                a1 <= to_signed(A_mat(i, 1), a1'length);
                a2 <= to_signed(A_mat(i, 2), a2'length);
                b0 <= to_signed(B_mat(0, j), b0'length);
                b1 <= to_signed(B_mat(1, j), b1'length);
                b2 <= to_signed(B_mat(2, j), b2'length);

                wait for clk_period;

                -- Inicia o cálculo do elemento Cij
                start <= '1';
                wait for clk_period;
                start <= '0';

                -- Aguarda resultado válido
                wait until done = '1';

                case i is
                    when 0 =>
                        case j is
                            when 0 => C11 <= result;
                            when 1 => C12 <= result;
                            when 2 => C13 <= result;
                            when others => null;
                        end case;
                    when 1 =>
                        case j is
                            when 0 => C21 <= result;
                            when 1 => C22 <= result;
                            when 2 => C23 <= result;
                            when others => null;
                        end case;
                    when 2 =>
                        case j is
                            when 0 => C31 <= result;
                            when 1 => C32 <= result;
                            when 2 => C33 <= result;
                            when others => null;
                        end case;
                    when others => null;
                end case;

                assert to_integer(result) = C_exp(i, j)
                    report "Resultado incorreto em C" & integer'image(i + 1) & integer'image(j + 1) &
                           ": esperado=" & integer'image(C_exp(i, j)) &
                           ", obtido=" & integer'image(to_integer(result))
                    severity error;

                report "C" & integer'image(i + 1) & integer'image(j + 1) &
                       " = " & integer'image(to_integer(result));

                wait until done = '0';
                wait for clk_period;
            end loop;
        end loop;

        assert false report "Teste concluído" severity note;
        wait;
    end process stim_proc;

end architecture sim;