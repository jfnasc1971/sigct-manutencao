# Inventário de Classes com Uso de APIs `deprecated` Pendentes e Ações Propostas

> [!NOTE]
> Os itens de **Prioridade Alta (`marked for removal`)**, **Lote A** (`JsonParser`, `RoundingMode`, `Locale`, `URL`, `KeyStoreUtils`) e **Lote C** (`HttpClient 4.x` → `4.5`) **já foram concluídos e removidos desta lista**.

Resta apenas o **Lote B** (preparação para evolução de bibliotecas da Onda 2):

---

## 1. Lote B — Preparação para Evolução de Bibliotecas (Onda 2)

### 1.1. Apache POI (`hssf.util.CellRangeAddress` e `hssf.util.Region` — 26 avisos)
- **Classes afetadas (9):**
  - `sigct-core`: `FaturamentoServiceCore.java`, `RelatorioEmpenhoServiceCore.java`, `RelatorioEmpenhoServiceCoreV2.java`, `RelatorioEmpenhoServiceCoreV3.java`
  - `sigct-web`: `DemandaBean.java`, `PainelEquipeBean.java`, `RelatorioAtendimentoContratacoesBean.java`, `RelatorioDemandaBean.java`, `RelatorioGmod.java`
- **Ação proposta:** Trocar `org.apache.poi.hssf.util.CellRangeAddress` e `Region` por `org.apache.poi.ss.util.CellRangeAddress` (pré-requisito obrigatório para subir o Apache POI para a série `5.x`).

### 1.2. `org.apache.commons.lang3.StringEscapeUtils` (2 avisos)
- **Classes afetadas (2):**
  - `sigct-core`: `IntegracaoRtcServiceCore.java`
  - `sigct-web`: `RelatorioDemandaBean.java`
- **Ação proposta:** Adicionar `org.apache.commons:commons-text` (compatível com JDK 1.8) e trocar para `org.apache.commons.text.StringEscapeUtils`.
