--
-- INICIO
--

--------------------------------------------------------------------------------
-- -- gctfn189_processar_indicadores_previa
-- --------------------------------------------------------------------------------

-- drop function if exists gct.gctfn189_processar_indicadores_previa(p_dt_referencia date, p_nu_matricula numeric, p_nu_contrato numeric, p_nu_equipe numeric);

CREATE OR REPLACE FUNCTION gct.gctfn189_processar_indicadores_previa(p_dt_referencia date, p_nu_matricula numeric, p_nu_contrato numeric DEFAULT NULL::numeric, p_nu_equipe numeric DEFAULT NULL::numeric)
 RETURNS void
 LANGUAGE plpgsql
AS $function$

/*

RELEASE NOTES

STRY00211349: SIGCT - Relatório de Indicadores contrato unificado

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
  
  raise notice 'INDICADOR (PREVIA) - DT. REF.: % - INICIANDO...', p_dt_referencia;

  if p_dt_referencia is null or p_nu_matricula is null then
    raise notice 'INDICADOR (PREVIA) - PARAMETROS INVALIDOS! [% %]', p_dt_referencia, p_nu_matricula;
    RETURN;
  end if;

  --
  -- VAMOS RECUPERAR TODAS AS EQUIPES ATIVAS E/OU CONCLUIDAS NO PERIODO
  --  
  v_sql := '
    SELECT
      f.nu_fatura,
      f.dt_final_fatura,
      e.nu_contrato,
      e.nu_equipe,
      e.co_equipe,
      e.nu_tipo_grupo,
      e.dt_considerar_fns
    FROM
      gct.gcttb087_equipe e
      inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
      inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
      INNER JOIN gct.gcttb033_grupo_contrato gc ON (
        gc.nu_contrato = e.nu_contrato
        AND e.nu_tipo_grupo = gc.nu_tipo_grupo
      )
      inner join gct.gcttb102_fatura f on (
        f.nu_faturamento = c.nu_faturamento
        and f.co_sitio = ai.co_sitio
        and f.nu_situacao_fatura = 2
      )
    WHERE
      gc.nu_tp_frma_calculo_pgto = 4
      and e.dt_considerar_fns is not null
      and ($1 is null or e.nu_contrato = $1)
      and ($2 is null or e.nu_equipe = $2)
    ORDER BY e.nu_contrato, e.co_equipe';

  FOR equipe IN EXECUTE v_sql USING p_nu_contrato, p_nu_equipe LOOP

    --
    -- COMO SE TRATA DE FATURAMENTO, REMOVE OS INDICADORES CALCULADOS ANTERIORMENTE
    --
    delete from gct.gcttb330_valor_indcdr_eqpe_previa where nu_equipe = equipe.nu_equipe and nu_fatura = equipe.nu_fatura;

    RAISE NOTICE 'INDICADOR (PREVIA) - DT. REF.: % | FATURA: % | CONTRATO: % | DT. CONSIDERAR FNS: % EQUIPE: % %', 
      p_dt_referencia, equipe.nu_fatura, equipe.nu_contrato, equipe.dt_considerar_fns,
        equipe.nu_equipe, equipe.co_equipe;

    --
    if equipe.nu_tipo_grupo = 10 then
      perform gct.gctfn193_indcdr_efivdde_previa(equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);
      perform gct.gctfn194_indcdr_prdtvdde_previa(equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);

      --
      -- OS INDICADORES DE QUALIDADE DEVEM SER PROCESSADOS EXATAMENTE NESSA ORDEM
      --
      perform gct.gctfn195_indcdr_reducao_defeitos_previa(equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);
      perform gct.gctfn196_indicador_nota_codigo_previa(equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);
      perform gct.gctfn197_indicador_qualidade_previa(equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);
    end if;

    if equipe.nu_tipo_grupo = 11 then
      perform gct.gctfn190_indcdr_eftvdde_suporte_previa(equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);
    end if;

    perform gct.gctfn191_indcdr_turnover_equipe_previa(equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);
    perform gct.gctfn198_calcular_fator_nivel_servico_previa(equipe.nu_equipe, equipe.nu_fatura, p_dt_referencia, p_nu_matricula);

  end loop;

  raise notice 'INDICADOR (PREVIA) - DT. REF.: % - ENCERRADO.', p_dt_referencia;

END;
$function$;

alter function gct.gctfn189_processar_indicadores_previa(p_dt_referencia date, p_nu_matricula numeric, p_nu_contrato numeric, p_nu_equipe numeric) owner to gct;



--------------------------------------------------------------------------------
-- -- gctfn190_indcdr_eftvdde_suporte_previa
-- --------------------------------------------------------------------------------

-- drop function if exists gct.gctfn190_indcdr_eftvdde_suporte_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);

CREATE OR REPLACE FUNCTION gct.gctfn190_indcdr_eftvdde_suporte_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$

/**

RELEASE NOTES

STRY00211349: SIGCT - Relatório de Indicadores contrato unificado

*/

DECLARE

  v_nu_tipo_indicador numeric;
  v_nu_tipo_grupo numeric;
  v_sg_tipo_indicador varchar;
  v_no_tipo_indicador varchar;
  v_nu_contrato numeric;
  v_no_tipo_grupo varchar;
  v_co_equipe varchar;
  v_qt_itens_atendidos numeric;
  v_qt_itens_contratados numeric;

  v_vr_calculo_indicador numeric := 0::numeric;
  v_dt_inicio_indicador timestamp;
  v_dt_final_indicador timestamp;

  v_nu_fatura numeric;
  v_de_fatura varchar;
  v_dt_inicio_fatura date;
  v_dt_final_fatura date;

  v_sql text;  
				
BEGIN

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
    and f.nu_fatura = p_nu_fatura;

  v_nu_tipo_indicador := 37;  -- FIXO CONFORME CARGA FEITA

  select
    trim(ti.sg_tipo_indicador),
    ti.no_tipo_indicador
  into 
    v_sg_tipo_indicador,
    v_no_tipo_indicador
  from
    gct.gcttb010_contrato c
    inner join gct.gcttb087_equipe e on e.nu_contrato = c.nu_contrato
    inner join gct.gcttb033_grupo_contrato gc on (
      gc.nu_contrato = e.nu_contrato
      and gc.nu_tipo_grupo = e.nu_tipo_grupo
    )
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = gc.nu_tipo_grupo
    inner join gct.gcttb115_grupo_indicador gi on (
      gi.nu_tipo_grupo = gc.nu_tipo_grupo
      and gi.nu_contrato = gc.nu_contrato
    )
    inner join gct.gcttb112_tipo_indicador ti on ( 
      ti.nu_tipo_indicador = gi.nu_tipo_indicador
      and ti.nu_tipo_indicador = v_nu_tipo_indicador
    )
  where
    e.nu_equipe = p_nu_equipe;

  select 
    e.nu_contrato,
    e.co_equipe,
    tg.nu_tipo_grupo,
    tg.no_tipo_grupo
  into
    v_nu_contrato,
    v_co_equipe,
    v_nu_tipo_grupo,
    v_no_tipo_grupo 
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  where
    e.nu_equipe = p_nu_equipe;

  if(v_sg_tipo_indicador is null) then
    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IE - Efetividade (Suporte) NAO FOI CONFIGURADO PARA O GRUPO.', 
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo;
    return v_vr_calculo_indicador;  
  end if;

  --
  -- SUPORTE
  --
  --
  -- IE = Quantidade_Itens_Atendidos / Quantidade_Itens_Backlog
  --

  --
  -- Quantidade_Itens_Atendidos
  --
  v_sql := '
    select
      count(distinct s.co_solicitacao) 
    from
      gct.gcttb086_solicitacao_equipe se
      inner join gct.gcttb087_equipe e on e.nu_equipe = se.nu_equipe
      inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
      inner join gct.gcttb191_servico_entregue se1 on (
        s.nu_situacao_solicitacao = se1.nu_situacao_atendimento
        and se1.nu_contrato = e.nu_contrato
        and se1.nu_tipo_grupo = e.nu_tipo_grupo
        and se1.nu_tipo_indicador = $1
      )
      inner join gct.gcttb055_servico_contrato sc on (
        sc.nu_contrato = e.nu_contrato
        and sc.nu_tipo_grupo = e.nu_tipo_grupo
        and sc.nu_tipo_servico = se.nu_tipo_servico
      )
    where
      e.nu_contrato = $2
      and e.nu_equipe = $3
      and cast(s.dh_prevista as date) between $4 and $5
      and cast(s.dh_efetiva as date) <= $5
      and sc.ic_servico_compoe_calculo_fns = $6
      and se.co_falha_solicitacao = $7';

  execute v_sql 
    using v_nu_tipo_indicador, v_nu_contrato, p_nu_equipe, v_dt_inicio_fatura, v_dt_final_fatura, 'S', 'NF' 
     into v_qt_itens_atendidos;      

  --
  -- Quantidade_Itens_Backlog
  --
  v_sql := '
    select
      count(distinct s.co_solicitacao) 
    from
      gct.gcttb086_solicitacao_equipe se
      inner join gct.gcttb087_equipe e on e.nu_equipe = se.nu_equipe
      inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
      inner join gct.gcttb192_servico_contratado se1 on (
        s.nu_situacao_solicitacao = se1.nu_situacao_atendimento
        and se1.nu_contrato = e.nu_contrato
        and se1.nu_tipo_grupo = e.nu_tipo_grupo
        and se1.nu_tipo_indicador = $1
      )
      inner join gct.gcttb055_servico_contrato sc on (
        sc.nu_contrato = e.nu_contrato
        and sc.nu_tipo_grupo = e.nu_tipo_grupo
        and sc.nu_tipo_servico = se.nu_tipo_servico
      )
    where
      e.nu_contrato = $2
      and e.nu_equipe = $3
      and cast(s.dh_prevista as date) between $4 and $5
      and sc.ic_servico_compoe_calculo_fns = $6
      and se.co_falha_solicitacao = $7';

  execute v_sql 
    using v_nu_tipo_indicador, v_nu_contrato, p_nu_equipe, v_dt_inicio_fatura, v_dt_final_fatura, 'S', 'NF' 
     into v_qt_itens_contratados;       

  v_vr_calculo_indicador := 0::numeric;

  if v_nu_tipo_indicador is not null then

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IE - Efetividade (Suporte) - PERIODO FATURAMENTO: % a % (%)', 
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_dt_inicio_fatura, v_dt_final_fatura, v_de_fatura;

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IE - Efetividade (Suporte) - QT. ITENS ATENDIDOS (A): %', 
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_qt_itens_atendidos;

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IE - Efetividade (Suporte) - QT. ITENS CONTRATADOS (B): %', 
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_qt_itens_contratados;

    if v_qt_itens_contratados <> 0 then
      v_vr_calculo_indicador := v_qt_itens_atendidos / v_qt_itens_contratados;
    end if;

      --
      -- GRAVA INSUMOS DO CALCULO DO INDICADOR
      --
      delete from gct.gcttb331_insumos_indcdr_eqpe_previa
       where nu_fatura = p_nu_fatura
         and nu_equipe = p_nu_equipe
         and nu_tipo_grupo = v_nu_tipo_grupo
         and nu_contrato = v_nu_contrato
         and nu_tipo_indicador = v_nu_tipo_indicador;

      insert into gct.gcttb331_insumos_indcdr_eqpe_previa (
        nu_fatura,
        nu_equipe,
        nu_tipo_grupo,
        nu_contrato,
        nu_tipo_indicador,
        qt_itens_entregues,
        qt_itens_contratados,
        vr_calculo_indicador,
        dh_geracao_indicador_equipe
      ) values (
        p_nu_fatura,
        p_nu_equipe,
        v_nu_tipo_grupo,
        v_nu_contrato,
        v_nu_tipo_indicador,
        v_qt_itens_atendidos,
        v_qt_itens_contratados,
        v_vr_calculo_indicador,
        current_timestamp
      );

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IE - Efetividade (Suporte) - VALOR INDICADOR (A/B): %/% = %', 
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_qt_itens_atendidos, v_qt_itens_contratados, v_vr_calculo_indicador;

    PERFORM gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe, p_nu_fatura, p_dt_referencia, v_nu_tipo_indicador, v_vr_calculo_indicador, 'S');
  end if;

  return v_vr_calculo_indicador;

