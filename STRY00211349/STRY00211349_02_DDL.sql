begin;

-- =============================================================================
-- STRY00211349: SIGCT - Relatório de Prévia de Indicadores (Contrato Unificado)
-- DDL de criação das sequences, tabelas e índice de armazenamento da prévia.
-- Script de retorno correspondente: STRY00211349_RETORNO_02_DDL.sql
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Limpeza prévia (ordem dependente -> independente)
-- -----------------------------------------------------------------------------
DROP INDEX IF EXISTS gct.ix_gcttb330_1;
DROP INDEX IF EXISTS gct.ix_gcttb330_2;
DROP INDEX IF EXISTS gct.ix_gcttb331_1;
DROP INDEX IF EXISTS gct.ix_gcttb331_2;
DROP TABLE IF EXISTS gct.gcttb331_insumos_indcdr_eqpe_previa;
DROP TABLE IF EXISTS gct.gcttb330_valor_indcdr_eqpe_previa;
DROP SEQUENCE IF EXISTS gct.gctsq331_nu_insumo_indicador;
DROP SEQUENCE IF EXISTS gct.gctsq330_nu_valor_indicador;

-- -----------------------------------------------------------------------------
-- Sequences
-- -----------------------------------------------------------------------------
CREATE SEQUENCE gct.gctsq330_nu_valor_indicador
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE gct.gctsq330_nu_valor_indicador OWNER TO gct;
GRANT USAGE, SELECT ON SEQUENCE gct.gctsq330_nu_valor_indicador TO gct;
COMMENT ON SEQUENCE gct.gctsq330_nu_valor_indicador IS 'Sequence geradora da chave primária da tabela gcttb330_valor_indcdr_eqpe_previa.';

CREATE SEQUENCE gct.gctsq331_nu_insumo_indicador
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE gct.gctsq331_nu_insumo_indicador OWNER TO gct;
GRANT USAGE, SELECT ON SEQUENCE gct.gctsq331_nu_insumo_indicador TO gct;
COMMENT ON SEQUENCE gct.gctsq331_nu_insumo_indicador IS 'Sequence geradora da chave primária da tabela gcttb331_insumos_indcdr_eqpe_previa.';

-- -----------------------------------------------------------------------------
-- Tabela gct.gcttb330_valor_indcdr_eqpe_previa
-- Armazena os valores calculados na prévia dos indicadores por equipe/fatura.
-- -----------------------------------------------------------------------------
CREATE TABLE gct.gcttb330_valor_indcdr_eqpe_previa (
    nu_valor_indicador numeric(20,0) NOT NULL DEFAULT nextval('gct.gctsq330_nu_valor_indicador'::regclass),
    nu_fatura numeric,
    nu_equipe numeric,
    nu_tipo_grupo numeric(10,0),
    nu_contrato numeric(6,0),
    nu_tipo_indicador numeric(3,0),
    dh_geracao_indicador_equipe timestamp without time zone,
    vr_calculo_indicador numeric,
    dt_referencia date,
    vr_peso_tipo_indicador numeric,
    vr_faixa_fns numeric,
    nu_ajuste numeric(10,0),
    nu_fatura_ajuste numeric,
    ic_previa character(1),
    nu_fatura_previa numeric(10,0),
    dt_inicio_indicador date,
    dt_final_indicador date,
    CONSTRAINT pk_gcttb330 PRIMARY KEY (nu_valor_indicador)
);

ALTER TABLE gct.gcttb330_valor_indcdr_eqpe_previa OWNER TO gct;

