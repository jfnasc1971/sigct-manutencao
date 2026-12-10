-- Function: gct.gctfn021_iqpv2(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_ic_registrar_valor character)
-- ERROR: operator does not exist: numeric = character varying
-- HINT: No operator matches the given name and argument types. You might need to add explicit type casts.

CREATE OR REPLACE FUNCTION gct.gctfn021_iqpv2(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_ic_registrar_valor character)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
	declare
		indicador numeric;
		qt_erro_executavel numeric;
		qt_ponto_funcao numeric;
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
				where ti.nu_tipo_indicador = 5
				order by gc.nu_contrato
			LOOP
				p_nu_tipo_grupo = contratos.nu_tipo_grupo;
				p_nu_contrato = contratos.nu_contrato; 
				p_nu_tipo_indicador =  contratos.nu_tipo_indicador;

			
				RAISE NOTICE 'RECUPERANDO IQP GRUPO 1 Contrato:(%) Data Inicio(%) Data Fim(%)',p_nu_contrato,p_dt_inicio_fatura,p_dt_fim_fatura;
				/** Contador de Erro Executado iqp G1**/
				select sum(t.qt_erro_aplicacao) into qt_erro_executavel from gct.gcttb119_amostra_entrega_indicador a
				inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = a.nu_ordem_servico) 
				inner join gct.gcttb124_amostra_termo_indicador t on (t.nu_entrega = a.nu_entrega)
				inner join gct.gcttb055_servico_contrato s on (s.nu_tipo_servico = os.nu_tipo_servico and s.nu_contrato = os.nu_contrato)
				inner join gct.gcttb102_fatura f on (f.nu_fatura = t.nu_fatura_gerada)
				inner join gct.gcttb010_contrato c on (c.nu_contrato = s.nu_contrato)
				inner join gct.gcttb102_fatura fam on  (fam.nu_fatura = a.nu_fatura_impactada)
				inner join gct.gcttb103_faturamento fat on (fat.nu_faturamento = fam.nu_faturamento and fat.nu_faturamento = c.nu_faturamento)			
				where os.nu_contrato = p_nu_contrato
				and (f.dt_inicio_fatura >= p_dt_inicio_fatura and f.dt_final_fatura <= p_dt_fim_fatura)
				and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
				and s.nu_tipo_grupo = p_nu_tipo_grupo
				and t.nu_tipo_termo in (1,2,4) and t.nu_situacao_termo = 1;

				/** Contador de Rejeitadas iqp G1**/
				
				select sum(os.qt_ordem_servico * vf.vr_fator_faixa * (a.pc_entrega / 100))
				into qt_ponto_funcao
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
				and (f.dt_inicio_fatura >= p_dt_inicio_fatura and f.dt_final_fatura <= p_dt_fim_fatura)
				and (fam.dt_inicio_fatura >= p_dt_inicio_fatura and fam.dt_final_fatura <= p_dt_fim_fatura)
				and s.nu_tipo_grupo = p_nu_tipo_grupo
				and t.nu_tipo_termo in (1,2,4) and t.nu_situacao_termo = 1;
			
			
			if(qt_ponto_funcao <= 0 ) then
			  indicador=1;
			else
			   indicador = qt_erro_executavel / qt_ponto_funcao;
			end if;

			
			select vr_fator_faixa into _vr_fator_faixa from gct.gcttb112_tipo_indicador i
			inner join gct.gcttb057_valor_faixa vf on (i.nu_tipo_faixa_fns = vf.nu_tipo_faixa)
			where nu_tipo_indicador = 5 
			and (indicador >= qt_inicio_faixa and indicador <= qt_final_faixa);

			if(indicador is null) then 
				indicador = 0; 
			end if;
			
			if(qt_erro_executavel is null) then 
				qt_erro_executavel = 0 ;
			end if;
			
			if(qt_ponto_funcao is null) then 
				qt_ponto_funcao = 0 ;
			end if;
			 
			if(_vr_fator_faixa is null) then 
			_vr_fator_faixa = 0 ;
			end if;

			select 'Quantidade erro executado('||qt_erro_executavel||') Qt Ponto Função('||qt_ponto_funcao||') Indicador('||indicador||') Valor Faixa('||_vr_fator_faixa||')' into de_processamento;
			RAISE NOTICE '%',de_processamento;	
			
			--OPEN retorno FOR SELECT p_nu_contrato as nu_contrato, p_nu_tipo_grupo as nu_tipo_grupo,
			--		p_dt_inicio_fatura as dt_inicio,p_dt_fim_fatura as dt_fim,indicador as vr_indicador,_vr_fator_faixa;

			if(p_ic_registrar_valor = 'S') then
				select 'S' into ic_ja_aplicado from gct.gcttb113_valor_indicador where
				nu_tipo_grupo = p_nu_tipo_grupo and nu_contrato = p_nu_contrato
				and dh_geracao_indicador = p_dt_fim_fatura
				and nu_tipo_indicador = 5;
				if(ic_ja_aplicado is null) then
					insert into gct.gcttb113_valor_indicador
					values(5,p_nu_tipo_grupo,p_nu_contrato,p_dt_fim_fatura,p_dt_inicio_fatura,p_dt_fim_fatura,indicador,
					_vr_fator_faixa,'N',qt_erro_executavel,qt_ponto_funcao,'Quantidade erro executado','Qt Ponto Função',de_processamento);		
				end if;
			end if;	
			END LOOP;		
			--RETURN (retorno);
		end;
	  $function$;
