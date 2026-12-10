-- DDL PostgreSQL 18: gct.gctfn026_fra_contrato
-- FIX: Cast explicito pe.nu_entrega::varchar = a.nu_entrega (1x)
-- FIX: Convertida diferenca de timestamps para dias inteiros (::date - ::date) (2x)
-- AVISO LEGADO/CATALOGO: Casts de nu_entrega e interval corrigidos, mas referencia coluna removida i.nu_tipo_faixa_fns em gcttb112_tipo_indicador.

CREATE OR REPLACE FUNCTION gct.gctfn026_fra_contrato(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_ic_registrar_valor character, p_nu_contrato numeric)
 RETURNS refcursor
 LANGUAGE plpgsql
AS $function$
	declare
		indicador numeric;
		diasComAtraso numeric;
		qtEntregas numeric;
		atrasoMedio numeric;
		retorno REFCURSOR;
		_vr_fator_faixa numeric;
		de_processamento character varying(500);
		ic_ja_aplicado character;
		_nu_tipo_indicador numeric;
		--p_nu_contrato numeric;
		p_nu_tipo_grupo numeric;
		contratos 		RECORD;
		faixas 		RECORD;
		p_nu_tipo_indicador numeric;
		sobra numeric ;
		valorDecomposto numeric;
		finalFaixaAnterior numeric;
		begin
			FOR contratos IN
				select distinct gc.nu_contrato,gi.nu_tipo_grupo,ti.nu_tipo_indicador
				from  gct.gcttb033_grupo_contrato gc 
				inner join gct.gcttb115_grupo_indicador gi on (gi.nu_contrato = gc.nu_contrato and gi.nu_tipo_grupo = gc.nu_tipo_grupo)
				inner join gct.gcttb112_tipo_indicador ti on (ti.nu_tipo_indicador = gi.nu_tipo_indicador)
				where ti.nu_tipo_indicador = 9
				and gc.nu_contrato = p_nu_contrato
				order by gc.nu_contrato
			LOOP
			p_nu_tipo_grupo = contratos.nu_tipo_grupo;
			--p_nu_contrato = contratos.nu_contrato; 
			p_nu_tipo_indicador =  contratos.nu_tipo_indicador;

			
			RAISE NOTICE 'RECUPERANDO FRA Contrato:(%) Data Inicio(%) Data Fim(%)',p_nu_contrato,p_dt_inicio_fatura,p_dt_fim_fatura;

			_nu_tipo_indicador=9;
			
			
			select COALESCE (sum((a.dh_efetiva_entrega::date - a.dh_prevista_entrega::date) - COALESCE(qt_pendencia,0)),0) into diasComAtraso from gct.gcttb119_amostra_entrega_indicador a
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
			group by nu_entrega)	pe  on (pe.nu_entrega::varchar = a.nu_entrega)
			where os.nu_contrato = p_nu_contrato
			and s.nu_tipo_grupo = p_nu_tipo_grupo
			and (a.dh_efetiva_entrega >= p_dt_inicio_fatura and a.dh_efetiva_entrega <= p_dt_fim_fatura)
			and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)			
			and a.nu_situacao_entrega = 9
			and (a.dh_efetiva_entrega::date - a.dh_prevista_entrega::date) - COALESCE(qt_pendencia,0)>0;

			
			select COALESCE(count(a.*),0) into qtEntregas from gct.gcttb119_amostra_entrega_indicador a
			inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = a.nu_ordem_servico) 
			inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
			inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
			where os.nu_contrato = p_nu_contrato
			and s.nu_tipo_grupo = p_nu_tipo_grupo
			and (a.dh_efetiva_entrega >= p_dt_inicio_fatura and a.dh_efetiva_entrega <= p_dt_fim_fatura)
			and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)			
			and a.nu_situacao_entrega = 9;
		
		valorDecomposto = 0;
		finalFaixaAnterior = 0;
		
		if (qtEntregas = 0) then  --Evitar divisão por ZERO
			atrasoMedio = 0;
		else
			atrasoMedio = diasComAtraso/qtEntregas;

		end if;

		FOR faixas IN 
			select vr_fator_faixa, qt_inicio_faixa , qt_final_faixa from gct.gcttb112_tipo_indicador i
			inner join gct.gcttb057_valor_faixa vf on (i.nu_tipo_faixa_fns = vf.nu_tipo_faixa)
			where nu_tipo_indicador = 9 --_nu_tipo_indicador 
			order by qt_inicio_faixa
			--and (diasComAtraso >= qt_inicio_faixa and diasComAtraso <= qt_final_faixa)
			--order by qt_inicio_faixa
			
		
		LOOP
			sobra = atrasoMedio - faixas.qt_final_faixa;
			if (atrasoMedio >= faixas.qt_final_faixa) then
				valorDecomposto = valorDecomposto + (faixas.qt_final_faixa - finalFaixaAnterior) * faixas.vr_fator_faixa;
			else
				if sobra < 0 then
					valorDecomposto = valorDecomposto + (atrasoMedio - finalFaixaAnterior) * faixas.vr_fator_faixa;
					exit;
				else
					valorDecomposto = valorDecomposto + sobra * faixas.vr_fator_faixa;
					exit;
				end if;
			end if;
			finalFaixaAnterior = faixas.qt_final_faixa;
		END LOOP;
		_vr_fator_faixa = valorDecomposto;

		if(_vr_fator_faixa is null ) then
			  _vr_fator_faixa=0;
		end if;	

		select 'Soma de dias com atraso('||diasComAtraso||') Qtd entregas validadas('||qtEntregas||')' into de_processamento;
		RAISE NOTICE 'Soma de dias com atraso % Qtd entregas validadas % valor faixa %',diasComAtraso,qtEntregas,_vr_fator_faixa;
		
		if(p_ic_registrar_valor = 'S') then
			select 'S' into ic_ja_aplicado from gct.gcttb113_valor_indicador where
			nu_tipo_grupo = p_nu_tipo_grupo and nu_contrato = p_nu_contrato
			and dh_geracao_indicador = p_dt_fim_fatura
			and nu_tipo_indicador = _nu_tipo_indicador;
			if(ic_ja_aplicado is null) then
				insert into gct.gcttb113_valor_indicador
				values(_nu_tipo_indicador,p_nu_tipo_grupo,p_nu_contrato,p_dt_fim_fatura,p_dt_inicio_fatura,p_dt_fim_fatura,atrasoMedio,_vr_fator_faixa,'N',diasComAtraso,qtEntregas,'Soma Dias Atraso Validadas','Qtd Entrega Validadas',de_processamento);		
			end if;
		end if;			

		END LOOP;		
		RETURN (retorno);
		end;
	  $function$;
