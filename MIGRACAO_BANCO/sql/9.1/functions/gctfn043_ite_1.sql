-- Function: gct.gctfn043_ite_1(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_nu_tipo_grupo numeric, p_nu_contrato numeric, p_tipo_indicador numeric, p_funcao_agrupador numeric)
-- ERROR: function gct.gctfn057_calcula_pendencia(character varying) does not exist
-- HINT: No function matches the given name and argument types. You might need to add explicit type casts.

CREATE OR REPLACE FUNCTION gct.gctfn043_ite_1(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_nu_tipo_grupo numeric, p_nu_contrato numeric, p_tipo_indicador numeric, p_funcao_agrupador numeric)
 RETURNS SETOF gct.gcttb119_amostra_entrega_indicador
 LANGUAGE plpgsql
AS $function$
begin
	/** Contador de efetivadas com atraso ITE**/
	return query 
		select distinct a.*
		from gct.gcttb119_amostra_entrega_indicador a
		inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = a.nu_ordem_servico) 
		inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
		inner join gct.gcttb010_contrato c on (c.nu_contrato = s.nu_contrato)
		inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
		inner join gct.gcttb103_faturamento f on (f.nu_faturamento = fam.nu_faturamento and f.nu_faturamento = c.nu_faturamento)
		inner join gct.gcttb034_etapa_contrato ec on (c.nu_contrato = ec.nu_contrato and ec.nu_tipo_etapa = a.nu_etapa_contratacao)
		inner join gct.gcttb057_valor_faixa vf on (ec.nu_tipo_faixa_faf = vf.nu_tipo_faixa)
		where os.nu_contrato = p_nu_contrato
		and os.nu_tipo_forma not in (131, 117)
		and s.nu_tipo_grupo = p_nu_tipo_grupo
		and (a.dh_efetiva_entrega >= p_dt_inicio_fatura and a.dh_efetiva_entrega <= p_dt_fim_fatura)
		and (a.dh_efetiva_entrega > (a.dh_prevista_entrega::date + (select gct.gctfn057_calcula_pendencia(a.nu_entrega))::int))
		and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
		and a.nu_situacao_entrega in (SELECT nu_situacao_entrega
						  FROM gct.gcttb122_situacao_entrega_indicador
						WHERE  nu_tipo_indicador = p_tipo_indicador 
						AND nu_funcao_agrupador = p_funcao_agrupador
					     )
		and a.nu_sistema_intgo = 0
	UNION ALL
		select distinct a.* 
		from gct.gcttb119_amostra_entrega_indicador a
		inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = a.nu_tipo_servico and s.nu_contrato = a.nu_contrato)
		inner join gct.gcttb102_fatura f on f.nu_fatura = a.nu_fatura_impactada
		where a.nu_contrato = p_nu_contrato
		and s.nu_tipo_grupo = p_nu_tipo_grupo
		and (a.dh_efetiva_entrega >= p_dt_inicio_fatura and a.dh_efetiva_entrega <= p_dt_fim_fatura)
		and (a.dh_efetiva_entrega > (a.dh_prevista_entrega::date + coalesce(a.qt_dias_pendencia,0)::int))
		and (f.dt_inicio_fatura >= p_dt_inicio_fatura and f.dt_final_fatura <= p_dt_fim_fatura)
		and a.nu_situacao_entrega in (SELECT nu_situacao_entrega
						  FROM gct.gcttb122_situacao_entrega_indicador
						WHERE  nu_tipo_indicador = p_tipo_indicador 
						AND nu_funcao_agrupador = p_funcao_agrupador
					     )
		and a.nu_sistema_intgo = 1;
end
$function$;
