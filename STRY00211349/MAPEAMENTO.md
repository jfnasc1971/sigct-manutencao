# Mapeamento do Relatório de Prévia de Indicadores (Contrato Unificado)

Este documento mapeia todas as abas ativas do relatório gerado por `RelatorioIndicadoresContratoUnificadoXLSX`, relacionando **aba do Excel**, **consulta SQL em `sql/`**, **named native query no XML**, **DTO JPA** e **classe geradora da planilha**.

---

## 1. Visão Geral das Abas (Ordem no Relatório)

| # | Aba no Relatório | Script `sql/` | Named Native Query (`relatorio_indicadores_contrato_unificado.xml`) | DTO (`br.gov.caixa.sigct.dto`) | Classe XLSX (`br.gov.caixa.sigct.relatorios`) | Cabeçalho |
| :-: | :--- | :--- | :--- | :--- | :--- | :---: |
| 1 | **Dashboard** | [99_dashboard.sql](sql/99_dashboard.sql) | `INDICADOR_CO_UNIFICADO.99_DASHBOARD` | `IndicadorDashboardDTO` | `IndicadorDashboardDetalhesXLSX` | `BLUE` |
| 2 | **IE(Desenvolvimento)** | [01_desenvolvimento_V7_ie.sql](sql/01_desenvolvimento_V7_ie.sql) | `INDICADOR_CO_UNIFICADO.01_DESENVOLVIMENTO_V7_IE` | `IndicadorDesenvolvimentoIeDTO` | `IndicadorDesenvolvimentoIeDetalhesXLSX` | `LIGHT_ORANGE` |
| 3 | **IP(Desenvolvimento)** | [02_desenvolvimento_V7_ip.sql](sql/02_desenvolvimento_V7_ip.sql) | `INDICADOR_CO_UNIFICADO.02_DESENVOLVIMENTO_V7_IP` | `IndicadorDesenvolvimentoIpDTO` | `IndicadorDesenvolvimentoIpDetalhesXLSX` | `LIGHT_ORANGE` |
| 4 | **IQ(Desenvolvimento)** | [03_desenvolvimento_V7_iq.sql](sql/03_desenvolvimento_V7_iq.sql) | `INDICADOR_CO_UNIFICADO.03_DESENVOLVIMENTO_V7_IQ` | `IndicadorDesenvolvimentoIqDTO` | `IndicadorDesenvolvimentoIqDetalhesXLSX` | `LIGHT_ORANGE` |
| 5 | **IT(Desenvolvimento)** | [04_desenvolvimento_V7_it.sql](sql/04_desenvolvimento_V7_it.sql) | `INDICADOR_CO_UNIFICADO.04_DESENVOLVIMENTO_V7_IT` | `IndicadorDesenvolvimentoItDTO` | `IndicadorDesenvolvimentoItDetalhesXLSX` | `LIGHT_ORANGE` |
| 6 | **FNS(Desenvolvimento)** | [05_desenvolvimento_V6_fns.sql](sql/05_desenvolvimento_V6_fns.sql) | `INDICADOR_CO_UNIFICADO.05_DESENVOLVIMENTO_V6_FNS` | `IndicadorDesenvolvimentoFnsDTO` | `IndicadorDesenvolvimentoFnsDetalhesXLSX` | `LIGHT_ORANGE` |
| 7 | **Backlog (Desenvolvimento)** | [35_backlog_desenvolvimento.sql](sql/35_backlog_desenvolvimento.sql) | `INDICADOR_CO_UNIFICADO.35_BACKLOG_DESENVOLVIMENTO` | `IndicadorBacklogDesenvolvimentoDTO` | `IndicadorBacklogDesenvolvimentoDetalhesXLSX` | `LIGHT_ORANGE` |
| 8 | **IE(Suporte)** | [07_suporte_V2_ie.sql](sql/07_suporte_V2_ie.sql) | `INDICADOR_CO_UNIFICADO.07_SUPORTE_V2_IE` | `IndicadorSuporteIeDTO` | `IndicadorSuporteIeDetalhesXLSX` | `PALE_BLUE` |
| 9 | **IT(Suporte)** | [08_suporte_V2_it.sql](sql/08_suporte_V2_it.sql) | `INDICADOR_CO_UNIFICADO.08_SUPORTE_V2_IT` | `IndicadorSuporteItDTO` | `IndicadorSuporteItDetalhesXLSX` | `PALE_BLUE` |
| 10 | **FNS(Suporte)** | [09_suporte_V1_fns.sql](sql/09_suporte_V1_fns.sql) | `INDICADOR_CO_UNIFICADO.09_SUPORTE_V1_FNS` | `IndicadorSuporteFnsDTO` | `IndicadorSuporteFnsDetalhesXLSX` | `PALE_BLUE` |
| 11 | **Situações Solicitação** | [11_situacoes_solicitacao.sql](sql/11_situacoes_solicitacao.sql) | `INDICADOR_CO_UNIFICADO.11_SITUACOES_SOLICITACAO` | `IndicadorSituacoesSolicitacaoDTO` | `IndicadorSituacoesSolicitacaoDetalhesXLSX` | `PALE_BLUE` |
| 12 | **Backlog (Suporte)** | [10_backlog_suporte.sql](sql/10_backlog_suporte.sql) | `INDICADOR_CO_UNIFICADO.10_BACKLOG_SUPORTE` | `IndicadorBacklogSuporteDTO` | `IndicadorBacklogSuporteDetalhesXLSX` | `PALE_BLUE` |
| 13 | **Sem data efetiva** | [30_suporte_historias_pronto_concluido_sem_data_efetiva_registrada_V2.sql](sql/30_suporte_historias_pronto_concluido_sem_data_efetiva_registrada_V2.sql) | `INDICADOR_CO_UNIFICADO.30_SUPORTE_V1_HISTORIAS_PRONTO_CONCLUIDO_SEM_DATA_EFETIVA_REGISTRADA` | `IndicadorSuporteHistoriasSemDataEfetivaDTO` | `IndicadorSuporteHistoriasSemDataEfetivaDetalhesXLSX` | `LIGHT_GREEN` |
| 14 | **Sem data início** | [31_suporte_historias_pronto_concluido_sem_data_inicio_registrada_V2.sql](sql/31_suporte_historias_pronto_concluido_sem_data_inicio_registrada_V2.sql) | `INDICADOR_CO_UNIFICADO.31_SUPORTE_V1_HISTORIAS_PRONTO_CONCLUIDO_SEM_DATA_INICIO_REGISTRADA` | `IndicadorSuporteHistoriasSemDataInicioDTO` | `IndicadorSuporteHistoriasSemDataInicioDetalhesXLSX` | `LIGHT_GREEN` |
| 15 | **Concluídos sem Contagem** | [32_suporte_historias_pronto_concluido_sem_pf_registrado_V2.sql](sql/32_suporte_historias_pronto_concluido_sem_pf_registrado_V2.sql) | `INDICADOR_CO_UNIFICADO.32_SUPORTE_V1_HISTORIAS_PRONTO_CONCLUIDO_SEM_PF_REGISTRADO` | `IndicadorSuporteHistoriasSemPfDTO` | `IndicadorSuporteHistoriasSemPfDetalhesXLSX` | `LIGHT_GREEN` |
| 16 | **Sem Contagem** | [33_solicitacoes_nao_contabilizadas_IP_V2.sql](sql/33_solicitacoes_nao_contabilizadas_IP_V2.sql) | `INDICADOR_CO_UNIFICADO.33_SOLICITACOES_NAO_CONTABILIZADAS_IP` | `IndicadorSolicitacoesNaoContabilizadasIpDTO` | `IndicadorSolicitacoesNaoContabilizadasIpDetalhesXLSX` | `LIGHT_GREEN` |
| 17 | **Vigência Membros** | [37_vigencia_membros.sql](sql/37_vigencia_membros.sql) | `INDICADOR_CO_UNIFICADO.37_VIGENCIA_MEMBROS` | `IndicadorVigenciaMembrosDTO` | `IndicadorVigenciaMembrosDetalhesXLSX` | `LIGHT_GREEN` |
| 18 | **Ausências Registradas** | [38_ausencias.sql](sql/38_ausencias.sql) | `INDICADOR_CO_UNIFICADO.38_AUSENCIAS` | `IndicadorAusenciasDTO` | `IndicadorAusenciasDetalhesXLSX` | `LIGHT_GREEN` |

