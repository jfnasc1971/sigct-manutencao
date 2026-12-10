-- Function: gct.gctfn009_ite(p_nu_contrato numeric, p_nu_tipo_grupo numeric, p_dt_inicio_fatura date, p_dt_fim_fatura date, p_ic_registrar_valor character)
-- ERROR: operator does not exist: numeric = character varying
-- HINT: No operator matches the given name and argument types. You might need to add explicit type casts.

CREATE OR REPLACE FUNCTION gct.gctfn009_ite(p_nu_contrato numeric, p_nu_tipo_grupo numeric, p_dt_inicio_fatura date, p_dt_fim_fatura date, p_ic_registrar_valor character)
 RETURNS refcursor
 LANGUAGE plpgsql
AS $function$
	declare
		indicador numeric;
		efetivadasComAtraso numeric;
		efetivadas numeric;
		retorno REFCURSOR;
		_vr_fator_faixa numeric;
		de_processamento character varying(500);
		ic_ja_aplicado character;
		_nu_tipo_indicador numeric;
		begin
			
			RAISE NOTICE 'RECUPERANDO ITE GRUPO % Contrato:(%) Data Inicio(%) Data Fim(%)',p_nu_tipo_grupo,p_nu_contrato,p_dt_inicio_fatura,p_dt_fim_fatura;

			if(p_nu_tipo_grupo = 1) then
				_nu_tipo_indicador=2;
			else
				_nu_tipo_indicador = 7;
			end if;	
			
			/** Contador de efetivadas com atraso iae**/
			select count(a.*) into efetivadasComAtraso from gct.gcttb119_amostra_entrega_indicador a
			inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = a.nu_ordem_servico) 
			inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
			inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
			left join (
			select (case when sum(ts_final_pendencia::date - ts_inicio_pendencia::date) is null then 0
				else 
				    sum(ts_final_pendencia::date - ts_inicio_pendencia::date)
				end)::integer as qt_pendencia,nu_entrega
			from gct.gcttb058_pendencia_entrega 	
			where ic_pendencia_procede = 'S'
			group by nu_entrega)	pe  on (pe.nu_entrega = a.nu_entrega)
			where os.nu_contrato = p_nu_contrato
			and s.nu_tipo_grupo = p_nu_tipo_grupo
			and (a.dh_efetiva_entrega >= p_dt_inicio_fatura and a.dh_efetiva_entrega <= p_dt_fim_fatura)
			and (a.dh_efetiva_entrega > (a.dh_prevista_entrega::date + pe.qt_pendencia)
			    )
			and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
			and nu_situacao_entrega in (
				select nu_situacao_entrega from gct.gcttb122_situacao_entrega_indicador
				where nu_tipo_agrupador_indicador = 1 and nu_tipo_indicador = 2
			);

			/** Contador de efetivadas iae **/
			select count(a.*) into efetivadas from gct.gcttb119_amostra_entrega_indicador a
			inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = a.nu_ordem_servico) 
			inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
			inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
			where os.nu_contrato = p_nu_contrato
			and s.nu_tipo_grupo = p_nu_tipo_grupo
			and (a.dh_efetiva_entrega >= p_dt_inicio_fatura and a.dh_efetiva_entrega <= p_dt_fim_fatura)
			and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
			and nu_situacao_entrega in (
				select nu_situacao_entrega from gct.gcttb122_situacao_entrega_indicador
				where nu_tipo_agrupador_indicador = 2 and nu_tipo_indicador = 2
			);
		
		if(efetivadas <= 0 ) then
		  indicador=1;
		else
		   indicador = 1- (efetivadasComAtraso / efetivadas);
		end if;

		
		select vr_fator_faixa into _vr_fator_faixa from gct.gcttb112_tipo_indicador i
		inner join gct.gcttb057_valor_faixa vf on (i.nu_tipo_faixa_fns = vf.nu_tipo_faixa)
		where nu_tipo_indicador = _nu_tipo_indicador 
		and (indicador >= qt_inicio_faixa and indicador <= qt_final_faixa);

		select 'Efetivadas Com Atraso('||efetivadasComAtraso||') Efetivadas('||efetivadas||') Indicador('||indicador||') Valor Faixa('||_vr_fator_faixa||')' into de_processamento;
		RAISE NOTICE '%',de_processamento;
		
		OPEN retorno FOR SELECT p_nu_contrato as nu_contrato, p_nu_tipo_grupo as nu_tipo_grupo,
				p_dt_inicio_fatura as dt_inicio,p_dt_fim_fatura as dt_fim,indicador as vr_indicador,_vr_fator_faixa;

		if(p_ic_registrar_valor = 'S') then
			select 'S' into ic_ja_aplicado from gct.gcttb113_valor_indicador where
			nu_tipo_grupo = p_nu_tipo_grupo and nu_contrato = p_nu_contrato
			and dh_geracao_indicador = p_dt_fim_fatura
			and nu_tipo_indicador = _nu_tipo_indicador;
			if(ic_ja_aplicado is null) then
				insert into gct.gcttb113_valor_indicador
				values(_nu_tipo_indicador,p_nu_tipo_grupo,p_nu_contrato,p_dt_fim_fatura,p_dt_inicio_fatura,p_dt_fim_fatura,0,_vr_fator_faixa,'N',efetivadasComAtraso,efetivadas,'Efetivadas Com Atraso','Efetivadas',de_processamento);		
			end if;
		end if;			
				
		RETURN (retorno);
		end;
	  $function$;
