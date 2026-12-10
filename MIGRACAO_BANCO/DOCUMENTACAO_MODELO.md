# Auditoria de Documentação do Modelo (`gct`)

Levantamento realizado no catálogo do banco `gctschema` via [bin/db.py](bin/db.py).

- **Planilha detalhada (todas as tabelas):** [documentacao_modelo.csv](documentacao_modelo.csv)
  - Formato: `TABELA;SITUACAO;COMENTARIO` (delimitador `;`, UTF-8 BOM)
  - `SITUACAO`: `OK` (possui comentário) ou `NOK` (sem comentário)
  - `COMENTARIO`: `N/A` quando vazio, ou os **30 primeiros caracteres** do comentário cadastrado
- **Planilha detalhada (todas as colunas):** [documentacao_modelo_colunas.csv](documentacao_modelo_colunas.csv)
  - Formato: `TABELA;COLUNA;SITUACAO;COMENTARIO` (delimitador `;`, UTF-8 BOM)
  - Mesmas regras de `SITUACAO` (`OK`/`NOK`) e `COMENTARIO` (`N/A` ou 30 primeiros caracteres)

---

## 1. Resumo Quantitativo — Tabelas (`473`)

| Indicador | Quantidade | Percentual |
| :--- | ---: | ---: |
| **Total de tabelas (`relkind = 'r'`)** | `473` | `100,0%` |
| **Documentadas (`OK`)** | `174` | `36,8%` |
| **Sem documentação (`NOK`)** | `299` | `63,2%` |

---

## 2. Outros Achados no Catálogo (`gct`)

### 2.1. Cobertura de Comentários em Colunas, Views e Functions
- **Colunas (`5.665` no total):**
  - **Documentadas (`OK`):** `963` (`17,0%`)
  - **Sem documentação (`NOK`):** `4.702` (`83,0%`)
  - **Distribuição por tabela (`473` tabelas):** `57` com **100%** das colunas documentadas, `135` **parcialmente** documentadas e `281` com **0%** das colunas documentadas.
- **Top 10 tabelas com mais colunas `NOK`:**
  - `gcttb423_rprcsmnto_amostra_termo_indicador`: `135 NOK` / `135` total (`0 OK`)
  - `gcttb593_amostra_rateio_custos_demanda`: `135 NOK` / `138` total (`3 OK`)
  - `gcttb124_amostra_termo_indicador`: `134 NOK` / `134` total (`0 OK`)
  - `gcttb108_amsta_termo_ordm_pgmno`: `121 NOK` / `121` total (`0 OK`)
  - `gcttb900_rtc24508595_3`: `121 NOK` / `121` total (`0 OK`)
  - `gcttb100_termo`: `85 NOK` / `142` total (`57 OK`)
  - `gcttb900_backup_005`: `73 NOK` / `73` total (`0 OK`)
  - `gcttb265_amsta_solicitacao`: `72 NOK` / `72` total (`0 OK`)
  - `gcttb178_amostra_solicitacao`: `71 NOK` / `71` total (`0 OK`)
  - `gcttb005_solicitacao`: `54 NOK` / `73` total (`19 OK`)
- **Views:** **`0` de `69`** views possuem `COMMENT ON VIEW` (`0,0%`).
- **Functions:** **`0` de `668`** functions possuem `COMMENT ON FUNCTION` (`0,0%`).

### 2.2. Tabelas Temporárias, de Backup ou Legado (`24` identificadas)
Foram encontradas `24` tabelas com nomenclatura de carga pontual, backup, temporária ou marcação de exclusão (das quais `23` estão `NOK` na documentação):
- `_gctvw020_unidade` (`NOK`)
- `gcttb002_contratante_EXCLUIR` (`NOK`) — além de não documentada, sua PK `pk_gcttb002` colide com o prefixo de `gcttb002_controle_acesso` (ver [NOMENCLATURA.md](NOMENCLATURA.md))
- `gcttb037_empregado_caixa_temp` (`NOK`)
- `gcttb900_backup_005`, `gcttb900_carga_faturamento`, `gcttb900_carga_solicitacao`, `gcttb900_hstco_objetos_bd` (`NOK`)
- **14 tabelas `gcttb900_rtc*`** (`rtc20980853_1`, `rtc21071845_1`, `rtc22586476_1..2`, `rtc23904004_1..2`, `rtc24422638_1..4`, `rtc24508595_1..4`) (`NOK`)
- **2 tabelas `gcttb900_stry*`** (`gcttb900_stry00095242_dados`, `gcttb900_stry00157711_1`) (`NOK`)
- `gcttb900_valida_vinculacao` (`OK`)

---

## 3. Recomendações
1. **Priorizar `COMMENT ON TABLE` e `COMMENT ON COLUMN`** nas `299` tabelas `NOK` de negócio (começando pelas tabelas principais sem documentação de colunas).
2. **Higienizar objetos temporários/legado** (`*_EXCLUIR`, `*_temp`, `gcttb900_rtc*`, `gcttb900_stry*`, `gcttb900_backup_005`) após confirmar que não são mais usados por rotinas ou relatórios.
3. **Adotar `COMMENT ON VIEW` / `COMMENT ON FUNCTION`** no padrão de entrega de novos objetos para manter o catálogo auto-documentado após a migração para o PostgreSQL 15.
