# Regras e Lógica dos Indicadores (`gctfn111_processar_indicadores`)

Este documento descreve a orquestração, os critérios de elegibilidade, as fórmulas e as regras de negócio de cada indicador executado a partir da função oficial [gctfn111_processar_indicadores](src/Objetos_BD/Functions/GCTFN111_PROCESSAR_INDICADORES_DDL.sql).

---

## 1. Orquestração Geral (`gctfn111_processar_indicadores`)

**Assinatura:**
```sql
gct.gctfn111_processar_indicadores(
    p_dt_referencia date,
    p_nu_matricula  numeric,
    p_nu_contrato   numeric DEFAULT NULL,
    p_nu_equipe     numeric DEFAULT NULL
)
```

### 1.1 Pré-condições e Período de Apuração
1. **Parâmetros obrigatórios:** `p_dt_referencia` e `p_nu_matricula` não podem ser nulos.
2. **Dia de execução:** só processa quando `extract(day from p_dt_referencia) = 5` (dia 5 do mês).
3. **Período de apuração:** mês imediatamente anterior à `p_dt_referencia`:
   - `v_dt_inicio_indicador` = 1º dia do mês anterior;
   - `v_dt_final_indicador` = último dia do mês anterior.
4. **Coleta de amostras:** executa `gct.gctfn123_coletar_amostra_indicadores(p_dt_referencia, p_nu_contrato, p_nu_equipe)` gravando o retrato nas tabelas `gcttb264` (equipes), `gcttb265` (solicitações), `gcttb266` (solicitações da equipe), `gcttb267` (ciclos de trabalho) e `gcttb268` (membros).

### 1.2 Sequência de Execução
1. **Por contrato (`gc.nu_tp_frma_calculo_pgto = 4`):**
   - Executa `gct.gctfn174_indicador_turnover(contrato.nu_contrato, p_nu_matricula)` (insumo para o IT das equipes).
2. **Seleção de equipes elegíveis:**
   - Equipes vinculadas a contrato com forma de cálculo `4` (`gc.nu_tp_frma_calculo_pgto = 4`), que possuam termo do tipo `11` em situação `1` ou `3` (`gcttb170_termo_equipe`) para fatura com `dt_final_fatura` dentro do período de apuração.
   - Remove registros anteriores em `gct.gcttb172_valor_indicador_equipe` para `(nu_equipe, nu_fatura)`.
   - Ignora a equipe se já existir termo de indicador emitido (`nu_tipo_termo = 21` e `nu_situacao_termo in (1, 3)`).
   - **Data de início FNS:** obtém `dt_considerar_fns` da equipe (ou via `gctfn137_obter_dt_considerar_fns_equipe`). A equipe só é habilitada para cálculo se `v_dt_considerar_fns <= v_dt_inicio_indicador`.
3. **Ordem obrigatória de cálculo por equipe:**
   1. `gctfn112_indicador_efetividade` (**IE Desenvolvimento**)
   2. `gctfn122_indicador_efetividade_suporte` (**IE Suporte**)
   3. `gctfn113_indicador_produtividade` (**IP Desenvolvimento**)
   4. `gctfn138_indicador_reducao_defeitos` (**IQRD** — subindicador de IQ)
   5. `gctfn139_indicador_nota_codigo` (**IQNP** — subindicador de IQ)
   6. `gctfn114_indicador_qualidade` (**IQ Desenvolvimento**)
   7. `gctfn115_indicador_turnover_equipe` (**IT Desenvolvimento e Suporte**)
   8. `gctfn116_calcular_fator_nivel_servico` (**FNS**)
   9. `gctfn118_gerar_termo_indicador` (geração do termo de indicador)
   10. `gctfn124_indicador_desempenho_equipe` (**IDE**)
4. **Pós-processamento por contrato:**
   - Executa `gct.gctfn141_indicador_desempenho_global(contrato.nu_contrato, p_dt_referencia, 1)` (**IGD**).

> **Persistência:** os insumos intermediários são gravados em `gct.gcttb293_insumos_indicador_equipe` e os valores finais/faixas FNS em `gct.gcttb172_valor_indicador_equipe` (via `gctfn119_registrar_valor_indicador_equipe`). No modo **Prévia** (`gctfn189`–`gctfn199`), a mesma lógica lê as tabelas operacionais e grava em `gcttb330_valor_indcdr_eqpe_previa` e `gcttb331_insumos_indcdr_eqpe_previa`.

---

## 2. Regras Detalhadas por Indicador

