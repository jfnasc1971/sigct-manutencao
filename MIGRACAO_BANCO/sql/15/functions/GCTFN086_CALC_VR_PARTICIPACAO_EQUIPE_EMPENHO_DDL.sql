-- DDL PostgreSQL 18: gct.gctfn086_calc_vr_participacao_equipe_empenho
-- FIX: Corrigido nome da tabela para gct.gcttb710_participacao_slctco_empenho
-- AVISO LEGADO/CATALOGO: Tabela corrigida para gcttb710_participacao_slctco_empenho, mas a coluna qt_dia_trabalho_ciclo nao existe na tabela.

CREATE OR REPLACE FUNCTION gct.gctfn086_calc_vr_participacao_equipe_empenho(p_nu_empenho numeric, p_nu_fatura numeric, p_nu_contrato numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$
DECLARE

  v_qt_dia_trabalho_ciclo numeric;
  v_vr_participacao_ciclo numeric;
  v_vr_vr_tamanho_ciclo   numeric;

  v_dt_inicio_atendimento timestamp;
  v_dt_final_atendimento  timestamp;

  v_qt_dias_trabalho numeric(12, 5);             
  
  v_ic_tipo_atendimento          char;
  v_ic_dias_calculo_pagamento    char;
  v_ic_permite_servico_extra     char;
  v_ic_permite_registro_ausencia char;
  v_ic_calculo_pro_rata          char;
  v_nu_rubrica_padrao            int;

  ciclos record;

BEGIN

  for ciclos in(
    select
      e.nu_contrato,
      e.nu_equipe,
      e.nu_tipo_grupo,
      e.co_sitio,
      a.nu_ciclo_trabalho,
      a.dt_inicio_ciclo_trabalho,
      a.dt_alvo_ciclo_trabalho,
      a.dt_final_ciclo_trabalho,
      f.dt_inicio_fatura,
      f.dt_final_fatura,
      se.nu_solicitacao
    from
      gct.gcttb176_amostra_ciclo_trabalho a
      inner join gct.gcttb177_amostra_solicitacao_equipe se on (
        se.nu_fatura_amostra = a.nu_fatura_amostra
        and se.nu_equipe = a.nu_equipe
        and a.nu_ciclo_trabalho = se.nu_ciclo_trabalho
      )
      inner join gct.gcttb102_fatura f on f.nu_fatura = a.nu_fatura_amostra
      inner join gct.gcttb175_amostra_equipe e on e.nu_fatura_amostra = a.nu_fatura_amostra and e.nu_equipe = a.nu_equipe
    where
      a.nu_fatura_amostra = p_nu_fatura
      --and e.nu_tipo_grupo = 62
      --and e.nu_equipe = 56
      and (p_nu_contrato is null or e.nu_contrato = p_nu_contrato)
      and (
       a.dt_inicio_ciclo_trabalho between f.dt_inicio_fatura and f.dt_final_fatura
       or a.dt_alvo_ciclo_trabalho between f.dt_inicio_fatura and f.dt_final_fatura
      )
    order by
      e.nu_equipe,
      a.dt_alvo_ciclo_trabalho
  )
  loop
    
    v_qt_dia_trabalho_ciclo := 0;
    v_vr_participacao_ciclo := 0;
    v_vr_vr_tamanho_ciclo   := 0;

    --
    --
    --
    select
      gc.ic_tipo_atendimento,
      gc.ic_dias_calculo_pagamento,
      gc.ic_permite_servico_extra,
      gc.ic_permite_registro_ausencia,
      gc.ic_calculo_pro_rata,
      gc.nu_rubrica_padrao,
      gc.ic_tipo_atendimento  
    into 
      v_ic_tipo_atendimento,
      v_ic_dias_calculo_pagamento,
      v_ic_permite_servico_extra,
      v_ic_permite_registro_ausencia,
      v_ic_calculo_pro_rata,
      v_nu_rubrica_padrao,
      v_ic_tipo_atendimento
    from
      gct.gcttb010_contrato c
      inner join gct.gcttb033_grupo_contrato gc on gc.nu_contrato = c.nu_contrato
    where
      gc.nu_contrato = ciclos.nu_contrato
      and gc.nu_tipo_grupo = ciclos.nu_tipo_grupo;

    v_dt_final_atendimento := ciclos.dt_final_fatura;

    if ciclos.dt_alvo_ciclo_trabalho <= ciclos.dt_final_fatura then
      v_dt_final_atendimento := ciclos.dt_alvo_ciclo_trabalho;
    end if;

    v_dt_inicio_atendimento := ciclos.dt_inicio_fatura;
    
    if ciclos.dt_inicio_ciclo_trabalho >= ciclos.dt_inicio_fatura then
      v_dt_inicio_atendimento := ciclos.dt_inicio_fatura;
    end if;

    select gct.gctfn305_dias_entre_data( 
             v_dt_inicio_atendimento, 
             v_dt_final_atendimento, 
             ciclos.co_sitio, 
             v_ic_dias_calculo_pagamento
           )
      into v_qt_dias_trabalho;

    INSERT INTO gct.gcttb710_participacao_slctco_empenho(
                nu_empenho, nu_equipe, nu_ciclo_trabalho, nu_solicitacao, nu_tipo_servico, 
                nu_rubrica, nu_unidade_custo, qt_dia_trabalho_ciclo, vr_participacao_ciclo)
        VALUES (p_nu_contrato, ciclos.nu_equipe, ciclos.nu_ciclo_trabalho, ciclos.nu_solicitacao, 1, 
                1, 1, 1, 1);

    raise notice 'EMPENHO - PARTICIPACAO CICLO: % % % % % %', 
      p_nu_contrato, ciclos.nu_equipe, ciclos.nu_ciclo_trabalho, 
      ciclos.dt_inicio_ciclo_trabalho, ciclos.dt_alvo_ciclo_trabalho,
      v_qt_dias_trabalho;

  end loop;

  return 0;

END;
$function$;
