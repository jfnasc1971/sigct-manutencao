# SIGCT - Estudo de Migração PostgreSQL 9.1 para PostgreSQL 11 ou 16

## Objetivo

Consolidar as análises realizadas sobre a migração do banco de dados do SIGCT, atualmente em PostgreSQL 9.1, para versões mais recentes propostas pela Infraestrutura (PostgreSQL 11 ou PostgreSQL 16).

---

# Situação Atual

| Item | Situação Atual |
|--------|--------|
| Banco de Dados | PostgreSQL 9.1 |
| Aplicação | Java 8 |
| Servidor | JBoss EAP 6.4 |
| ORM | Hibernate 4.2.7 |
| Camada de Persistência | JPA 2.x |
| Funções PL/pgSQL | Aproximadamente 672 |
| Regras de Negócio | Fortemente concentradas no banco |

## Decisão Atual do Projeto

A modernização da aplicação poderá inicialmente manter o PostgreSQL 9.1 para reduzir riscos e escopo.

A migração do banco permanece como iniciativa paralela e deve ser planejada e mensurada separadamente.

---

# Comparação dos Cenários

## Cenário A - PostgreSQL 9.1 → 11

### Vantagens

- Menor salto tecnológico.
- Menor percepção de mudança pela equipe.
- Alguns ambientes corporativos ainda possuem homologações nessa versão.

### Desvantagens

- PostgreSQL 11 também já é uma versão antiga.
- Exige praticamente o mesmo esforço de homologação funcional.
- Não elimina a necessidade de uma futura migração.
- Mantém dívida técnica significativa.

### Avaliação

Risco: Médio

Benefício: Baixo

Recomendação: Não recomendado como destino final.

---

## Cenário B - PostgreSQL 9.1 → 16

### Vantagens

- Elimina grande parte da dívida técnica.
- Plataforma suportada por muitos anos.
- Melhorias substanciais de performance.
- Melhorias no planner.
- Melhor suporte de ferramentas.
- Maior compatibilidade futura com frameworks e drivers.

### Desvantagens

- Salto tecnológico maior.
- Necessidade de validação completa das funções PL/pgSQL.

### Avaliação

Risco: Médio/Alto

Benefício: Muito Alto

Recomendação: Cenário preferencial.

---

# Riscos da Migração

## Riscos Técnicos

### Casts Implícitos

Exemplo:

```sql
integer = varchar
```

O PostgreSQL moderno é mais rigoroso que o PostgreSQL 9.1.

---

### Mudanças no Otimizador de Consultas

Consultas podem passar a utilizar planos diferentes.

Impacto potencial:

- Solicitações
- Pagamentos
- Faturamento
- Indicadores
- Relatórios

---

### Funções PL/pgSQL

Este é o principal risco do SIGCT.

Deve-se avaliar:

- EXECUTE
- REFCURSOR
- RECORD
- TEMP TABLE
- EXCEPTION
- SQL dinâmico
- Cursores
- Funções recursivas

---

### Integração Java/Hibernate

Maior risco fora do banco.

Combinação crítica:

- Hibernate 4.2.7
- Driver JDBC legado
- PostgreSQL 16

Validar:

- Persistência
- Merge
- Remove
- Native Queries
- Named Queries
- ORM XML

---

# Recomendação Técnica

## Posição Recomendada

Migrar diretamente:

```text
PostgreSQL 9.1 → PostgreSQL 16
```

Utilizar PostgreSQL 11 apenas como plano de contingência caso sejam encontradas incompatibilidades relevantes durante as homologações.

Justificativa:

- O esforço de homologação é praticamente igual.
- Evita dupla migração futura.
- Reduz dívida técnica.
- Maior vida útil da solução.

---

# Plano de Migração

## Fase 0 - Inventário

Levantar:

- Tabelas
- Views
- Triggers
- Sequences
- Índices
- Funções
- Extensões
- Linguagens instaladas

## Fase 1 - Compatibilidade

Restaurar backup em PostgreSQL 16.

Catalogar:

- Erros de restauração
- Objetos inválidos
- Problemas de compilação

## Fase 2 - Correções

Ajustar:

- SQL incompatível
- Funções PL/pgSQL
- Views
- Triggers

## Fase 3 - Homologação Funcional

Executar todos os testes descritos neste documento.