COMMENT ON TABLE gct.gcttb330_valor_indcdr_eqpe_previa IS 'Tabela de prévia dos valores de indicadores apurados por equipe e fatura (STRY00211349).';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.nu_valor_indicador IS 'Identificador único do registro de valor de indicador na prévia (PK).';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.nu_fatura IS 'Identificador da fatura de referência.';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.nu_equipe IS 'Identificador da equipe avaliada.';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.nu_tipo_grupo IS 'Identificador do tipo de grupo da equipe (ex.: Desenvolvimento, Suporte).';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.nu_contrato IS 'Identificador do contrato da equipe.';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.nu_tipo_indicador IS 'Identificador do tipo de indicador (IE, IP, IQ, IT, FNS, etc.).';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.dh_geracao_indicador_equipe IS 'Data e hora da geração do cálculo na prévia.';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.vr_calculo_indicador IS 'Valor apurado para o indicador na prévia.';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.dt_referencia IS 'Data de referência utilizada no processamento da prévia.';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.vr_peso_tipo_indicador IS 'Peso do indicador na composição do FNS.';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.vr_faixa_fns IS 'Valor da faixa FNS correspondente ao resultado do indicador.';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.nu_ajuste IS 'Identificador do ajuste (quando aplicável; nulo na apuração regular).';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.nu_fatura_ajuste IS 'Identificador da fatura de ajuste (quando aplicável).';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.ic_previa IS 'Indicador de registro gerado em modo prévia (S/N).';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.nu_fatura_previa IS 'Identificador da fatura de prévia.';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.dt_inicio_indicador IS 'Data inicial do período considerado no cálculo do indicador.';
COMMENT ON COLUMN gct.gcttb330_valor_indcdr_eqpe_previa.dt_final_indicador IS 'Data final do período considerado no cálculo do indicador.';

-- -----------------------------------------------------------------------------
-- Tabela gct.gcttb331_insumos_indcdr_eqpe_previa
-- Armazena os insumos detalhados utilizados no cálculo da prévia dos indicadores.
-- -----------------------------------------------------------------------------
CREATE TABLE gct.gcttb331_insumos_indcdr_eqpe_previa (
    nu_insumo_indicador numeric DEFAULT nextval('gct.gctsq331_nu_insumo_indicador'::regclass) NOT NULL,
    nu_fatura numeric,
    nu_equipe numeric,
    nu_tipo_grupo numeric(10,0),
    nu_contrato numeric(6,0),
    nu_ajuste numeric,
    nu_tipo_indicador numeric,
    qt_itens_entregues numeric,
    qt_itens_contratados numeric,
    qt_itens_entregues_anterior numeric,
    qt_itens_contratados_anterior numeric,
    vr_soma_notas numeric,
    vr_soma_indicadores numeric,
    vr_soma_pesos_indicadores numeric,
    vr_media_indicador numeric,
    qt_indicadores numeric,
    nu_ciclo_trabalho numeric,
    qt_dias_trabalho numeric,
    qt_defeitos numeric,
    qt_dias_trabalho_defeito numeric,
    qt_dias_trabalho_pf numeric,
    qt_membros numeric,
    dt_inicio_indicador date,
    dt_final_indicador date,
    vr_produtividade_esperada numeric,
    nu_tamanho_sprints numeric,
    vr_faixa_fns numeric,
    qt_faixa_fns numeric,
    vr_media_ide numeric,
    vr_peso_ide numeric,
    vr_indicador_turnover numeric,
    vr_peso_turnover numeric,
    vr_calculo_indicador numeric,
    dh_geracao_indicador_equipe timestamp with time zone,
    CONSTRAINT pk_gcttb331 PRIMARY KEY (nu_insumo_indicador)
);

ALTER TABLE gct.gcttb331_insumos_indcdr_eqpe_previa OWNER TO gct;

