-- Function: gct.gctfn039_iae_1(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_nu_tipo_grupo numeric, p_nu_contrato numeric, p_tipo_indicador numeric, p_funcao_agrupador numeric)
-- ERROR: operator does not exist: numeric = character varying
-- HINT: No operator matches the given name and argument types. You might need to add explicit type casts.

CREATE OR REPLACE FUNCTION gct.gctfn039_iae_1(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_nu_tipo_grupo numeric, p_nu_contrato numeric, p_tipo_indicador numeric, p_funcao_agrupador numeric)
 RETURNS TABLE(contador bigint)
 LANGUAGE plpgsql
AS $function$
begin
	/** Contador de Aceitas iae G1**/
	return query
		SELECT COUNT(a.*) FROM
		( 
			SELECT COUNT(b.*) FROM(
				select distinct a.*
				from gct.gcttb119_amostra_entrega_indicador a
				inner join gct.gcttb124_amostra_termo_indicador t on (t.nu_entrega = a.nu_entrega)
				inner join gct.gcttb102_fatura f on (f.nu_fatura = t.nu_fatura_gerada)
				inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = t.nu_ordem_servico) 
				inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
				inner join gct.gcttb010_contrato c on (c.nu_contrato = s.nu_contrato)
				inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
				inner join gct.gcttb103_faturamento fat on (fat.nu_faturamento = fam.nu_faturamento and fat.nu_faturamento = c.nu_faturamento)
				where t.nu_tipo_termo in (SELECT nu_tipo_termo
								  FROM gct.gcttb128_tipo_termo_indicador
								WHERE  nu_tipo_indicador = p_tipo_indicador 
								AND nu_funcao_agrupador = p_funcao_agrupador
							     )
				and t.nu_situacao_termo in (SELECT nu_situacao_termo
								  FROM gct.gcttb127_situacao_termo_indicador
								WHERE  nu_tipo_indicador = p_tipo_indicador 
								AND nu_funcao_agrupador = p_funcao_agrupador
							     )
				and os.nu_contrato = p_nu_contrato
				and os.nu_tipo_forma not in (131, 117)
				and s.nu_tipo_grupo = p_nu_tipo_grupo
				and (f.dt_inicio_fatura >= p_dt_inicio_fatura and f.dt_final_fatura <= p_dt_fim_fatura)
				and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
				and a.nu_sistema_intgo = 0
			) AS b
			UNION ALL
			SELECT COUNT(c.*) FROM(
				select distinct a.*
				from gct.gcttb119_amostra_entrega_indicador a
				inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = a.nu_tipo_servico and s.nu_contrato = a.nu_contrato)
				inner join gct.gcttb102_fatura f on f.nu_fatura = a.nu_fatura_impactada
				where a.nu_contrato = p_nu_contrato
				and s.nu_tipo_grupo = p_nu_tipo_grupo
				and (a.dh_efetiva_entrega >= p_dt_inicio_fatura and a.dh_efetiva_entrega <= p_dt_fim_fatura)
				and (f.dt_inicio_fatura >= p_dt_inicio_fatura and f.dt_final_fatura <= p_dt_fim_fatura)
				and a.nu_situacao_entrega in (SELECT nu_situacao_entrega
								  FROM gct.gcttb122_situacao_entrega_indicador
								WHERE  nu_tipo_indicador = p_tipo_indicador 
								AND nu_funcao_agrupador = p_funcao_agrupador
							     )
				and a.nu_sistema_intgo = 1
			) AS c
		) AS a;

end
$function$;
