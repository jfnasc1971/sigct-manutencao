-- Function: gct.gctfn052_iqp_2(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_nu_tipo_grupo numeric, p_nu_contrato numeric, p_tipo_indicador numeric, p_funcao_agrupador numeric)
-- ERROR: operator does not exist: numeric = character varying
-- HINT: No operator matches the given name and argument types. You might need to add explicit type casts.

CREATE OR REPLACE FUNCTION gct.gctfn052_iqp_2(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_nu_tipo_grupo numeric, p_nu_contrato numeric, p_tipo_indicador numeric, p_funcao_agrupador numeric)
 RETURNS TABLE(nu_entrega numeric, pc_entrega numeric, qt_ordem_servico numeric, vr_fator_faixa numeric)
 LANGUAGE plpgsql
AS $function$
begin
	/** Contador de Rejeitadas iqp G1**/
	--select sum(os.qt_ordem_servico * vf.vr_fator_faixa * (a.pc_entrega / 100)) into qt_ponto_funcao
	return query select a.nu_entrega, a.pc_entrega, os.qt_ordem_servico, vf.vr_fator_faixa
	from gct.gcttb119_amostra_entrega_indicador a
	inner join gct.gcttb025_etapa_contratacao ec on (ec.nu_ordem_servico = a.nu_ordem_servico and ec.nu_etapa_contratacao = a.nu_etapa_contratacao)
	inner join gct.gcttb124_amostra_termo_indicador t on (t.nu_entrega = a.nu_entrega)
	inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = a.nu_ordem_servico) 
	inner join gct.gcttb034_etapa_contrato ecc on (ecc.nu_tipo_etapa = ec.nu_tipo_etapa and ecc.nu_contrato = os.nu_contrato)
	inner join gct.gcttb057_valor_faixa vf on (vf.nu_tipo_faixa = ecc.nu_tipo_faixa_faf)
	inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
	inner join gct.gcttb102_fatura f on (f.nu_fatura = t.nu_fatura_gerada)
	inner join gct.gcttb010_contrato c on (c.nu_contrato = s.nu_contrato)
	inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
	inner join gct.gcttb103_faturamento fat on (fat.nu_faturamento = fam.nu_faturamento and fat.nu_faturamento = c.nu_faturamento)
	where os.nu_contrato = p_nu_contrato
	and os.nu_tipo_forma not in (131, 117)
	and (f.dt_inicio_fatura >= p_dt_inicio_fatura and f.dt_final_fatura <= p_dt_fim_fatura)
	and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
	and s.nu_tipo_grupo = p_nu_tipo_grupo
	and t.nu_tipo_termo in (SELECT nu_tipo_termo
					  FROM gct.gcttb128_tipo_termo_indicador
					WHERE  nu_tipo_indicador = p_tipo_indicador 
					AND nu_funcao_agrupador = p_funcao_agrupador
				     )
	and t.nu_situacao_termo in (SELECT nu_situacao_termo
					  FROM gct.gcttb127_situacao_termo_indicador
					WHERE  nu_tipo_indicador = p_tipo_indicador 
					AND nu_funcao_agrupador = p_funcao_agrupador
				     );
end
$function$;
