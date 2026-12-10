-- Function: gct.gctfn111_processar_indicadores(p_dt_referencia date, p_nu_matricula numeric, p_nu_contrato numeric, p_nu_equipe numeric)
-- ERROR: record "equipe" is not assigned yet

CREATE OR REPLACE FUNCTION gct.gctfn111_processar_indicadores(p_dt_referencia date, p_nu_matricula numeric, p_nu_contrato numeric DEFAULT NULL::numeric, p_nu_equipe numeric DEFAULT NULL::numeric)
 RETURNS void
 LANGUAGE plpgsql
AS $function$

/*

RELEASE NOTES

STRY00023791: STRY00175812: SIGCT - Cancelamento dos TIDs Contrato Unificado
RTC 24893609 - SIGCT - Tratamento de Turnover
RTC 23671403 - SIGCT - Indicadores do contrato especializado

*/

DECLARE

  v_dt_inicio_indicador date;
  v_dt_final_indicador date;
  v_dt_considerar_fns date;
  v_nu_fatura numeric;
  v_de_fatura varchar;
  v_dt_inicio_fatura date;
  v_dt_final_fatura date;
  v_qt_termo_gerado numeric;

  v_sql text;

  contrato RECORD;
  equipe RECORD;

BEGIN
  
  raise notice 'INDICADOR - DT. REF.: % - INICIANDO...', p_dt_referencia;

  if p_dt_referencia is null or p_nu_matricula is null then
    raise notice 'INDICADOR - PARAMETROS INVALIDOS! [% %]', p_dt_referencia, p_nu_matricula;
    RETURN;
  end if;

  if extract(day from p_dt_referencia) <> 5 then
    raise notice 'INDICADOR - DT. REF.: % - NADA A FAZER NESSA DATA :)', p_dt_referencia;
    raise notice 'INDICADOR - DT. REF.: % - ENCERRADO.', p_dt_referencia;
    RETURN;
  end if;

  --
  -- DETERMINANDO O PERIODO A SER CALCULADO
  --
  v_dt_inicio_indicador = date_trunc('month', p_dt_referencia::date) - interval '1 month';
  v_dt_final_indicador := date_trunc('month', p_dt_referencia::date) - interval '1 day';

  raise notice 'INDICADOR - DT. REF.: % | DATA INICIO INDICADOR: % | DATA FINAL INDICADOR: %', 
    p_dt_referencia, v_dt_inicio_indicador, v_dt_final_indicador;

  --
  -- AMOSTRAS
  --
  perform gct.gctfn123_coletar_amostra_indicadores(p_dt_referencia, p_nu_contrato, p_nu_equipe);

  --
  -- INDICADORES DA CONTRATADA
  -- 
  -- ESTES INDICADORES SAO INSUMOS PARA OUTROS ENTAO SAO CALCULADOS PARA CADA CONTRATO ANTES DOS DEMAIS
  --
  v_sql := '
    SELECT
      distinct c.nu_contrato,
      c.no_contrato
    FROM
      gct.gcttb010_contrato c
      INNER JOIN gct.gcttb033_grupo_contrato gc ON gc.nu_contrato = c.nu_contrato
    WHERE
      gc.nu_tp_frma_calculo_pgto = 4
      and ($1 is null or gc.nu_contrato = $1)
    order by
      c.nu_contrato,
      c.no_contrato  
  ';

  FOR contrato IN EXECUTE v_sql USING p_nu_contrato LOOP

    --
    -- TURNOVER
    --
    perform gct.gctfn174_indicador_turnover(contrato.nu_contrato, p_nu_matricula);  

  END LOOP;

  --
  -- VAMOS RECUPERAR TODAS AS EQUIPES QUE TEM TERMOS EMITIDOS DENTRO DO PERIODO
  --  
  v_sql := '
    SELECT
      DISTINCT f.nu_fatura,
      f.dt_final_fatura,
      e.nu_contrato,
      e.nu_equipe,
      e.co_equipe,
      e.nu_tipo_grupo,
      e.dt_considerar_fns
    FROM
      gct.gcttb087_equipe e
      INNER JOIN gct.gcttb033_grupo_contrato gc ON (
        gc.nu_contrato = e.nu_contrato
        AND e.nu_tipo_grupo = gc.nu_tipo_grupo
      )
      INNER JOIN gct.gcttb170_termo_equipe te ON (
        te.nu_tipo_termo = 11
        AND te.nu_situacao_termo in (1, 3)
        AND te.nu_equipe = e.nu_equipe
      )
      INNER JOIN gct.gcttb102_fatura f ON f.nu_fatura = te.nu_fatura_gerada
    WHERE
      gc.nu_tp_frma_calculo_pgto = 4
      AND f.dt_final_fatura BETWEEN $1 AND $2';

  IF p_nu_contrato IS NOT NULL THEN
    v_sql := v_sql || ' AND e.nu_contrato = ' || p_nu_contrato;
  END IF;

  IF p_nu_equipe IS NOT NULL THEN
    v_sql := v_sql || ' AND e.nu_equipe = ' || p_nu_equipe;
  END IF;

  v_sql := v_sql || ' ORDER BY f.nu_fatura, e.nu_contrato, e.co_equipe';

  FOR equipe IN EXECUTE v_sql USING v_dt_inicio_indicador, v_dt_final_indicador LOOP

    --
    -- COMO SE TRATA DE FATURAMENTO, REMOVE OS INDICADORES CALCULADOS ANTERIORMENTE
    --
    delete from gct.gcttb172_valor_indicador_equipe where nu_equipe = equipe.nu_equipe and nu_fatura = equipe.nu_fatura;

  END LOOP;

  FOR equipe IN EXECUTE v_sql USING v_dt_inicio_indicador, v_dt_final_indicador LOOP

    --
    -- PERIODO DE FATURAMENTO
    --
    select
      f.nu_fatura,
      f.de_fatura,
      f.dt_inicio_fatura,
      f.dt_final_fatura
    into
      v_nu_fatura,
      v_de_fatura,
      v_dt_inicio_fatura,
      v_dt_final_fatura
    from
      gct.gcttb087_equipe e
      inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
      inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
      inner join gct.gcttb102_fatura f on f.nu_faturamento = c.nu_faturamento and f.co_sitio = ai.co_sitio
    where
      e.nu_equipe = p_nu_equipe
      and f.dt_final_fatura between v_dt_inicio_indicador and v_dt_final_indicador;

    select
      count(*) into v_qt_termo_gerado
    from
      gct.gcttb170_termo_equipe te
    where
      te.nu_equipe = p_nu_equipe
      and te.nu_tipo_termo = 21
      and te.nu_fatura_gerada = v_nu_fatura
      and te.nu_situacao_termo in (1, 3);

    if v_qt_termo_gerado > 0 then
      raise notice 'INDICADOR - DT. REF.: % | FATURA: % | CONTRATO: % | EQUIPE: % % | JA EXISTE TERMO DE INDICADOR EMITIDO, NAO SERA GERADO OUTRO.', 
        p_dt_referencia, equipe.nu_fatura, equipe.nu_contrato, equipe.nu_equipe, equipe.co_equipe;
      continue;
    end if;

    v_dt_considerar_fns := equipe.dt_considerar_fns;

    if equipe.dt_considerar_fns is null then
      
      v_dt_considerar_fns := gct.gctfn137_obter_dt_considerar_fns_equipe(equipe.nu_equipe);
    
    end if;

    if v_dt_considerar_fns <= v_dt_inicio_indicador then

      RAISE NOTICE 'INDICADOR - DT. REF.: % | FATURA: % | CONTRATO: % | DT. CONSIDERAR FNS: % EQUIPE: % %', 
        p_dt_referencia, equipe.nu_fatura, equipe.nu_contrato, v_dt_considerar_fns,
          equipe.nu_equipe, equipe.co_equipe;

      perform gct.gctfn112_indicador_efetividade        (equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);
      perform gct.gctfn122_indicador_efetividade_suporte(equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);
      perform gct.gctfn113_indicador_produtividade      (equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);
      
      --
      -- OS INDICADORES DE QUALIDADE DEVEM PROCESSADOS EXATAMENTE NESSA ORDEM
      --
      perform gct.gctfn138_indicador_reducao_defeitos   (equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);
      perform gct.gctfn139_indicador_nota_codigo        (equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);
      perform gct.gctfn114_indicador_qualidade          (equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);
            
      perform gct.gctfn115_indicador_turnover_equipe    (equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);
      perform gct.gctfn116_calcular_fator_nivel_servico (equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);

      --
      --
      --
      perform gct.gctfn118_gerar_termo_indicador        (equipe.nu_equipe, equipe.nu_fatura, p_nu_matricula);

      --
      --
      --
      perform gct.gctfn124_indicador_desempenho_equipe  (equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);

      raise notice '';

    else
      
      RAISE NOTICE 'INDICADOR - DT. REF.: % | FATURA: % | CONTRATO: % | DT. CONSIDERAR FNS: % EQUIPE: % % - NAO HABILITADO PARA CALCULO', 
        p_dt_referencia, equipe.nu_fatura, equipe.nu_contrato, v_dt_considerar_fns,
          equipe.nu_equipe, equipe.co_equipe;

    end if;  

  END LOOP;

  --
  -- INDICADORES DA CONTRATADA
  -- 
  -- UTILIZAM OS DEMAIS INDICADORES COMO INSUMOS E POR ISSO SAO PROCESSADOS POR ULTIMO
  --
  v_sql := '
    SELECT
      distinct c.nu_contrato,
      c.no_contrato
    FROM
      gct.gcttb010_contrato c
      INNER JOIN gct.gcttb033_grupo_contrato gc ON gc.nu_contrato = c.nu_contrato
    WHERE
      gc.nu_tp_frma_calculo_pgto = 4
      and ($1 is null or gc.nu_contrato = $1)
    order by
      c.nu_contrato,
      c.no_contrato  
  ';

  FOR contrato IN EXECUTE v_sql USING p_nu_contrato LOOP

    --
    -- IDG - INDICE GLOBAL DE DESENVOLVIMENTO
    --
    perform gct.gctfn141_indicador_desempenho_global(contrato.nu_contrato, p_dt_referencia, 1);

  END LOOP;

  raise notice 'INDICADOR - DT. REF.: % - ENCERRADO.', p_dt_referencia;

END;
$function$;
