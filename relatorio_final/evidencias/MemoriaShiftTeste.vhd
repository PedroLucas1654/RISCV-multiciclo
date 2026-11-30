library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;
use STD.TEXTIO.ALL;
use STD.ENV.ALL;

architecture TesteShift of Memoria is
    type memoria_array is array (0 to 4095) of std_logic_vector(31 downto 0);
    signal palavras : memoria_array := (others => (others => '0'));

    type resultados_array is array (0 to 13) of std_logic_vector(31 downto 0);
    constant esperado : resultados_array := (
         0 => x"00000001", -- SLL 0
         1 => x"00000002", -- SLL 1
         2 => x"80000000", -- SLL 31
         3 => x"00000001", -- SLL 32 usa cinco bits
         4 => x"80000000", -- SRL 0
         5 => x"40000000", -- SRL 1
         6 => x"00000001", -- SRL 31
         7 => x"80000000", -- SRL 32 usa cinco bits
         8 => x"80000000", -- SRA 0
         9 => x"C0000000", -- SRA 1
        10 => x"FFFFFFFF", -- SRA 31
        11 => x"80000000", -- SRA 32 usa cinco bits
        12 => x"7FFFFFFC", -- SRL de -8 por 1
        13 => x"FFFFFFFC"  -- SRA de -8 por 1
    );
begin
    process(endereco, MemRead, palavras)
    begin
        if MemRead = '1' and unsigned(endereco(31 downto 14)) = 0 then
            DadoLido <= palavras(to_integer(unsigned(endereco(13 downto 2))));
        else
            DadoLido <= (others => '0');
        end if;
    end process;

    process
        file programa : text open read_mode is "relatorio_final/evidencias/programa_shift.hex";
        variable linha : line;
        variable palavra : std_logic_vector(31 downto 0);
        variable carregadas : integer := 0;
        variable aprovados : integer := 0;
    begin
        while not endfile(programa) loop
            assert carregadas < palavras'length
                report "Programa Shift maior que a memoria" severity failure;
            readline(programa, linha);
            hread(linha, palavra);
            palavras(carregadas) <= palavra;
            carregadas := carregadas + 1;
        end loop;
        report "Instrucoes Shift carregadas: " & integer'image(carregadas);

        loop
            wait until rising_edge(clk);
            if MemWrite = '1' then
                assert aprovados < esperado'length
                    report "Escrita extra no teste Shift" severity failure;
                assert unsigned(endereco) = to_unsigned(16#2000# + 4 * aprovados, 32)
                    report "Endereco inesperado no teste Shift" severity failure;
                assert DadoEscrita = esperado(aprovados)
                    report "Shift " & integer'image(aprovados + 1) &
                           ": esperado " & to_hstring(esperado(aprovados)) &
                           ", obtido " & to_hstring(DadoEscrita)
                    severity failure;
                palavras(to_integer(unsigned(endereco(13 downto 2)))) <= DadoEscrita;
                report "SHIFT APROVADO " & integer'image(aprovados + 1) &
                       ": " & to_hstring(DadoEscrita);
                aprovados := aprovados + 1;
                if aprovados = esperado'length then
                    report "14 testes Shift aprovados, 0 reprovados";
                    finish;
                end if;
            end if;
        end loop;
    end process;

    process
    begin
        wait for 4000 ns;
        assert false report "Tempo esgotado antes dos 14 testes Shift" severity failure;
    end process;
end TesteShift;