END;
$function$;

alter function gct.gctfn190_indcdr_eftvdde_suporte_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric) owner to gct;



--------------------------------------------------------------------------------
-- -- gctfn191_indcdr_turnover_equipe_previa
-- --------------------------------------------------------------------------------

-- drop function if exists gct.gctfn191_indcdr_turnover_equipe_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);

CREATE OR REPLACE FUNCTION gct.gctfn191_indcdr_turnover_equipe_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$

/**

RELEASE NOTES

STRY00211349: SIGCT - Relatório de Indicadores contrato unificado

*/

DECLARE

  v_nu_tipo_indicador numeric;
  v_nu_tipo_grupo numeric;
  v_sg_tipo_indicador varchar;
  v_no_tipo_indicador varchar;
  v_nu_contrato numeric;
  v_no_tipo_grupo varchar;
  v_co_equipe varchar;

  v_dt_inicio_indicador date;
  v_dt_final_indicador date;
  v_dt_inicio_trimestre_indicador date;
  v_dt_final_trimestre_indicador date;
  v_vr_calculo_indicador numeric := 0::numeric;

  v_sql text;

BEGIN

  --
  -- DETERMINANDO O PERIODO A SER CALCULADO OU DATA FINAL DO INDICADOR
  --
  v_dt_inicio_indicador = date_trunc('month', p_dt_referencia::date) - interval '1 month';
  v_dt_final_indicador := date_trunc('month', p_dt_referencia::date) - interval '1 day';  

  select
    ti.nu_tipo_indicador,
    trim(ti.sg_tipo_indicador),
    ti.no_tipo_indicador
  into 
    v_nu_tipo_indicador,
    v_sg_tipo_indicador,
    v_no_tipo_indicador
  from
    gct.gcttb010_contrato c
    inner join gct.gcttb087_equipe e on e.nu_contrato = c.nu_contrato
    inner join gct.gcttb033_grupo_contrato gc on (
      gc.nu_contrato = e.nu_contrato
      and gc.nu_tipo_grupo = e.nu_tipo_grupo
    )
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = gc.nu_tipo_grupo
    inner join gct.gcttb115_grupo_indicador gi on (
      gi.nu_tipo_grupo = gc.nu_tipo_grupo
      and gi.nu_contrato = gc.nu_contrato
    )
    inner join gct.gcttb112_tipo_indicador ti on ( 
      ti.nu_tipo_indicador = gi.nu_tipo_indicador
      and ti.sg_tipo_indicador = 'IT'
    )
  where
    e.nu_equipe = p_nu_equipe;

  select 
    e.nu_contrato,
    e.co_equipe,
    tg.nu_tipo_grupo,
    tg.no_tipo_grupo
  into
    v_nu_contrato,
    v_co_equipe,
    v_nu_tipo_grupo,
    v_no_tipo_grupo 
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  where
    e.nu_equipe = p_nu_equipe;

  if(v_sg_tipo_indicador is null) then
    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % | % GRUPO: % | O INDICADOR IT(Turnover) NAO FOI CONFIGURADO PARA O GRUPO.', 
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo;
    return v_vr_calculo_indicador;  
  end if;

  --
  -- TURNOVER EH UM INDICADOR DA CONTRATADA, NAO VAMOS CALCULAR, SOMENTE RECUPERAR
  --
  v_sql := '
    select
      vic.dt_inicio_indicador,
      vic.dt_final_indicador,
      vic.vr_calculo_indicador
    from
      gct.gcttb269_valor_indicador_contratada vic
      inner join gct.gcttb087_equipe e on e.nu_contrato = vic.nu_contrato
    where
      e.nu_equipe = $1
      and vic.nu_tipo_indicador = $2
      and $3 between vic.dt_inicio_indicador and coalesce(vic.dt_final_indicador,$4)';

  execute v_sql 
    using p_nu_equipe, v_nu_tipo_indicador, v_dt_final_indicador, '9999-12-31'::date
     into v_dt_inicio_trimestre_indicador, v_dt_final_trimestre_indicador, v_vr_calculo_indicador;

  if v_vr_calculo_indicador is null then  
    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IT - Turnover | O INDICADOR NAO FOI CALCULADO PARA A DATA REFERENCIA: %', 
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_dt_final_indicador;
  end if;

  if v_vr_calculo_indicador is NOT null then  

      --
      -- GRAVA INSUMOS DO CALCULO DO INDICADOR
      --
      delete from gct.gcttb331_insumos_indcdr_eqpe_previa
        where nu_fatura = p_nu_fatura
          and nu_equipe = p_nu_equipe
          and nu_tipo_grupo = v_nu_tipo_grupo
          and nu_contrato = v_nu_contrato
          and nu_tipo_indicador = v_nu_tipo_indicador;

      insert into gct.gcttb331_insumos_indcdr_eqpe_previa (
        nu_fatura,
        nu_equipe,
        nu_tipo_grupo,
        nu_contrato,
        nu_tipo_indicador,
        dt_inicio_indicador,
        dt_final_indicador,
        vr_calculo_indicador,
        dh_geracao_indicador_equipe
      ) values (
        p_nu_fatura,
        p_nu_equipe,
        v_nu_tipo_grupo,
        v_nu_contrato,
        v_nu_tipo_indicador,
        v_dt_inicio_trimestre_indicador,
        v_dt_final_trimestre_indicador,
        v_vr_calculo_indicador,
        current_timestamp
      );

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IT - Turnover | PERIODO: % a %', 
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_dt_inicio_indicador, v_dt_final_indicador;

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IT - Turnover | PERIODO INDICADOR (TRIMESTRE): % A %', 
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_dt_inicio_trimestre_indicador, v_dt_final_trimestre_indicador;

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IT - Turnover | VALOR INDICADOR CONTRATADA: %', 
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_vr_calculo_indicador;

    PERFORM gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe, p_nu_fatura, p_dt_referencia, v_nu_tipo_indicador, v_vr_calculo_indicador);

  end if;

  return v_vr_calculo_indicador;

END;
$function$;

alter function gct.gctfn191_indcdr_turnover_equipe_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric) owner to gct;



--------------------------------------------------------------------------------
-- -- gctfn192_calcular_fator_nivel_servico_previa
-- --------------------------------------------------------------------------------

-- drop function if exists gct.gctfn192_calcular_fator_nivel_servico_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);

CREATE OR REPLACE FUNCTION gct.gctfn192_calcular_fator_nivel_servico_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$

/**

RELEASE NOTES

STRY00211349: SIGCT - Relatório de Indicadores contrato unificado

*/

DECLARE

  v_nu_tipo_indicador numeric;
  v_nu_tipo_grupo numeric;
  v_sg_tipo_indicador varchar;
  v_no_tipo_indicador varchar;
  v_nu_contrato numeric;
  v_no_tipo_grupo varchar;
  v_co_equipe varchar;

  v_vr_faixa_fns numeric;
  v_qt_faixa_fns numeric;

  v_dt_inicio_indicador date;
  v_dt_final_indicador date;
  v_vr_calculo_indicador numeric := 0::numeric;

  v_sql text;

  insumo record;
				
BEGIN

  --
  -- DETERMINANDO O PERIODO A SER CALCULADO
  --
  v_dt_inicio_indicador = date_trunc('month', p_dt_referencia::date) - interval '1 month';
  v_dt_final_indicador := date_trunc('month', p_dt_referencia::date) - interval '1 day' + time '23:59:59';

  select
    ti.nu_tipo_indicador,
    trim(ti.sg_tipo_indicador),
    ti.no_tipo_indicador
  into 
    v_nu_tipo_indicador,
    v_sg_tipo_indicador,
    v_no_tipo_indicador
  from
    gct.gcttb010_contrato c
    inner join gct.gcttb087_equipe e on e.nu_contrato = c.nu_contrato
    inner join gct.gcttb033_grupo_contrato gc on (
      gc.nu_contrato = e.nu_contrato
      and gc.nu_tipo_grupo = e.nu_tipo_grupo
    )
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = gc.nu_tipo_grupo
    inner join gct.gcttb115_grupo_indicador gi on (
      gi.nu_tipo_grupo = gc.nu_tipo_grupo
      and gi.nu_contrato = gc.nu_contrato
    )
    inner join gct.gcttb112_tipo_indicador ti on ( 
      ti.nu_tipo_indicador = gi.nu_tipo_indicador
      and ti.sg_tipo_indicador = 'FNS'
    )
  where
    e.nu_equipe = p_nu_equipe;

  select 
    e.nu_contrato,
    e.co_equipe,
    tg.nu_tipo_grupo,
    tg.no_tipo_grupo
  into
    v_nu_contrato,
    v_co_equipe,
    v_nu_tipo_grupo,
    v_no_tipo_grupo 
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  where
    e.nu_equipe = p_nu_equipe;

  if(v_sg_tipo_indicador is null) then
    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % | % GRUPO: % | INDICADOR FNS - Fator de Nivel de Servico - NAO FOI CONFIGURADO PARA O GRUPO.', 
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo;
    return v_vr_calculo_indicador;  
  end if;

  v_vr_faixa_fns := 0;
  v_qt_faixa_fns := 0;

  v_sql := '
    select
      ti.nu_tipo_indicador,
      ti.sg_tipo_indicador,
      ti.no_tipo_indicador,
      vie.vr_faixa_fns
    from
      gct.gcttb330_valor_indcdr_eqpe_previa vie
      inner join gct.gcttb102_fatura f on f.nu_fatura = vie.nu_fatura
      inner join gct.gcttb087_equipe e on e.nu_equipe = vie.nu_equipe
      inner join gct.gcttb115_grupo_indicador gi on (
        gi.nu_contrato = e.nu_contrato
        and gi.nu_tipo_grupo = e.nu_tipo_grupo
        and gi.nu_tipo_indicador = vie.nu_tipo_indicador
        and gi.ic_aplica_indicador = $1
        and gi.ic_compoe_fns = $2
      )
      inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = vie.nu_tipo_indicador
    where
      vie.nu_equipe = $3
      and vie.nu_fatura = $4
      and vie.nu_tipo_indicador in (36,37,38,39,40)
      and vie.vr_faixa_fns is not null';

  RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | FNS - Fator de Nivel de Servico | PERIODO: % a %', 
    p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_dt_inicio_indicador, v_dt_final_indicador;

  for insumo in execute v_sql using 'N', 'S', p_nu_equipe, p_nu_fatura loop
    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | FNS - Fator de Nivel de Servico | INDICADOR: % % | FAIXA FNS: %', 
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, insumo.nu_tipo_indicador, trim(insumo.sg_tipo_indicador), insumo.vr_faixa_fns;

    v_vr_faixa_fns := v_vr_faixa_fns + insumo.vr_faixa_fns;
    v_qt_faixa_fns := v_qt_faixa_fns + 1;
  end loop;

  if v_nu_tipo_indicador is not null then
    
    if v_qt_faixa_fns <> 0 then 
      v_vr_calculo_indicador := v_vr_faixa_fns / v_qt_faixa_fns;
    end if;

    --
    -- GRAVA INSUMOS DO CALCULO DO INDICADOR
    --
    delete from gct.gcttb331_insumos_indcdr_eqpe_previa
      where nu_fatura = p_nu_fatura
        and nu_equipe = p_nu_equipe
        and nu_tipo_grupo = v_nu_tipo_grupo
        and nu_contrato = v_nu_contrato
        and nu_tipo_indicador = v_nu_tipo_indicador;

    insert into gct.gcttb331_insumos_indcdr_eqpe_previa (
      nu_fatura,
      nu_equipe,
      nu_tipo_grupo,
      nu_contrato,
      nu_tipo_indicador,
      vr_faixa_fns,
      qt_faixa_fns,
      vr_calculo_indicador,
      dh_geracao_indicador_equipe
    ) values (
      p_nu_fatura,
      p_nu_equipe,
      v_nu_tipo_grupo,
      v_nu_contrato,
      v_nu_tipo_indicador,
      v_vr_faixa_fns,
      v_qt_faixa_fns,
      v_vr_calculo_indicador,
      current_timestamp
    );

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | FNS - Fator de Nivel de Servico | VALOR INDICADOR (%/%): %', 
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_vr_faixa_fns, v_qt_faixa_fns, v_vr_calculo_indicador;

  end if;

  PERFORM gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe, p_nu_fatura, p_dt_referencia, v_nu_tipo_indicador, v_vr_calculo_indicador, 'N');

  return v_vr_calculo_indicador;

