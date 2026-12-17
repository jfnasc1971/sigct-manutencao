# STRY00211349 — SIGCT: Relatório de Prévia de Indicadores (Contrato Unificado)

Relatório consolidado em Excel (`.xls`) — ou pacote `.zip` com um `.xls` por contrato — para acompanhamento prévio dos indicadores de **Desenvolvimento** e **Suporte**, insumos de cálculo, backlog e pendências de saneamento antes do fechamento oficial da fatura.

Referência de estrutura verificada em [SIGCT_PREVIA_INDICADORES_01411_2025_2026-12-16_2320.xls](docs/SIGCT_PREVIA_INDICADORES_01411_2025_2026-12-16_2320.xls).

---

## Abas do Relatório (em ordem)

### 1. `Dashboard`
Visão executiva consolidada por equipe (1 linha por equipe), reunindo os resultados da prévia (`IE`, `IP`, `IQ`, `IT`, `FNS`), sinalização de alerta (`ALERTA FNS = S` quando algum fator de faixa/FNS é menor que `1`), contadores de saneamento e indicadores de ausências/turnover.

**Colunas (23):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `VR. IE`, `FAIXA FNS IE`, `VR. IP`, `VR. IQ`, `FAIXA FNS IQ`, `VR. IT`, `FAIXA FNS IT`, `VR. FNS APLICADO`, `ALERTA FNS`, `QT. SEM DATA EFETIVA`, `QT. SEM DATA INICIO`, `QT. CONCLUIDOS SEM PF`, `QT. DIAS AUSENCIA`, `QT. TURNOVER`

---

### 2. `IE(Desenvolvimento)`
Apuração prévia do **Indicador de Efetividade (Desenvolvimento)** por equipe e fatura.

**Colunas (14):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `INDICADOR`, `QT. ENTREGUES`, `QT. CONTRATADOS`, `VALOR INDICADOR`, `FAIXA FNS`

---

### 3. `IP(Desenvolvimento)`
Apuração prévia do **Indicador de Produtividade (Desenvolvimento)** por equipe e fatura, com detalhamento de Pontos de Função, membros, dias trabalhados, defeitos e produtividade esperada.

**Colunas (24):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `INDICADOR`, `DESCRICAO INDICADOR`, `QT. DIAS FATURAMENTO`, `TAMANHO SPRINTS`, `QT. MEMBROS`, `QT. DIAS TRABALHO`, `QT. DEFEITOS`, `QT. DIAS TRABALHO DEFEITO`, `QT. DIAS TRABALHO PF`, `DT. INICIO DES.`, `DT. INICIO FNS`, `QT. MESES DESENVOLVIMENTO`, `VR. PRODUTIVIDADE ESPERADA`, `VALOR INDICADOR`, `VALOR INDICADOR AJUSTADO`

---

### 4. `IQ(Desenvolvimento)`
Apuração prévia do **Indicador de Qualidade (Desenvolvimento)** por equipe e fatura, combinando **IQRD** (redução de defeitos) e **IQNP** (nota de código).

**Colunas (25):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `INDICADOR`, `QT. DEFEITOS CORRIGIDOS ANTERIOR`, `QT. DEFEITOS ABERTOS ANTERIOR`, `QT. DEFEITOS CORRIGIDOS`, `QT. DEFEITOS ABERTOS`, `RAZAO IQRD`, `IQRD`, `PESO IQRD`, `SOMA NOTAS`, `QT. SIGLAS`, `NOTA MEDIA IQNP`, `IQNP`, `PESO IQNP`, `VALOR CALCULO INDICADOR`, `FAIXA FNS GRAVADA`, `VALOR CALCULO INDICADOR`

---

### 5. `IT(Desenvolvimento)`
Apuração prévia do **Indicador de Turnover (Desenvolvimento)** no trimestre de referência por equipe.

**Colunas (16):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `INDICADOR`, `DT. INICIO INDICADOR`, `DT. FINAL INDICADOR`, `QT. DESLIGAMENTO PERFIS`, `QT. PERFIL CONTRATADOS`, `VALOR CALCULO INDICADOR`, `FAIXA FNS`

---

### 6. `FNS(Desenvolvimento)`
Consolidação prévia do **Fator de Níveis de Serviço (Desenvolvimento)** por equipe e fatura, reunindo as faixas de `IE`, `IP`, `IQ` e `IT`.

**Colunas (15):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `INDICADOR`, `IE`, `IP`, `IQ`, `IT`, `FAIXA FNS`

---

### 7. `Backlog (Desenvolvimento)`
Detalhamento das solicitações vinculadas a ciclos de trabalho dentro do período da fatura aberta para equipes de **Desenvolvimento**.

**Colunas (24):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `COD. CICLO TRABALHO`, `DT. ALVO CICLO`, `DT. FINAL CICLO`, `SOLICITACAO`, `COMPOE FNS`, `RUBRICA`, `SERVICENOW`, `SOLICITACAO`, `SISTEMA`, `TIPO SOLICITACAO`, `SITUACAO`, `DT. PREVISTA`, `DT. INICIO DES.`, `DT. EFETIVA`, `DT. RESOLUCAO`

