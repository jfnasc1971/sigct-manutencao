# Migração de Functions PL/pgSQL (PostgreSQL 9.1 → PostgreSQL 15)

Este diretório contém os DDLs das **37 functions** extraídas de `sql/9.1/functions`, convertidos para o padrão `NOME_FUNCTION_DDL.sql` e validados contra o banco `gctschema` (**PostgreSQL 15**) via `plpgsql_check`.

---

## 1. Functions totalmente corrigidas e validadas (`14` — 0 erros no `plpgsql_check`)

| Arquivo DDL | Correção aplicada |
| :--- | :--- |
| [BUSCAVALORFAIXA_DDL.sql](functions/BUSCAVALORFAIXA_DDL.sql) | Substituído identificador inexistente `qt_dia_atraso` pelo parâmetro `quantidade`. |
| [CALCULAR_MD5_DDL.sql](functions/CALCULAR_MD5_DDL.sql) | Corrigida chamada `gct.normalizar_texto(...)` → `gct.normalizar(...)`. |
| [GCTFN007_CAPTURA_AMOSTRA_INDICADOR_DDL.sql](functions/GCTFN007_CAPTURA_AMOSTRA_INDICADOR_DDL.sql) | Cast explícito `nu_entrega = e.nu_entrega::varchar` (`gcttb119.nu_entrega` é `varchar`). |
| [GCTFN039_IAE_1_DDL.sql](functions/GCTFN039_IAE_1_DDL.sql) | Cast explícito `t.nu_entrega::varchar = a.nu_entrega`. |
| [GCTFN040_IAE_2_DDL.sql](functions/GCTFN040_IAE_2_DDL.sql) | Cast explícito `t.nu_entrega::varchar = a.nu_entrega` e `COUNT(a.*)::numeric` para casar com `RETURNS TABLE(contador numeric)`. |
| [GCTFN043_ITE_1_DDL.sql](functions/GCTFN043_ITE_1_DDL.sql) | Cast explícito `a.nu_entrega::numeric` na chamada de `gctfn057_calcula_pendencia`. |
| [GCTFN050_IPP_2_DDL.sql](functions/GCTFN050_IPP_2_DDL.sql) | Cast explícito `pe.nu_entrega::varchar = a.nu_entrega`, `a.nu_entrega::numeric` em `gctfn057_calcula_pendencia`, e casts `::numeric`/`::date` no `RETURN QUERY`. |
| [GCTFN051_IQP_1_DDL.sql](functions/GCTFN051_IQP_1_DDL.sql) | Cast explícito `t.nu_entrega::varchar = a.nu_entrega`. |
| [GCTFN052_IQP_2_DDL.sql](functions/GCTFN052_IQP_2_DDL.sql) | Cast explícito `t.nu_entrega::varchar = a.nu_entrega` e `a.nu_entrega::numeric` no `RETURN QUERY`. |
| [GCTFN055_FRA_1_DDL.sql](functions/GCTFN055_FRA_1_DDL.sql) | Cast `a.nu_entrega::numeric` em `gctfn057_calcula_pendencia`, `(dh_efetiva_entrega::date - dh_prevista_entrega::date)` para evitar `interval - integer`, e casts `::numeric`/`::date` no `RETURN QUERY`. |
| [GCTFN104_CALC_TAMANHO_TOTAL_EQUIPE_DDL.sql](functions/GCTFN104_CALC_TAMANHO_TOTAL_EQUIPE_DDL.sql) | Corrigido nome da view para `gct.gctvw047_amostra_ciclos_trabalho_empenho`. |
| [GCTFN129_CONSOLIDAR_DSTRBCO_CUSTOS_DDL.sql](functions/GCTFN129_CONSOLIDAR_DSTRBCO_CUSTOS_DDL.sql) | Ajustada chamada interna para a sobrecarga existente de 4 argumentos `(p_de_fatura, p_nu_mtrca_responsavel, faturamento.nu_contrato, faturamento.ic_tipo_contratacao::varchar)`. |
| [GCTFN406_CALCULAR_INDICADOR_RETROATIVO_DDL.sql](functions/GCTFN406_CALCULAR_INDICADOR_RETROATIVO_DDL.sql) | Corrigido `RAISE NOTICE` de `p_dt_inicio_periodo_consulta` / `p_dt_final_periodo_consulta` para `p_dt_inicio_atendimento` / `v_dt_final_fatura`. |
| [GCTFN436_PESQUISA_DESCR_ACAO_EQUIPE_DDL.sql](functions/GCTFN436_PESQUISA_DESCR_ACAO_EQUIPE_DDL.sql) | Removido operador `||` sobrando antes de `;` e ajustado `INTO` de 7 para 6 variáveis. |

