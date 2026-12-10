# Levantamento de `dblink` em `sql/crebas.sql`

Inventário completo de todas as referências, definições, dependências e permissões relacionadas a `dblink` extraídas de [sql/crebas.sql](sql/crebas.sql).

---

## 1. Visão Geral

- **`CREATE EXTENSION dblink`:** não está presente em [sql/crebas.sql](sql/crebas.sql) (as views assumem que a extensão `dblink` já existe no schema `public`).
- **Views usando `public.dblink(...)`:** `2` (`gctvw020_unidade_backup` e `gctvw021_empregado`).
- **Views locais dependentes:** `2` (`gctvw033_unidade_custo` e `gctvw33_unidade_custo`, ambas referenciando `gctvw020_unidade_backup`).
- **Functions / Triggers referenciando `dblink` ou essas views:** `0` em [sql/crebas.sql](sql/crebas.sql).
- **Credenciais em texto claro no DDL:** ambas as views embutem `user=dblink_sigct` e `password=dblink_sigct` na string de conexão.

### Destino Remoto Comum
- **Host:** `pgsql1.proinfo.caixa`
- **Porta:** `5401`
- **Banco (`dbname`):** `posprd01`
- **Usuário:** `dblink_sigct`

---

## 2. Views que Utilizam `public.dblink(...)`

### 2.1. `gct.gctvw020_unidade_backup`
- **Localização:** [sql/crebas.sql#L427118-L427151](sql/crebas.sql#L427118-L427151)
- **Owner:** `postgres`
- **Tabelas remotas consultadas (`posprd01`):**
  - `icosm001.ICOTBU24_UNIDADE` (`U24`)
  - `icosm001.ICOTBU21_TPUNIDADE` (`U21`)
- **Filtro remoto:** `U24.IC_ULTIMA_SITUACAO = 'AT' AND U24.NU_TP_UNIDADE_U21 = U21.NU_TIPO_UNIDADE`
- **Colunas retornadas (`15`):**
  `nu_unidade smallint`, `nu_natural integer`, `nu_dv_nu_unidade smallint`, `no_unidade varchar(35)`, `sg_unidade char(5)`, `nu_cgc_unidade numeric(12,0)`, `nu_dv_cgc smallint`, `ic_ultima_situacao char(2)`, `dt_inicio date`, `dt_fim date`, `sg_uf_l22 char(2)`, `sg_localizacao char(2)`, `nu_tp_unidade_u21 smallint`, `de_tipo_unidade varchar(40)`, `sg_tipo_unidade char(5)`.

### 2.2. `gct.gctvw021_empregado`
- **Localização:** [sql/crebas.sql#L427157-L427186](sql/crebas.sql#L427157-L427186)
- **Owner:** `postgres`
- **Tabelas remotas consultadas (`posprd01`):**
  - `ICO.ICOTBH01_EMPRO_CXA` (`TBH01`)
  - `ICO.ICOTBU24_UNIDADE` (`TBU24`) — `INNER JOIN` por `NU_NATURAL_U24 = NU_NATURAL`
  - `ICO.ICOTBH03_FUNCAO` (`TBH03`) — `LEFT JOIN` por `NU_FUNCAO_H03 = NU_FUNCAO`
- **Colunas retornadas (`11`):**
  `nu_matricula integer`, `nu_dv_matricula smallint`, `no_pessoa varchar(70)`, `nu_unidade_u24 smallint`, `nu_natural_u24 integer`, `nu_cpf_empregado numeric(11,0)`, `nu_unidade smallint`, `sg_unidade char(5)`, `nu_funcao smallint`, `no_funcao varchar(24)`, `nu_tp_unidade_u21 smallint`.

---

## 3. Views Locais Dependentes (`2`)

Ambas fazem `JOIN` com `gct.gctvw020_unidade_backup` cruzando `nu_unidade_custo = uni.nu_unidade::numeric` em `gcttb005_solicitacao` e `gcttb001_area_interna` (`UNION ALL`):

1. **`gct.gctvw033_unidade_custo`** — [sql/crebas.sql#L427357-L427358](sql/crebas.sql#L427357-L427358) (`Owner: postgres`)
2. **`gct.gctvw33_unidade_custo`** — [sql/crebas.sql#L427757-L427758](sql/crebas.sql#L427757-L427758) (`Owner: postgres`, definição idêntica à `gctvw033_unidade_custo`)

---

## 4. Permissões da Role `dblink_sigct` em `sql/crebas.sql`

Total de **`1.373`** comandos `GRANT ALL ... TO dblink_sigct;` no schema `gct`:

| Tipo de Objeto | Quantidade |
| :--- | ---: |
| `SCHEMA` (`gct`) | `1` |
| `FUNCTION` | `654` |
| `TABLE` (tabelas e views) | `547` |
| `SEQUENCE` | `171` |
| **Total** | **`1.373`** |

---

## 5. Roteiro Sugerido para Remoção

```sql
-- 1. Remover (ou adaptar previamente) as views dependentes
DROP VIEW IF EXISTS gct.gctvw033_unidade_custo;
DROP VIEW IF EXISTS gct.gctvw33_unidade_custo;

-- 2. Remover as views que utilizam public.dblink
DROP VIEW IF EXISTS gct.gctvw020_unidade_backup;
DROP VIEW IF EXISTS gct.gctvw021_empregado;

-- 3. Remover a extensao dblink (caso nao haja outros usos no banco)
DROP EXTENSION IF EXISTS dblink;
```

*(Após confirmar que não há mais uso da role `dblink_sigct`, revogar seus privilégios e removê-la do cluster quando apropriado.)*