## Fase 4 - Go Live

Executar migração definitiva após aceite.

---

# Testes para Validação da Migração

## 1. Inventário de Objetos

Comparar:

- Quantidade de tabelas
- Quantidade de views
- Quantidade de triggers
- Quantidade de sequences
- Quantidade de índices
- Quantidade de funções

Critério:

```text
Nenhuma diferença
```

---

## 2. Compilação de Objetos

Validar:

- Funções
- Views
- Triggers

Especial atenção para:

```text
EXECUTE
REFCURSOR
RECORD
TEMP TABLE
EXCEPTION
```

---

## 3. Integridade dos Dados

Comparar registros entre as bases:

- Solicitação
- Equipe
- Pagamento
- Membros
- Contratos
- Demais tabelas críticas

Critério:

```text
Diferença = 0
```

---

## 4. Testes Funcionais

### Solicitações

- Inclusão
- Alteração
- Cancelamento
- Aprovação
- Rejeição

### Equipes

- Criação
- Alteração
- Inativação
- Inclusão de membros

### Contratos

- Criação
- Alteração
- Encerramento

### Pagamentos

- Cálculo
- Reprocessamento
- Estorno

### Faturamento

- Apuração
- Fechamento

### Indicadores

- Produtividade
- Metas
- Ranking

---

## 5. Testes das Funções PL/pgSQL

Classificar:

### Classe A

Funções críticas:

- Pagamento
- Faturamento
- Produtividade

### Classe B

Funções operacionais.

### Classe C

Funções legadas.

---

## 6. Testes de Performance

Comparar:

- Tempo de execução
- Plano de execução
- Consumo de recursos

Critério:

```text
Não aceitar degradação superior a 20%
```

---

## 7. Testes Java/Hibernate

Validar:

```java
persist()
merge()
remove()
```

Validar também:

- Native Queries
- Named Queries
- orm.xml
- persistence.xml

---

# Scripts de Inventário e Comparação

## Inventário de Objetos

```sql
SELECT 'TABLE', schemaname, tablename
FROM pg_tables
UNION ALL
SELECT 'VIEW', schemaname, viewname
FROM pg_views;
```

---

## Inventário de Funções

```sql
SELECT
    n.nspname,
    p.proname,
    pg_get_function_arguments(p.oid),
    pg_get_function_result(p.oid)
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace;
```

---

## Hash das Funções

```sql
SELECT
    n.nspname,
    p.proname,
    md5(pg_get_functiondef(p.oid)) AS hash
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace;
```

---

## Índices

```sql
SELECT *
FROM pg_indexes
WHERE schemaname='gct';
```

---

## Triggers

```sql
SELECT *
FROM information_schema.triggers;
```

---

## Sequences

```sql
SELECT *
FROM information_schema.sequences;
```

---

## Views

```sql
SELECT
    schemaname,
    viewname,
    md5(definition)
FROM pg_views;
```

---

## Localização de SQL Dinâmico

```sql
SELECT
    n.nspname,
    p.proname
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE pg_get_functiondef(p.oid) ILIKE '%execute%';
```

---

## Localização de REFCURSOR

```sql
SELECT
    n.nspname,
    p.proname
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE pg_get_functiondef(p.oid) ILIKE '%refcursor%';
```

---

## Localização de TEMP TABLE

```sql
SELECT
    n.nspname,
    p.proname
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE pg_get_functiondef(p.oid) ILIKE '%temporary table%';
```

---

# Critério Formal de Aceite

A migração somente será considerada homologada quando:

- 100% dos objetos forem migrados;
- 100% das funções críticas forem executadas com sucesso;
- Não houver perda de dados;
- Não houver divergência financeira;
- Não houver divergência nos indicadores;
- Todos os fluxos críticos forem homologados;
- Não houver degradação relevante de performance.

---

# Conclusão

A recomendação técnica atual é considerar o PostgreSQL 16 como versão alvo principal do SIGCT, mantendo PostgreSQL 11 apenas como alternativa de contingência caso sejam identificadas incompatibilidades relevantes durante o inventário e homologação das funções PL/pgSQL.

O próximo passo recomendado é executar o inventário completo do banco atual e construir uma matriz de compatibilidade envolvendo funções, triggers, views, índices e consultas críticas do sistema.