---

### 8. `IE(Suporte)`
Apuração prévia do **Indicador de Efetividade (Suporte)** por equipe e fatura.

**Colunas (14):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `INDICADOR`, `QT. ENTREGUES`, `QT. CONTRATADOS`, `VALOR INDICADOR`, `FAIXA FNS`

---

### 9. `IT(Suporte)`
Apuração prévia do **Indicador de Turnover (Suporte)** no trimestre de referência por equipe.

**Colunas (16):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `INDICADOR`, `DT. INICIO INDICADOR`, `DT. FINAL INDICADOR`, `QT. DESLIGAMENTO PERFIS`, `QT. PERFIL CONTRATADOS`, `VALOR CALCULO INDICADOR`, `FAIXA FNS`

---

### 10. `FNS(Suporte)`
Consolidação prévia do **Fator de Níveis de Serviço (Suporte)** por equipe e fatura, reunindo as faixas de `IE` e `IT`.

**Colunas (13):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `INDICADOR`, `IE`, `IT`, `FAIXA FNS`

---

### 11. `Situações Solicitação`
Parametrização de situações de atendimento configuradas para o contrato (entregues e contratados) por grupo e indicador.

**Colunas (5):**
`CONTRATO`, `GRUPO`, `INDICADOR`, `AGRUPADOR`, `SITUACAO`

---

### 12. `Backlog (Suporte)`
Detalhamento das solicitações com data prevista no período da fatura aberta para equipes de **Suporte**.

**Colunas (21):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `SOLICITACAO`, `COMPOE FNS`, `RUBRICA`, `SERVICENOW`, `SOLICITACAO`, `SISTEMA`, `TIPO SOLICITACAO`, `SITUACAO`, `DT. PREVISTA`, `DT. INICIO DES.`, `DT. EFETIVA`, `DT. RESOLUCAO`

---

### 13. `Sem data efetiva`
Solicitações com situação `PRONTO` ou `CONCLUÍDO` sem data efetiva (`dh_efetiva`) registrada, em equipes vinculadas à prévia.

**Colunas (18):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `SOLICITACAO`, `TIPO SOLICITACAO`, `SITUACAO`, `SOLICITACAO`, `COD. CICLO TRABALHO`, `DT. ALVO CICLO`, `DT. INICIO DES.`, `DT. PREVISTA`, `DT. EFETIVA`

---

### 14. `Sem data início`
Solicitações do tipo `DEFEITO` ou `MANUTENÇÃO CORRETIVA` sem data de início de desenvolvimento (`dh_inicio_desenvolvimento`) registrada.

**Colunas (16):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `SOLICITACAO`, `TIPO SOLICITACAO`, `SITUACAO`, `SOLICITACAO`, `DT. INICIO DES.`, `DT. PREVISTA`, `DT. EFETIVA`

---

### 15. `Concluídos sem Contagem`
Solicitações concluídas/prontas/implantadas (excluindo defeitos/corretivas/serviço técnico especializado) com tamanho de serviço zerado ou nulo (`0 PF`).

**Colunas (18):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `SOLICITACAO`, `TIPO SOLICITACAO`, `SITUACAO`, `SOLICITACAO`, `COD. CICLO TRABALHO`, `DT. INICIO DES.`, `DT. PREVISTA`, `DT. EFETIVA`, `TAMANHO SERVICO`

---

### 16. `Sem Contagem`
Diagnóstico das solicitações concluídas no período da fatura que não foram contabilizadas no cálculo do `IP`, com o respectivo motivo de exclusão.

**Colunas (13):**
`EQUIPE`, `CONTRATO`, `AREA`, `COMUNIDADE`, `GRUPO`, `FATURA`, `DT. INICIO FATURA`, `DT. FINAL FATURA`, `DT. INICIO FNS`, `SOLICITACAO`, `TIPO SOLICITACAO`, `TAMANHO SERVICO`, `MOTIVO`

---

### 17. `Vigência Membros`
Histórico de vigência dos membros alocados às equipes do contrato, perfil profissional e marcação de turnover.

**Colunas (10):**
`EQUIPE`, `GRUPO`, `AREA`, `COMUNIDADE`, `PERFIL`, `MATRICULA`, `MEMBRO`, `DT. INICIO MEMBRO`, `DT. FIM MEMBRO`, `TURNOVER`

---

### 18. `Ausências Registradas`
Registro de ausências por equipe, fatura e perfil profissional, com quantidade de dias e justificativa.

**Colunas (9):**
`EQUIPE`, `GRUPO`, `AREA`, `COMUNIDADE`, `FATURA`, `DT. FINAL FATURA`, `PERFIL`, `QT. DIA AUSENCIA`, `JUSTIFICATIVA`
