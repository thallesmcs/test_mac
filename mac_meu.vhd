library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity mac_meu is
  port (
    clock  : in  std_logic := '0' ;
    reset  : in  std_logic := '0' ;
    A, B : in  signed(4 downto 0) := (others => '0');
    RESULT : out  signed(31 downto 0)
  ) ;
end mac_meu;

architecture behavior of mac_meu is

    signal mult_reg : signed(9 downto 0) := (others => '0') ;
    signal acc_reg  : signed(31 downto 0) := (others => '0') ;

begin

    process(clock, reset)
    begin
        if reset = '1' then
            mult_reg <= (others => '0') ;
            acc_reg  <= (others => '0') ;
        elsif rising_edge(clock) then
            mult_reg <= A * B;
            acc_reg  <= acc_reg + mult_reg;
        end if ;
    end process ;

    RESULT <= acc_reg;

end behavior ;