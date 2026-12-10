-- Function: gct.gctfn007_captura_amostra_indicador(p_dt_inicio_fatura date, p_dt_fim_fatura date)
-- ERROR: operator does not exist: character varying = numeric
-- HINT: No operator matches the given name and argument types. You might need to add explicit type casts.

CREATE OR REPLACE FUNCTION gct.gctfn007_captura_amostra_indicador(p_dt_inicio_fatura date, p_dt_fim_fatura date)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
	declare
		de_retorno character varying(550);
		rows_affected numeric;
		--retorno REFCURSOR;
		begin    
--- Amostra Entrega
		
				insert into gct.gcttb119_amostra_entrega_indicador
				select distinct f.nu_fatura,
				e.nu_entrega,
				e.nu_etapa_contratacao,
				e.nu_ordem_servico,
				e.nu_mtrca_cdsto_entrega,
				e.nu_situacao_entrega,
				e.nu_solicitacao,
				e.dh_acionamento,
				e.dh_prevista_inicio_atendimento,
				e.dh_efetiva_inicio_atendimento,
				e.dh_prevista_entrega,
				e.dh_efetiva_entrega,
				e.ic_validado,
				e.ic_entregue,
				e.ic_recebido,
				e.pc_entrega,
				e.pc_executado,
				e.co_entrega,
				e.vr_previsto_entrega,
				e.de_entrega,
				e.dh_cdsto_entrega,
				e.dt_limite_validacao,
				e.qt_dia_atividade_caixa,
				e.nu_tipo_preco,
				e.nu_situacao_entrega_retornar,
				1,
				1,
				e.dh_acao_entrega,
				e.nu_sistema_intgo,
				e.co_entrega_externa,
				e.ic_vdp,
				os.qt_ordem_servico from gct.gcttb026_entrega e
				inner join gct.gcttb023_ordem_servico os on (e.nu_ordem_servico = os.nu_ordem_servico)
				inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
				inner join gct.gcttb010_contrato c on (c.nu_contrato = s.nu_contrato)
				inner join gct.gcttb001_area_interna ai on (ai.nu_area_interna = os.nu_area_contratante)
				inner join (select de_fatura,co_sitio,nu_fatura,dt_inicio_fatura,dt_final_fatura,nu_faturamento from gct.gcttb102_fatura where 
					   dt_inicio_fatura >=p_dt_inicio_fatura and dt_final_fatura <=  p_dt_fim_fatura
				) 
				f on (ai.co_sitio = f.co_sitio)
				inner join gct.gcttb103_faturamento fat on (fat.nu_faturamento = f.nu_faturamento and fat.nu_faturamento = c.nu_faturamento)			
				where os.nu_contrato in (select distinct nu_contrato from gct.gcttb115_grupo_indicador)
				and(
				
				   (e.dh_prevista_entrega >= p_dt_inicio_fatura and e.dh_prevista_entrega <= p_dt_fim_fatura)
				    or 
				    (e.dh_efetiva_entrega >= p_dt_inicio_fatura and e.dh_efetiva_entrega <= p_dt_fim_fatura)
				)
				or e.nu_ordem_servico in (select nu_ordem_servico from gct.gcttb100_termo t
					inner join gct.gcttb102_fatura _fa on (_fa.nu_fatura = t.nu_fatura_gerada)
					where _fa.dt_inicio_fatura >=p_dt_inicio_fatura and _fa.dt_inicio_fatura <= p_dt_fim_fatura
					and nu_tipo_termo = 2 and nu_situacao_termo = 1
				)
				and not exists(select 1 from gct.gcttb119_amostra_entrega_indicador where nu_fatura_impactada = f.nu_fatura and nu_entrega = e.nu_entrega);
