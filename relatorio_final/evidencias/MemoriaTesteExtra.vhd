library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;
use STD.TEXTIO.ALL;
use STD.ENV.ALL;

architecture TesteExtra of Memoria is

    type memoria_array is array (0 to 4095) of std_logic_vector(31 downto 0);
    signal palavras : memoria_array := (others => (others => '0'));

    type resultados_array is array (0 to 25) of std_logic_vector(31 downto 0);
    constant esperado : resultados_array := (
         0 => x"FFFFFFFE", -- rs1 negativo: ORI
         1 => x"00000004", -- rs1 negativo: ANDI
         2 => x"FFFFFFFA", -- rs1 negativo: XORI
         3 => x"A5A5A5F5", -- padrao A5: ORI
         4 => x"000000A0", -- padrao A5: ANDI
         5 => x"5A5A5A5A", -- padrao A5: XORI
         6 => x"800007FF", -- bit de sinal: ORI
         7 => x"80000000", -- bit de sinal: ANDI
         8 => x"7FFFFFFF", -- bit de sinal: XORI
         9 => x"A5A5A5F5", -- sequencia: ORI
        10 => x"000000F5", -- sequencia: ANDI
        11 => x"0000005F", -- sequencia: XORI
        12 => x"0000005F", -- destino igual a origem
        13 => x"00000123", -- x0 como origem: ORI
        14 => x"00000000", -- x0 como origem: ANDI
        15 => x"FFFFFFFF", -- x0 como origem: XORI
        16 => x"00000000", -- x0 como destino: ORI
        17 => x"00000000", -- x0 como destino: ANDI
        18 => x"00000000", -- x0 como destino: XORI
        19 => x"00000000", -- x0 como origem e destino
        20 => x"A5A5A5F5", -- alternancia: ORI
        21 => x"05050505", -- alternancia: AND
        22 => x"050505AF", -- alternancia: XORI
        23 => x"0F0F0FAF", -- alternancia: OR
        24 => x"000000AF", -- alternancia: ANDI
        25 => x"0F0F0FA0"  -- alternancia: XOR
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
        file programa : text open read_mode is "tests/extra/programa_extra.hex";
        variable linha : line;
        variable palavra : std_logic_vector(31 downto 0);
        variable carregadas : integer := 0;
        variable aprovados : integer := 0;
    begin
        while not endfile(programa) loop
            assert carregadas < palavras'length
                report "Programa maior que a memoria" severity failure;
            readline(programa, linha);
            hread(linha, palavra);
            palavras(carregadas) <= palavra;
            carregadas := carregadas + 1;
        end loop;

        report "Instrucoes carregadas: " & integer'image(carregadas);

        loop
            wait until rising_edge(clk);
            if MemWrite = '1' then
                assert aprovados < esperado'length
                    report "Escrita extra na memoria" severity failure;
                assert unsigned(endereco) = to_unsigned(512 + 4 * aprovados, 32)
                    report "Endereco inesperado no teste " & integer'image(aprovados + 1)
                    severity failure;
                assert DadoEscrita = esperado(aprovados)
                    report "Teste " & integer'image(aprovados + 1) &
                           ": esperado " & to_hstring(esperado(aprovados)) &
                           ", obtido " & to_hstring(DadoEscrita)
                    severity failure;

                palavras(to_integer(unsigned(endereco(13 downto 2)))) <= DadoEscrita;
                report "APROVADO " & integer'image(aprovados + 1) &
                       ": " & to_hstring(DadoEscrita);
                aprovados := aprovados + 1;

                if aprovados = esperado'length then
                    report "26 testes aprovados, 0 reprovados";
                    finish;
                end if;
            end if;
        end loop;
    end process;

    process
    begin
        wait for 4000 ns;
        assert false report "Tempo esgotado antes dos 26 testes" severity failure;
    end process;

end TesteExtra;
