# Especificação de Requisitos — STRY00211349
## Prévia de Indicadores (Contrato Unificado)

---

## 1. Objetivo
Permitir o processamento prévio e a geração de relatório gerencial dos indicadores de **Desenvolvimento** e **Suporte** dos Contratos Unificados **antes do fechamento oficial do faturamento**, possibilitando que gestores e equipes identifiquem desvios (ex.: Faixa FNS < 1) e pendências de saneamento (solicitações sem data efetiva, sem data de início, sem contagem de PF, etc.) em tempo hábil.

---

## 2. Escopo Funcional

### 2.1 Tela e Navegação
- **Tela:** `testeIndicadores.xhtml` (seção *Prévia de Indicadores dos Contratos Unificados*).
- **Redirecionamento:** criado `index.html` em `/sigct/view/teste/` direcionando para `/sigct/view/teste/prepare_listar.jsf`.

### 2.2 Requisitos Funcionais (visão para APF / PF)

| Código | Funcionalidade | Tipo Sugerido (APF) | Descrição |
| :---: | :--- | :---: | :--- |
| **RF01** | **Listar Contratos Elegíveis** | CE | Carrega a lista de contratos no combo de seleção (`[[Todos os contratos]]` ou contrato específico). |
| **RF02** | **Executar Prévia dos Indicadores** | EE | Aciona de forma assíncrona (`@Asynchronous`, transação `REQUIRES_NEW`, timeout de 30 minutos) o processamento da prévia via `gct.gctfn189_processar_indicadores_previa` para todos os contratos listados, exibindo ampulheta de processamento (`<a4j:status>`). Grava os resultados nas tabelas de prévia (`gcttb330` e `gcttb331`), sem alterar os dados oficiais de faturamento. |
| **RF03** | **Gerar Relatório de Prévia (.xls / .zip)** | SE | Gera e disponibiliza para download:<br>• **Contrato específico:** arquivo `.xls` (`SIGCT_PREVIA_INDICADORES_${CO_CONTRATO}_yyyy-MM-dd_HHmm.xls`).<br>• **Todos os contratos (`0` ou nulo):** gera um `.xls` por contrato e compacta em um único `.zip` (`SIGCT_PREVIA_INDICADORES_yyyy-MM-dd_HHmm.zip`). |

---

## 3. Abas do Relatório Gerado (18 Abas)

Cada aba apresenta cabeçalho informativo (`"PRÉVIA DE INDICADORES"`, data/hora de geração e aviso `"Apenas informativo. Os valores podem mudar até o dia do efetivo processamento."`).

| # | Aba | Origem / Finalidade | Qtd. Colunas |
| :-: | :--- | :--- | :---: |
| 1 | `Dashboard` | Visão executiva consolidada por equipe com `IE`, `IP`, `IQ`, `IT`, `FNS`, `ALERTA FNS` e contadores de pendências, ausências e turnover. | 23 |
| 2 | `IE(Desenvolvimento)` | Efetividade por sprint/equipe (Desenvolvimento). | 14 |
| 3 | `IP(Desenvolvimento)` | Produtividade em PF/dias úteis por equipe (Desenvolvimento). | 24 |
| 4 | `IQ(Desenvolvimento)` | Qualidade ponderada (`IQRD` + `IQNP`) por equipe (Desenvolvimento). | 25 |
| 5 | `IT(Desenvolvimento)` | Turnover trimestral por equipe (Desenvolvimento). | 16 |
| 6 | `FNS(Desenvolvimento)` | Consolidação do Fator de Níveis de Serviço (`IE`, `IP`, `IQ`, `IT`). | 15 |
| 7 | `Backlog (Desenvolvimento)` | Solicitações em ciclos de trabalho da fatura aberta (Desenvolvimento). | 24 |
| 8 | `IE(Suporte)` | Efetividade por equipe (Suporte). | 14 |
| 9 | `IT(Suporte)` | Turnover trimestral por equipe (Suporte). | 16 |
| 10 | `FNS(Suporte)` | Consolidação do Fator de Níveis de Serviço (`IE`, `IT`). | 13 |
| 11 | `Situações Solicitação` | Parametrização de situações entregues/contratadas do contrato. | 5 |
| 12 | `Backlog (Suporte)` | Solicitações com data prevista na fatura aberta (Suporte). | 21 |
| 13 | `Sem data efetiva` | Solicitações `PRONTO`/`CONCLUÍDO` sem `dh_efetiva` registrada. | 18 |
| 14 | `Sem data início` | Defeitos/corretivas sem `dh_inicio_desenvolvimento`. | 16 |
| 15 | `Concluídos sem Contagem` | Entregas concluídas (não defeito/STE) com `0 PF`. | 18 |
| 16 | `Sem Contagem` | Diagnóstico de solicitações concluídas não contabilizadas no `IP` e motivo. | 13 |
| 17 | `Vigência Membros` | Histórico de vigência de membros, perfis e flag de turnover. | 10 |
| 18 | `Ausências Registradas` | Ausências lançadas por equipe, fatura e perfil com justificativa. | 9 |

