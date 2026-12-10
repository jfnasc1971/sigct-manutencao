-- =============================================================================
-- Rollback: Recriacao dos 34 Indices Removidos por sql/drop_indices_redundantes.sql
-- Definicoes exatas extraidas via pg_get_indexdef() do catalogo de gctschema.
--
-- NOTA: Utiliza CREATE INDEX CONCURRENTLY IF NOT EXISTS (PG 9.5+ / PG 18)
--       para nao bloquear leituras/escritas (nao executar dentro de BEGIN/COMMIT).
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. ROLLBACK DOS 14 INDICES DUPLICADOS EXATOS
-- -----------------------------------------------------------------------------
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb010_01 ON gct.gcttb010_contrato USING btree (nu_contrato);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb037_1 ON gct.gcttb037_empregado_caixa USING btree (nu_matricula);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb057_1 ON gct.gcttb057_valor_faixa USING btree (nu_tipo_faixa, qt_inicio_faixa, qt_final_faixa);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb076_1 ON gct.gcttb076_acao_perfil USING btree (nu_acao_perfil);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb100_18 ON gct.gcttb100_termo USING btree (nu_tipo_termo);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb119_5 ON gct.gcttb119_amostra_entrega_indicador USING btree (nu_fatura_impactada, nu_entrega, nu_sistema_intgo);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb155_1 ON gct.gcttb155_entidade_afetada USING btree (nu_entidade_afetada);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb170_7 ON gct.gcttb170_termo_equipe USING btree (nu_tipo_termo, nu_situacao_termo, nu_equipe);
CREATE UNIQUE INDEX CONCURRENTLY IF NOT EXISTS idx_gcttb175_2 ON gct.gcttb175_amostra_equipe USING btree (nu_fatura_amostra, nu_equipe, COALESCE(nu_ajuste, (0)::numeric));
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb312_1 ON gct.gcttb312_amostra_qtd_cntrtcao USING btree (nu_amostra);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb313_1 ON gct.gcttb313_amostra_frmnta_sprte USING btree (nu_amostra);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb314_1 ON gct.gcttb314_amostra_ctgra_srvco USING btree (nu_amostra);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb316_1 ON gct.gcttb316_amostra_grpo_frmnta_sprte USING btree (nu_amostra);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb317_1 ON gct.gcttb317_amostra_frmnta_sprte_eqpe USING btree (nu_amostra);

-- -----------------------------------------------------------------------------
-- 2. ROLLBACK DOS 20 INDICES SOBREPOSTOS POR PREFIXO
-- -----------------------------------------------------------------------------
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb004_1 ON gct.gcttb004_area_sistema USING btree (nu_area_interna);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb067_1 ON gct.gcttb067_solicita_altera_preco USING btree (nu_entrega);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_gcttb086_retorno_2 ON gct.gcttb086_retorno USING btree (nu_equipe);
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_gcttb086_2 ON gct.gcttb086_solicitacao_equipe USING btree (nu_equipe);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb087_02 ON gct.gcttb087_equipe USING btree (nu_contrato);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb100_19 ON gct.gcttb100_termo USING btree (nu_situacao_termo);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb101_2 ON gct.gcttb101_solicitacao_termo USING btree (nu_termo, nu_solicitacao);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb102_2 ON gct.gcttb102_fatura USING btree (nu_faturamento);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb111_01 ON gct.gcttb111_ajuste USING btree (nu_ordem_servico);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb119_1 ON gct.gcttb119_amostra_entrega_indicador USING btree (nu_fatura_impactada);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb170_2 ON gct.gcttb170_termo_equipe USING btree (nu_ajuste);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb170_4 ON gct.gcttb170_termo_equipe USING btree (nu_fatura_paga);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb178_3 ON gct.gcttb178_amostra_solicitacao USING btree (nu_ajuste);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb186_2 ON gct.gcttb186_termo_ajuste_equipe USING btree (nu_termo_equipe_original);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_amostra_externa_1 ON gct.gcttb203_amostra_externa USING btree (co_amostra_externa);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_amostra_entrega_extna_1 ON gct.gcttb209_amostra_entrega_extna USING btree (co_amostra_externa);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_amsta_extna_prlnr_1 ON gct.gcttb215_amsta_extna_prlnr USING btree (co_amostra_externa_prlnr);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb216_1 ON gct.gcttb216_rejeicao_rtc USING btree (co_rtc);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb217_1 ON gct.gcttb217_pendencia_rtc USING btree (co_rtc);
CREATE INDEX CONCURRENTLY IF NOT EXISTS ix_gcttb218_1 ON gct.gcttb218_carga_rtc USING btree (nu_contrato);
