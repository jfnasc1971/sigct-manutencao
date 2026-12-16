begin;

--
-- STRY00211349: SIGCT - Relatório de Indicadores contrato unificado  
--

--
-- INICIO
--

DROP TABLE IF EXISTS gct.gcttb330_valor_indcdr_eqpe_previa;
DROP TABLE IF EXISTS gct.gcttb331_insumos_indcdr_eqpe_previa;
DROP SEQUENCE IF EXISTS gct.gctsq330_nu_valor_indicador;
DROP SEQUENCE IF EXISTS gct.gctsq331_nu_insumo_indicador;

CREATE SEQUENCE gct.gctsq330_nu_valor_indicador
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE gct.gctsq330_nu_valor_indicador OWNER TO gct;
GRANT USAGE, SELECT ON SEQUENCE gct.gctsq330_nu_valor_indicador TO gct;

CREATE SEQUENCE gct.gctsq331_nu_insumo_indicador
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE gct.gctsq331_nu_insumo_indicador OWNER TO gct;
GRANT USAGE, SELECT ON SEQUENCE gct.gctsq331_nu_insumo_indicador TO gct;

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

CREATE INDEX ix_gcttb331_1 ON gct.gcttb331_insumos_indcdr_eqpe_previa USING btree (nu_fatura, nu_equipe, nu_tipo_grupo, nu_contrato);

--
-- FIM
--

commit;
