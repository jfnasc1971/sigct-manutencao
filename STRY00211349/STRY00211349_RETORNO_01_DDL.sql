--
-- INICIO
--

drop function if exists gct.gctfn189_processar_indicadores_previa(p_dt_referencia date, p_nu_matricula numeric, p_nu_contrato numeric, p_nu_equipe numeric);
drop function if exists gct.gctfn190_indcdr_eftvdde_suporte_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);
drop function if exists gct.gctfn191_indcdr_turnover_equipe_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);
drop function if exists gct.gctfn192_calcular_fator_nivel_servico_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);
drop function if exists gct.gctfn193_indcdr_efivdde_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);
drop function if exists gct.gctfn194_indcdr_prdtvdde_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);
drop function if exists gct.gctfn195_indcdr_reducao_defeitos_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);
drop function if exists gct.gctfn196_indicador_nota_codigo_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);
drop function if exists gct.gctfn197_indicador_qualidade_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);
drop function if exists gct.gctfn198_calcular_fator_nivel_servico_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);
drop function if exists gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_tipo_indicador numeric, p_vr_indicador numeric, p_ic_recupera_vr_faixa character);


--
-- FIM
--