---

## 4. Regras de Negócio Principais
1. **Isolamento da Prévia:** os cálculos da prévia gravam exclusivamente nas tabelas `gcttb330_valor_indcdr_eqpe_previa` e `gcttb331_insumos_indcdr_eqpe_previa`, não gerando termos (`gcttb170`) nem alterando registros oficiais (`gcttb172` / `gcttb293`).
2. **Destaque de Risco:** nos relatórios e no `Dashboard`, valores de **Faixa FNS / FNS Aplicado menores que `1`** são destacados em vermelho negrito.
3. **Formatação Numérica:** colunas de `VALOR INDICADOR` / `VALOR CALCULO INDICADOR` exibem 5 casas decimais; demais valores decimais exibem 2 casas decimais.
4. **Rastreabilidade:** as regras completas de cálculo dos indicadores encontram-se documentadas em [INDICADORES.md](INDICADORES.md) e o mapeamento técnico em [MAPEAMENTO.md](MAPEAMENTO.md).

---

## 5. Tabelas Criadas no Banco de Dados (Contagem de PF / ALI)

### 5.1 `gct.gcttb330_valor_indcdr_eqpe_previa` (17 colunas)
Armazena os valores calculados e faixas FNS na prévia por equipe, fatura e indicador.

| # | Coluna | Tipo | Restrição | Descrição |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `nu_valor_indicador` | `numeric(20,0)` | `NOT NULL`, **PK** (`pk_gcttb330`), default `gctsq330_nu_valor_indicador` | Identificador único do registro |
| 2 | `nu_fatura` | `numeric` | — | Identificador da fatura |
| 3 | `nu_equipe` | `numeric` | — | Identificador da equipe |
| 4 | `nu_tipo_grupo` | `numeric(10,0)` | — | Tipo de grupo (Desenvolvimento / Suporte) |
| 5 | `nu_contrato` | `numeric(6,0)` | — | Identificador do contrato |
| 6 | `nu_tipo_indicador` | `numeric(3,0)` | — | Tipo de indicador (IE, IP, IQ, IT, FNS, etc.) |
| 7 | `dh_geracao_indicador_equipe` | `timestamp without time zone` | — | Data/hora da geração na prévia |
| 8 | `vr_calculo_indicador` | `numeric` | — | Valor calculado do indicador |
| 9 | `dt_referencia` | `date` | — | Data de referência do processamento |
| 10 | `vr_peso_tipo_indicador` | `numeric` | — | Peso do indicador na composição |
| 11 | `vr_faixa_fns` | `numeric` | — | Valor da faixa FNS apurada |
| 12 | `nu_ajuste` | `numeric(10,0)` | — | Identificador de ajuste (nulo na prévia regular) |
| 13 | `nu_fatura_ajuste` | `numeric` | — | Identificador da fatura de ajuste |
| 14 | `ic_previa` | `character(1)` | — | Indicador de modo prévia (`S`/`N`) |
| 15 | `nu_fatura_previa` | `numeric(10,0)` | — | Identificador da fatura de prévia |
| 16 | `dt_inicio_indicador` | `date` | — | Data inicial do período do indicador |
| 17 | `dt_final_indicador` | `date` | — | Data final do período do indicador |

---