END;
$function$;

alter function gct.gctfn192_calcular_fator_nivel_servico_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric) owner to gct;



--------------------------------------------------------------------------------
-- -- gctfn193_indcdr_efivdde_previa
--------------------------------------------------------------------------------

-- drop function if exists gct.gctfn193_indcdr_efivdde_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);

CREATE OR REPLACE FUNCTION gct.gctfn193_indcdr_efivdde_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$

/**

RELEASE NOTES

STRY00211349: SIGCT - Relatório de Indicadores contrato unificado

*/

DECLARE

  v_nu_tipo_indicador numeric;
  v_nu_tipo_grupo numeric;
  v_sg_tipo_indicador varchar;
  v_no_tipo_indicador varchar;
  v_nu_contrato numeric;
  v_no_tipo_grupo varchar;
  v_co_equipe varchar;
  v_qt_itens_atendidos numeric;
  v_qt_itens_contratados numeric;

  v_vr_calculo_indicador numeric := 0::numeric;
  v_dt_inicio_indicador timestamp;
  v_dt_final_indicador timestamp;

  v_nu_fatura numeric;
  v_de_fatura varchar;
  v_dt_inicio_fatura date;
  v_dt_final_fatura date;

  v_sql text;

  sprint record;
  v_qt_sprints numeric;
  v_vr_efetividade_sprint numeric;
  v_vr_efetividade numeric;

BEGIN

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
    and f.nu_fatura = p_nu_fatura;

  v_nu_tipo_indicador := 36;  -- FIXO CONFORME CARGA FEITA

  select
    trim(ti.sg_tipo_indicador),
    ti.no_tipo_indicador
  into
    v_sg_tipo_indicador,
    v_no_tipo_indicador
  from
    gct.gcttb010_contrato c
    inner join gct.gcttb087_equipe e on e.nu_contrato = c.nu_contrato
    inner join gct.gcttb033_grupo_contrato gc on (
      gc.nu_contrato = e.nu_contrato
      and gc.nu_tipo_grupo = e.nu_tipo_grupo
    )
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = gc.nu_tipo_grupo
    inner join gct.gcttb115_grupo_indicador gi on (
      gi.nu_tipo_grupo = gc.nu_tipo_grupo
      and gi.nu_contrato = gc.nu_contrato
    )
    inner join gct.gcttb112_tipo_indicador ti on (
      ti.nu_tipo_indicador = gi.nu_tipo_indicador
      and ti.nu_tipo_indicador = v_nu_tipo_indicador
    )
  where
    e.nu_equipe = p_nu_equipe;

  select
    e.nu_contrato,
    e.co_equipe,
    tg.nu_tipo_grupo,
    tg.no_tipo_grupo
  into
    v_nu_contrato,
    v_co_equipe,
    v_nu_tipo_grupo,
    v_no_tipo_grupo
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  where
    e.nu_equipe = p_nu_equipe;

  if(v_sg_tipo_indicador is null) then
    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | INDICADOR IE - Efetividade (Desenvolvimento) - NAO FOI CONFIGURADO PARA O GRUPO.',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo;
    return v_vr_calculo_indicador;
  end if;

  --
  -- DESENVOLVIMENTO
  --
  --
  -- IE = (Somatorio(((Quantidade_Itens_Prontos_Sprint1 / Quantidade_Itens_Backlog_Sprint1) +
  --        (Quantidade_Itens_Prontos_SprintN / Quantidade_Itens_Backlog_SprintN))) /
  --                                       N(quantidade de sprints)
  --

  --
  -- Sprints no periodo
  --
  v_sql := '
    select
      cct.nu_equipe,
      cct.nu_ciclo_trabalho,
      cct.co_ciclo_trabalho,
      cct.dt_inicio_ciclo_trabalho,
      cct.nu_situacao_ciclo_trabalho,
      cct.dt_alvo_ciclo_trabalho
    from
      gct.gcttb087_equipe e
      inner join gct.gcttb088_ciclo_trabalho cct on (
        cct.nu_equipe = e.nu_equipe
      )
    where
      e.nu_contrato = $1
      and e.nu_equipe = $2
      and cct.nu_situacao_ciclo_trabalho in (1, 2)
      and cast(cct.dt_alvo_ciclo_trabalho as date) between $3 and $4';

  RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IE - Efetividade (Desenvolvimento) - PERIODO FATURAMENTO: % a % (%)',
    p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_dt_inicio_fatura, v_dt_final_fatura, v_de_fatura;

  v_qt_sprints := 0;
  v_vr_efetividade := 0;

  FOR sprint IN EXECUTE v_sql USING v_nu_contrato, p_nu_equipe, v_dt_inicio_fatura, v_dt_final_fatura LOOP

    v_vr_efetividade_sprint := 0;

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IE - Efetividade (Desenvolvimento) - SPRINT: % DT INICIO: % SITUACAO: % DT. ALVO: %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo,
      SUBSTR(sprint.co_ciclo_trabalho,0,10), sprint.dt_inicio_ciclo_trabalho::DATE,
      sprint.nu_situacao_ciclo_trabalho, sprint.dt_alvo_ciclo_trabalho::DATE;

    --
    -- Quantidade_Itens_Atendidos
    --
    -- entregues com data efetiva informada
    --
    v_sql := '
      select
        count(distinct s.co_solicitacao)
      from
        gct.gcttb086_solicitacao_equipe se
        inner join gct.gcttb087_equipe e on e.nu_equipe = se.nu_equipe
        inner join gct.gcttb088_ciclo_trabalho cct on (
          cct.nu_equipe = se.nu_equipe
          and cct.nu_ciclo_trabalho = se.nu_ciclo_trabalho
        )
        inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
        inner join gct.gcttb191_servico_entregue se1 on (
          s.nu_situacao_solicitacao = se1.nu_situacao_atendimento
          and se1.nu_contrato = e.nu_contrato
          and se1.nu_tipo_grupo = e.nu_tipo_grupo
          and se1.nu_tipo_indicador = $1
        )
        inner join gct.gcttb055_servico_contrato sc on (
          sc.nu_contrato = e.nu_contrato
          and sc.nu_tipo_grupo = e.nu_tipo_grupo
          and sc.nu_tipo_servico = se.nu_tipo_servico
        )
      where
        e.nu_contrato = $2
        and e.nu_equipe = $3
        and sc.ic_servico_compoe_calculo_fns = $4
        and se.co_falha_solicitacao = $5
        and cct.nu_ciclo_trabalho = $6
        and s.dh_efetiva is not null
        and cast(s.dh_efetiva as date) <= $7';

    execute v_sql
      using v_nu_tipo_indicador, v_nu_contrato, p_nu_equipe, 'S', 'NF', sprint.nu_ciclo_trabalho, v_dt_final_fatura
      into v_qt_itens_atendidos;

    --
    -- Quantidade_Itens_Backlog
    --
    -- contratados não importando se possui data efetiva
    v_sql := '
      select
        count(distinct s.co_solicitacao)
      from
        gct.gcttb086_solicitacao_equipe se
        inner join gct.gcttb087_equipe e on e.nu_equipe = se.nu_equipe
        inner join gct.gcttb088_ciclo_trabalho cct on (
          cct.nu_equipe = se.nu_equipe
          and cct.nu_ciclo_trabalho = se.nu_ciclo_trabalho
        )
        inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
        inner join gct.gcttb192_servico_contratado se1 on (
          s.nu_situacao_solicitacao = se1.nu_situacao_atendimento
          and se1.nu_contrato = e.nu_contrato
          and se1.nu_tipo_grupo = e.nu_tipo_grupo
          and se1.nu_tipo_indicador = $1
        )
        inner join gct.gcttb055_servico_contrato sc on (
          sc.nu_contrato = e.nu_contrato
          and sc.nu_tipo_grupo = e.nu_tipo_grupo
          and sc.nu_tipo_servico = se.nu_tipo_servico
        )
      where
        e.nu_contrato = $2
        and e.nu_equipe = $3
        and sc.ic_servico_compoe_calculo_fns = $4
        and se.co_falha_solicitacao = $5
        and cct.nu_ciclo_trabalho = $6';

    execute v_sql
      using v_nu_tipo_indicador, v_nu_contrato, p_nu_equipe, 'S', 'NF', sprint.nu_ciclo_trabalho
      into v_qt_itens_contratados;

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IE - Efetividade (Desenvolvimento) - SPRINT: % QT. PRONTOS: % QT. BACKLOG: %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, SUBSTR(sprint.co_ciclo_trabalho,0,10),
        v_qt_itens_atendidos, v_qt_itens_contratados;

    if v_qt_itens_contratados > 0 then

      v_qt_sprints := v_qt_sprints + 1;
      v_vr_efetividade_sprint := v_qt_itens_atendidos / v_qt_itens_contratados;
      v_vr_efetividade := v_vr_efetividade + v_vr_efetividade_sprint;

      --
      -- GRAVA INSUMOS DO CALCULO DO INDICADOR
      --
      delete from gct.gcttb331_insumos_indcdr_eqpe_previa
       where nu_fatura = p_nu_fatura
         and nu_equipe = p_nu_equipe
         and nu_tipo_grupo = v_nu_tipo_grupo
         and nu_contrato = v_nu_contrato
         and nu_tipo_indicador = v_nu_tipo_indicador
         and nu_ciclo_trabalho = sprint.nu_ciclo_trabalho;

      insert into gct.gcttb331_insumos_indcdr_eqpe_previa (
        nu_fatura,
        nu_equipe,
        nu_tipo_grupo,
        nu_contrato,
        nu_tipo_indicador,
        qt_itens_entregues,
        qt_itens_contratados,
        nu_ciclo_trabalho,
        vr_calculo_indicador,
        dh_geracao_indicador_equipe
      ) values (
        p_nu_fatura,
        p_nu_equipe,
        v_nu_tipo_grupo,
        v_nu_contrato,
        v_nu_tipo_indicador,
        v_qt_itens_atendidos,
        v_qt_itens_contratados,
        sprint.nu_ciclo_trabalho,
        v_vr_efetividade_sprint,
        current_timestamp
      );

      PERFORM gct.gctfn394_registrar_valor_indicador_ciclo_trabalho_previa(p_nu_fatura, p_nu_equipe,
        sprint.nu_ciclo_trabalho, v_nu_tipo_grupo, v_nu_tipo_indicador, v_vr_efetividade_sprint);

      RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IE - Efetividade (Desenvolvimento) - SPRINT: % EFETIVIDADE (A / B) : (% / %) = %',
        p_nu_equipe, v_co_equipe, v_no_tipo_grupo, SUBSTR(sprint.co_ciclo_trabalho,0,10),
          v_qt_itens_atendidos, v_qt_itens_contratados, v_vr_efetividade_sprint;

    end if;

  END LOOP;

  v_vr_calculo_indicador := 1::numeric;

  if v_nu_tipo_indicador is not null then

    if v_qt_sprints <> 0 then
      v_vr_calculo_indicador := v_vr_efetividade / v_qt_sprints;
    end if;

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IE - Efetividade (Desenvolvimento) - VALOR INDICADOR SOMA(A / B) / QT. SPRINTS : (% / %) = %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_vr_efetividade, v_qt_sprints, v_vr_calculo_indicador;

    PERFORM gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe, p_nu_fatura, p_dt_referencia, v_nu_tipo_indicador, v_vr_calculo_indicador, 'S');
  end if;

  return v_vr_calculo_indicador;

