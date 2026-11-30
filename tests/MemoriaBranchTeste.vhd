library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;
use STD.TEXTIO.ALL;
use STD.ENV.ALL;

-- Arquitetura alternativa da memoria para verificar os branches.
-- Para executar este teste, analise este arquivo por ultimo antes do testbench.
architecture TesteBranch of Memoria is
    type memoria_array is array (0 to 4095) of std_logic_vector(31 downto 0);
    signal palavras : memoria_array := (others => (others => '0'));

    type resultados_array is array (0 to 7) of std_logic_vector(31 downto 0);
    constant esperado : resultados_array := (
        0 => x"00000001", -- BLT tomado
        1 => x"00000000", -- BLT nao tomado
        2 => x"00000001", -- BGE tomado
        3 => x"00000000", -- BGE nao tomado
        4 => x"00000001", -- BLTU tomado
        5 => x"00000000", -- BLTU nao tomado
        6 => x"00000001", -- BGEU tomado
        7 => x"00000000"  -- BGEU nao tomado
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
        file programa : text open read_mode is "tests/programa_branch.hex";
        variable linha : line;
        variable palavra : std_logic_vector(31 downto 0);
        variable carregadas : integer := 0;
        variable aprovados : integer := 0;
    begin
        while not endfile(programa) loop
            assert carregadas < palavras'length
                report "Programa de branch maior que a memoria" severity failure;
            readline(programa, linha);
            hread(linha, palavra);
            palavras(carregadas) <= palavra;
            carregadas := carregadas + 1;
        end loop;
        report "Instrucoes do teste de branch carregadas: " & integer'image(carregadas);

        loop
            wait until rising_edge(clk);
            if MemWrite = '1' then
                assert aprovados < esperado'length
                    report "Escrita extra no teste de branch" severity failure;
                assert unsigned(endereco) = to_unsigned(16#2000# + 4 * aprovados, 32)
                    report "Endereco inesperado no teste de branch " & integer'image(aprovados + 1)
                    severity failure;
                assert DadoEscrita = esperado(aprovados)
                    report "Branch " & integer'image(aprovados + 1) &
                           ": esperado " & to_hstring(esperado(aprovados)) &
                           ", obtido " & to_hstring(DadoEscrita)
                    severity failure;

                palavras(to_integer(unsigned(endereco(13 downto 2)))) <= DadoEscrita;
                report "BRANCH APROVADO " & integer'image(aprovados + 1) &
                       ": " & to_hstring(DadoEscrita);
                aprovados := aprovados + 1;
                if aprovados = esperado'length then
                    report "8 testes de branch aprovados, 0 reprovados";
                    finish;
                end if;
            end if;
        end loop;
    end process;

    process
    begin
        wait for 10000 ns;
        assert false report "Tempo esgotado antes dos 8 testes de branch" severity failure;
    end process;
end TesteBranch;