### 5.2 `gct.gcttb331_insumos_indcdr_eqpe_previa` (34 colunas)
Armazena os insumos e variáveis intermediárias utilizados no cálculo da prévia.

| # | Coluna | Tipo | Restrição | Descrição |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `nu_insumo_indicador` | `numeric` | `NOT NULL`, **PK** (`pk_gcttb331`), default `gctsq331_nu_insumo_indicador` | Identificador único do insumo |
| 2 | `nu_fatura` | `numeric` | — | Identificador da fatura |
| 3 | `nu_equipe` | `numeric` | — | Identificador da equipe |
| 4 | `nu_tipo_grupo` | `numeric(10,0)` | — | Tipo de grupo |
| 5 | `nu_contrato` | `numeric(6,0)` | — | Identificador do contrato |
| 6 | `nu_ajuste` | `numeric` | — | Identificador de ajuste |
| 7 | `nu_tipo_indicador` | `numeric` | — | Tipo de indicador |
| 8 | `qt_itens_entregues` | `numeric` | — | Quantidade de itens entregues (IE/IQRD) |
| 9 | `qt_itens_contratados` | `numeric` | — | Quantidade de itens contratados/abertos (IE/IQRD/IT) |
| 10 | `qt_itens_entregues_anterior` | `numeric` | — | Defeitos corrigidos no período anterior (IQRD) |
| 11 | `qt_itens_contratados_anterior` | `numeric` | — | Defeitos abertos no período anterior (IQRD) |
| 12 | `vr_soma_notas` | `numeric` | — | Soma das notas de código (IQNP) |
| 13 | `vr_soma_indicadores` | `numeric` | — | Soma ponderada de subindicadores |
| 14 | `vr_soma_pesos_indicadores` | `numeric` | — | Soma dos pesos dos subindicadores |
| 15 | `vr_media_indicador` | `numeric` | — | Média apurada do indicador |
| 16 | `qt_indicadores` | `numeric` | — | Quantidade de indicadores/desligamentos (IT) |
| 17 | `nu_ciclo_trabalho` | `numeric` | — | Identificador do ciclo de trabalho |
| 18 | `qt_dias_trabalho` | `numeric` | — | Total de dias trabalhados (IP) |
| 19 | `qt_defeitos` | `numeric` | — | Quantidade de defeitos no período (IP) |
| 20 | `qt_dias_trabalho_defeito` | `numeric` | — | Dias úteis alocados a defeitos (IP) |
| 21 | `qt_dias_trabalho_pf` | `numeric` | — | Dias líquidos para Pontos de Função (IP) |
| 22 | `qt_membros` | `numeric` | — | Quantidade efetiva de membros (IP) |
| 23 | `dt_inicio_indicador` | `date` | — | Data inicial do insumo |
| 24 | `dt_final_indicador` | `date` | — | Data final do insumo |
| 25 | `vr_produtividade_esperada` | `numeric` | — | Produtividade esperada de referência (IP) |
| 26 | `nu_tamanho_sprints` | `numeric` | — | Total de Pontos de Função entregues (IP) |
| 27 | `vr_faixa_fns` | `numeric` | — | Valor da faixa FNS associada |
| 28 | `qt_faixa_fns` | `numeric` | — | Quantidade auxiliar de faixas FNS |
| 29 | `vr_media_ide` | `numeric` | — | Média do indicador IDE |
| 30 | `vr_peso_ide` | `numeric` | — | Peso do indicador IDE |
| 31 | `vr_indicador_turnover` | `numeric` | — | Valor do indicador de turnover (IT) |
| 32 | `vr_peso_turnover` | `numeric` | — | Peso do indicador de turnover (IT) |
| 33 | `vr_calculo_indicador` | `numeric` | — | Valor calculado a partir dos insumos |
| 34 | `dh_geracao_indicador_equipe` | `timestamp with time zone` | — | Data/hora da geração do insumo |

---

### 5.3 Sequences e Índices Associados
- **Sequences:** `gct.gctsq330_nu_valor_indicador`, `gct.gctsq331_nu_insumo_indicador`
- **Índices:** `gct.ix_gcttb330_1`, `gct.ix_gcttb330_2`, `gct.ix_gcttb331_1`, `gct.ix_gcttb331_2`