END;
$function$;

alter function gct.gctfn193_indcdr_efivdde_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric) owner to gct;


--------------------------------------------------------------------------------
-- -- gctfn194_indcdr_prdtvdde_previa
--------------------------------------------------------------------------------

-- drop function if exists gct.gctfn194_indcdr_prdtvdde_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);

CREATE OR REPLACE FUNCTION gct.gctfn194_indcdr_prdtvdde_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$

/**

RELEASE NOTES

STRY00211349: SIGCT - Relatório de Indicadores contrato unificado

*/

DECLARE

  v_nu_tipo_indicador numeric;
  v_nu_tipo_grupo numeric;
  v_sg_tipo_indicador varchar;
  v_no_tipo_indicador varchar;
  v_nu_contrato numeric;
  v_no_tipo_grupo varchar;
  v_co_equipe varchar;
  v_qt_tamanho_sprints numeric;
  v_qt_solicitacoes numeric;
  v_produtividade_esperada numeric;
  v_qt_membros numeric;
  v_qt_dias_trabalhados numeric;
  v_qt_dias_trabalhados_media numeric;
  v_qt_dias_trabalhados_defeito numeric;
  v_qt_defeitos numeric;
  v_qt_dias_trabalhados_liquido numeric;
  v_qt_dias_uteis_ajustado numeric;
  v_qt_dias_uteis numeric;

  v_vr_calculo_indicador numeric := 0::numeric;
  v_dt_inicio_indicador timestamp;
  v_dt_final_indicador timestamp;
  v_vr_limite_minimo_indicador numeric;
  v_vr_limite_maximo_indicador numeric;

  v_nu_fatura numeric;
  v_de_fatura varchar;
  v_dt_inicio_fatura date;
  v_dt_final_fatura date;

  v_dt_considerar_fns date;

  v_sql text;

BEGIN

  --
  -- PERIODO DE FATURAMENTO
  --
  select
    f.nu_fatura,
    f.de_fatura,
    f.dt_inicio_fatura,
    f.dt_final_fatura,
    e.dt_considerar_fns
  into
    v_nu_fatura,
    v_de_fatura,
    v_dt_inicio_fatura,
    v_dt_final_fatura,
    v_dt_considerar_fns
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
    inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
    inner join gct.gcttb102_fatura f on f.nu_faturamento = c.nu_faturamento and f.co_sitio = ai.co_sitio
  where
    e.nu_equipe = p_nu_equipe
    and f.nu_fatura = p_nu_fatura;

  select
    ti.nu_tipo_indicador,
    trim(ti.sg_tipo_indicador) as sg_tipo_indicador,
    ti.no_tipo_indicador,
    gi.vr_limite_minimo_indicador,
    gi.vr_limite_maximo_indicador
  into
    v_nu_tipo_indicador,
    v_sg_tipo_indicador,
    v_no_tipo_indicador,
    v_vr_limite_minimo_indicador,
    v_vr_limite_maximo_indicador
  from
    gct.gcttb010_contrato c
    inner join gct.gcttb087_equipe e on e.nu_contrato = c.nu_contrato
    inner join gct.gcttb033_grupo_contrato gc on (
      gc.nu_contrato = e.nu_contrato
      and gc.nu_tipo_grupo = e.nu_tipo_grupo
    )
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = gc.nu_tipo_grupo
    inner join gct.gcttb115_grupo_indicador gi on (
      gi.nu_tipo_grupo = gc.nu_tipo_grupo
      and gi.nu_contrato = gc.nu_contrato
    )
    inner join gct.gcttb112_tipo_indicador ti on (
      ti.nu_tipo_indicador = gi.nu_tipo_indicador
      and ti.sg_tipo_indicador = 'IP'
    )
  where
    e.nu_equipe = p_nu_equipe;

  select
    e.nu_contrato,
    e.co_equipe,
    tg.nu_tipo_grupo,
    tg.no_tipo_grupo
  into
    v_nu_contrato,
    v_co_equipe,
    v_nu_tipo_grupo,
    v_no_tipo_grupo
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  where
    e.nu_equipe = p_nu_equipe;

  if(v_sg_tipo_indicador is null) then
    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IP - Produtividade - NAO FOI CONFIGURADO PARA O GRUPO.',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo;
    return v_vr_calculo_indicador;
  end if;

  --
  -- DESENVOLVIMENTO
  --
  --
  -- IP = Pontos_Funcao / ( Colaboradores * PE * Dias_Uteis )
  --

  --
  -- Quantidade de Pontos de Funcao
  --
  -- desconsiderar solicitacoes de defeito e corretiva
  -- Tipos: DEFEITO, MANUTENÇÃO CORRETIVA, MANUTENCAO CORRETIVA
  --
  v_sql := '
    select
      sum(se.nu_tamanho_servico),
      count(*)
    from
      gct.gcttb086_solicitacao_equipe se
      inner join gct.gcttb087_equipe e on e.nu_equipe = se.nu_equipe
      inner join gct.gcttb088_ciclo_trabalho cct on (
        cct.nu_equipe = se.nu_equipe
        and cct.nu_ciclo_trabalho = se.nu_ciclo_trabalho
      )
      inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
      inner join gct.gcttb191_servico_entregue se1 on (
        s.nu_situacao_solicitacao = se1.nu_situacao_atendimento
        and se1.nu_contrato = e.nu_contrato
        and se1.nu_tipo_grupo = e.nu_tipo_grupo
        and se1.nu_tipo_indicador = $7
      )
      inner join gct.gcttb055_servico_contrato sc on (
        sc.nu_contrato = e.nu_contrato
        and sc.nu_tipo_grupo = e.nu_tipo_grupo
        and sc.nu_tipo_servico = se.nu_tipo_servico
      )
    where
      e.nu_contrato = $1
      and se.nu_equipe = $2
      and sc.ic_servico_compoe_calculo_fns = $3
      and se.co_falha_solicitacao = $4
      and s.dh_efetiva is NOT null
      and cct.nu_situacao_ciclo_trabalho in (1, 2)
      and upper(s.de_tipo_solicitacao) NOT in (''DEFEITO'', ''MANUTENÇÃO CORRETIVA'', ''MANUTENCAO CORRETIVA'')
      and cct.dt_alvo_ciclo_trabalho::date between $5::date and $6::date';

  execute v_sql
    using v_nu_contrato, p_nu_equipe, 'S', 'NF', v_dt_inicio_fatura, v_dt_final_fatura, v_nu_tipo_indicador
     into v_qt_tamanho_sprints, v_qt_solicitacoes;

  --
  -- Quantidade efetiva de membros
  --
  v_sql := '
    select
      sum(
        gct.gctfn305_dias_entre_data(
          case
            when a.dt_inicio_membro < $1 then $1
            else a.dt_inicio_membro
          end,
          case
            when a.dt_fim_membro is null or a.dt_fim_membro > $2 then $2
            else a.dt_fim_membro
          end,
          ai.co_sitio,
          gc.ic_dias_calculo_pagamento
        )
      ),
      sum(
        gct.gctfn305_dias_entre_data(
          case
            when a.dt_inicio_membro < $1 then $1
            else a.dt_inicio_membro
          end,
          case
            when a.dt_fim_membro is null or a.dt_fim_membro > $2 then $2
            else a.dt_fim_membro
          end,
          ai.co_sitio,
          gc.ic_dias_calculo_pagamento
        )
        /
        gct.gctfn305_dias_entre_data($1, $2, ai.co_sitio, gc.ic_dias_calculo_pagamento)
      )
    from
      gct.gcttb419_vigencia_membros_equipe a
      inner join gct.gcttb087_equipe e on e.nu_equipe = a.nu_equipe
      inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
      inner join gct.gcttb033_grupo_contrato gc on gc.nu_contrato = e.nu_contrato and gc.nu_tipo_grupo = e.nu_tipo_grupo
      inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
    where
      e.nu_contrato = $3
      and a.nu_equipe = $4
      and coalesce(a.ic_membro_excluido, ''N'') = ''N''
      and a.dt_inicio_membro <= $2
      and (
        a.dt_fim_membro is null
        or
        a.dt_fim_membro >= $1
      )';

  EXECUTE v_sql
    USING v_dt_inicio_fatura, v_dt_final_fatura, v_nu_contrato, p_nu_equipe
     INTO v_qt_dias_trabalhados, v_qt_membros;

  v_qt_dias_trabalhados_media := 0;
  if coalesce(v_qt_membros,0) <> 0 then
    v_qt_dias_trabalhados_media := coalesce(v_qt_dias_trabalhados,0) / v_qt_membros;
  end if;

  --
  -- Quantidade de dias trabalhados em solicitacoes de defeito/corretiva
  -- Premissa: os defeitos sao atendidos por uma unica pessoa da equipe.
  -- Assim, E considera os dias uteis distintos das solicitacoes (sem sobrepor periodos).
  --
  v_sql := '
    with feriados as (
      select f.dt_feriado::date as dt_feriado
      from gct.gctvw026_feriado f
      inner join gct.gcttb003_codigo_sitio cs on cs.sg_uf = f.sg_uf_l22
      where cs.co_sitio = ''BR''
      union
      select f.dt_feriado::date
      from gct.gctvw026_feriado f
      where f.sg_uf_l22 is null
    ),
    solicitacoes as (
      select distinct
        s.co_solicitacao,
        case
          when s.dh_inicio is not null and s.dh_inicio::date < $5::date then $5::date
          else s.dh_inicio::date
        end as dt_inicio,
        s.dh_prevista::date as dt_fim
      from
        gct.gcttb086_solicitacao_equipe se
        inner join gct.gcttb087_equipe e on e.nu_equipe = se.nu_equipe
        inner join gct.gcttb088_ciclo_trabalho cct on (
          cct.nu_equipe = se.nu_equipe
          and cct.nu_ciclo_trabalho = se.nu_ciclo_trabalho
        )
        inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
        inner join gct.gcttb191_servico_entregue se1 on (
          s.nu_situacao_solicitacao = se1.nu_situacao_atendimento
          and se1.nu_contrato = e.nu_contrato
          and se1.nu_tipo_grupo = e.nu_tipo_grupo
          and se1.nu_tipo_indicador = $7
        )
        inner join gct.gcttb055_servico_contrato sc on (
          sc.nu_contrato = e.nu_contrato
          and sc.nu_tipo_grupo = e.nu_tipo_grupo
          and sc.nu_tipo_servico = se.nu_tipo_servico
        )
      where
        e.nu_contrato = $1
        and se.nu_equipe = $2
        and sc.ic_servico_compoe_calculo_fns = $3
        and se.co_falha_solicitacao = $4
        and cct.nu_situacao_ciclo_trabalho in (1, 2)
        and cast(cct.dt_alvo_ciclo_trabalho as date) between $5::date and $6::date
        and upper(s.de_tipo_solicitacao) in (''DEFEITO'', ''MANUTENÇÃO CORRETIVA'', ''MANUTENCAO CORRETIVA'')
        and s.dh_prevista is not null
    ),
    dias as (
      select
        s.co_solicitacao,
        generate_series(
          s.dt_inicio,
          s.dt_fim,
          interval ''1 day''
        )::date as dia
      from solicitacoes s
      where s.dt_inicio is not null
        and s.dt_fim >= s.dt_inicio
    )
    select
      count(distinct d.dia),
      count(distinct d.co_solicitacao)
    from dias d
    where extract(dow from d.dia) not in (0,6)
      and not exists (
        select 1
        from feriados f
        where f.dt_feriado = d.dia
      )';

  EXECUTE v_sql
    USING v_nu_contrato, p_nu_equipe, 'S', 'NF', v_dt_inicio_fatura, v_dt_final_fatura, v_nu_tipo_indicador
     INTO v_qt_dias_trabalhados_defeito, v_qt_defeitos;

  if v_qt_dias_trabalhados_defeito > 0 then
    v_qt_dias_trabalhados_defeito := ceil(v_qt_dias_trabalhados_defeito);
  end if;

  --
  -- Produtividade esperada
  --
  v_produtividade_esperada := gct.gctfn142_recuperar_vr_fator_produtividade(v_dt_considerar_fns, v_dt_final_fatura);

  --
  -- Quantidade de dias uteis
  --
  v_sql := '
    select
      gct.gctfn305_dias_entre_data($1, $2, ai.co_sitio, gc.ic_dias_calculo_pagamento)
    from
      gct.gcttb087_equipe e
      inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
      inner join gct.gcttb033_grupo_contrato gc on gc.nu_contrato = e.nu_contrato and gc.nu_tipo_grupo = e.nu_tipo_grupo
      inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
    where
      e.nu_contrato = $3
      and e.nu_equipe = $4';

  EXECUTE v_sql
    USING v_dt_inicio_fatura, v_dt_final_fatura, v_nu_contrato, p_nu_equipe
     INTO v_qt_dias_uteis;

  v_vr_calculo_indicador := 0::numeric;

  RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IP - Produtividade - PERIODO FATURAMENTO: % a % (%)',
    p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_dt_inicio_fatura, v_dt_final_fatura, v_de_fatura;
  RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IP - Produtividade - QT. ITENS COM CONTAGEM: % QT. PONTOS DE FUNCAO (A): %',
    p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_qt_solicitacoes, coalesce(v_qt_tamanho_sprints,0);

  if v_nu_tipo_indicador is not null and coalesce(v_qt_solicitacoes,0) > 0 then

    v_qt_dias_trabalhados_liquido := greatest(coalesce(v_qt_dias_trabalhados,0) - coalesce(v_qt_dias_trabalhados_defeito,0), 0);
    v_qt_dias_uteis_ajustado := 0;

    if coalesce(v_qt_membros,0) <> 0 then
      v_qt_dias_uteis_ajustado := v_qt_dias_trabalhados_liquido / v_qt_membros;
    end if;

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IP - Produtividade - QT. COLABORADORES (B): %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_qt_membros;

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IP - Produtividade - QT. DIAS TRABALHADOS (D): % | MEDIA DIAS TRABALHADOS (D/B): %/% = %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, coalesce(v_qt_dias_trabalhados,0), coalesce(v_qt_dias_trabalhados,0), v_qt_membros, coalesce(v_qt_dias_trabalhados_media,0);

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IP - Produtividade - QT. DEFEITOS (F): % | QT. DIAS TRABALHADOS DEFEITOS (E): %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, coalesce(v_qt_defeitos,0), coalesce(v_qt_dias_trabalhados_defeito,0);

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IP - Produtividade - QT. DIAS TRABALHADOS PF (D - E): % | QT. DIAS TRABALHADOS PF (AJUSTADO): (% - %)/% = %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, coalesce(v_qt_dias_trabalhados_liquido,0), coalesce(v_qt_dias_trabalhados,0), coalesce(v_qt_dias_trabalhados_defeito,0), v_qt_membros, v_qt_dias_uteis_ajustado;

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IP - Produtividade - PRODUTIVIDADE ESPERADA (PE): %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_produtividade_esperada;

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IP - Produtividade - QT. DIAS UTEIS (C): %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_qt_dias_uteis;

    if (v_qt_membros * v_produtividade_esperada * v_qt_dias_uteis_ajustado) <> 0 then
      v_vr_calculo_indicador := coalesce(v_qt_tamanho_sprints,0) / (v_qt_membros * v_produtividade_esperada * v_qt_dias_uteis_ajustado);
    end if;

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IP - Produtividade - VALOR INDICADOR A/(B * PE * (D - E)): %/(% * % * %) = %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, coalesce(v_qt_tamanho_sprints,0), v_qt_membros,
        v_produtividade_esperada, v_qt_dias_uteis_ajustado, v_vr_calculo_indicador;

    if trunc(v_vr_calculo_indicador,2) <= 0.30 then
      v_vr_calculo_indicador := 0.30;
        RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IP - Produtividade - VALOR INDICADOR <= 0.30, AJUSTADO PARA 0.30',
          p_nu_equipe, v_co_equipe, v_no_tipo_grupo;
    end if;

    if trunc(v_vr_calculo_indicador,2) >= 1.27 then
      v_vr_calculo_indicador := 1.27;
        RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IP - Produtividade - VALOR INDICADOR >= 1.27, AJUSTADO PARA 1.27',
          p_nu_equipe, v_co_equipe, v_no_tipo_grupo;
    end if;

    PERFORM gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe, p_nu_fatura, p_dt_referencia, v_nu_tipo_indicador, v_vr_calculo_indicador, 'N');

  else

    v_vr_calculo_indicador := 0.30;

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IP - Produtividade - AJUSTADO PARA 0.30',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo;

    PERFORM gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe, p_nu_fatura, p_dt_referencia, v_nu_tipo_indicador, v_vr_calculo_indicador, 'N');
  end if;

  --
  -- GRAVA INSUMOS DO CALCULO DO INDICADOR
  --
  delete from gct.gcttb331_insumos_indcdr_eqpe_previa
    where nu_fatura = p_nu_fatura
      and nu_equipe = p_nu_equipe
      and nu_tipo_grupo = v_nu_tipo_grupo
      and nu_contrato = v_nu_contrato
      and nu_tipo_indicador = v_nu_tipo_indicador;

  insert into gct.gcttb331_insumos_indcdr_eqpe_previa (
    nu_fatura,
    nu_equipe,
    nu_tipo_grupo,
    nu_contrato,
    nu_tipo_indicador,
    qt_itens_entregues,
    qt_dias_trabalho,
    qt_defeitos,
    qt_dias_trabalho_defeito,
    qt_dias_trabalho_pf,
    qt_membros,
    dt_inicio_indicador,
    dt_final_indicador,
    vr_produtividade_esperada,
    nu_tamanho_sprints,
    vr_calculo_indicador,
    dh_geracao_indicador_equipe
  ) values (
    p_nu_fatura,
    p_nu_equipe,
    v_nu_tipo_grupo,
    v_nu_contrato,
    v_nu_tipo_indicador,
    coalesce(v_qt_solicitacoes,0),
    coalesce(v_qt_dias_trabalhados,0),
    coalesce(v_qt_defeitos,0),
    coalesce(v_qt_dias_trabalhados_defeito,0),
    coalesce(v_qt_dias_trabalhados_liquido,0),
    v_qt_membros,
    v_dt_inicio_fatura,
    v_dt_final_fatura,
    v_produtividade_esperada,
    coalesce(v_qt_tamanho_sprints,0),
    v_vr_calculo_indicador,
    current_timestamp
  );

  return v_vr_calculo_indicador;