### 2.1 IT Contratada — Turnover (`gctfn174_indicador_turnover`)
- **Fonte:** [GCTFN174_INDICADOR_TURNOVER_DDL.sql](src/Objetos_BD/Functions/GCTFN174_INDICADOR_TURNOVER_DDL.sql)
- **Escopo:** por contrato, considerando o trimestre encerrado no período de apuração.
- **Desligamentos (`v_qt_desligamentos`):** quantidade de matrículas distintas (`m.nu_matricula`) em `gcttb268_amsta_membros_equipe` com `dt_fim_membro` no trimestre, `ic_membro_turnover = 'S'` e `ic_membro_excluido = 'N'`.
- **Perfis ativos ao final do trimestre:** quantidade de matrículas distintas vigentes ao final do trimestre.
- **Persistência:** gravado em `gct.gcttb269_valor_indicador_contratada` com respectiva faixa FNS.

---

### 2.2 IE (Desenvolvimento) — Efetividade (`gctfn112_indicador_efetividade`)
- **Fonte:** [GCTFN112_INDICADOR_EFETIVIDADE_DDL.sql](src/Objetos_BD/Functions/GCTFN112_INDICADOR_EFETIVIDADE_DDL.sql)
- **Escopo:** equipes configuradas com o indicador `IE` (Desenvolvimento), avaliando as sprints (`gcttb267_amsta_ciclo_trabalho`) cuja `dt_alvo_ciclo_trabalho` está entre `dt_inicio_fatura` e `dt_final_fatura`.
- **Critérios comuns das solicitações:** `se.ic_solicitacao_compoe_fns = 'S'` e `se.co_falha_solicitacao = 'NF'`.
- **Por sprint:**
  - `Quantidade_Itens_Atendidos`: solicitações distintas (`s.co_solicitacao`) com situação configurada em `gcttb191_servico_entregue` e `s.dh_efetiva::date <= v_dt_final_fatura`.
  - `Quantidade_Itens_Backlog`: solicitações distintas com situação configurada em `gcttb192_servico_contratado` (independentemente de data efetiva).
  - Apenas sprints com `Quantidade_Itens_Backlog > 0` entram na média.
- **Fórmula:**
  $$\text{IE} = \frac{\sum_{i=1}^{N} \left(\frac{\text{Atendidos}_i}{\text{Backlog}_i}\right)}{N}$$
  - Se $N = 0$ (nenhuma sprint com backlog), assume `1`.
- **Faixa FNS:** recuperada via `gctfn119` (`p_ic_recupera_vr_faixa = 'S'`).

---

### 2.3 IE (Suporte) — Efetividade (`gctfn122_indicador_efetividade_suporte`)
- **Fonte:** [GCTFN122_INDICADOR_EFETIVIDADE_SUPORTE_DDL.sql](src/Objetos_BD/Functions/GCTFN122_INDICADOR_EFETIVIDADE_SUPORTE_DDL.sql)
- **Escopo:** equipes configuradas para `IE` (Suporte), considerando solicitações com `s.dh_prevista::date` entre `v_dt_inicio_fatura` e `v_dt_final_fatura`.
- **Critérios comuns:** `se.ic_solicitacao_compoe_fns = 'S'` e `se.co_falha_solicitacao = 'NF'`.
- **Contagens:**
  - `QT. ITENS ATENDIDOS (A)`: solicitações distintas em `gcttb191_servico_entregue` com `s.dh_efetiva::date <= v_dt_final_fatura`.
  - `QT. ITENS CONTRATADOS (B)`: solicitações distintas em `gcttb192_servico_contratado`.
- **Fórmula:**
  $$\text{IE (Suporte)} = \frac{A}{B}$$
  - Se $B = 0$, assume `1`.
- **Faixa FNS:** recuperada via `gctfn119` (`p_ic_recupera_vr_faixa = 'S'`).

---

### 2.4 IP (Desenvolvimento) — Produtividade (`gctfn113_indicador_produtividade`)
- **Fonte:** [GCTFN113_INDICADOR_PRODUTIVIDADE_DDL.sql](src/Objetos_BD/Functions/GCTFN113_INDICADOR_PRODUTIVIDADE_DDL.sql)
- **Escopo:** equipes configuradas para `IP`, considerando ciclos com `dt_alvo_ciclo_trabalho::date` entre `v_dt_inicio_fatura` e `v_dt_final_fatura`.
- **Componentes:**
  1. **Pontos de Função (`A` = `v_qt_tamanho_sprints`):** soma de `se.nu_tamanho_servico` das solicitações com `ic_solicitacao_compoe_fns = 'S'`, `co_falha_solicitacao = 'NF'`, `dh_efetiva IS NOT NULL`, situação em `gcttb191_servico_entregue`, excluindo tipos `DEFEITO`, `MANUTENÇÃO CORRETIVA` e `MANUTENCAO CORRETIVA`.
  2. **Colaboradores (`B` = `v_qt_membros`) e Dias Trabalhados (`D` = `v_qt_dias_trabalhados`):** calculados sobre `gcttb268_amsta_membros_equipe` vigentes na fatura, usando `gctfn305_dias_entre_data` com o sítio da área e `gc.ic_dias_calculo_pagamento`.
  3. **Dias Trabalhados em Defeitos (`E` = `v_qt_dias_trabalhados_defeito`):** dias úteis distintos (excluindo sábados, domingos e feriados de `gctvw026_feriado`) entre `dh_inicio` (limitado ao início da fatura) e `dh_prevista` das solicitações de tipo `DEFEITO` / `MANUTENÇÃO CORRETIVA` / `MANUTENCAO CORRETIVA`, arredondado para cima (`ceil`).
  4. **Dias Líquidos por Membro:**
     $$\text{Dias PF Ajustado} = \frac{\max(D - E,\ 0)}{B}$$
  5. **Produtividade Esperada (`PE`):** obtida via `gct.gctfn142_recuperar_vr_fator_produtividade(v_dt_considerar_fns, v_dt_final_fatura)` (em função do tempo de maturidade da equipe).