> **Observação:** Todas as consultas de indicadores (`01`–`05`, `07`–`09`), saneamento (`30`–`33`) e o `Dashboard` (`99`) utilizam as tabelas de prévia `gct.gcttb330_valor_indcdr_eqpe_previa` e `gct.gcttb331_insumos_indcdr_eqpe_previa`.

---

## 2. Arquitetura Java da Funcionalidade

| Camada | Classe / Arquivo | Responsabilidade |
| :--- | :--- | :--- |
| **View** | `src/Fontes/sigct/sigct-web/src/main/webapp/view/teste/testeIndicadores.xhtml` | Seleção de contrato, disparo assíncrono da prévia (`<a4j:commandButton>` com ampulheta `<a4j:status>`) e download do relatório (`<h:commandButton>`). |
| **Redirect** | `src/Fontes/sigct/sigct-web/src/main/webapp/view/teste/index.html` | Redireciona `/sigct/view/teste/` para `/sigct/view/teste/prepare_listar.jsf`. |
| **Bean JSF** | `br.gov.caixa.sigct.bean.RelatorioIndicadoresContratoUnficadoBean` | Executa a prévia por contrato (`executarPreviaIndicadores()`) e gera `.xls` individual ou `.zip` com todos os contratos (`gerarRelatorioIndicadores()`). |
| **Serviço (Interface)** | `br.gov.caixa.sigct.service.RelatorioIndicadoresContratoUnificadoService` | Contrato EJB local para execução da prévia e listagem das 18 consultas. |
| **Serviço (Core EJB)** | `br.gov.caixa.sigct.service.RelatorioPreviaIndicadoresContratoUnificadoServiceCore` | `executarPreviaIndicadores` (`@Asynchronous`, `REQUIRES_NEW`, timeout 30 min, JDBC via `ConnectionFactory` chamando `gct.gctfn189_processar_indicadores_previa`) e consultas via `Filter` + `container.getFilterNative(...)`. |
| **Queries XML** | `src/Fontes/sigct/sigct-core/src/main/resources/META-INF/query/relatorio_indicadores_contrato_unificado.xml` | Definição de todas as `<named-native-query>` com filtro opcional `(:nuContrato is null or ...)`. |
| **Enum de Títulos** | `br.gov.caixa.sigct.enumeration.IndicadorTitulosEnum` | Centraliza os títulos padronizados das colunas de todos os relatórios. |
| **Base XLSX** | `br.gov.caixa.sigct.relatorios.RelatorioBase` | Estilos (`BLUE`, `LIGHT_ORANGE`, `PALE_BLUE`, `LIGHT_GREEN`, `DECIMAL_2`, `DECIMAL_5`, `PADRAO_RED_BOLD_A_ESQUERDA`, `PADRAO_RED_BOLD_A_DIREITA`) e helper `getEstiloFaixaFns(...)`. |
| **Orquestrador XLSX** | `br.gov.caixa.sigct.relatorios.RelatorioIndicadoresContratoUnificadoXLSX` | Cria o `HSSFWorkbook` e invoca cada `Indicador*DetalhesXLSX` na ordem oficial das abas. |

