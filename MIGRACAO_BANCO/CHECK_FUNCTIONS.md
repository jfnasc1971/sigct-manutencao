# Verificação de Árvores de Chamadas de Functions (`plpgsql_check` — PostgreSQL 15)

Validação estática realizada no banco `gctschema` via [bin/db.py](bin/db.py) utilizando `plpgsql_check_function_tb`.

---

## 1. `gct.gctfn300_fechar_faturamento`

- **Status geral:** **33 functions distintas** alcançáveis na árvore de chamadas; **todas as 33 com `0` erros** (`[OK: 0 err]`).
- **Observações do código:**
  - O loop por equipe possui `EXCEPTION WHEN OTHERS` que apenas emite `RAISE NOTICE` e segue para a próxima equipe.
  - **Ponto de atenção lógico (legado do 9.1):** no `SELECT ... INTO v_dt_inicio_fatura, v_dt_final_fatura, v_qt_faturas ... GROUP BY ...`, se não houver faturas para `v_dt_referencia`, o `GROUP BY` retorna 0 linhas e `v_qt_faturas` recebe `NULL` (não `0`), fazendo `if (v_qt_faturas = 0)` não encerrar a execução. Recomenda-se `COALESCE(v_qt_faturas, 0) = 0`.

### Árvore de chamadas

```text
- gctfn300_fechar_faturamento [OK: 0 err, 0 warn]
  - gctfn301_coletar_amostra_faturamento [OK: 0 err, 0 warn]
    - gctfn405_obter_qntde_membros_equipe_periodo [OK: 0 err, 2 warn]
    - gctfn135_recuperar_rubrica [OK: 0 err, 0 warn]
  - gctfn302_gerar_termo_equipe [OK: 0 err, 8 warn]
    - gctfn305_dias_entre_data [OK: 0 err, 1 warn]
    - gctfn046_gerar_codigo_termo [OK: 0 err, 0 warn]
  - gctfn402_gerar_termo_equipe_perfil [OK: 0 err, 7 warn]
    - gctfn305_dias_entre_data (já listada)
    - gctfn046_gerar_codigo_termo (já listada)
  - gctfn451_gerar_termo_equipe_milheiros [OK: 0 err, 27 warn]
    - gctfn301_coletar_amostra_faturamento (já listada)
    - gctfn305_dias_entre_data (já listada)
    - gctfn046_gerar_codigo_termo (já listada)
  - gctfn303_calcular_indicador [OK: 0 err, 0 warn]
    - gctfn306_indicador_qualidade [OK: 0 err, 2 warn]
      - gctfn314_registrar_valor_indicador_equipe [OK: 0 err, 0 warn]
        - gctfn317_calc_fns_indic_equipe [OK: 0 err, 0 warn]
    - gctfn307_indicador_prazo [OK: 0 err, 2 warn]
      - gctfn316_calc_dt_prevista [OK: 0 err, 0 warn]
      - gctfn314_registrar_valor_indicador_equipe (já listada)
    - gctfn308_indicador_estoque [OK: 0 err, 1 warn]
      - gctfn316_calc_dt_prevista (já listada)
      - gctfn314_registrar_valor_indicador_equipe (já listada)
    - gctfn309_indicador_valor [OK: 0 err, 2 warn]
      - gctfn315_registrar_valor_indicador_ciclo_trabalho [OK: 0 err, 0 warn]
      - gctfn314_registrar_valor_indicador_equipe (já listada)
    - gctfn310_indicador_produto [OK: 0 err, 2 warn]
      - gctfn315_registrar_valor_indicador_ciclo_trabalho (já listada)
      - gctfn314_registrar_valor_indicador_equipe (já listada)
    - gctfn311_indicador_produtividade [OK: 0 err, 7 warn]
      - gctfn305_dias_entre_data (já listada)
      - gctfn315_registrar_valor_indicador_ciclo_trabalho (já listada)
      - gctfn314_registrar_valor_indicador_equipe (já listada)
    - gctfn312_indicador_desenvolvimento [OK: 0 err, 2 warn]
      - gctfn314_registrar_valor_indicador_equipe (já listada)
    - gctfn355_indicador_estoque_servico [OK: 0 err, 2 warn]
      - gctfn316_calc_dt_prevista (já listada)
      - gctfn314_registrar_valor_indicador_equipe (já listada)
    - gctfn356_indicador_prazo_servico [OK: 0 err, 2 warn]
      - gctfn316_calc_dt_prevista (já listada)
      - gctfn314_registrar_valor_indicador_equipe (já listada)
    - gctfn357_indicador_qualidade_servico [OK: 0 err, 2 warn]
      - gctfn314_registrar_valor_indicador_equipe (já listada)
    - gctfn377_indicador_capacitacao [OK: 0 err, 2 warn]
      - gctfn314_registrar_valor_indicador_equipe (já listada)
    - gctfn378_indicador_assistido [OK: 0 err, 2 warn]
      - gctfn314_registrar_valor_indicador_equipe (já listada)
    - gctfn379_indicador_disponibilidade_periodo [OK: 0 err, 2 warn]
      - gctfn314_registrar_valor_indicador_equipe (já listada)
    - gctfn395_indicador_valor_agregado_sprint [OK: 0 err, 4 warn]
    - gctfn396_indicador_estoque_sprint [OK: 0 err, 4 warn]
    - gctfn398_indicador_desenvolvimento_assistido [OK: 0 err, 4 warn]
    - gctfn313_indicador_desempenho [OK: 0 err, 6 warn]
      - gctfn314_registrar_valor_indicador_equipe (já listada)
  - gctfn304_aplicar_indicador [OK: 0 err, 0 warn]
  - gctfn374_processar_rentencao_pagamento [OK: 0 err, 0 warn]
```

