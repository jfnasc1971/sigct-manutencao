-- DDL PostgreSQL 18: gct.gctfn406_calcular_indicador_retroativo
-- FIX: Corrigido RAISE NOTICE de p_dt_inicio_periodo_consulta/p_dt_final_periodo_consulta para p_dt_inicio_atendimento/v_dt_final_fatura

CREATE OR REPLACE FUNCTION gct.gctfn406_calcular_indicador_retroativo(p_nu_equipe numeric, p_dt_inicio_atendimento date)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$

DECLARE

    
    v_processou_indicador       numeric;
    v_nu_equipe                 numeric;
    v_nu_tipo_grupo             numeric;
    v_nu_contrato               numeric;
    v_co_sitio                  text;
    v_nu_situacao_equipe        numeric;
    v_dt_final_atendimento      date;    
    v_dt_final_fatura			date;
    equipe                      RECORD;
BEGIN


    -- dados da equipe 
    select nu_equipe, nu_tipo_grupo, nu_contrato, co_sitio, nu_situacao_equipe,dt_final_atendimento
    into v_nu_equipe, v_nu_tipo_grupo, v_nu_contrato, v_co_sitio,v_nu_situacao_equipe,v_dt_final_atendimento
    from gct.gcttb087_equipe
    where nu_equipe = p_nu_equipe;

   	select f.dt_final_fatura into v_dt_final_fatura
   	from gct.gcttb102_fatura f
    where f.co_sitio =v_co_sitio
    and p_dt_inicio_atendimento between f.dt_inicio_fatura and f.dt_final_fatura ;

    RAISE NOTICE 'Dados da equipe[ Equipe: % | Dt. Inicio Consulta.: % | Dt. Final Consulta.: % | Tipo grupo: % | Contrato: % | Sitio: % | Situação %]',
        v_nu_equipe, p_dt_inicio_atendimento, v_dt_final_fatura, v_nu_tipo_grupo, v_nu_contrato, v_co_sitio,v_nu_situacao_equipe;
   
   v_processou_indicador := 1;
       
  FOR equipe IN 
  		select 
  				c.nu_contrato
  				,e.nu_equipe
  				,e.dt_inicio_atendimento
  				,e.dt_final_atendimento
				,tg.nu_tipo_grupo
				,gc.ic_tipo_atendimento
				,gc.dt_considerar_fns
				,gc.ic_calculo_pro_rata
				,ai.nu_area_interna
				,ai.nu_mtrca_responsavel
				,ai.no_sigla_area
				,ai.co_sitio
				,gc.ic_dias_calculo_pagamento
				,gc.ic_permite_servico_extra
				,gc.ic_permite_registro_ausencia
				,gc.ic_calculo_pro_rata
				,f.dt_inicio_fatura
				,f.dt_final_fatura
				,f.nu_fatura
				from gct.gcttb010_contrato c
				inner join gct.gcttb033_grupo_contrato gc on (gc.nu_contrato = c.nu_contrato)
				inner join gct.gcttb032_tipo_grupo tg on (tg.nu_tipo_grupo = gc.nu_tipo_grupo)
				inner join gct.gcttb103_faturamento fat on  (fat.nu_faturamento = c.nu_faturamento)
				inner join gct.gcttb102_fatura f on  (fat.nu_faturamento = f.nu_faturamento)
				inner join gct.gcttb087_equipe e on (e.nu_contrato = gc.nu_contrato and e.nu_tipo_grupo = gc.nu_tipo_grupo )
				inner join gct.gcttb001_area_interna ai on (ai.nu_area_interna = e.nu_area_interna)
				where c.ic_tipo_contratacao = 'E'
				and e.nu_situacao_equipe <> 3
				and ai.co_sitio = f.co_sitio
				and f.dt_final_fatura = v_dt_final_fatura
				and e.nu_equipe = p_nu_equipe
        and ( c.nu_contrato = v_nu_contrato ) 
				--Para não gerar termos pendentes (valor zero) depois que a equipe for concluída.
			/*	é necessario a sentença abaixo?  
			 * and ( 
					(e.dt_final_atendimento is null and date(e.dt_inicio_atendimento) <= f.dt_final_fatura)  
					or
					(date(e.dt_inicio_atendimento) <= f.dt_final_fatura and date(e.dt_final_atendimento) <= f.dt_final_fatura and date(e.dt_final_atendimento) >= f.dt_inicio_fatura)
					or 
					(date(e.dt_inicio_atendimento) <= f.dt_final_fatura and date(e.dt_final_atendimento) >= f.dt_inicio_fatura)
					)*/
				ORDER BY c.nu_contrato, e.nu_equipe
	   LOOP			
          RAISE NOTICE 'CALCULO DE INDICADORES - DT. REFERENCIA: % | EQUIPE: %', p_dt_inicio_atendimento, equipe.nu_equipe;
       	  
		  -- remove calculos feitos anteriormente, se hover 
          RAISE NOTICE 'CALCULO DE INDICADORES - DT. REFERENCIA: % | EQUIPE: % REMOVENDO INDICADORES ANTERIORES', p_dt_inicio_atendimento, equipe.nu_equipe;
       
        delete from gct.gcttb172_valor_indicador_equipe
         where nu_equipe = equipe.nu_equipe
           and nu_tipo_grupo = equipe.nu_tipo_grupo
           and nu_fatura = equipe.nu_fatura;
         
         if (p_dt_inicio_atendimento >= equipe.dt_considerar_fns ) then
        
					PERFORM gct.gctfn306_indicador_qualidade(equipe.nu_equipe,equipe.nu_tipo_grupo,equipe.nu_fatura);
					PERFORM gct.gctfn307_indicador_prazo(equipe.nu_equipe,equipe.nu_tipo_grupo,equipe.nu_fatura);
					PERFORM gct.gctfn308_indicador_estoque(equipe.nu_equipe,equipe.nu_tipo_grupo,equipe.nu_fatura);
					PERFORM gct.gctfn309_indicador_valor(equipe.nu_equipe,equipe.nu_tipo_grupo,equipe.nu_fatura);
					PERFORM gct.gctfn310_indicador_produto(equipe.nu_equipe,equipe.nu_tipo_grupo,equipe.nu_fatura);
					PERFORM gct.gctfn311_indicador_produtividade(equipe.nu_equipe,equipe.nu_tipo_grupo,equipe.nu_fatura);
					PERFORM gct.gctfn312_indicador_desenvolvimento(equipe.nu_equipe,equipe.nu_tipo_grupo,equipe.nu_fatura);
					PERFORM gct.gctfn313_indicador_desempenho(equipe.nu_equipe,equipe.nu_tipo_grupo,equipe.nu_fatura);
			 
			  --- abaixo deste inserir os indicadores ICET,ICPZ e ICQL
         else         
				
					RAISE NOTICE 'CALCULO DE INDICADORES - GRUPO CONTRATO O CALCULO, APENAS APARTIR DE (%)',equipe.dt_considerar_fns;
					v_processou_indicador := 0;
		 		
				 end if;	
         
	   end loop;
	  return v_processou_indicador;
 END;
$function$;
