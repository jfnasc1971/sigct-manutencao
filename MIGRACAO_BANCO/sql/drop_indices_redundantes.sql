-- =============================================================================
-- Tratamento de Indices Duplicados Exatos e Sobrepostos por Prefixo (Schema gct)
-- Gerado com base em sql/crebas.sql e validado no catalogo de gctschema (PG 18)
--
-- NOTA: Utiliza DROP INDEX CONCURRENTLY (nao executa dentro de BEGIN/COMMIT)
--       para nao bloquear leituras/escritas caso seja aplicado em producao.
-- Rollback correspondente: sql/rollback_indices_redundantes.sql
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. INDICES DUPLICADOS EXATOS (14 indices - remocao segura)
--    11 duplicam exatamente a PK e 3 duplicam outro indice identico.
-- -----------------------------------------------------------------------------
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb010_01;   -- duplica PK (nu_contrato)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb037_1;    -- duplica PK (nu_matricula)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb057_1;    -- duplica PK (nu_tipo_faixa, qt_inicio_faixa, qt_final_faixa)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb076_1;    -- duplica PK (nu_acao_perfil)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb100_18;   -- duplica ix_gcttb100_15 (nu_tipo_termo)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb119_5;    -- duplica PK (nu_fatura_impactada, nu_entrega, nu_sistema_intgo)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb155_1;    -- duplica PK (nu_entidade_afetada)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb170_7;    -- duplica ix_gcttb170_6 (nu_tipo_termo, nu_situacao_termo, nu_equipe)
DROP INDEX CONCURRENTLY IF EXISTS gct.idx_gcttb175_2;   -- duplica UNIQUE idx_gcttb175_1 (nu_fatura_amostra, nu_equipe, coalesce(nu_ajuste, 0))
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb312_1;    -- duplica PK (nu_amostra)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb313_1;    -- duplica PK (nu_amostra)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb314_1;    -- duplica PK (nu_amostra)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb316_1;    -- duplica PK (nu_amostra)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb317_1;    -- duplica PK (nu_amostra)

-- -----------------------------------------------------------------------------
-- 2. INDICES MENORES SOBREPOSTOS POR PREFIXO (20 indices nao-PK/nao-UNIQUE)
--    Cada indice abaixo e prefixo esquerdo exato de um indice composto ou PK.
-- -----------------------------------------------------------------------------
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb004_1;               -- coberto por PK (nu_area_interna, nu_modulo, nu_sistema)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb067_1;               -- coberto por PK (nu_entrega, ts_solicitacao_alteracao)
DROP INDEX CONCURRENTLY IF EXISTS gct.idx_gcttb086_retorno_2;      -- coberto por idx_gcttb086_retorno_3 (nu_equipe, nu_tipo_servico, nu_solicitacao)
DROP INDEX CONCURRENTLY IF EXISTS gct.idx_gcttb086_2;              -- coberto por idx_gcttb086_3 (nu_equipe, nu_tipo_servico, nu_solicitacao)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb087_02;              -- coberto por ix_gcttb087_01 (nu_contrato, nu_situacao_equipe)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb100_19;              -- coberto por idx_gcttb100_01 (nu_situacao_termo, nu_fatura_paga, nu_contrato)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb101_2;               -- coberto por PK (nu_termo, nu_solicitacao, nu_tipo_quantidade)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb102_2;               -- coberto por idx_gcttb102_5 (nu_faturamento, co_sitio, dt_inicio_fatura, dt_final_fatura)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb111_01;              -- coberto por ix_gcttb111_02 e ix_gcttb111_03 (nu_ordem_servico, ...)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb119_1;               -- coberto por PK (nu_fatura_impactada, nu_entrega, nu_sistema_intgo)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb170_2;               -- coberto por ix_gcttb170_10 (nu_ajuste, nu_tipo_termo, nu_situacao_termo, nu_equipe)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb170_4;               -- coberto por ix_gcttb170_8 (nu_fatura_paga, nu_tipo_termo, ...)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb178_3;               -- coberto por ix_gcttb178_4 (nu_ajuste, nu_solicitacao, (dh_efetiva)::date) [sem WHERE]
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb186_2;               -- coberto por ix_gcttb186_4 (nu_termo_equipe_original, nu_equipe)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_amostra_externa_1;        -- coberto por PK (co_amostra_externa, nu_entidade_origem, dt_final_fatura)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_amostra_entrega_extna_1;  -- coberto por PK (co_amostra_externa, dt_final_fatura)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_amsta_extna_prlnr_1;      -- coberto por PK (co_amostra_externa_prlnr, nu_entidade_origem_prlnr, ts_registro_amostra_prlnr)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb216_1;               -- coberto por PK (co_rtc, ts_modificacao)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb217_1;               -- coberto por PK (co_rtc, ts_inicio_pendencia, ts_final_pendencia)
DROP INDEX CONCURRENTLY IF EXISTS gct.ix_gcttb218_1;               -- coberto por ix_gcttb218_3 (nu_contrato, nu_area_interna)

-- -----------------------------------------------------------------------------
-- 3. PARES NAO REMOVIDOS (O PREFIXO E A PROPRIA PK - MANTIDOS POR SEGURANCA)
--    - gcttb026_entrega: PK (nu_entrega) vs ix_gcttb026_2 (nu_entrega, nu_ordem_servico, nu_situacao_entrega)
--    - gcttb102_fatura:  PK (nu_fatura)  vs ix_gcttb102_4 (nu_fatura, dt_final_fatura, dt_inicio_fatura)
--    - gcttb177_amostra_solicitacao_equipe: PK (nu_amostra) vs UNIQUE idx_gcttb177_1 (nu_amostra, nu_fatura_amostra, ...)
-- -----------------------------------------------------------------------------
