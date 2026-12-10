# Plano: Execução do Lote A (APIs `deprecated` mecânicas em JDK 1.8)

## Escopo
Corrigir **59 ocorrências** em **25 arquivos `.java`** mantendo 100% de compatibilidade com **JDK 1.8**.

---

## 1. Gson `JsonParser.parseString(...)` (4 arquivos, 8 avisos)
- **Arquivos:**
  - `sigct-backend-web`: `JsonService.java` (L25), `JsonToXsdConverter.java` (L25), `OrdemServicoUtil.java` (L37)
  - `sigct-core`: `Util.java` (L32)
- **Alteração:** `new JsonParser().parse(str)` → `JsonParser.parseString(str)`.

---

## 2. `BigDecimal` → `java.math.RoundingMode` (2 arquivos, 24 avisos)
- **Arquivos:**
  - `sigct-core`: `Util.java` (L175, L209, L211, L212, L240, L241)
  - `sigct-web`: `PainelEquipeBean.java` (L6538–L6545)
- **Alteração:** Adicionar `import java.math.RoundingMode;` e substituir `BigDecimal.ROUND_UP`, `BigDecimal.ROUND_HALF_UP`, `BigDecimal.ROUND_DOWN` e `BigDecimal.ROUND_HALF_EVEN` por `RoundingMode.UP`, `RoundingMode.HALF_UP`, `RoundingMode.DOWN` e `RoundingMode.HALF_EVEN`.

---

## 3. `new Locale(String, String)` → `Locale.Builder` (13 arquivos, 14 avisos)
- **Arquivos:**
  - `sigct-backend-web`: `CustomBigDecimalSerializer.java` (L15), `CustomNumberSerializer.java` (L15), `ReportBuilderServlet.java` (L106), `HtmlUtils.java` (L15), `Test.java` (L10)
  - `sigct-batch`: `FormatUtils.java` (L10)
  - `sigct-core`: `DadosFaturaEquipeRelatorioIndicadorEquipeMensalDTO.java` (L54), `DadosFaturaEquipeRelatorioIndicadorEquipeValorFNSDTO.java` (L83), `ParamEmiteRateioCustosDTO.java` (L88), `RelatorioDistribuicaoCustosParamDTO.java` (L98), `AmostraTermoOrdemPagamentoEquipe.java` (L513), `Util.java` (L340)
  - `sigct-web`: `PainelEquipeBean.java` (L1650, L7491)
- **Alteração:** `new Locale(lang, country)` → `new Locale.Builder().setLanguage(lang).setRegion(country).build()`.

---

## 4. `new URL(String)` → `URI.create(String).toURL()` (10 arquivos, 12 avisos)
- **Arquivos:**
  - `service-now-client`: `ServiceNowClient.java` (L61, L182)
  - `sigct-backend-web`: `APPWS002ITEMPORTFOLIOFULLService.java` (L30), `CentroCustoService.java` (L12), `SolicitacaoService.java` (L414), `JsonClient.java` (L23), `JsonClientSinop.java` (L41), `JsonClientSipgc.java` (L36), `OrdemServicoUtil.java` (L46), `ServiceNowClient.java` (L62, L181)
  - `sigct-core`: `Util.java` (L42)
- **Alteração:** Adicionar `import java.net.URI;` e substituir `new URL(str)` por `URI.create(str).toURL()` (preserva `MalformedURLException` sem alterar assinaturas `throws`).

---

## 5. `PrivateKey.serialVersionUID` (1 arquivo, 1 aviso)
- **Arquivo:** `sigct-backend-web` → `src/test/java/br/gov/caixa/sigct/tests/KeyStoreUtils.java` (L24)
- **Alteração:** Remover a referência depreciada a `serialVersionUID` em `PrivateKey`.

---

## Verificação
1. Executar `./src/build.sh` (`JDK 1.8`) e compilar os demais projetos (`Objetos_BD`, `sigct-backend`, `sigct-client`, `service-now-client`) com `-Dmaven.compiler.showDeprecation=true`.
2. Confirmar **0 ocorrências** das 5 APIs do Lote A nos logs do compilador.