---

## 3. Padrão de Colunas e Formatação

### 3.1 Bloco Inicial Padrão (Abas de Indicadores e Detalhes)
Nas abas `01`–`05`, `07`–`09`, `10`, `30`–`33`, `35` e `99`:
1. `EQUIPE` (`e.co_equipe`)
2. `CONTRATO` (`c.co_contrato || ' - ' || c.no_contrato`)
3. `AREA` (`ai.no_sigla_area`)
4. `COMUNIDADE` (`com.no_comunidade`)
5. `GRUPO` (`tg.no_tipo_grupo`)
6. `FATURA` (`f.de_fatura`)
7. `DT. INICIO FATURA` (`f.dt_inicio_fatura`)
8. `DT. FINAL FATURA` (`f.dt_final_fatura`)
9. `DT. INICIO FNS` (`e.dt_considerar_fns`)
10. `INDICADOR` (`trim(ti.sg_tipo_indicador) || ' - ' || ti.no_tipo_indicador`) — nas abas de indicadores (`01`–`05`, `07`–`09`).

### 3.2 Regras Visuais Padronizadas
- **Título da planilha**: `"PRÉVIA DE INDICADORES"`, data de geração (`DATA_HORA_A_ESQUERDA`) e aviso informativo (`"Apenas informativo. Os valores podem mudar até o dia do efetivo processamento."`).
- **Largura de colunas**: `EQUIPE` (15 padrão), `CONTRATO` (`* 5`), `COMUNIDADE` (`* 3` ou `* 4`), `INDICADOR` (`* 2`), `TIPO SOLICITACAO` (`* 3`), `SOLICITACAO` (`* 3`), `MOTIVO` (`* 4`).
- **Formatação numérica**:
  - `VALOR INDICADOR` / `VALOR CALCULO INDICADOR`: `DECIMAL_5` (`###,###,###,##0.00000`).
  - Demais valores decimais/percentuais convertidos: `DECIMAL_2` (`###,###,###,##0.00`).
  - `FAIXA FNS` / `VR. FNS APLICADO` quando `< 1`: `PADRAO_RED_BOLD_A_ESQUERDA` nas abas de indicadores e `PADRAO_RED_BOLD_A_DIREITA` no `Dashboard`.
