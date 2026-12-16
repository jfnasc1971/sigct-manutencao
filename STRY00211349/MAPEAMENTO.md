# Mapeamento de colunas e labels

O mapeamento descreve as colunas retornadas pelos scripts em `sql/`. As seções comuns se aplicam somente aos scripts indicados; as demais colunas aparecem nas seções específicas. Para expressões, é indicada a origem ou o cálculo, não uma coluna fictícia.

## Colunas comuns de equipe e fatura

Aplicam-se aos scripts [01](sql/01_desenvolvimento_V7_ie.sql), [02](sql/02_desenvolvimento_V7_ip.sql), [03](sql/03_desenvolvimento_V7_iq.sql), [04](sql/04_desenvolvimento_V7_it.sql), [05](sql/05_desenvolvimento_V6_fns.sql), [06](sql/06_suporte_V1_ide.sql), [07](sql/07_suporte_V2_ie.sql), [08](sql/08_suporte_V2_it.sql), [09](sql/09_suporte_V1_fns.sql), [34](sql/34_quantidade_dias_atendimento_defeitos.sql) e [35](sql/35_backlog_desenvolvimento.sql).

| Coluna ou expressão | Label |
|---|---|
| `e.co_equipe` | `EQUIPE` |
| `c.co_contrato` | `CODIGO CONTRATO` |
| `c.no_contrato` | `CONTRATO` |
| `ai.no_sigla_area` | `AREA` |
| `com.no_comunidade` | `COMUNIDADE` |
| `tg.no_tipo_grupo` | `GRUPO` |
| `f.de_fatura` | `FATURA` |
| `f.nu_fatura` | `COD. FATURA` |
| `f.dt_final_fatura` | `DT. FINAL FATURA` |
| `e.dt_considerar_fns` | `DATA CONSIDERAR FNS` |

`f.nu_fatura` é convertido para `varchar`, exceto no script 34. No script 35, `e` representa uma tabela de amostra; nos demais, a tabela de equipe.

| Coluna | Label | Scripts |
|---|---|---|
| `f.dt_inicio_fatura` | `DT. INICIO FATURA` | 01–05, 07–09 e 35 |
| `ti.sg_tipo_indicador` | `INDICADOR` | 01–09 |

No script 06, `DT. INICIO FATURA` consta na CTE, mas não no resultado final.

## Colunas comuns de solicitação

Aplicam-se aos scripts [30](sql/30_suporte_V1_historias_pronto_concluido_sem_data_efetiva_registrada.sql), [31](sql/31_suporte_V1_historias_pronto_concluido_sem_data_inicio_registrada.sql), [32](sql/32_suporte_V1_historias_pronto_concluido_sem_pf_registrado.sql), [35](sql/35_backlog_desenvolvimento.sql) e [36](sql/36_solicitacoes_suporte.sql).

| Coluna ou expressão | Label |
|---|---|
| `c.no_contrato` | `CONTRATO` |
| `e.co_equipe` | `EQUIPE` |
| `tg.no_tipo_grupo` | `GRUPO` |
| `ai.no_sigla_area` | `AREA` |
| `com.no_comunidade` | `COMUNIDADE` |
| `s.co_solicitacao` | `HISTORIA/ITEM DE BACKLOG` |
| `s.de_tipo_solicitacao` | `TIPO` |
| `s.de_situacao_solicitacao` | `SITUACAO` |
| `s.no_solicitacao`, com tratamento e/ou recorte | `DESCRICAO` |
| `s.dh_inicio_desenvolvimento` | `DT. INICIO` |
| `s.dh_prevista` | `DT. PREVISTA` |
| `s.dh_efetiva` | `DT. EFETIVA` |

Para `DESCRICAO`, os scripts 30–32 usam `SUBSTR(s.no_solicitacao, 0, 35)`; o 36 usa `SUBSTR(s.no_solicitacao, 0, 50)`; o 35 substitui caracteres de controle por espaços e usa `SUBSTR(..., 1, 50)`.

## Colunas específicas por script

### [01 — Desenvolvimento: IE](sql/01_desenvolvimento_V7_ie.sql)

| Coluna ou expressão | Label |
|---|---|
| `SUM(ise.qt_itens_entregues)` | `QT. ITENS COM ENTREGUES` |
| `SUM(ise.qt_itens_contratados)` | `QT. ITENS CONTRATADOS` |
| `ise.vr_calculo_indicador` | `VALOR INDICADOR` |
| `vie.vr_faixa_fns` | `FAIXA FNS` |

### [02 — Desenvolvimento: IP](sql/02_desenvolvimento_V7_ip.sql)

