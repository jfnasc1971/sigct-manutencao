# Plano: Execução do Lote C (Apache HttpClient 4.x → API 4.5)

## Escopo
Migrar todas as **6 classes** que usam APIs depreciadas do `httpclient:4.x` (`DefaultHttpClient`, `BasicHttpParams`, `HttpConnectionParams`, `ClientConnectionManager`, `Scheme`, `SSLSocketFactory`, `ConnRoutePNames`, `HttpEntity.consumeContent()`) para a API moderna do **HttpClient 4.5.14** (já atualizado na Onda 1).

---

## Alterações Planejadas

### 1. `HttpUtils.java` (2 cópias: `sigct-core` e `sigct-backend-web`)
- **Arquivos:**
  - `sigct-core`: `br/gov/caixa/sigct/util/HttpUtils.java`
  - `sigct-backend-web`: `br/gov/caixa/sigct/backend/util/HttpUtils.java`
- **Alteração:**
  - Substituir `ClientConnectionManager`, `SchemeRegistry`, `Scheme` e `org.apache.http.conn.ssl.SSLSocketFactory` por `org.apache.http.conn.ssl.SSLConnectionSocketFactory` + `NoopHostnameVerifier.INSTANCE` e `HttpClients.custom().setSSLSocketFactory(...)` (ou retornar `CloseableHttpClient` / `SSLConnectionSocketFactory` configurada para uso pelos callers).

### 2. `IntegracaoRtcServiceCore.java` (`sigct-core`) e `RtcClient.java` (`sigct-backend-web`)
- **Alterações:**
  - Substituir `BasicHttpParams` / `HttpConnectionParams.setConnectionTimeout(..., 15000)` por `RequestConfig.custom().setConnectTimeout(15000).build()`.
  - Substituir `new DefaultHttpClient(httpParams)` + `HttpUtils.wrapClient(...)` por `HttpClients.custom().setDefaultRequestConfig(requestConfig).setSSLSocketFactory(...).build()`.
  - Substituir `response.getEntity().consumeContent()` por `EntityUtils.consume(response.getEntity())` (3 ocorrências em `IntegracaoRtcServiceCore` e 1 em `RtcClient`).

### 3. `TesteConexaoServiceNow.java` (`sigct-web`)
- **Alterações:**
  - Substituir `BasicHttpParams`, `HttpConnectionParams` (`30000`) e `ConnRoutePNames.DEFAULT_PROXY` por `RequestConfig.Builder` (`setConnectTimeout(30000)`, `setSocketTimeout(30000)`, `setProxy(proxy)`).
  - Substituir `new DefaultHttpClient(httpParams)` por `HttpClients.custom().setDefaultRequestConfig(requestConfig.build()).build()`.

### 4. `RtcService.java` (`sigct-backend-web`)
- **Alterações:**
  - Substituir `SSLSocketFactory(new TrustSelfSignedStrategy())`, `ALLOW_ALL_HOSTNAME_VERIFIER`, `DefaultHttpClient` e `Scheme("https", 9443, factory)` por `SSLContextBuilder.create().loadTrustMaterial(new TrustSelfSignedStrategy()).build()` + `SSLConnectionSocketFactory(..., NoopHostnameVerifier.INSTANCE)` + `HttpClients.custom().setSSLSocketFactory(sf).build()` passado ao `ApacheHttpClient4Executor`.

---

## Verificação
1. Executar `./src/build.sh clean test -Dmaven.compiler.showDeprecation=true` (`sigct`) e compilar `sigct-backend` com `JAVA_HOME=/projetos/lib/jvm/jdk1.8` e `-Dmaven.compiler.showDeprecation=true`.
2. Confirmar **0 avisos** de `DefaultHttpClient`, `HttpParams`, `ClientConnectionManager`, `SSLSocketFactory`, `Scheme`, `ConnRoutePNames` e `consumeContent`.