---

## 2. `gct.gctfn080_gerar_empenho`

- **Status geral:** **19 functions distintas** alcançáveis na árvore de chamadas; **todas as 19 com `0` erros** (`[OK: 0 err]`).
- **Observação:** `gctfn086_calc_vr_participacao_equipe_empenho` (listada no relatório geral de erros) **não** faz parte da árvore de chamadas de `gctfn080_gerar_empenho`.

### Árvore de chamadas

```text
- gctfn080_gerar_empenho [OK: 0 err, 2 warn]
  - gctfn081_recuperar_termos_empenho [OK: 0 err, 0 warn]
  - gctfn087_recuperar_equipes_empenho [OK: 0 err, 1 warn]
  - gctfn082_recuperar_indicadores_empenho [OK: 0 err, 0 warn]
  - gctfn083_calcular_participacao_empenho [OK: 0 err, 2 warn]
    - gctfn305_dias_entre_data [OK: 0 err, 1 warn]
    - gctfn316_calc_dt_prevista [OK: 0 err, 0 warn]
    - gctfn103_calc_dias_trabalhados_equipe [OK: 0 err, 0 warn]
    - gctfn102_calc_dias_ociosos_equipe [OK: 0 err, 0 warn]
      - gctfn305_dias_entre_data (já listada)
      - gctfn103_calc_dias_trabalhados_equipe (já listada)
  - gctfn084_calc_participacao_ciclo_empenho [OK: 0 err, 10 warn]
    - gctfn101_calc_dias_trabalhados_ciclo [OK: 0 err, 1 warn]
      - gctfn305_dias_entre_data (já listada)
    - gctfn100_calc_tamanho_ciclo [OK: 0 err, 0 warn]
  - gctfn085_calc_participacao_solicitacao_empenho [OK: 0 err, 1 warn]
    - gctfn323_recuperar_rubrica [OK: 0 err, 0 warn]
      - gctfn322_recuperar_rubrica_padrao [OK: 0 err, 0 warn]
    - gctfn316_calc_dt_prevista (já listada)
  - gctfn132_calcular_participacao_empenho [OK: 0 err, 2 warn]
    - gctfn305_dias_entre_data (já listada)
    - gctfn316_calc_dt_prevista (já listada)
    - gctfn103_calc_dias_trabalhados_equipe (já listada)
  - gctfn134_calc_participacao_ciclo_empenho [OK: 0 err, 10 warn]
    - gctfn101_calc_dias_trabalhados_ciclo (já listada)
    - gctfn100_calc_tamanho_ciclo (já listada)
  - gctfn133_calc_participacao_solicitacao_empenho [OK: 0 err, 5 warn]
  - gctfn088_processar_empenho_zero [OK: 0 err, 0 warn]
```

---

Para as demais functions com erros apontados pelo `plpgsql_check`, consulte [relatorio_functions_triggers.csv](relatorio_functions_triggers.csv) e [sql/18/README.md](sql/18/README.md).
