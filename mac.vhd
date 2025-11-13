library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mac is
	generic (
		WIDTH : natural := 16
	);
	port (
		clk     : in  std_logic;
		rst     : in  std_logic;
		en      : in  std_logic;
		clr     : in  std_logic;
		a       : in  std_logic_vector(WIDTH - 1 downto 0);
		b       : in  std_logic_vector(WIDTH - 1 downto 0);
		acc_out : out std_logic_vector((2 * WIDTH) - 1 downto 0)
	);
end entity mac;

architecture rtl of mac is
	signal acc_reg  : unsigned((2 * WIDTH) - 1 downto 0) := (others => '0');
	signal mult_val : unsigned((2 * WIDTH) - 1 downto 0);
begin
	mult_val <= unsigned(a) * unsigned(b);

	-- Multiply-accumulate with synchronous reset and clear
	process (clk)
	begin
		if rising_edge(clk) then
			if rst = '1' then
				acc_reg <= (others => '0');
			elsif clr = '1' then
				acc_reg <= (others => '0');
			elsif en = '1' then
				acc_reg <= acc_reg + mult_val;
			end if;
		end if;
	end process;

	acc_out <= std_logic_vector(acc_reg);
end architecture rtl;
