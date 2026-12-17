# TODO - STRY00211349 (Pendências)

1. **Validador (`validar_relatorio.py`) — quebra de linha no fallback `psql`**:
   - Quando executado fora do ambiente com `psycopg2` (`db.py`), o fallback via `psql -A -F \x1f` quebra linhas quando campos texto livres (`no_solicitacao` em `Concluídos sem Contagem` e `de_justificativa_alteracao` em `Ausências Registradas`) contêm quebras de linha (`\n`), gerando contagem maior no `BD` (`458` vs `453` e `63` vs `55`).
   - **Sugestão:** instalar `xlrd` no `.venv` do `db.py` ou ajustar `run_query` no `validar_relatorio.py` para usar separador de registro (`-R`) ou JSON (`row_to_json`) no `psql`.

2. **Consulta `sql/34_quantidade_dias_atendimento_defeitos_V2.sql`**:
   - Falha na execução no banco com `UndefinedTable: relation "gct.gcttb328_hstro_atendimento_defeito" does not exist`.
   - Definir se a tabela/consulta será criada/corrigida para a prévia ou removida definitivamente.

3. **Abas mantidas comentadas em `RelatorioIndicadoresContratoUnficadoBean.java`**:
   - `IDE(Suporte)` (`listarIndicadorSuporteIde`)
   - `Dias Atendimento Defeitos` (`listarIndicadorDiasAtendimentoDefeitos`)
   - `Solicitações Suporte` (`listarIndicadorSolicitacoesSuporte`)
   - Confirmar se permanecem desativadas ou se devem ser reativadas em próxima etapa.

4. **Validação em lote dos 16 contratos**:
   - Após deploy do EAR gerado pelo `src/Fontes/build`, baixar o `.zip` consolidado (`SIGCT_PREVIA_INDICADORES_yyyy-MM-dd_HHmm.zip`) em `testeIndicadores.xhtml` e validar com `validar_relatorio.py`.
