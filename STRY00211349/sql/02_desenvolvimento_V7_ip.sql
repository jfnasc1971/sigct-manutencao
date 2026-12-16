select distinct
  e.co_equipe "EQUIPE",
  c.co_contrato "CODIGO CONTRATO",
  c.no_contrato "CONTRATO",
  ai.no_sigla_area "AREA",
  com.no_comunidade "COMUNIDADE",
  tg.no_tipo_grupo "GRUPO",
  f.de_fatura "FATURA",
  f.nu_fatura::varchar "COD. FATURA",
  f.dt_inicio_fatura "DT. INICIO FATURA",
  f.dt_final_fatura "DT. FINAL FATURA",
  e.dt_considerar_fns "DATA CONSIDERAR FNS",    
  ti.sg_tipo_indicador  AS "INDICADOR",
  ti.sg_tipo_indicador ||' - '|| ti.no_tipo_indicador AS "INDICADOR",
  gct.gctfn305_dias_entre_data(f.dt_inicio_fatura, f.dt_final_fatura, 'BR', 'U') AS "QT. DIAS FATURAMENTO",
  coalesce(ise.nu_tamanho_sprints,0) as "QT. PONTOS DE FUNCAO",
  coalesce(ise.qt_membros,0) as "QT. COLABORADORES",
  coalesce(ise.qt_dias_trabalho,0) as "QT. DIAS TRABALHADOS",
  coalesce(ise.qt_defeitos,0) as "QT. DEFEITOS",
  least(coalesce(ise.qt_dias_trabalho_defeito,0), coalesce(ise.qt_dias_trabalho,0)) as "QT. DIAS TRABALHADOS DEFEITOS",
  coalesce(ise.qt_dias_trabalho_pf,0) as "QT. DIAS TRABALHADOS PF",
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
  ) "DT. INICIO DESENVOLVIMENTO",
  e.dt_considerar_fns "DATA CONSIDERAR FNS",   
  (
    EXTRACT(year FROM age(f.dt_final_fatura, e.dt_considerar_fns)) * 12 +
    EXTRACT(MONTH FROM age(f.dt_final_fatura, e.dt_considerar_fns))
  ) + 4 "QT. MESES DESENVOLVIMENTO",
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
  ) as "PRODUTIVIDADE ESPERADA",
  case
    when coalesce(ise.qt_dias_trabalho,0) > 0
     and least(coalesce(ise.qt_dias_trabalho_defeito,0), coalesce(ise.qt_dias_trabalho,0)) = coalesce(ise.qt_dias_trabalho,0)
    then null
    else coalesce(ise.vr_calculo_indicador,0)
  end AS "VALOR INDICADOR",
  case 
    when vie.vr_calculo_indicador >= 1.27 then 1.27
    when vie.vr_calculo_indicador <= 0.30 then 0.30
    else vie.vr_calculo_indicador
  end AS "VALOR INDICADOR AJUSTADO"
from
  gct.gcttb087_equipe e
  inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
  inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
  inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
  inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  inner join gct.gcttb170_termo_equipe te on (
    te.nu_equipe = e.nu_equipe
    and te.nu_tipo_termo = 21
    and te.nu_situacao_termo in (1, 3)
  )
  inner join gct.gcttb102_fatura f on f.nu_fatura = te.nu_fatura_gerada
  inner join gct.gcttb172_valor_indicador_equipe vie on (
    vie.nu_equipe = e.nu_equipe
    and vie.nu_fatura = f.nu_fatura
  )
  inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = vie.nu_tipo_indicador
  left join gct.gcttb293_insumos_indicador_equipe ise on (
    ise.nu_equipe = vie.nu_equipe
    and ise.nu_tipo_indicador = vie.nu_tipo_indicador
    and ise.nu_fatura = vie.nu_fatura
  )
where
  1 = 1
  and tg.no_tipo_grupo = 'Desenvolvimento'
  and ti.sg_tipo_indicador='IP'
  and ise.nu_ajuste is null
  --and e.co_equipe = 'BRE202500237'
  --and e.nu_contrato = 202
order by
  f.dt_final_fatura;