- **Fórmula:**
  $$\text{IP} = \frac{A}{B \times \text{PE} \times \text{Dias PF Ajustado}}$$
- **Regras de piso e teto:**
  - Se não houver solicitações com contagem (`v_qt_solicitacoes = 0`), assume `0.30`.
  - Se `trunc(IP, 2) <= 0.30`, ajusta para `0.30`.
  - Se `trunc(IP, 2) >= 1.27`, ajusta para `1.27`.
- **Faixa FNS:** não utiliza tabela de faixas (`p_ic_recupera_vr_faixa = 'N'`).

---

### 2.5 IQRD — Redução de Defeitos (`gctfn138_indicador_reducao_defeitos`)
- **Fonte:** [GCTFN138_INDICADOR_REDUCAO_DEFEITOS_DDL.sql](src/Objetos_BD/Functions/GCTFN138_INDICADOR_REDUCAO_DEFEITOS_DDL.sql)
- **Subindicador do IQ** (`nu_tipo_indicador = 43`).
- **Escopo:** solicitações de tipo `DEFEITO`, `MANUTENÇÃO CORRETIVA` ou `MANUTENCAO CORRETIVA`, com `ic_solicitacao_compoe_fns = 'S'` e `co_falha_solicitacao = 'NF'`, nos ciclos da fatura **atual** e da fatura **anterior**.
- **Componentes:**
  - $B$ (`v_qt_itens_estoque_anterior`): defeitos **abertos** (`dh_efetiva IS NULL`, situação em `gcttb192_servico_contratado`) no período anterior.
  - $D$ (`v_qt_itens_estoque`): defeitos **abertos** no período atual.
  - $C$ (`v_qt_itens_entregues`): defeitos **corrigidos** (`dh_efetiva IS NOT NULL`, situação em `gcttb191_servico_entregue`) no período atual.
- **Fórmula:**
  $$\text{IQRD} = \frac{B + D}{C + B}$$
  - Só calcula e registra se $C + B \neq 0$.
- **Faixa FNS:** recuperada via `gctfn119` (`p_ic_recupera_vr_faixa = 'S'`).

---

### 2.6 IQNP — Nota de Código (`gctfn139_indicador_nota_codigo`)
- **Fonte:** [GCTFN139_INDICADOR_NOTA_CODIGO_DDL.sql](src/Objetos_BD/Functions/GCTFN139_INDICADOR_NOTA_CODIGO_DDL.sql)
- **Subindicador do IQ** (`nu_tipo_indicador = 44`).
- **Escopo:** solicitações contratadas (`gcttb192_servico_contratado`) nos ciclos do período com `ic_solicitacao_compoe_fns = 'S'` e `co_falha_solicitacao = 'NF'`, cruzadas com `gct.gcttb263_nota_codigo` por `no_sigla_sistema` e mês/ano de `v_dt_final_fatura` (`MM/YYYY`).
- **Fórmula (média ponderada por sigla de sistema):**
  $$\text{IQNP} = \frac{\sum (\text{vr\_nota}_s \times \text{qt\_atendimentos}_s)}{\sum \text{qt\_atendimentos}_s}$$
- **Faixa FNS:** recuperada via `gctfn119` (`p_ic_recupera_vr_faixa = 'S'`).

---

