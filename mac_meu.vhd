library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity mac_meu is
  port (
    clock  : in  std_logic := '0' ;
    reset  : in  std_logic := '0' ;
    A, B : in  unsigned(3 downto 0) := (others => '0');
    RESULT : out  unsigned(9 downto 0)
  ) ;
end mac_meu;

architecture behavior of mac_meu is

    signal mult_reg : unsigned(7 downto 0) := (others => '0') ;
    signal acc_reg  : unsigned(9 downto 0) := (others => '0') ;

begin

    mult_reg <= A * B;

    process(clock, reset)
    begin
        if reset = '1' then
            acc_reg  <= (others => '0') ;
        elsif rising_edge(clock) then
            acc_reg  <= acc_reg + mult_reg;
        end if ;
    end process ;

    RESULT <= acc_reg;

end behavior ;