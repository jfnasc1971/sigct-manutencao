-- Function: gct.gctfn010_iee(p_nu_contrato numeric, p_nu_tipo_grupo numeric, p_dt_inicio_fatura date, p_dt_fim_fatura date, p_ic_registrar_valor character)
-- ERROR: column "nu_tipo_agrupador_indicador" does not exist

CREATE OR REPLACE FUNCTION gct.gctfn010_iee(p_nu_contrato numeric, p_nu_tipo_grupo numeric, p_dt_inicio_fatura date, p_dt_fim_fatura date, p_ic_registrar_valor character)
 RETURNS refcursor
 LANGUAGE plpgsql
AS $function$
	declare
		indicador numeric;
		previstasAceitas numeric;
		previstas numeric;
		retorno REFCURSOR;
		_vr_fator_faixa numeric;
		de_processamento character varying(500);
		ic_ja_aplicado character;
		_nu_tipo_indicador numeric;
		begin
			
			RAISE NOTICE 'RECUPERANDO IEE GRUPO % Contrato:(%) Data Inicio(%) Data Fim(%)',p_nu_tipo_grupo,p_nu_contrato,p_dt_inicio_fatura,p_dt_fim_fatura;
				
				if(p_nu_tipo_grupo = 1) then
					_nu_tipo_indicador=3;
				else
					_nu_tipo_indicador = 8;
				end if;	
				
				/** Contador de Previstas Aceitas com atraso iae **/
				select count(a.*) into previstasAceitas from gct.gcttb119_amostra_entrega_indicador a
				inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = a.nu_ordem_servico) 
				inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
				inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
				where os.nu_contrato = p_nu_contrato
				and s.nu_tipo_grupo = p_nu_tipo_grupo
				and (a.dh_prevista_entrega >= p_dt_inicio_fatura and a.dh_prevista_entrega <= p_dt_fim_fatura)
				and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
				and nu_situacao_entrega in (
					select nu_situacao_entrega from gct.gcttb122_situacao_entrega_indicador
					where nu_tipo_agrupador_indicador = 1 and nu_tipo_indicador = 3
				);

				/** Contador de Previstas iae G1**/
				select count(a.*) into previstas from gct.gcttb119_amostra_entrega_indicador a
				inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = a.nu_ordem_servico) 
				inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
				inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
				where os.nu_contrato = p_nu_contrato
				and s.nu_tipo_grupo = p_nu_tipo_grupo
				and (a.dh_prevista_entrega >= p_dt_inicio_fatura and a.dh_prevista_entrega <= p_dt_fim_fatura)
				and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
				and nu_situacao_entrega in (
					select nu_situacao_entrega from gct.gcttb122_situacao_entrega_indicador
					where nu_tipo_agrupador_indicador = 2 and nu_tipo_indicador = 3
				);
			
			if(previstas <= 0 ) then
			  indicador=1;
			else
			   indicador = (previstasAceitas / previstas);
			end if;

			select vr_fator_faixa into _vr_fator_faixa from gct.gcttb112_tipo_indicador i
			inner join gct.gcttb057_valor_faixa vf on (i.nu_tipo_faixa_fns = vf.nu_tipo_faixa)
			where nu_tipo_indicador = _nu_tipo_indicador 
			and (indicador >= qt_inicio_faixa and indicador <= qt_final_faixa);
			select 'Previstas Aceitas('||previstasAceitas||') Previstas('||previstas||') Indicador('||indicador||') Valor Faixa('||_vr_fator_faixa||')' into de_processamento;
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
					values(_nu_tipo_indicador,p_nu_tipo_grupo,p_nu_contrato,p_dt_fim_fatura,p_dt_inicio_fatura,p_dt_fim_fatura,0,_vr_fator_faixa,'N',previstasAceitas,previstas,'Previstas Aceitas','Previstas',de_processamento);		
				end if;
			end if;	
					
			RETURN (retorno);
		end;
	  $function$;