### 2.7 IQ (Desenvolvimento) — Qualidade (`gctfn114_indicador_qualidade`)
- **Fonte:** [GCTFN114_INDICADOR_QUALIDADE_DDL.sql](src/Objetos_BD/Functions/GCTFN114_INDICADOR_QUALIDADE_DDL.sql)
- **Insumos:** lê de `gcttb172_valor_indicador_equipe` as faixas FNS (`vr_faixa_fns`) e pesos (`vr_peso_tipo_indicador`) dos subindicadores `43` (`IQRD`) e `44` (`IQNP`).
- **Fórmula:**
  - Se houver apenas **1** subindicador apurado (`qt_indicadores < 2`): `IQ = vr_faixa_fns` desse subindicador.
  - Se houver os **2** subindicadores apurados (`qt_indicadores = 2`):
    $$\text{IQ} = \frac{(\text{Faixa}_{43} \times \text{Peso}_{43}) + (\text{Faixa}_{44} \times \text{Peso}_{44})}{\text{Peso}_{43} + \text{Peso}_{44}}$$
    *(quando a soma dos pesos for diferente de 1, utiliza apenas o somatório ponderado).*
- **Faixa FNS:** não aplica tabela adicional (`p_ic_recupera_vr_faixa = 'N'`).

---

### 2.8 IT (Equipe — Desenvolvimento e Suporte) — Turnover (`gctfn115_indicador_turnover_equipe`)
- **Fonte:** [GCTFN115_INDICADOR_TURNOVER_EQUIPE_DDL.sql](src/Objetos_BD/Functions/GCTFN115_INDICADOR_TURNOVER_EQUIPE_DDL.sql)
- **Regra:** recupera o valor de Turnover apurado para a contratada (`gcttb269_valor_indicador_contratada` — calculado na `gctfn174`) vigente para o trimestre encerrado em `v_dt_final_indicador` e o associa à equipe/fatura.
- **Persistência:** grava o período do trimestre em `gcttb293` e registra o valor da equipe via `gctfn119`.

---

### 2.9 FNS — Fator de Níveis de Serviço (`gctfn116_calcular_fator_nivel_servico`)
- **Fonte:** [GCTFN116_CALCULAR_FATOR_NIVEL_SERVICO_DDL.sql](src/Objetos_BD/Functions/GCTFN116_CALCULAR_FATOR_NIVEL_SERVICO_DDL.sql)
- **Escopo:** indicadores da equipe em `gcttb172_valor_indicador_equipe` com `nu_tipo_indicador in (36, 37, 38, 39, 40)` (`IE Des.`, `IE Sup.`, `IP`, `IQ`, `IT`) configurados em `gcttb115_grupo_indicador` com `ic_aplica_indicador = 'N'` e `ic_compoe_fns = 'S'`, cujo `vr_faixa_fns` não seja nulo.
- **Fórmula (média aritmética simples das faixas FNS):**
  $$\text{FNS} = \frac{\sum \text{vr\_faixa\_fns}}{\text{qt\_indicadores\_componentes}}$$
  - **Desenvolvimento:** média entre `IE (36)`, `IP (38)`, `IQ (39)` e `IT (40)`.
  - **Suporte:** média entre `IE (37)` e `IT (40)`.
- **Faixa FNS:** não aplica tabela adicional (`p_ic_recupera_vr_faixa = 'N'`).

---

### 2.10 IDE — Desempenho da Equipe (`gctfn124_indicador_desempenho_equipe`)
- **Fonte:** [GCTFN124_INDICADOR_DESEMPENHO_EQUIPE_DDL.sql](src/Objetos_BD/Functions/GCTFN124_INDICADOR_DESEMPENHO_EQUIPE_DDL.sql)
- **Escopo:** indicadores `36` (`IE`), `38` (`IP`) e `39` (`IQ`) da equipe/fatura em `gcttb172_valor_indicador_equipe`.
- **Fórmula (média ponderada pelas faixas FNS e pesos configurados):**
  $$\text{IDE} = \frac{\sum (\text{vr\_faixa\_fns} \times \text{vr\_peso\_tipo\_indicador})}{\sum \text{vr\_peso\_tipo\_indicador}}$$

---

### 2.11 IGD — Índice Global de Desenvolvimento (`gctfn141_indicador_desempenho_global`)
- **Fonte:** [GCTFN141_INDICADOR_DESEMPENHO_GLOBAL_DDL.sql](src/Objetos_BD/Functions/GCTFN141_INDICADOR_DESEMPENHO_GLOBAL_DDL.sql)
- **Escopo:** consolidado por contrato (executado ao final da `gctfn111`).
- **Componentes:**
  - Média das faixas FNS do `IDE` das equipes do contrato no período (`v_vr_media_indicador_ide`) com seu peso (`v_vr_peso_ide`).
  - Faixa FNS do `Turnover` da contratada vigente no último dia do trimestre (`v_vr_indicador_turnover`, assumindo `1` se nulo) com seu peso (`v_vr_peso_turnover`).
- **Fórmula:**
  $$\text{IGD} = (\text{Média IDE} \times \text{Peso IDE}) + (\text{Turnover} \times \text{Peso Turnover})$$
- **Persistência:** gravado em `gcttb269_valor_indicador_contratada` via `gctfn173_registrar_valor_indicador`.
