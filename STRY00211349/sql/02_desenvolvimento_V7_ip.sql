select
  row_number() over() as id,
  e.co_equipe,
  c.co_contrato,
  c.no_contrato,
  ai.no_sigla_area,
  com.no_comunidade,
  tg.no_tipo_grupo,
  f.de_fatura,
  f.dt_inicio_fatura,
  f.dt_final_fatura,
  e.dt_considerar_fns,
  ti.sg_tipo_indicador,
  ti.no_tipo_indicador,
  gct.gctfn305_dias_entre_data(f.dt_inicio_fatura, f.dt_final_fatura, 'BR', 'U') as qt_dias_faturamento,
  coalesce(ise.nu_tamanho_sprints,0) as nu_tamanho_sprints,
  coalesce(ise.qt_membros,0) as qt_membros,
  coalesce(ise.qt_dias_trabalho,0) as qt_dias_trabalho,
  coalesce(ise.qt_defeitos,0) as qt_defeitos,
  least(coalesce(ise.qt_dias_trabalho_defeito,0), coalesce(ise.qt_dias_trabalho,0)) as qt_dias_trabalho_defeito,
  coalesce(ise.qt_dias_trabalho_pf,0) as qt_dias_trabalho_pf,
  (
    select
      CAST(s1.dh_inicio_desenvolvimento AS DATE)
    from
      gct.gcttb087_equipe e1
      inner join gct.gcttb086_solicitacao_equipe se1 on se1.nu_equipe = e1.nu_equipe
      inner join gct.gcttb005_solicitacao s1 on s1.nu_solicitacao = se1.nu_solicitacao
    where
      e1.nu_equipe = e.nu_equipe
      and s1.dh_inicio_desenvolvimento is not null
    order by
      s1.dh_inicio_desenvolvimento limit 1
  ) as dt_inicio_desenvolvimento,
  (
    EXTRACT(year FROM age(f.dt_final_fatura, e.dt_considerar_fns)) * 12 +
    EXTRACT(MONTH FROM age(f.dt_final_fatura, e.dt_considerar_fns))
  ) + 4 as qt_meses_desenvolvimento,
  coalesce(
    nullif(ise.vr_produtividade_esperada, 0),
    (
      select fv.vr_faixa
      from gct.gcttb287_faixa_valor fv
      where fv.nu_faixa = 1
        and (
          extract(year from age(vie.dt_final_indicador::date, coalesce(e.dt_considerar_fns, e.dt_inicio_atendimento)::date)) * 12
          + extract(month from age(vie.dt_final_indicador::date, coalesce(e.dt_considerar_fns, e.dt_inicio_atendimento)::date))
        ) between fv.vr_inicial and fv.vr_final
        and f.dt_final_fatura >= fv.dt_inicio_vigencia
        and (fv.dt_fim_vigencia is null or f.dt_final_fatura <= fv.dt_fim_vigencia)
    ),
    0
  ) as vr_produtividade_esperada,
  case
    when coalesce(ise.qt_dias_trabalho,0) > 0
     and least(coalesce(ise.qt_dias_trabalho_defeito,0), coalesce(ise.qt_dias_trabalho,0)) = coalesce(ise.qt_dias_trabalho,0)
    then null
    else coalesce(ise.vr_calculo_indicador,0)
  end as vr_calculo_indicador,
  case
    when vie.vr_calculo_indicador >= 1.27 then 1.27
    when vie.vr_calculo_indicador <= 0.30 then 0.30
    else vie.vr_calculo_indicador
  end as vr_indicador_ajustado
from
  gct.gcttb087_equipe e
  inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
  inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
  inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
  inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  inner join gct.gcttb102_fatura f on (
    f.nu_faturamento = c.nu_faturamento
    and f.co_sitio = ai.co_sitio
    and f.nu_situacao_fatura = 2
  )
  inner join gct.gcttb330_valor_indcdr_eqpe_previa vie on (
    vie.nu_equipe = e.nu_equipe
    and vie.nu_fatura = f.nu_fatura
    and vie.nu_tipo_grupo = tg.nu_tipo_grupo
    and vie.nu_contrato = c.nu_contrato
  )
  inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = vie.nu_tipo_indicador
  left join gct.gcttb331_insumos_indcdr_eqpe_previa ise on (
    ise.nu_equipe = vie.nu_equipe
    and ise.nu_tipo_indicador = vie.nu_tipo_indicador
    and ise.nu_fatura = vie.nu_fatura
  )
where
  1 = 1
  and tg.no_tipo_grupo = 'Desenvolvimento'
  and ti.sg_tipo_indicador = 'IP'
  and ise.nu_ajuste is null
  --and e.co_equipe = 'BRE202500237'
  --and e.nu_contrato = 202
order by
  f.dt_final_fatura;
