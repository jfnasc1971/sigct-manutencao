-- DDL PostgreSQL 18: gct.gctfn020_ippv2
-- FIX: Cast explicito pe.nu_entrega::varchar = a.nu_entrega (1x)
-- FIX: Convertida diferenca de timestamps para horas numeric via extract(epoch) (1x)
-- AVISO LEGADO/CATALOGO: Casts de nu_entrega e interval corrigidos, mas referencia coluna removida i.nu_tipo_faixa_fns em gcttb112_tipo_indicador.

CREATE OR REPLACE FUNCTION gct.gctfn020_ippv2(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_ic_registrar_valor character)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
	declare
		indicador numeric;
		horas_previstas numeric;
		horas_executadas numeric;
		--retorno REFCURSOR;
		_vr_fator_faixa numeric;
		de_processamento character varying(500);
		ic_ja_aplicado character;
		p_nu_contrato numeric;
		p_nu_tipo_grupo numeric;
		contratos 		RECORD;
		p_nu_tipo_indicador numeric;
		begin

			FOR contratos IN
				select distinct gc.nu_contrato,gi.nu_tipo_grupo,ti.nu_tipo_indicador
				from  gct.gcttb033_grupo_contrato gc 
				inner join gct.gcttb115_grupo_indicador gi on (gi.nu_contrato = gc.nu_contrato and gi.nu_tipo_grupo = gc.nu_tipo_grupo)
				inner join gct.gcttb112_tipo_indicador ti on (ti.nu_tipo_indicador = gi.nu_tipo_indicador)
				where ti.nu_tipo_indicador = 4
				order by gc.nu_contrato
			LOOP
				p_nu_tipo_grupo = contratos.nu_tipo_grupo;
				p_nu_contrato = contratos.nu_contrato; 
				p_nu_tipo_indicador =  contratos.nu_tipo_indicador;
				
				RAISE NOTICE 'RECUPERANDO IPP GRUPO % Contrato:(%) Data Inicio(%) Data Fim(%)',p_nu_tipo_grupo,p_nu_contrato,p_dt_inicio_fatura,p_dt_fim_fatura;
				/** Contador horas pevissta ipp **/
				select sum((a.dh_prevista_entrega - a.dh_prevista_inicio_atendimento))*24 into horas_previstas
				from gct.gcttb124_amostra_termo_indicador t
				inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = t.nu_ordem_servico) 
				inner join gct.gcttb119_amostra_entrega_indicador a on (os.nu_ordem_servico = a.nu_ordem_servico)
				inner join gct.gcttb102_fatura f on (f.nu_fatura = t.nu_fatura_gerada) 
				inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
				inner join gct.gcttb010_contrato c on (c.nu_contrato = s.nu_contrato)
				inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
				inner join gct.gcttb103_faturamento fat on (fat.nu_faturamento = fam.nu_faturamento and fat.nu_faturamento = c.nu_faturamento)			
				where os.nu_contrato = p_nu_contrato and t.nu_tipo_termo in(2,9) and t.nu_situacao_termo in (1,5)
				and (f.dt_inicio_fatura >= p_dt_inicio_fatura and f.dt_final_fatura <= p_dt_fim_fatura)
				and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
				and s.nu_tipo_grupo = p_nu_tipo_grupo;
				

				/** Contador de horas executadas ipp **/
				select (extract(epoch from sum(a.dh_efetiva_entrega - a.dh_prevista_inicio_atendimento)) / 3600.0)::numeric - 
					case when (sum(ts_final_pendencia::date - ts_inicio_pendencia::date)*24) is null 
					then 0 
					else 
					(sum(ts_final_pendencia::date - ts_inicio_pendencia::date)*24) 
					end into horas_executadas
				from gct.gcttb124_amostra_termo_indicador t 
				inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = t.nu_ordem_servico) 
				inner join gct.gcttb119_amostra_entrega_indicador a on (os.nu_ordem_servico = a.nu_ordem_servico)
				inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
				inner join gct.gcttb102_fatura f on (f.nu_fatura = t.nu_fatura_gerada)
				inner join gct.gcttb010_contrato c on (c.nu_contrato = s.nu_contrato)
				inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
				inner join gct.gcttb103_faturamento fat on (fat.nu_faturamento = fam.nu_faturamento and fat.nu_faturamento = c.nu_faturamento)			
				left join gct.gcttb058_pendencia_entrega pe on(pe.nu_entrega::varchar = a.nu_entrega and ic_pendencia_procede = 'S')		 
				where os.nu_contrato = p_nu_contrato and t.nu_tipo_termo in(2,9) and t.nu_situacao_termo in (1,5)
				and (f.dt_inicio_fatura >= p_dt_inicio_fatura and f.dt_final_fatura <= p_dt_fim_fatura)
				and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
				and s.nu_tipo_grupo = p_nu_tipo_grupo;
			
			
			if(horas_executadas <= 0 ) then
			  indicador=1;
			else
			   indicador = horas_previstas / horas_executadas;
			end if;

			
			select vr_fator_faixa into _vr_fator_faixa from gct.gcttb112_tipo_indicador i
			inner join gct.gcttb057_valor_faixa vf on (i.nu_tipo_faixa_fns = vf.nu_tipo_faixa)
			where nu_tipo_indicador = 4
			and (indicador >= qt_inicio_faixa and indicador <= qt_final_faixa);

			if(indicador is null) then 
				indicador = 0; 
			end if;
			
			if(horas_previstas is null) then 
				horas_previstas = 0 ;
			end if;
			
			if(horas_executadas is null) then 
				horas_executadas = 0 ;
			end if;
			
			if(_vr_fator_faixa is null) then 
			_vr_fator_faixa = 0 ;
			end if;
			
			
			select 'Horas previstas('||horas_previstas||') Horas executadas('||horas_executadas||') Indicador('||indicador||') Valor Faixa('||_vr_fator_faixa||')' into de_processamento;
			RAISE NOTICE '%',de_processamento;

			
			--OPEN retorno FOR SELECT p_nu_contrato as nu_contrato, p_nu_tipo_grupo as nu_tipo_grupo,
			--		p_dt_inicio_fatura as dt_inicio,p_dt_fim_fatura as dt_fim,indicador as vr_indicador,_vr_fator_faixa;
			if(p_ic_registrar_valor = 'S') then
				select 'S' into ic_ja_aplicado from gct.gcttb113_valor_indicador where
				nu_tipo_grupo = p_nu_tipo_grupo and nu_contrato = p_nu_contrato
				and dh_geracao_indicador = p_dt_fim_fatura
				and nu_tipo_indicador = 4;
				RAISE NOTICE 'vai aplicar (%)',p_ic_registrar_valor;
				if(ic_ja_aplicado is null) then
					insert into gct.gcttb113_valor_indicador
					values(4,p_nu_tipo_grupo,p_nu_contrato,p_dt_fim_fatura,p_dt_inicio_fatura,p_dt_fim_fatura,indicador,
					_vr_fator_faixa,'N',horas_previstas,horas_executadas,'Horas Previstas','Horas Executadas',de_processamento);		
				end if;
			end if;	
			END LOOP;		
			--RETURN (retorno);
		end;
	  $function$;