COMMENT ON TABLE gct.gcttb331_insumos_indcdr_eqpe_previa IS 'Tabela de insumos detalhados utilizados no cálculo da prévia dos indicadores por equipe e fatura (STRY00211349).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.nu_insumo_indicador IS 'Identificador único do registro de insumo na prévia (PK).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.nu_fatura IS 'Identificador da fatura de referência.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.nu_equipe IS 'Identificador da equipe avaliada.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.nu_tipo_grupo IS 'Identificador do tipo de grupo da equipe.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.nu_contrato IS 'Identificador do contrato da equipe.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.nu_ajuste IS 'Identificador do ajuste (quando aplicável; nulo na apuração regular).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.nu_tipo_indicador IS 'Identificador do tipo de indicador associado ao insumo.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.qt_itens_entregues IS 'Quantidade de itens entregues no período (IE/IQRD).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.qt_itens_contratados IS 'Quantidade de itens contratados/abertos no período (IE/IQRD/IT).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.qt_itens_entregues_anterior IS 'Quantidade de defeitos corrigidos no período anterior (IQRD).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.qt_itens_contratados_anterior IS 'Quantidade de defeitos abertos no período anterior (IQRD).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.vr_soma_notas IS 'Soma das notas de código (IQNP).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.vr_soma_indicadores IS 'Soma ponderada de indicadores intermediários.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.vr_soma_pesos_indicadores IS 'Soma dos pesos dos indicadores.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.vr_media_indicador IS 'Média apurada do indicador.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.qt_indicadores IS 'Quantidade de indicadores/desligamentos contabilizados (IT).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.nu_ciclo_trabalho IS 'Identificador do ciclo de trabalho (quando aplicável).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.qt_dias_trabalho IS 'Quantidade total de dias de trabalho apurados (IP).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.qt_defeitos IS 'Quantidade de defeitos contabilizados no período (IP).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.qt_dias_trabalho_defeito IS 'Quantidade de dias de trabalho alocados a defeitos (IP).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.qt_dias_trabalho_pf IS 'Quantidade de dias de trabalho líquidos para Pontos de Função (IP).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.qt_membros IS 'Quantidade efetiva de membros da equipe no período (IP).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.dt_inicio_indicador IS 'Data inicial do período considerado para o insumo.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.dt_final_indicador IS 'Data final do período considerado para o insumo.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.vr_produtividade_esperada IS 'Produtividade esperada de referência (IP).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.nu_tamanho_sprints IS 'Total de Pontos de Função entregues nas sprints (IP).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.vr_faixa_fns IS 'Valor da faixa FNS associado ao insumo.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.qt_faixa_fns IS 'Quantidade/contagem auxiliar de faixa FNS.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.vr_media_ide IS 'Média do indicador IDE.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.vr_peso_ide IS 'Peso do indicador IDE.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.vr_indicador_turnover IS 'Valor do indicador de turnover (IT).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.vr_peso_turnover IS 'Peso do indicador de turnover (IT).';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.vr_calculo_indicador IS 'Valor calculado do indicador a partir dos insumos.';
COMMENT ON COLUMN gct.gcttb331_insumos_indcdr_eqpe_previa.dh_geracao_indicador_equipe IS 'Data e hora da geração do registro de insumo na prévia.';

-- -----------------------------------------------------------------------------
-- Índices
-- -----------------------------------------------------------------------------
CREATE INDEX ix_gcttb330_1 ON gct.gcttb330_valor_indcdr_eqpe_previa USING btree (nu_equipe, nu_fatura, nu_tipo_indicador, nu_tipo_grupo, nu_contrato);
CREATE INDEX ix_gcttb330_2 ON gct.gcttb330_valor_indcdr_eqpe_previa USING btree (nu_contrato, nu_fatura);
CREATE INDEX ix_gcttb331_1 ON gct.gcttb331_insumos_indcdr_eqpe_previa USING btree (nu_fatura, nu_equipe, nu_tipo_grupo, nu_contrato);
CREATE INDEX ix_gcttb331_2 ON gct.gcttb331_insumos_indcdr_eqpe_previa USING btree (nu_equipe, nu_fatura, nu_tipo_indicador, nu_ciclo_trabalho);

-- =============================================================================
-- FIM
-- =============================================================================

commit;