--- Amostra Termo
				insert into gct.gcttb124_amostra_termo_indicador
				select distinct f.nu_fatura,
				t.nu_termo,
				t.nu_entrega,
				t.nu_avaliacao_entrega,
				t.nu_ordem_servico,
				t.co_sitio,
				t.nu_contrato,
				t.nu_motivo_termo,
				t.nu_tipo_termo,
				t.nu_area_pagamento,
				t.nu_mtrca_responsavel_area,
				t.nu_matricula_avalia_entrega,
				t.co_termo,
				t.nu_situacao_termo,
				t.dh_emissao_termo,
				t.dh_validacao_termo,
				t.dt_limite_ajuste_termo,
				t.vr_financeiro_termo,
				t.qt_solicitacao,
				t.qt_entrega,
				t.dh_acionamento,
				t.dh_efetiva_inicio_atendimento,
				t.dh_prevista_entrega,
				t.dh_efetiva_entrega,
				t.vr_previsto_entrega,
				t.pc_entrega,
				t.qt_erro_aplicacao,
				t.ic_teste_aplicacao,
				t.dh_avaliacao_entrega,
				t.qt_erro_artefato,
				t.qt_dia_pendente_caixa,
				t.de_avaliacao_entrega,
				t.ic_entrega_validado,
				t.qt_indice_ponto_defeito,
				t.nu_faixa_faf_servico,
				t.vr_faixa_faf_servico,
				t.nu_faixa_fra_forma,
				t.vr_faixa_fra_forma,
				t.nu_faixa_fre_forma,
				t.vr_faixa_fre_forma,
				t.nu_faixa_faf_forma,
				t.vr_faixa_faf_forma,
				t.nu_faixa_faq_forma,
				t.vr_faixa_faq_forma,
				t.nu_faixa_faf_etapa,
				t.vr_faixa_faf_etapa,
				t.nu_faixa_faq_etapa,
				t.vr_faixa_faq_etapa,
				t.nu_faixa_faf_produtividade,
				t.vr_faixa_faf_produtividade,
				t.nu_tipo_preco,
				t.vr_preco_forma,
				t.vr_desconto_atraso,
				t.vr_desconto_erro,
				t.vr_liquido_entrega,
				t.vr_pago_entrega,
				t.vr_retido_termo_aceite,
				t.nu_fatura_gerada,
				t.nu_fatura_paga,
				t.nu_modulo,
				t.nu_sistema,
				t.nu_demanda,
				t.no_faixa_fra_forma,
				t.no_faixa_fre_forma,
				t.no_faixa_faf_forma,
				t.no_faixa_faq_forma,
				t.no_faixa_faf_etapa,
				t.no_faixa_faq_etapa,
				t.no_faixa_faf_produtividade,
				t.dh_avalicao_os,
				t.nu_matricula_avalia_os,
				t.de_avaliacao_os,
				t.ic_houve_transferencia_cnhco,
				t.qt_dias_atraso_transferencia,
				t.dt_limite_transferencia,
				t.dt_transferencia_conhecimento,
				t.vr_liquido_os,
				t.vr_previsto_os,
				t.nu_avaliacao_os,
				t.ic_culpa_exclusiva_contratada,
				t.de_cancelamento_suspensao,
				t.dh_cancelamento_suspensao,
				t.nu_matricula_cancelar_suspende,
				t.no_faixa_faf_servico,
				t.pc_executado,
				t.vr_pago_canecelamento_suspensao,
				t.vr_pago_termo_recebimento,
				t.vr_indicador_iae,
				t.vr_indicador_ite,
				t.vr_indicador_iee,
				t.vr_indicador_ipp,
				t.vr_indicador_iqp,
				t.vr_faixa_fns_iae,
				t.vr_faixa_fns_ite,
				t.vr_faixa_fns_iee,
				t.vr_faixa_fns_ipp,
				t.vr_faixa_fns_iqp,
				t.nu_tipo_grupo,
				t.vr_financeiro_termo_original,
				t.nu_faixa_faf_categoria_forma,
				t.nu_faixa_faf_tipo_forma_contrato,
				t.nu_faixa_faq_categoria_forma,
				t.nu_faixa_faq_tipo_forma_contrato,
				t.no_faixa_faf_categoria_forma,
				t.no_faixa_faf_tipo_forma_contrato,
				t.no_faixa_faq_categoria_forma,
				t.no_faixa_faq_tipo_forma_contrato,
				t.vr_faixa_faf_categoria_forma,
				t.vr_faixa_faf_tipo_forma,
				t.vr_faixa_faq_categoria_forma,
				t.vr_faixa_faq_tipo_forma,
				t.nu_unidade_custo,
				t.nu_termo_ajustado,
				t.de_motivo_ajuste,
				t.vr_retido_termo_aceite_original,
				t.nu_condicao_vdp,
				t.qt_calculo_vdp,
				t.nu_tipo_situacao_entrega_vdp,
				t.nu_tipo_situacao_ordem_servico_vdp 
				from gct.gcttb100_termo t 
				inner join gct.gcttb102_fatura f on (f.nu_fatura = t.nu_fatura_gerada)
				where f.dt_inicio_fatura >=p_dt_inicio_fatura and f.dt_inicio_fatura <= p_dt_fim_fatura
				and nu_tipo_termo in (1,2,4) and nu_situacao_termo = 1
				and t.nu_contrato in (select distinct nu_contrato from gct.gcttb115_grupo_indicador)
				and not exists(
					select 1 from gct.gcttb124_amostra_termo_indicador a where a.nu_fatura_impactada = f.nu_fatura and a.nu_termo = t.nu_termo
				);
				
				--GET DIAGNOSTICS rows_affected = ROW_COUNT;
				--de_retorno = rows_affected || ' Entregas registrada na tabela de amostra Indicador';
				--OPEN retorno FOR SELECT de_retorno as de_processamento;
				--return  (retorno);
				
end;
$function$;