| Coluna ou expressão | Label |
|---|---|
| `ti.sg_tipo_indicador || ' - ' || ti.no_tipo_indicador` | `INDICADOR` |
| `gct.gctfn305_dias_entre_data(f.dt_inicio_fatura, f.dt_final_fatura, 'BR', 'U')` | `QT. DIAS FATURAMENTO` |
| `COALESCE(ise.nu_tamanho_sprints, 0)` | `QT. PONTOS DE FUNCAO` |
| `COALESCE(ise.qt_membros, 0)` | `QT. COLABORADORES` |
| `COALESCE(ise.qt_dias_trabalho, 0)` | `QT. DIAS TRABALHADOS` |
| `COALESCE(ise.qt_defeitos, 0)` | `QT. DEFEITOS` |
| `LEAST(COALESCE(ise.qt_dias_trabalho_defeito, 0), COALESCE(ise.qt_dias_trabalho, 0))` | `QT. DIAS TRABALHADOS DEFEITOS` |
| `COALESCE(ise.qt_dias_trabalho_pf, 0)` | `QT. DIAS TRABALHADOS PF` |
| Primeira `s1.dh_inicio_desenvolvimento` não nula da equipe, convertida para `date` | `DT. INICIO DESENVOLVIMENTO` |
| Meses entre `f.dt_final_fatura` e `e.dt_considerar_fns`, mais 4 | `QT. MESES DESENVOLVIMENTO` |
| `ise.vr_produtividade_esperada`, ou faixa `fv.vr_faixa`, ou zero | `PRODUTIVIDADE ESPERADA` |
| `ise.vr_calculo_indicador`, com tratamento de dias trabalhados e nulos | `VALOR INDICADOR` |
| `vie.vr_calculo_indicador`, limitado entre 0,30 e 1,27 | `VALOR INDICADOR AJUSTADO` |

Este script retorna duas colunas chamadas `INDICADOR` (a sigla e a concatenação acima) e duas chamadas `DATA CONSIDERAR FNS` (ambas de `e.dt_considerar_fns`).

### [03 — Desenvolvimento: IQ](sql/03_desenvolvimento_V7_iq.sql)

| Coluna ou expressão | Label |
|---|---|
| `COALESCE(rd.qt_itens_entregues_anterior, 0)` | `DEFEITOS CORRIGIDOS PERIODO ANTERIOR` |
| `COALESCE(rd.qt_itens_contratados_anterior, 0)` | `DEFEITOS ABERTOS PERIODO ANTERIOR` |
| `COALESCE(rd.qt_itens_entregues, 0)` | `DEFEITOS CORRIGIDOS` |
| `COALESCE(rd.qt_itens_contratados, 0)` | `DEFEITOS ABERTOS` |
| `rd.vr_calculo_indicador` | `RAZAO IQRD` |
| `v43.vr_faixa_fns`, ou 1,00 conforme condições de defeitos | `VALOR IQRD` |
| Constante `0.60` | `PESO IQRD` |
| `NULLIF(np.vr_soma_notas, 0)` | `SOMA NOTAS` |
| `COALESCE(np.qt_itens_entregues, 0)` | `QT. SIGLAS` |
| `np.vr_calculo_indicador`, se a soma de notas não for nula nem zero | `NOTA MEDIA IQNP` |
| `v44.vr_faixa_fns`, se a soma de notas não for nula nem zero | `VALOR IQNP` |
| Constante `0.40` | `PESO IQNP` |
| `vie.vr_calculo_indicador` | `VALOR INDICADOR GRAVADO` |
| `vie.vr_faixa_fns` | `FAIXA FNS GRAVADA` |
| Soma ponderada de `VALOR IQRD` e `VALOR IQNP`, ou o único valor disponível | `VALOR INDICADOR` |

### [04 — Desenvolvimento: IT](sql/04_desenvolvimento_V7_it.sql) e [08 — Suporte: IT](sql/08_suporte_V2_it.sql)

| Coluna | Label |
|---|---|
| `ic.dt_inicio_indicador` | `DT. INICIO TRIMESTRE` |
| `ic.dt_final_indicador` | `DT. FIM TRIMESTRE` |
| `ic.qt_desligamento_perfis` | `QT. DESLIGAMENTOS (TRIMESTRE)` |
| `ic.qt_perfil_contratados` | `QT. CONTRATADOS (TRIMESTRE)` |
| `vie.vr_calculo_indicador` | `VALOR INDICADOR` |
| `vie.vr_faixa_fns` | `FAIXA FNS` |

### [05 — Desenvolvimento: FNS](sql/05_desenvolvimento_V6_fns.sql)

| Coluna ou expressão | Label |
|---|---|
| `vie1.vr_faixa_fns`, indicador 36 | `IE` |
| `vie1.vr_faixa_fns`, indicador 38 | `IP` |
| `vie1.vr_faixa_fns`, indicador 39 | `IQ` |
| `vie1.vr_faixa_fns`, indicador 40 | `IT` |
| `vie.vr_calculo_indicador` | `FNS APLICADO` |

