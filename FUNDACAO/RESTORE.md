# SIGCT - Estratégia de Restauração de Backup PostgreSQL 9.1 em PostgreSQL 16

## Contexto

O ambiente SIGCT possui backups gerados no formato PostgreSQL Custom Dump (-Fc), que é o formato recomendado para testes de migração e restauração entre versões distintas do PostgreSQL.

Exemplo de geração:

```bash
pg_dump -Fc -U usuario -d sigct -f sigct.dump
```

Arquivos neste formato normalmente começam com a assinatura:

```text
PGDMP
```

O conteúdo não é legível diretamente em um editor de texto.

---

# É possível restaurar um dump PostgreSQL 9.1 diretamente no PostgreSQL 16?

Sim.

Na maioria dos casos, dumps lógicos gerados com:

```bash
pg_dump -Fc
```

podem ser restaurados diretamente em PostgreSQL 16.

Entretanto, podem ocorrer incompatibilidades em:

- Funções PL/pgSQL;
- Views;
- Triggers;
- Extensões;
- SQL legado;
- Casts implícitos.

As tabelas e os dados normalmente são restaurados sem problemas.

---

# Verificar a Versão de Origem do Dump

Antes da restauração recomenda-se identificar a versão do PostgreSQL que gerou o backup.

Exemplo:

```bash
pg_restore -l sigct.dump | head
```

ou

```bash
strings sigct.dump | head -50
```

É comum encontrar informações semelhantes a:

```text
Dumped from database version 9.1.24
Dumped by pg_dump version 9.1.24
```

---

# Procedimento Recomendado para a Migração

## Passo 1 - Instalar PostgreSQL 16

Criar uma base vazia:

```sql
CREATE DATABASE sigct16;
```

---

## Passo 2 - Inspecionar o Conteúdo do Backup

Gerar catálogo dos objetos sem restaurar:

```bash
pg_restore -l sigct.dump > catalogo.lst
```

Esse catálogo permitirá identificar:

- tabelas;
- índices;
- sequences;
- funções;
- triggers;
- views.

---

## Passo 3 - Extrair o SQL Completo

Gerar uma versão legível do backup:

```bash
pg_restore -f sigct.sql sigct.dump
```

Benefícios:

- análise prévia das funções;
- busca de padrões incompatíveis;
- auditoria do código PL/pgSQL.

---

## Passo 4 - Levantar Possíveis Incompatibilidades

Executar buscas no arquivo extraído:

### SQL Dinâmico

```bash
grep -in "execute" sigct.sql
```

### Cursores

```bash
grep -in "refcursor" sigct.sql
```

### Tabelas Temporárias

```bash
grep -in "temporary table" sigct.sql
```

### Tratamento de Exceções

```bash
grep -in "exception" sigct.sql
```

Esse levantamento fornece uma estimativa inicial do risco da migração.

---

## Passo 5 - Restaurar no PostgreSQL 16

Exemplo:

```bash
pg_restore \
  --verbose \
  --dbname=sigct16 \
  sigct.dump \
  > restore.log 2>&1
```

Alternativamente:

```bash
pg_restore \
  --verbose \
  --clean \
  --create \
  --dbname=postgres \
  sigct.dump \
  > restore.log 2>&1
```

---

## Passo 6 - Catalogar Erros

Após a restauração:

```bash
grep -i error restore.log
```

```bash
grep -i warning restore.log
```

Registrar:

- erros de funções;
- erros de views;
- erros de triggers;
- erros relacionados a extensões;
- objetos não restaurados.

---

# Expectativa para o SIGCT

## Tabelas

Probabilidade de sucesso:

```text
> 99%
```

## Dados

Probabilidade de sucesso:

```text
> 99%
```

## Índices

Probabilidade de sucesso:

```text
> 95%
```

## Sequences

Probabilidade de sucesso:

```text
> 99%
```

## Funções PL/pgSQL

Este é o principal ponto de atenção.

Especialmente funções que utilizam:

```sql
EXECUTE
```

```sql
REFCURSOR
```

```sql
RECORD
```

```sql
CREATE TEMP TABLE
```

---

# Estratégia Recomendada para o SIGCT

```text
Backup .dump (-Fc)
        ↓
pg_restore -l
        ↓
Extração do SQL completo
        ↓
Inventário das funções
        ↓
Restauração em PostgreSQL 16
        ↓
Levantamento dos erros
        ↓
Correções necessárias
        ↓
Homologação funcional
```

---

# Conclusão

A existência de backups em formato Custom Dump (-Fc) é uma vantagem para o projeto de migração do SIGCT.

Esse formato permite:

- restauração seletiva de objetos;
- repetição dos testes quantas vezes forem necessárias;
- extração do SQL completo para análise;
- identificação antecipada de incompatibilidades.

A recomendação técnica é utilizar imediatamente um ambiente de homologação PostgreSQL 16 para executar uma restauração completa do backup atual e produzir um relatório de compatibilidade contendo erros, alertas e quantidade de objetos restaurados com sucesso.
