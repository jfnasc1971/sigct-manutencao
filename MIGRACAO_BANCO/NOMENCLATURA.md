# Padronização de Nomenclatura — Primary Keys (`gct`)

## 1. Regra Aplicada
- **Padrão esperado:** `pk_<prefixo_tabela>` (ex.: `gcttb010_contrato` → `pk_gcttb010`).
- **Arquivo CSV gerado:** [pks_nomenclatura.csv](pks_nomenclatura.csv) (delimitador `;`, UTF-8 BOM).
- **Colunas:** `TIPO;TABELA;NOME_PK;NOME_PK_ACERTADO;SITUACAO`
  - `TIPO`: `PK`
  - `NOME_PK_ACERTADO`: vazio quando `SITUACAO = OK`; preenchido com `pk_<prefixo>` quando `SITUACAO = Corrigir`.

---

## 2. Resumo Quantitativo (`gctschema`)
- **Total de PKs analisadas:** `395`
- **`OK` (já no padrão):** `323`
- **`Corrigir` (fora do padrão):** `72`

*(Nota: existem ainda `78` tabelas sem PK no schema `gct`, não listadas neste levantamento de PKs.)*

---

## 3. Alerta de Colisões de Prefixo no Schema (`12` casos)

No PostgreSQL, o nome de uma constraint (`PK`) precisa ser **único dentro do schema `gct`**. Nos `12` casos abaixo, o `NOME_PK_ACERTADO` sugerido pelo prefixo já está em uso por outra tabela — portanto, antes de renomear, será necessário definir um sufixo ou desativar a tabela conflitante:

| Tabela (`Corrigir`) | `NOME_PK` atual | `NOME_PK_ACERTADO` (colide) | Já utilizado pela tabela |
| :--- | :--- | :--- | :--- |
| `gcttb002_controle_acesso` | `pk_gcttb002_1` | `pk_gcttb002` | `gcttb002_contratante_EXCLUIR` |
| `gcttb086_retorno` | `pk_gcttb086_retorno` | `pk_gcttb086` | `gcttb086_solicitacao_equipe` |
| `gcttb088_retorno` | `pk_gcttb088_retorno` | `pk_gcttb088` | `gcttb088_ciclo_trabalho` |
| `gcttb130_calculo_indicador` | `pk_gcttb130_1` | `pk_gcttb130` | `gcttb130_integrar_sistema` |
| `gcttb131_tipo_faixa_indicador` | `pk_gcttb131_1` | `pk_gcttb131` | `gcttb131_integrar_contrato` |
| `gcttb199_avlco_atndmnto_equipe` | `pk_gcttb199_1` | `pk_gcttb199` | `gcttb199_tarefa_vinculacao` |
| `gcttb200_mensuracao_rtc` | `pk_gcttb200_mensuracao_rtc` | `pk_gcttb200` | `gcttb200_sistema_operacional` |
| `gcttb900_backup_005` | `pk_gcttb900_005_1` | `pk_gcttb900` | `gcttb900_hstco_objetos_bd` |
| `gcttb900_carga_solicitacao` | `gcttb900_carga_solicitacao_pkey` | `pk_gcttb900` | `gcttb900_hstco_objetos_bd` |
| `gcttb900_rtc20980853_1` | `pk_rtc20980853_1` | `pk_gcttb900` | `gcttb900_hstco_objetos_bd` |
| `gcttb900_rtc22586476_1` | `pk_gcttb900_1` | `pk_gcttb900` | `gcttb900_hstco_objetos_bd` |
| `gcttb900_rtc23904004_1` | `pk_gcttb900_rtc23904004_1` | `pk_gcttb900` | `gcttb900_hstco_objetos_bd` |

---

## 4. Padronização de Nomenclatura — Índices (`IX`)

### 4.1. Regra Aplicada
- **Padrão esperado:** `ix_<prefixo_tabela>_<sequencial>` (ex.: `ix_gcttb010_01`, `ix_gcttb022_01`).
- **Escopo:** todos os índices não-PK do schema `gct` no banco `gctschema`.
- **Arquivo CSV gerado:** [ix_nomenclatura.csv](ix_nomenclatura.csv) (delimitador `;`, UTF-8 BOM).
- **Colunas:** `TIPO;TABELA;NOME_IX;NOME_IX_ACERTADO;SITUACAO`
  - `TIPO`: `IX`
  - `NOME_IX_ACERTADO`: vazio quando `SITUACAO = OK`; preenchido com `ix_<prefixo>_<sequencial>` (2 dígitos, evitando colisão com sequenciais já existentes para o mesmo prefixo) quando `SITUACAO = Corrigir`.

### 4.2. Resumo Quantitativo (`gctschema`)
- **Total de índices (não-PK) analisados:** `268`
- **`OK` (já no padrão):** `213`
- **`Corrigir` (fora do padrão):** `55`

*(Exemplos de desvios encontrados: `idx_gcttb...`, `ix_gctb022_1`, `ak_gcttb079`, `ak_gcttb087` e índices com nome de tabela/prefixo diferente. Alguns dos índices marcados como `Corrigir` também aparecem na lista de remoção de [sql/drop_indices_redundantes.sql](sql/drop_indices_redundantes.sql).)*
