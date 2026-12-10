-- Function: gct.gctfn019_ieev2(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_ic_registrar_valor character)
-- ERROR: column "nu_tipo_agrupador_indicador" does not exist

CREATE OR REPLACE FUNCTION gct.gctfn019_ieev2(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_ic_registrar_valor character)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
	declare
		indicador numeric;
		previstasAceitas numeric;
		previstas numeric;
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
				where ti.nu_tipo_indicador in (3,8)
				order by gc.nu_contrato
			LOOP
				p_nu_tipo_grupo = contratos.nu_tipo_grupo;
				p_nu_contrato = contratos.nu_contrato; 
				p_nu_tipo_indicador =  contratos.nu_tipo_indicador;


				RAISE NOTICE 'RECUPERANDO IEE GRUPO % Contrato:(%) Data Inicio(%) Data Fim(%)',p_nu_tipo_grupo,p_nu_contrato,p_dt_inicio_fatura,p_dt_fim_fatura;
				
				/** Contador de Previstas Aceitas com atraso iae **/
				select count(distinct a.*) into previstasAceitas from gct.gcttb119_amostra_entrega_indicador a
				inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = a.nu_ordem_servico) 
				inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
				inner join gct.gcttb010_contrato c on (c.nu_contrato = s.nu_contrato)
				inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
				inner join gct.gcttb103_faturamento f on (f.nu_faturamento = fam.nu_faturamento and f.nu_faturamento = c.nu_faturamento)			
				where os.nu_contrato = p_nu_contrato
				and s.nu_tipo_grupo = p_nu_tipo_grupo
				and (a.dh_prevista_entrega >= p_dt_inicio_fatura and a.dh_prevista_entrega <= p_dt_fim_fatura)
				and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
				and nu_situacao_entrega in (
					select nu_situacao_entrega from gct.gcttb122_situacao_entrega_indicador
					where nu_tipo_agrupador_indicador = 1 and nu_tipo_indicador = 3
				);

				/** Contador de Previstas iae G1**/
				select count(distinct a.*) into previstas from gct.gcttb119_amostra_entrega_indicador a
				inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = a.nu_ordem_servico) 
				inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
				inner join gct.gcttb010_contrato c on (c.nu_contrato = s.nu_contrato)
				inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
				inner join gct.gcttb103_faturamento f on (f.nu_faturamento = fam.nu_faturamento and f.nu_faturamento = c.nu_faturamento)			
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
			where nu_tipo_indicador = p_nu_tipo_indicador 
			and (indicador >= qt_inicio_faixa and indicador <= qt_final_faixa);
			select 'Previstas Aceitas('||previstasAceitas||') Previstas('||previstas||') Indicador('||indicador||') Valor Faixa('||_vr_fator_faixa||')' into de_processamento;
			RAISE NOTICE '%',de_processamento;
			
			--OPEN retorno FOR SELECT p_nu_contrato as nu_contrato, p_nu_tipo_grupo as nu_tipo_grupo,
			--		p_dt_inicio_fatura as dt_inicio,p_dt_fim_fatura as dt_fim,indicador as vr_indicador,_vr_fator_faixa;

			if(p_ic_registrar_valor = 'S') then
				select 'S' into ic_ja_aplicado from gct.gcttb113_valor_indicador where
				nu_tipo_grupo = p_nu_tipo_grupo and nu_contrato = p_nu_contrato
				and dh_geracao_indicador = p_dt_fim_fatura
				and nu_tipo_indicador = p_nu_tipo_indicador;
				if(ic_ja_aplicado is null) then
					insert into gct.gcttb113_valor_indicador
					values(p_nu_tipo_indicador,p_nu_tipo_grupo,p_nu_contrato,p_dt_fim_fatura,p_dt_inicio_fatura,p_dt_fim_fatura,indicador,_vr_fator_faixa,'N',previstasAceitas,previstas,'Previstas Aceitas','Previstas',de_processamento);		
				end if;
			end if;	
			END LOOP;		
			--RETURN (retorno);
		end;
	  $function$;