END;
$function$;

alter function gct.gctfn194_indcdr_prdtvdde_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric) owner to gct;


--------------------------------------------------------------------------------
-- -- gctfn195_indcdr_reducao_defeitos_previa
--------------------------------------------------------------------------------

-- drop function if exists gct.gctfn195_indcdr_reducao_defeitos_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);

CREATE OR REPLACE FUNCTION gct.gctfn195_indcdr_reducao_defeitos_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$

/**

RELEASE NOTES

STRY00211349: SIGCT - Relatório de Indicadores contrato unificado

*/

DECLARE

  v_nu_tipo_indicador numeric;
  v_nu_tipo_grupo numeric;
  v_sg_tipo_indicador varchar;
  v_no_tipo_indicador varchar;
  v_nu_contrato numeric;
  v_no_tipo_grupo varchar;
  v_co_equipe varchar;
  v_dt_inicio_indicador date;
  v_dt_final_indicador date;
  v_dt_inicio_fatura_anterior date;
  v_dt_final_fatura_anterior date;

  v_qt_itens_estoque numeric;
  v_qt_itens_estoque_anterior numeric;
  v_qt_itens_entregues numeric;
  v_qt_itens_entregues_anterior numeric;

  v_vr_calculo_indicador numeric := 0::numeric;

  v_nu_fatura numeric;
  v_de_fatura varchar;
  v_dt_inicio_fatura date;
  v_dt_final_fatura date;
  v_dt_considerar_fns date;

  v_sql text;