### [06 — IDE](sql/06_suporte_V1_ide.sql)

| Coluna ou expressão | Label |
|---|---|
| `vie1.vr_faixa_fns`, indicador 36 | `IE` |
| `gi.vr_peso_tipo_indicador`, indicador 36 | `IE (PESO)` |
| `IE * IE (PESO)` | `IE * PESO` |
| `vie1.vr_faixa_fns`, indicador 39 | `IQ` |
| `gi.vr_peso_tipo_indicador`, indicador 39 | `IQ (PESO)` |
| `IQ * IQ (PESO)` | `IQ * PESO` |
| `vie1.vr_faixa_fns`, indicador 38 | `IP` |
| `gi.vr_peso_tipo_indicador`, indicador 38 | `IP (PESO)` |
| `IP * IP (PESO)` | `IP * PESO` |
| `vie.vr_faixa_fns` | `VALOR INDICADOR` |

### [07 — Suporte: IE](sql/07_suporte_V2_ie.sql)

| Coluna ou expressão | Label |
|---|---|
| `ise.qt_itens_entregues` | `QT. ITENS COM ENTREGUES` |
| `ise.qt_itens_contratados` | `QT. ITENS CONTRATADOS` |
| `ise.vr_calculo_indicador`, ou nulo se ambos os quantitativos forem zero | `VALOR INDICADOR` |
| `vie.vr_faixa_fns`, ou nulo se ambos os quantitativos forem zero | `VALOR INDICADOR AJUSTADO` |

### [09 — Suporte: FNS](sql/09_suporte_V1_fns.sql)

| Coluna ou expressão | Label |
|---|---|
| `vie1.vr_faixa_fns`, indicador 37 | `IE` |
| `vie1.vr_faixa_fns`, indicador 40 | `IT` |
| `(IE + IT) / 2` | `FNS APLICADO` |

### [30 — Histórias sem data efetiva](sql/30_suporte_V1_historias_pronto_concluido_sem_data_efetiva_registrada.sql) e [31 — Histórias sem data de início](sql/31_suporte_V1_historias_pronto_concluido_sem_data_inicio_registrada.sql)

Retornam apenas as colunas comuns de solicitação.

### [32 — Histórias sem PF](sql/32_suporte_V1_historias_pronto_concluido_sem_pf_registrado.sql)

| Coluna | Label |
|---|---|
| `se.nu_tamanho_servico` | `CONTAGEM PF` |

### [33 — Solicitações não contabilizadas no IP](sql/33_solicitacoes_nao_contabilizadas_IP.sql)

| Coluna ou expressão | Label |
|---|---|
| `e.co_equipe` | `EQUIPE` |
| `c.co_contrato` | `CONTRATO` |
| `f.de_fatura` | `CICLO` |
| `COALESCE(s.co_solicitacao, se.nu_solicitacao::varchar)` | `HISTORIA/ITEM DE BACKLOG` |
| `s.de_tipo_solicitacao` | `TIPO SOLICITAÇÃO` |
| `motivo`: concatenação dos motivos calculados na CTE `det` | `MOTIVO` |
| `se.nu_tamanho_servico` | `VALOR CONTAGEM` |

### [34 — Dias de atendimento de defeitos](sql/34_quantidade_dias_atendimento_defeitos.sql)

| Coluna ou expressão | Label |
|---|---|
| `s.co_solicitacao` | `HISTORIA/ITEM DE BACKLOG` |
| `ha.de_situacao_solicitacao` | `SITUACAO` |
| `ha.dh_inicio_desenvolvimento` | `DT. INICIO` |
| `ha.dh_efetiva` | `DT. EFETIVA` |
| `ha.dh_apropriacao::date` | `DT. APROPRIACAO` |

### [35 — Backlog de desenvolvimento](sql/35_backlog_desenvolvimento.sql)

Além das colunas comuns de equipe/fatura e de solicitação:

| Coluna | Label |
|---|---|
| `cct.co_ciclo_trabalho` | `SPRINT` |
| `cct.dt_alvo_ciclo_trabalho` | `DT. ALVO SPRINT` |
| `e.dt_considerar_fns` | `DT. CONSIDERAR FNS` |
| `se.nu_tamanho_servico` | `CONTAGEM PF` |

### [36 — Solicitações de suporte](sql/36_solicitacoes_suporte.sql)

Além das colunas comuns de solicitação:

| Coluna | Label |
|---|---|
| `f.de_fatura` | `FATURA` |
| `e.dt_considerar_fns` | `DT. CONSIDERAR FNS` |
| `f.dt_final_fatura` | `DT. INICIO FATURA` |
| `f.dt_final_fatura` | `DT. FINAL FATURA` |

O script 36 atribui os dois labels de data da fatura à mesma coluna `f.dt_final_fatura`; o mapeamento reproduz o SQL existente.