---

## 2. Functions com correções parciais que referenciam colunas/objetos removidos (`11`)

Essas functions receberam as correções de tipo, `interval` ou nome de tabela, mas ainda falham no `plpgsql_check` porque o modelo atual de `gctschema` não possui mais determinadas colunas:

- **Coluna removida `i.nu_tipo_faixa_fns` em `gcttb112_tipo_indicador` (`8`):**
  - `GCTFN008_IAE_DDL.sql`, `GCTFN011_IPP_DDL.sql`, `GCTFN012_IQP_DDL.sql`, `GCTFN017_IAEV2_DDL.sql`, `GCTFN020_IPPV2_DDL.sql`, `GCTFN021_IQPV2_DDL.sql`, `GCTFN025_FRA_DDL.sql`, `GCTFN026_FRA_CONTRATO_DDL.sql`
  - *(Todas já tiveram o cast de `nu_entrega` e, no caso de `IPP`/`IPPV2`/`FRA`, a conversão de `interval` para horas `numeric` ou dias `::date - ::date` corrigidos.)*
- **Coluna removida `nu_tipo_agrupador_indicador` em `gcttb122_situacao_entrega_indicador` (`2`):**
  - `GCTFN009_ITE_DDL.sql`, `GCTFN018_ITEV2_DDL.sql` *(casts de `nu_entrega` corrigidos).*
- **Tabela corrigida, mas coluna ausente (`1`):**
  - `GCTFN086_CALC_VR_PARTICIPACAO_EQUIPE_EMPENHO_DDL.sql`: nome da tabela corrigido para `gct.gcttb710_participacao_slctco_empenho`, porém a coluna `qt_dia_trabalho_ciclo` não existe nessa tabela.

---

## 3. Functions legadas / incompatíveis com o catálogo atual (`12`)

Mantidas no diretório `functions/` com aviso `-- AVISO LEGADO/CATALOGO:` no cabeçalho para decisão de descarte ou refatoração pela equipe:

- `GCTFN004_ATUALIZA_FATORES_TERMO_DDL.sql`: referencia a tabela inexistente `gct.demandas_migradas` (legado de migração).
- `GCTFN010_IEE_DDL.sql` e `GCTFN019_IEEV2_DDL.sql`: referenciam a coluna removida `nu_tipo_agrupador_indicador` em `gcttb122_situacao_entrega_indicador`.
- `GCTFN031_CALCULAR_INDICADOR_SISTEMA_DDL.sql` e `GCTFN036_CALCULAR_INDICADOR_DDL.sql`: referenciam a coluna removida `ti.nu_tipo_faixa_fns` em `gcttb112_tipo_indicador`.
- `GCTFN068_CONFIG_PERMISSAO_CONTRATACAO_DDL.sql`, `GCTFN069_CNTRLE_STCO_ORDEM_SERVICO_DDL.sql` e `GCTFN070_CNTRLE_STCO_ENTREGA_DDL.sql`: o `INSERT` original inclui 4 colunas (`nu_contrato`, `nu_tipo_grupo`, `nu_tipo_servico`, `nu_tipo_forma`) que foram removidas das tabelas `gcttb149_permissao_contratacao`, `gcttb153_cntrle_stco_ordem_servico` e `gcttb150_cntrle_stco_entrega`.
- `GCTFN130_CONSOLIDAR_DSTRBCO_CUSTOS_DEMANDA_DDL.sql`: referencia a coluna `nu_fatura` inexistente em `gcttb600_dstrbco_custo` (que utiliza `de_fatura` / `dt_mes_ano_referencia`).
- `GCTFN201_ORDEM_PAGAMENTO_DDL.sql` e `GCTFN202_ORDEM_PAGAMENTO_DDL.sql`: chamam `gctfn200_gerar_ordem_pagamento(numeric)` (1 argumento), mas a assinatura atual exige `(p_nu_fatura numeric, p_nu_contrato numeric)` e `gcttb102_fatura` não possui `nu_contrato`.
- `GCTFN111_PROCESSAR_INDICADORES_DDL.sql`: utiliza `RECORD` dinâmico (`FOR equipe IN EXECUTE v_sql`), gerando aviso estático esperado do `plpgsql_check` (`record "equipe" is not assigned yet`), sem impedimento em execução normal.