BEGIN

  --
  -- PERIODO DE FATURAMENTO
  --
  select
    f.nu_fatura,
    f.de_fatura,
    f.dt_inicio_fatura,
    f.dt_final_fatura,
    e.dt_considerar_fns
  into
    v_nu_fatura,
    v_de_fatura,
    v_dt_inicio_fatura,
    v_dt_final_fatura,
    v_dt_considerar_fns
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
    inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
    inner join gct.gcttb102_fatura f on f.nu_faturamento = c.nu_faturamento and f.co_sitio = ai.co_sitio
  where
    e.nu_equipe = p_nu_equipe
    and f.nu_fatura = p_nu_fatura;

  v_dt_inicio_fatura_anterior := v_dt_inicio_fatura - interval '1 month';
  v_dt_final_fatura_anterior  := v_dt_final_fatura - interval '1 month';

  select
    ti.nu_tipo_indicador,
    trim(ti.sg_tipo_indicador),
    ti.no_tipo_indicador
  into
    v_nu_tipo_indicador,
    v_sg_tipo_indicador,
    v_no_tipo_indicador
  from
    gct.gcttb010_contrato c
    inner join gct.gcttb087_equipe e on e.nu_contrato = c.nu_contrato
    inner join gct.gcttb033_grupo_contrato gc on (
      gc.nu_contrato = e.nu_contrato
      and gc.nu_tipo_grupo = e.nu_tipo_grupo
    )
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = gc.nu_tipo_grupo
    inner join gct.gcttb115_grupo_indicador gi on (
      gi.nu_tipo_grupo = gc.nu_tipo_grupo
      and gi.nu_contrato = gc.nu_contrato
    )
    inner join gct.gcttb112_tipo_indicador ti on (
      ti.nu_tipo_indicador = gi.nu_tipo_indicador
      and ti.sg_tipo_indicador = 'IQRD'
    )
  where
    e.nu_equipe = p_nu_equipe;

  select
    e.nu_contrato,
    e.co_equipe,
    tg.nu_tipo_grupo,
    tg.no_tipo_grupo
  into
    v_nu_contrato,
    v_co_equipe,
    v_nu_tipo_grupo,
    v_no_tipo_grupo
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  where
    e.nu_equipe = p_nu_equipe;

  if(v_sg_tipo_indicador is null) then
    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQRD (Reducao de defeitos) - NAO FOI CONFIGURADO PARA O GRUPO.',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo;
    return v_vr_calculo_indicador;
  end if;

  --
  -- Fator = (∑DPanterior + ∑DPatual) / (∑DP Corrigidosatual + ∑ DPanterior)
  --

  --
  -- Somatorio da quantidade de Defeitos em aberto ao fim do periodo
  --
  v_sql := '
    select
      count(distinct s.co_solicitacao)
    from
      gct.gcttb086_solicitacao_equipe se
      inner join gct.gcttb087_equipe e on e.nu_equipe = se.nu_equipe
      inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
      inner join gct.gcttb088_ciclo_trabalho cct on (
        cct.nu_equipe = se.nu_equipe
        and cct.nu_ciclo_trabalho = se.nu_ciclo_trabalho
      )
      inner join gct.gcttb192_servico_contratado se1 on (
        s.nu_situacao_solicitacao = se1.nu_situacao_atendimento
        and se1.nu_contrato = e.nu_contrato
        and se1.nu_tipo_grupo = e.nu_tipo_grupo
        and se1.nu_tipo_indicador = $1
      )
      inner join gct.gcttb055_servico_contrato sc on (
        sc.nu_contrato = e.nu_contrato
        and sc.nu_tipo_grupo = e.nu_tipo_grupo
        and sc.nu_tipo_servico = se.nu_tipo_servico
      )
    where
      se.nu_equipe = $2
      and cct.nu_situacao_ciclo_trabalho in (1, 2)
      and cast(cct.dt_alvo_ciclo_trabalho as date) between $3 and $4
      and s.dh_efetiva is null
      and upper(s.de_tipo_solicitacao) in (''DEFEITO'', ''MANUTENÇÃO CORRETIVA'', ''MANUTENCAO CORRETIVA'')
      and sc.ic_servico_compoe_calculo_fns = $5
      and se.co_falha_solicitacao = $6';

  -- Somatório da quantidade de Defeitos que constam abertos (Periodo Anterior)
  execute v_sql
    using v_nu_tipo_indicador, p_nu_equipe, v_dt_inicio_fatura_anterior, v_dt_final_fatura_anterior, 'S', 'NF'
     into v_qt_itens_estoque_anterior;

  -- Somatório da quantidade de Defeitos que constam abertos (Periodo Atual)
  execute v_sql
    using v_nu_tipo_indicador, p_nu_equipe, v_dt_inicio_fatura, v_dt_final_fatura, 'S', 'NF'
     into v_qt_itens_estoque;

  --
  -- Somatorio da quantidade de Defeitos corrigidos/resolvidos no periodo
  --
  v_sql := '
    select
      count(distinct s.co_solicitacao)
    from
      gct.gcttb086_solicitacao_equipe se
      inner join gct.gcttb087_equipe e on e.nu_equipe = se.nu_equipe
      inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
      inner join gct.gcttb088_ciclo_trabalho cct on (
        cct.nu_equipe = se.nu_equipe
        and cct.nu_ciclo_trabalho = se.nu_ciclo_trabalho
      )
      inner join gct.gcttb191_servico_entregue se1 on (
        s.nu_situacao_solicitacao = se1.nu_situacao_atendimento
        and se1.nu_contrato = e.nu_contrato
        and se1.nu_tipo_grupo = e.nu_tipo_grupo
        and se1.nu_tipo_indicador = $1
      )
      inner join gct.gcttb055_servico_contrato sc on (
        sc.nu_contrato = e.nu_contrato
        and sc.nu_tipo_grupo = e.nu_tipo_grupo
        and sc.nu_tipo_servico = se.nu_tipo_servico
      )
    where
      se.nu_equipe = $2
      and cct.nu_situacao_ciclo_trabalho in (1, 2)
      and cast(cct.dt_alvo_ciclo_trabalho as date) between $3 and $4
      and s.dh_efetiva is NOT null
      and upper(s.de_tipo_solicitacao) in (''DEFEITO'', ''MANUTENÇÃO CORRETIVA'', ''MANUTENCAO CORRETIVA'')
      and sc.ic_servico_compoe_calculo_fns = $5
      and se.co_falha_solicitacao = $6';

  -- Somatório da quantidade de Defeitos corrigidos/resolvidos no período anterior
  execute v_sql
    using v_nu_tipo_indicador, p_nu_equipe, v_dt_inicio_fatura_anterior, v_dt_final_fatura_anterior, 'S', 'NF'
     into v_qt_itens_entregues_anterior;

  -- Somatório da quantidade de Defeitos corrigidos/resolvidos no período
  execute v_sql
    using v_nu_tipo_indicador, p_nu_equipe, v_dt_inicio_fatura, v_dt_final_fatura, 'S', 'NF'
     into v_qt_itens_entregues;

  RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQRD (Reducao de defeitos) | PERIODO FATURAMENTO: % a %',
    p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_dt_inicio_fatura, v_dt_final_fatura;

  RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQRD (Reducao de defeitos) | PERIODO FATURAMENTO ANTERIOR: % A %',
    p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_dt_inicio_fatura_anterior, v_dt_final_fatura_anterior;

  RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQRD (Reducao de defeitos) | DEFEITOS CORRIGIDOS PERIODO ANTERIOR (DPCA): % | DEFEITOS ABERTOS PERIODO ANTERIOR (DPA): %',
    p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_qt_itens_entregues_anterior, v_qt_itens_estoque_anterior;

  RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQRD (Reducao de defeitos) | DEFEITOS CORRIGIDOS (DPC): % | DEFEITOS ABERTOS (DP): %',
    p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_qt_itens_entregues, v_qt_itens_estoque;

  v_vr_calculo_indicador := null;

  if v_nu_tipo_indicador is not null then

    -- (Estoque Anterior(B) + Estoque Atual(D)) / (Entregue Atual(C) + Estoque Anterior(B))

    if v_qt_itens_estoque_anterior + v_qt_itens_entregues <> 0 then
      v_vr_calculo_indicador := (v_qt_itens_estoque_anterior + v_qt_itens_estoque) / (v_qt_itens_entregues + v_qt_itens_estoque_anterior);
    end if;

    --
    -- GRAVA INSUMOS DO CALCULO DO INDICADOR
    --
    delete from gct.gcttb331_insumos_indcdr_eqpe_previa
      where nu_fatura = p_nu_fatura
        and nu_equipe = p_nu_equipe
        and nu_tipo_grupo = v_nu_tipo_grupo
        and nu_contrato = v_nu_contrato
        and nu_tipo_indicador = v_nu_tipo_indicador;

    insert into gct.gcttb331_insumos_indcdr_eqpe_previa (
      nu_fatura,
      nu_equipe,
      nu_tipo_grupo,
      nu_contrato,
      nu_tipo_indicador,
      qt_itens_entregues,
      qt_itens_contratados,
      qt_itens_entregues_anterior,
      qt_itens_contratados_anterior,
      vr_calculo_indicador,
      dh_geracao_indicador_equipe
    ) values (
      p_nu_fatura,
      p_nu_equipe,
      v_nu_tipo_grupo,
      v_nu_contrato,
      v_nu_tipo_indicador,
      v_qt_itens_entregues,
      v_qt_itens_estoque,
      v_qt_itens_entregues_anterior,
      v_qt_itens_estoque_anterior,
      v_vr_calculo_indicador,
      current_timestamp
    );

    -- (Estoque Anterior(B) + Estoque Atual(D)) / (Entregue Atual(C) + Estoque Anterior(B))

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQRD (Reducao de defeitos) | VALOR INDICADOR (B + D)/(C + B): (% + %) / (% + %) = %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo,
      v_qt_itens_estoque_anterior, v_qt_itens_estoque,
      v_qt_itens_entregues, v_qt_itens_estoque_anterior,
      v_vr_calculo_indicador;

    if v_vr_calculo_indicador is NOT null then
      PERFORM gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe, p_nu_fatura, p_dt_referencia, v_nu_tipo_indicador, v_vr_calculo_indicador, 'S');
    end if;

  end if;

  return v_vr_calculo_indicador;

END;
$function$;

alter function gct.gctfn195_indcdr_reducao_defeitos_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric) owner to gct;


--------------------------------------------------------------------------------
-- -- gctfn196_indicador_nota_codigo_previa
--------------------------------------------------------------------------------

-- drop function if exists gct.gctfn196_indicador_nota_codigo_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);

CREATE OR REPLACE FUNCTION gct.gctfn196_indicador_nota_codigo_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$

/**

RELEASE NOTES

STRY00211349: SIGCT - Relatório de Indicadores contrato unificado

*/

DECLARE

  v_nu_tipo_indicador numeric;
  v_nu_tipo_grupo numeric;
  v_sg_tipo_indicador varchar;
  v_no_tipo_indicador varchar;
  v_nu_contrato numeric;
  v_no_tipo_grupo varchar;
  v_co_equipe varchar;
  v_dt_inicio_indicador date;
  v_dt_final_indicador date;
  v_dt_inicio_perido_anterior date;
  v_dt_final_perido_anterior date;

  v_nu_fatura numeric;
  v_dt_inicio_fatura date;
  v_dt_final_fatura date;
  v_de_fatura varchar;

  v_vr_calculo_indicador numeric := 0::numeric;

  v_vr_soma_notas numeric;
  v_vr_soma_qt_atendimentos numeric;

  v_sql text;

  nota record;

