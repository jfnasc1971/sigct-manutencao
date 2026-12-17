begin;

-- =============================================================================
-- STRY00211349: SIGCT - Relatório de Prévia de Indicadores (Contrato Unificado)
-- Script de RETORNO (rollback) do STRY00211349_02_DDL.sql.
-- Remove índice, tabelas e sequences criados para a prévia de indicadores.
-- =============================================================================

DROP INDEX IF EXISTS gct.ix_gcttb330_1;
DROP INDEX IF EXISTS gct.ix_gcttb330_2;
DROP INDEX IF EXISTS gct.ix_gcttb331_1;
DROP INDEX IF EXISTS gct.ix_gcttb331_2;

DROP TABLE IF EXISTS gct.gcttb331_insumos_indcdr_eqpe_previa;
DROP TABLE IF EXISTS gct.gcttb330_valor_indcdr_eqpe_previa;

DROP SEQUENCE IF EXISTS gct.gctsq331_nu_insumo_indicador;
DROP SEQUENCE IF EXISTS gct.gctsq330_nu_valor_indicador;

commit;
