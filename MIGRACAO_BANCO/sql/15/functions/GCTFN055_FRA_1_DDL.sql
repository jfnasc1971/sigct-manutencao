-- DDL PostgreSQL 18: gct.gctfn055_fra_1
-- FIX: Cast explicito a.nu_entrega::numeric na chamada de gctfn057_calcula_pendencia (2x)
-- FIX: Convertida diferenca de timestamps para dias inteiros (::date - ::date) (2x)
-- FIX: Casts explicitos (::numeric e ::date) para compatibilizar com RETURNS TABLE

CREATE OR REPLACE FUNCTION gct.gctfn055_fra_1(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_nu_tipo_grupo numeric, p_nu_contrato numeric, p_tipo_indicador numeric, p_funcao_agrupador numeric)
 RETURNS TABLE(nu_entrega numeric, dh_prevista_entrega date, dh_efetiva_entrega date, qt_pendencia integer)
 LANGUAGE plpgsql
AS $function$
begin

	/**Dias com atraso **/
	return query 
		select a.nu_entrega::numeric, a.dh_prevista_entrega::date, a.dh_efetiva_entrega::date, (select gct.gctfn057_calcula_pendencia(a.nu_entrega::numeric))::int as qt_pendencia 
		from gct.gcttb119_amostra_entrega_indicador a
		inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = a.nu_ordem_servico) 
		inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
		inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
		where os.nu_contrato = p_nu_contrato
		and os.nu_tipo_forma not in (131, 117)
		and s.nu_tipo_grupo = p_nu_tipo_grupo
		and (a.dh_efetiva_entrega >= p_dt_inicio_fatura and a.dh_efetiva_entrega <= p_dt_fim_fatura)
		and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
		and a.nu_situacao_entrega in (SELECT si.nu_situacao_entrega
								  FROM gct.gcttb122_situacao_entrega_indicador si
								WHERE  si.nu_tipo_indicador = p_tipo_indicador 
								AND si.nu_funcao_agrupador = p_funcao_agrupador
							     )
		and ((a.dh_efetiva_entrega::date - a.dh_prevista_entrega::date) - (select gct.gctfn057_calcula_pendencia(a.nu_entrega::numeric))::int)>0
		and a.nu_sistema_intgo = 0
	UNION ALL
		select a.nu_entrega::numeric, a.dh_prevista_entrega::date, a.dh_efetiva_entrega::date, COALESCE(a.qt_dias_pendencia,0)::int as qt_pendencia 
		from gct.gcttb119_amostra_entrega_indicador a
		inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = a.nu_tipo_servico and s.nu_contrato = a.nu_contrato)
		inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
		where a.nu_contrato = p_nu_contrato
		and s.nu_tipo_grupo = p_nu_tipo_grupo
		and (a.dh_efetiva_entrega >= p_dt_inicio_fatura and a.dh_efetiva_entrega <= p_dt_fim_fatura)
		and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
		and a.nu_situacao_entrega in (SELECT si.nu_situacao_entrega
								  FROM gct.gcttb122_situacao_entrega_indicador si
								WHERE  si.nu_tipo_indicador = p_tipo_indicador 
								AND si.nu_funcao_agrupador = p_funcao_agrupador
							     )
		and ((a.dh_efetiva_entrega::date - a.dh_prevista_entrega::date) - COALESCE(a.qt_dias_pendencia,0))>0
		and a.nu_sistema_intgo = 1;
end
$function$;