BEGIN

  select
    ti.nu_tipo_indicador,
    trim(ti.sg_tipo_indicador),
    ti.no_tipo_indicador
  into
    v_nu_tipo_indicador,
    v_sg_tipo_indicador,
    v_no_tipo_indicador
  from
    gct.gcttb010_contrato c
    inner join gct.gcttb087_equipe e on e.nu_contrato = c.nu_contrato
    inner join gct.gcttb033_grupo_contrato gc on (
      gc.nu_contrato = e.nu_contrato
      and gc.nu_tipo_grupo = e.nu_tipo_grupo
    )
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = gc.nu_tipo_grupo
    inner join gct.gcttb115_grupo_indicador gi on (
      gi.nu_tipo_grupo = gc.nu_tipo_grupo
      and gi.nu_contrato = gc.nu_contrato
    )
    inner join gct.gcttb112_tipo_indicador ti on (
      ti.nu_tipo_indicador = gi.nu_tipo_indicador
      and ti.sg_tipo_indicador = 'IQNP'
    )
  where
    e.nu_equipe = p_nu_equipe;

  select
    e.nu_contrato,
    e.co_equipe,
    tg.nu_tipo_grupo,
    tg.no_tipo_grupo
  into
    v_nu_contrato,
    v_co_equipe,
    v_nu_tipo_grupo,
    v_no_tipo_grupo
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  where
    e.nu_equipe = p_nu_equipe;

  --
  -- PERIODO DE FATURAMENTO
  --
  select
    e.co_equipe,
    f.nu_fatura,
    f.de_fatura,
    f.dt_inicio_fatura,
    f.dt_final_fatura
  into
    v_co_equipe,
    v_nu_fatura,
    v_de_fatura,
    v_dt_inicio_fatura,
    v_dt_final_fatura
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
    inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
    inner join gct.gcttb102_fatura f on (
      f.nu_faturamento = c.nu_faturamento
      and f.co_sitio = ai.co_sitio
    )
  where
    e.nu_equipe = p_nu_equipe
    and f.nu_fatura = p_nu_fatura;

  raise notice 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQNP (Notas de Código) - PERIODO FATURAMENTO: % a %',
    p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_dt_inicio_fatura, v_dt_final_fatura;

  if(v_sg_tipo_indicador is null) then
    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQNP (Notas de Código) - NAO FOI CONFIGURADO PARA O GRUPO.',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo;
    return v_vr_calculo_indicador;
  end if;

  --
  -- Somatório da nota ponderada por quantidade de atendimentos por sigla
  --
  v_sql := '
    select
      s.no_sigla_sistema,
      coalesce(n.vr_nota_apurada,0) vr_nota,
      count(distinct s.no_sigla_sistema) qt_solicitacoes
    from
      gct.gcttb086_solicitacao_equipe se
      inner join gct.gcttb087_equipe e on e.nu_equipe = se.nu_equipe
      inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
      inner join gct.gcttb088_ciclo_trabalho cct on (
        cct.nu_equipe = se.nu_equipe
        and cct.nu_ciclo_trabalho = se.nu_ciclo_trabalho
      )
      inner join gct.gcttb192_servico_contratado se1 on (
        s.nu_situacao_solicitacao = se1.nu_situacao_atendimento
        and se1.nu_contrato = e.nu_contrato
        and se1.nu_tipo_grupo = e.nu_tipo_grupo
        and se1.nu_tipo_indicador = $1
      )
      inner join gct.gcttb055_servico_contrato sc on (
        sc.nu_contrato = e.nu_contrato
        and sc.nu_tipo_grupo = e.nu_tipo_grupo
        and sc.nu_tipo_servico = se.nu_tipo_servico
      )
      left join gct.gcttb263_nota_codigo n on (
        n.no_sigla_sistema = s.no_sigla_sistema
        and n.no_ciclo_apurado = to_char($7, ''MM/YYYY'')
      )
    where
      se.nu_equipe = $2
      and cct.nu_situacao_ciclo_trabalho in (1, 2)
      and cast(cct.dt_alvo_ciclo_trabalho as date) between $3 and $4
      and sc.ic_servico_compoe_calculo_fns = $5
      and se.co_falha_solicitacao = $6
    group by
      s.no_sigla_sistema,
      n.vr_nota_apurada';

  v_vr_soma_notas := 0;
  v_vr_soma_qt_atendimentos := 0;

  for nota in execute v_sql using v_nu_tipo_indicador, p_nu_equipe, v_dt_inicio_fatura,
    v_dt_final_fatura, 'S', 'NF', v_dt_final_fatura
  loop
    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQNP (Notas de Código) | SIGLA: % | NOTA: % | QT. ATENDIMENTOS: %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, nota.no_sigla_sistema, nota.vr_nota, nota.qt_solicitacoes;
     v_vr_soma_notas = v_vr_soma_notas + (nota.vr_nota * nota.qt_solicitacoes);
     v_vr_soma_qt_atendimentos = v_vr_soma_qt_atendimentos + (nota.qt_solicitacoes);
  end loop;

  v_vr_calculo_indicador := null;

  RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQNP (Notas de Código) | SOMA NOTAS: % | QT. SIGLAS: %',
    p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_vr_soma_notas, v_vr_soma_qt_atendimentos;

  if v_nu_tipo_indicador is not null then

    if v_vr_soma_qt_atendimentos <> 0 then
      v_vr_calculo_indicador := v_vr_soma_notas/v_vr_soma_qt_atendimentos;
    end if;

    --
    -- GRAVA INSUMOS DO CALCULO DO INDICADOR
    --
    delete from gct.gcttb331_insumos_indcdr_eqpe_previa
      where nu_fatura = p_nu_fatura
        and nu_equipe = p_nu_equipe
        and nu_tipo_grupo = v_nu_tipo_grupo
        and nu_contrato = v_nu_contrato
        and nu_tipo_indicador = v_nu_tipo_indicador;

    insert into gct.gcttb331_insumos_indcdr_eqpe_previa (
      nu_fatura,
      nu_equipe,
      nu_tipo_grupo,
      nu_contrato,
      nu_tipo_indicador,
      qt_itens_entregues,
      vr_soma_notas,
      vr_calculo_indicador,
      dh_geracao_indicador_equipe
    ) values (
      p_nu_fatura,
      p_nu_equipe,
      v_nu_tipo_grupo,
      v_nu_contrato,
      v_nu_tipo_indicador,
      v_vr_soma_qt_atendimentos,
      v_vr_soma_notas,
      v_vr_calculo_indicador,
      current_timestamp
    );

    if v_vr_calculo_indicador is NOT null then
      PERFORM gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe, p_nu_fatura, p_dt_referencia, v_nu_tipo_indicador, v_vr_calculo_indicador, 'S');

      RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQNP (Notas de Código) | VALOR INDICADOR soma(A)/soma(B): (% / %) = %',
        p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_vr_soma_notas, v_vr_soma_qt_atendimentos,
        v_vr_calculo_indicador;
    else
      RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQNP (Notas de Código) | VALOR INDICADOR: NAO APURADO',
        p_nu_equipe, v_co_equipe, v_no_tipo_grupo;
    end if;
  end if;

  return v_vr_calculo_indicador;

END;
$function$;

alter function gct.gctfn196_indicador_nota_codigo_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric) owner to gct;


--------------------------------------------------------------------------------
-- -- gctfn197_indicador_qualidade_previa
--------------------------------------------------------------------------------

-- drop function if exists gct.gctfn197_indicador_qualidade_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);

CREATE OR REPLACE FUNCTION gct.gctfn197_indicador_qualidade_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$

/**

RELEASE NOTES

STRY00211349: SIGCT - Relatório de Indicadores contrato unificado

*/

DECLARE

  v_nu_tipo_indicador numeric;
  v_nu_tipo_grupo numeric;
  v_sg_tipo_indicador varchar;
  v_no_tipo_indicador varchar;
  v_nu_contrato numeric;
  v_no_tipo_grupo varchar;
  v_co_equipe varchar;

  v_vr_iqrd numeric;
  v_vr_iqnp numeric;
  v_vr_soma_indicadores numeric;
  v_vr_soma_pesos numeric;
  v_conta_indicadores numeric;

  v_dt_inicio_indicador date;
  v_dt_final_indicador date;
  v_vr_calculo_indicador numeric := 0::numeric;

  insumo record;

  v_sql text;

BEGIN

  --
  -- DETERMINANDO O PERIODO A SER CALCULADO
  --
  v_dt_inicio_indicador = date_trunc('month', p_dt_referencia::date) - interval '1 month';
  v_dt_final_indicador := date_trunc('month', p_dt_referencia::date) - interval '1 day';

  select
    ti.nu_tipo_indicador,
    trim(ti.sg_tipo_indicador),
    ti.no_tipo_indicador
  into
    v_nu_tipo_indicador,
    v_sg_tipo_indicador,
    v_no_tipo_indicador
  from
    gct.gcttb010_contrato c
    inner join gct.gcttb087_equipe e on e.nu_contrato = c.nu_contrato
    inner join gct.gcttb033_grupo_contrato gc on (
      gc.nu_contrato = e.nu_contrato
      and gc.nu_tipo_grupo = e.nu_tipo_grupo
    )
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = gc.nu_tipo_grupo
    inner join gct.gcttb115_grupo_indicador gi on (
      gi.nu_tipo_grupo = gc.nu_tipo_grupo
      and gi.nu_contrato = gc.nu_contrato
    )
    inner join gct.gcttb112_tipo_indicador ti on (
      ti.nu_tipo_indicador = gi.nu_tipo_indicador
      and ti.sg_tipo_indicador = 'IQ'
    )
  where
    e.nu_equipe = p_nu_equipe;

  select
    e.nu_contrato,
    e.co_equipe,
    tg.nu_tipo_grupo,
    tg.no_tipo_grupo
  into
    v_nu_contrato,
    v_co_equipe,
    v_nu_tipo_grupo,
    v_no_tipo_grupo
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  where
    e.nu_equipe = p_nu_equipe;

  if(v_sg_tipo_indicador is null) then
    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQ - Qualidade - NAO FOI CONFIGURADO PARA O GRUPO.',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo;
    return v_vr_calculo_indicador;
  end if;

  v_vr_calculo_indicador := 0;
  v_vr_soma_indicadores := 0;

  v_sql := '
    select
      ti.nu_tipo_indicador,
      ti.sg_tipo_indicador,
      vie.vr_peso_tipo_indicador,
      vie.vr_faixa_fns,
      count(*) qt_indicadores
    from
      gct.gcttb330_valor_indcdr_eqpe_previa vie
      inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = vie.nu_tipo_indicador
    where
      vie.nu_equipe = $1
      and vie.nu_fatura = $2
      and ti.nu_tipo_indicador in (43,44)
    group by
      ti.nu_tipo_indicador,
      ti.sg_tipo_indicador,
      vie.vr_peso_tipo_indicador,
      vie.vr_faixa_fns';

  v_vr_soma_pesos := 0;

  for insumo in execute v_sql using p_nu_equipe, p_nu_fatura loop

    if insumo.qt_indicadores < 2 then
      v_vr_soma_indicadores := insumo.vr_faixa_fns;

      RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQ - Qualidade | INDICADOR: % % | PESO: % | FAIXA FNS: % | VALOR: %',
        p_nu_equipe, v_co_equipe, v_no_tipo_grupo, insumo.nu_tipo_indicador, trim(insumo.sg_tipo_indicador),
        insumo.vr_peso_tipo_indicador, insumo.vr_faixa_fns, v_vr_soma_indicadores;

    end if;

    if insumo.qt_indicadores = 2 then
      v_vr_soma_indicadores := v_vr_soma_indicadores + (insumo.vr_faixa_fns * insumo.vr_peso_tipo_indicador);
      v_vr_soma_pesos := v_vr_soma_pesos + insumo.vr_peso_tipo_indicador;

      RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQ - Qualidade | INDICADOR: % % | PESO: % | FAIXA FNS: % | VALOR: %',
        p_nu_equipe, v_co_equipe, v_no_tipo_grupo, insumo.nu_tipo_indicador, trim(insumo.sg_tipo_indicador),
        insumo.vr_peso_tipo_indicador, insumo.vr_faixa_fns, insumo.vr_peso_tipo_indicador * insumo.vr_faixa_fns;
    end if;
  end loop;

  if v_nu_tipo_indicador is not null then

    if v_vr_soma_pesos <> 1 then

      v_vr_calculo_indicador := v_vr_soma_indicadores;

      RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQ - Qualidade | VALOR INDICADOR: %',
        p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_vr_calculo_indicador;

    end if;

    if v_vr_soma_pesos = 1 then

      v_vr_calculo_indicador := v_vr_soma_indicadores / v_vr_soma_pesos;

      RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQ - Qualidade | SOMA DOS PESOS: %',
        p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_vr_soma_pesos;

      RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | IQ - Qualidade | VALOR INDICADOR (A/B): % / % = %',
        p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_vr_soma_indicadores, v_vr_soma_pesos, v_vr_calculo_indicador;

    end if;

    --
    -- GRAVA INSUMOS DO CALCULO DO INDICADOR
    --
    delete from gct.gcttb331_insumos_indcdr_eqpe_previa
      where nu_fatura = p_nu_fatura
        and nu_equipe = p_nu_equipe
        and nu_tipo_grupo = v_nu_tipo_grupo
        and nu_contrato = v_nu_contrato
        and nu_tipo_indicador = v_nu_tipo_indicador;

    insert into gct.gcttb331_insumos_indcdr_eqpe_previa (
      nu_fatura,
      nu_equipe,
      nu_tipo_grupo,
      nu_contrato,
      nu_tipo_indicador,
      vr_soma_indicadores,
      vr_soma_pesos_indicadores,
      vr_calculo_indicador,
      dh_geracao_indicador_equipe
    ) values (
      p_nu_fatura,
      p_nu_equipe,
      v_nu_tipo_grupo,
      v_nu_contrato,
      v_nu_tipo_indicador,
      v_vr_soma_indicadores,
      v_vr_soma_pesos,
      v_vr_calculo_indicador,
      current_timestamp
    );

    PERFORM gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe, p_nu_fatura, p_dt_referencia, v_nu_tipo_indicador, v_vr_calculo_indicador, 'N');

  end if;

  return v_vr_calculo_indicador;

