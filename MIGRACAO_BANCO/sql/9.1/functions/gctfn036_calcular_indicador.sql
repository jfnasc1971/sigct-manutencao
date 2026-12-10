-- Function: gct.gctfn036_calcular_indicador(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_nu_contrato numeric, p_ic_previa character)
-- ERROR: column ti.nu_tipo_faixa_fns does not exist

CREATE OR REPLACE FUNCTION gct.gctfn036_calcular_indicador(p_dt_inicio_fatura date, p_dt_fim_fatura date, p_nu_contrato numeric, p_ic_previa character)
 RETURNS SETOF gct.gcttb113_valor_indicador
 LANGUAGE plpgsql
AS $function$
		declare
		grupos RECORD;
		indicadores RECORD;
		agrupadores RECORD;
		faixas RECORD;

		indicador numeric;

		de_processamento character varying(200);
		ic_ja_aplicado character;
		
		p_nu_tipo_grupo numeric;
		p_nu_tipo_indicador numeric;
		p_nu_tipo_agrupador numeric;
		p_de_funcao_agregacao_agrupador text;
		p_de_funcao_agrupador text;
		p_de_calculo_indicador text;
		p_nu_tipo_faixa numeric;
		p_vr_fator_faixa numeric;
		p_ic_forma_busca character varying(1);
		p_no_tipo_agrupador text;
		p_vr_padrao numeric;
		
		agrupamento float;
		c integer;
		j integer;
		agrupador float array[10];
		de_agrupador text array[10];
				
		sobra numeric;
		valorDecomposto numeric;
		finalFaixaAnterior numeric;
			 
		begin

			FOR grupos IN --iteracao para recolher todos os grupos do p_nu_contrato 
				select gc.nu_tipo_grupo
				from  gct.gcttb033_grupo_contrato gc 
				where gc.nu_contrato = p_nu_contrato
				order by gc.nu_tipo_grupo
			LOOP
			p_nu_tipo_grupo = grupos.nu_tipo_grupo;
			
				FOR indicadores IN --iteracao para recolher todos os indicadores parametrizados para p_nu_grupo e p_nu_contrato e informações de indicadores
					select gi.nu_tipo_indicador,
					ti.de_calculo_indicador, ti.nu_tipo_faixa_fns, ti.vr_padrao,
					tf.ic_forma_busca
					from  gct.gcttb115_grupo_indicador gi
					inner join gct.gcttb112_tipo_indicador ti on (ti.nu_tipo_indicador = gi.nu_tipo_indicador)
					inner join gct.gcttb056_tipo_faixa tf on (tf.nu_tipo_faixa = ti.nu_tipo_faixa_fns)
					where gi.nu_contrato = p_nu_contrato 
					and gi.nu_tipo_grupo = p_nu_tipo_grupo
					order by gi.nu_tipo_indicador

				LOOP
				p_nu_tipo_indicador =  indicadores.nu_tipo_indicador;	
				p_de_calculo_indicador = indicadores.de_calculo_indicador;
				p_nu_tipo_faixa = indicadores.nu_tipo_faixa_fns;
				p_vr_padrao = indicadores.vr_padrao;
				p_ic_forma_busca = indicadores.ic_forma_busca;
								
					c = 0;
					de_processamento = ' ';
					
					FOR agrupadores IN --iteracao para recolher todos os agrupamentos parametrizados para p_nu_tipo_indicador
						select ia.nu_tipo_agrupador, ia.de_funcao_agregacao_agrupador, ia.de_agrupador, tg.de_funcao_agrupador, tg.no_tipo_agrupador
						from gct.gcttb125_indicador_agrupador ia
						inner join gct.gcttb123_tipo_agrupador tg on (tg.nu_tipo_agrupador = ia.nu_tipo_agrupador)
						where ia.nu_tipo_indicador = p_nu_tipo_indicador
					LOOP
					c = c + 1;
					
					p_nu_tipo_agrupador = agrupadores.nu_tipo_agrupador;
					p_de_funcao_agregacao_agrupador = agrupadores.de_funcao_agregacao_agrupador;
					p_de_funcao_agrupador = agrupadores.de_funcao_agrupador;
					p_no_tipo_agrupador = agrupadores.no_tipo_agrupador;
					de_agrupador[c] = agrupadores.de_agrupador;

					EXECUTE 'SELECT '||p_de_funcao_agregacao_agrupador||' FROM '||p_de_funcao_agrupador||'('''||p_dt_inicio_fatura||''','''||p_dt_fim_fatura||''' , '||p_nu_tipo_grupo||', '||p_nu_contrato||', '''||p_ic_previa||''')  a ' INTO agrupamento;

					agrupador[c] = agrupamento;
					de_processamento = de_processamento||p_no_tipo_agrupador||': '||agrupador[c]||' ';

					EXECUTE 'SELECT '''||replace(p_de_calculo_indicador, de_agrupador[c], agrupador[c]::text)||'''' into p_de_calculo_indicador;
					
					
					END LOOP;
					
					if c <> 0 then
											
						BEGIN

						    EXECUTE 'SELECT '||p_de_calculo_indicador into indicador;
					
						EXCEPTION

						    WHEN division_by_zero THEN

							indicador = p_vr_padrao;

						END;

						--aplica o vr_indicador na faixa para determinar o vr_desconto

						if (p_ic_forma_busca) = 'D' then
						
							select vr_fator_faixa into p_vr_fator_faixa 
							from gct.gcttb112_tipo_indicador i
							inner join gct.gcttb057_valor_faixa vf on (i.nu_tipo_faixa_fns = vf.nu_tipo_faixa)
							where nu_tipo_indicador = p_nu_tipo_indicador 
							and (indicador >= qt_inicio_faixa and indicador <= qt_final_faixa);

						elsif (p_ic_forma_busca) = 'C' then

							valorDecomposto = 0;
							finalFaixaAnterior = 0;
							
							FOR faixas IN 

								select vr_fator_faixa, qt_inicio_faixa , qt_final_faixa 
								from gct.gcttb112_tipo_indicador i
								inner join gct.gcttb057_valor_faixa vf on (i.nu_tipo_faixa_fns = vf.nu_tipo_faixa)
								where nu_tipo_indicador = 9 
								order by qt_inicio_faixa
										
							LOOP
								sobra = indicador - faixas.qt_final_faixa;
								if (indicador >= faixas.qt_final_faixa) then
									valorDecomposto = valorDecomposto + (faixas.qt_final_faixa - finalFaixaAnterior) * faixas.vr_fator_faixa;
								else
									if sobra < 0 then
										valorDecomposto = valorDecomposto + (indicador - finalFaixaAnterior) * faixas.vr_fator_faixa;
										exit;
									else
										valorDecomposto = valorDecomposto + sobra * faixas.vr_fator_faixa;
										exit;
									end if;
								end if;
								finalFaixaAnterior = faixas.qt_final_faixa;
							END LOOP;
							p_vr_fator_faixa = valorDecomposto;

						end if; 
				
							select 'S' into ic_ja_aplicado 
							from gct.gcttb113_valor_indicador 
							where nu_tipo_grupo = p_nu_tipo_grupo 
							and nu_contrato = p_nu_contrato
							and dh_geracao_indicador = p_dt_fim_fatura
							and nu_tipo_indicador = p_nu_tipo_indicador;
							

							if(ic_ja_aplicado is null) then
								insert into gct.gcttb113_valor_indicador
								values(p_nu_tipo_indicador, p_nu_tipo_grupo, p_nu_contrato, p_dt_fim_fatura, p_dt_inicio_fatura, p_dt_fim_fatura, 
								indicador, p_vr_fator_faixa, p_ic_previa, null, null, null, null, de_processamento);
							end if;

							return query select p_nu_tipo_indicador::numeric(3,0), p_nu_tipo_grupo::numeric(2,0), p_nu_contrato::numeric(6,0), p_dt_fim_fatura, 
							p_dt_inicio_fatura, p_dt_fim_fatura, indicador::numeric(11,2), p_vr_fator_faixa::numeric(11,5), p_ic_previa::character(1), 
							null::numeric, null::numeric, null::character varying(50), null::character varying(50), de_processamento::character varying(200);										
					
					end if;	
						
				END LOOP;
			
			END LOOP;

		end;
$function$;