END;
$function$;

alter function gct.gctfn197_indicador_qualidade_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric) owner to gct;


--------------------------------------------------------------------------------
-- -- gctfn198_calcular_fator_nivel_servico_previa
--------------------------------------------------------------------------------

-- drop function if exists gct.gctfn198_calcular_fator_nivel_servico_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric);

CREATE OR REPLACE FUNCTION gct.gctfn198_calcular_fator_nivel_servico_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$

/**

RELEASE NOTES

STRY00211349: SIGCT - Relatório de Indicadores contrato unificado

*/

DECLARE

  v_nu_tipo_indicador numeric;
  v_nu_tipo_grupo numeric;
  v_sg_tipo_indicador varchar;
  v_no_tipo_indicador varchar;
  v_nu_contrato numeric;
  v_no_tipo_grupo varchar;
  v_co_equipe varchar;

  v_vr_faixa_fns numeric;
  v_qt_faixa_fns numeric;

  v_dt_inicio_indicador date;
  v_dt_final_indicador date;
  v_vr_calculo_indicador numeric := 0::numeric;

  v_sql text;

  insumo record;

BEGIN

  --
  -- DETERMINANDO O PERIODO A SER CALCULADO
  --
  v_dt_inicio_indicador = date_trunc('month', p_dt_referencia::date) - interval '1 month';
  v_dt_final_indicador := date_trunc('month', p_dt_referencia::date) - interval '1 day' + time '23:59:59';

  select
    ti.nu_tipo_indicador,
    trim(ti.sg_tipo_indicador),
    ti.no_tipo_indicador
  into
    v_nu_tipo_indicador,
    v_sg_tipo_indicador,
    v_no_tipo_indicador
  from
    gct.gcttb010_contrato c
    inner join gct.gcttb087_equipe e on e.nu_contrato = c.nu_contrato
    inner join gct.gcttb033_grupo_contrato gc on (
      gc.nu_contrato = e.nu_contrato
      and gc.nu_tipo_grupo = e.nu_tipo_grupo
    )
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = gc.nu_tipo_grupo
    inner join gct.gcttb115_grupo_indicador gi on (
      gi.nu_tipo_grupo = gc.nu_tipo_grupo
      and gi.nu_contrato = gc.nu_contrato
    )
    inner join gct.gcttb112_tipo_indicador ti on (
      ti.nu_tipo_indicador = gi.nu_tipo_indicador
      and ti.sg_tipo_indicador = 'FNS'
    )
  where
    e.nu_equipe = p_nu_equipe;

  select
    e.nu_contrato,
    e.co_equipe,
    tg.nu_tipo_grupo,
    tg.no_tipo_grupo
  into
    v_nu_contrato,
    v_co_equipe,
    v_nu_tipo_grupo,
    v_no_tipo_grupo
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  where
    e.nu_equipe = p_nu_equipe;

  if(v_sg_tipo_indicador is null) then
    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % | % GRUPO: % | INDICADOR FNS - Fator de Nivel de Servico - NAO FOI CONFIGURADO PARA O GRUPO.',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo;
    return v_vr_calculo_indicador;
  end if;

  v_vr_faixa_fns := 0;
  v_qt_faixa_fns := 0;

  v_sql := '
    select
      ti.nu_tipo_indicador,
      ti.sg_tipo_indicador,
      ti.no_tipo_indicador,
      vie.vr_faixa_fns
    from
      gct.gcttb330_valor_indcdr_eqpe_previa vie
      inner join gct.gcttb102_fatura f on f.nu_fatura = vie.nu_fatura
      inner join gct.gcttb087_equipe e on e.nu_equipe = vie.nu_equipe
      inner join gct.gcttb115_grupo_indicador gi on (
        gi.nu_contrato = e.nu_contrato
        and gi.nu_tipo_grupo = e.nu_tipo_grupo
        and gi.nu_tipo_indicador = vie.nu_tipo_indicador
        and gi.ic_aplica_indicador = $1
        and gi.ic_compoe_fns = $2
      )
      inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = vie.nu_tipo_indicador
    where
      vie.nu_equipe = $3
      and vie.nu_fatura = $4
      and vie.nu_tipo_indicador in (36,37,38,39,40)
      and vie.vr_faixa_fns is not null';

  RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | FNS - Fator de Nivel de Servico | PERIODO: % a %',
    p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_dt_inicio_indicador, v_dt_final_indicador;

  for insumo in execute v_sql using 'N', 'S', p_nu_equipe, p_nu_fatura loop
    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | FNS - Fator de Nivel de Servico | INDICADOR: % % | FAIXA FNS: %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, insumo.nu_tipo_indicador, trim(insumo.sg_tipo_indicador), insumo.vr_faixa_fns;

    v_vr_faixa_fns := v_vr_faixa_fns + insumo.vr_faixa_fns;
    v_qt_faixa_fns := v_qt_faixa_fns + 1;
  end loop;

  if v_nu_tipo_indicador is not null then

    if v_qt_faixa_fns <> 0 then
      v_vr_calculo_indicador := v_vr_faixa_fns / v_qt_faixa_fns;
    end if;

    --
    -- GRAVA INSUMOS DO CALCULO DO INDICADOR
    --
    delete from gct.gcttb331_insumos_indcdr_eqpe_previa
      where nu_fatura = p_nu_fatura
        and nu_equipe = p_nu_equipe
        and nu_tipo_grupo = v_nu_tipo_grupo
        and nu_contrato = v_nu_contrato
        and nu_tipo_indicador = v_nu_tipo_indicador;

    insert into gct.gcttb331_insumos_indcdr_eqpe_previa (
      nu_fatura,
      nu_equipe,
      nu_tipo_grupo,
      nu_contrato,
      nu_tipo_indicador,
      vr_faixa_fns,
      qt_faixa_fns,
      vr_calculo_indicador,
      dh_geracao_indicador_equipe
    ) values (
      p_nu_fatura,
      p_nu_equipe,
      v_nu_tipo_grupo,
      v_nu_contrato,
      v_nu_tipo_indicador,
      v_vr_faixa_fns,
      v_qt_faixa_fns,
      v_vr_calculo_indicador,
      current_timestamp
    );

    RAISE NOTICE 'INDICADOR (PREVIA) - EQUIPE: % % | GRUPO: % | FNS - Fator de Nivel de Servico | VALOR INDICADOR (%/%): %',
      p_nu_equipe, v_co_equipe, v_no_tipo_grupo, v_vr_faixa_fns, v_qt_faixa_fns, v_vr_calculo_indicador;

  end if;

  PERFORM gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe, p_nu_fatura, p_dt_referencia, v_nu_tipo_indicador, v_vr_calculo_indicador, 'N');

  return v_vr_calculo_indicador;

END;
$function$;

alter function gct.gctfn198_calcular_fator_nivel_servico_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_matricula numeric) owner to gct;


--------------------------------------------------------------------------------
-- -- gctfn199_registrar_valor_indcdr_eqpe_previa
--------------------------------------------------------------------------------

-- drop function if exists gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_tipo_indicador numeric, p_vr_indicador numeric, p_ic_recupera_vr_faixa character);

CREATE OR REPLACE FUNCTION gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_tipo_indicador numeric, p_vr_indicador numeric, p_ic_recupera_vr_faixa character DEFAULT 'S'::bpchar)
 RETURNS void
 LANGUAGE plpgsql
AS $function$

/*

RELEASE NOTES

STRY00211349: SIGCT - Relatório de Indicadores contrato unificado

*/

DECLARE

  indicador record;

  v_dt_inicio_indicador date;
  v_dt_final_indicador date;
  v_vr_calculo_indicador numeric;
  v_vr_faixa_fns numeric;

BEGIN

  --
  -- DETERMINANDO O PERIODO A SER CALCULADO
  --
  v_dt_inicio_indicador = date_trunc('month', p_dt_referencia::date) - interval '1 month';
  v_dt_final_indicador := date_trunc('month', p_dt_referencia::date) - interval '1 day' + time '23:59:59';

  for indicador in (
    select
      e.nu_equipe,
      e.nu_contrato,
      e.nu_tipo_grupo,
      f.nu_fatura,
      f.dt_final_fatura,
      ti.nu_tipo_indicador,
      ti.sg_tipo_indicador,
      ti.no_tipo_indicador,
      gi.vr_peso_tipo_indicador
    from
      gct.gcttb087_equipe e
      inner join gct.gcttb033_grupo_contrato gc on (
        gc.nu_tipo_grupo = e.nu_tipo_grupo
        and gc.nu_contrato = e.nu_contrato
      )
      inner join gct.gcttb115_grupo_indicador gi on (
        gc.nu_contrato = gi.nu_contrato
        and gc.nu_tipo_grupo = gi.nu_tipo_grupo
      )
      inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = gi.nu_tipo_indicador
      inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
      inner join gct.gcttb102_fatura f on f.nu_fatura = p_nu_fatura
    where
      gi.nu_tipo_indicador = p_nu_tipo_indicador
      and e.nu_equipe = p_nu_equipe
  )
  loop

    --
    -- REMOVE O CALCULO FEITO ANTERIORMENTE
    --
    delete
      from gct.gcttb330_valor_indcdr_eqpe_previa
    where
      nu_fatura = indicador.nu_fatura
      and nu_equipe = indicador.nu_equipe
      and nu_tipo_indicador = indicador.nu_tipo_indicador
      and nu_tipo_grupo = indicador.nu_tipo_grupo
      and nu_contrato = indicador.nu_contrato;

    v_vr_calculo_indicador := p_vr_indicador;
    v_vr_faixa_fns := null;

    if p_ic_recupera_vr_faixa = 'S' then
      v_vr_faixa_fns := gct.gctfn120_recuperar_valor_faixa(indicador.nu_contrato, indicador.nu_tipo_grupo, indicador.nu_tipo_indicador, p_vr_indicador);
    else
      v_vr_faixa_fns := p_vr_indicador;
    end if;

    insert into gct.gcttb330_valor_indcdr_eqpe_previa(
      nu_fatura,
      nu_equipe,
      nu_tipo_grupo,
      nu_contrato,
      nu_tipo_indicador,
      dh_geracao_indicador_equipe,
      vr_calculo_indicador,
      dt_referencia,
      vr_peso_tipo_indicador,
      vr_faixa_fns,
      ic_previa,
      dt_inicio_indicador,
      dt_final_indicador
    )
    values (
      indicador.nu_fatura,
      indicador.nu_equipe,
      indicador.nu_tipo_grupo,
      indicador.nu_contrato,
      indicador.nu_tipo_indicador,
      current_timestamp,
      v_vr_calculo_indicador,
      indicador.dt_final_fatura,
      indicador.vr_peso_tipo_indicador,
      v_vr_faixa_fns,
      'S',
      v_dt_inicio_indicador,
      v_dt_final_indicador
    );

  end loop;

END;

$function$;

alter function gct.gctfn199_registrar_valor_indcdr_eqpe_previa(p_nu_equipe numeric, p_nu_fatura numeric, p_dt_referencia date, p_nu_tipo_indicador numeric, p_vr_indicador numeric, p_ic_recupera_vr_faixa character) owner to gct;



--
-- FIM
--
