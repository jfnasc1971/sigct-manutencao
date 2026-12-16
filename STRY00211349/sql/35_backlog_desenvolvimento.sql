with cte as (
  select
    distinct f.nu_fatura,
    f.dt_inicio_fatura,
    f.dt_final_fatura,
    e.nu_equipe,
    e.nu_contrato,
    ise.nu_tamanho_sprints,
    date_trunc(
      'month',
      f.dt_final_fatura :: date + interval '1 month'
    ) + interval '4 day' as dt_referencia
  from
    gct.gcttb087_equipe e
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
    and ti.sg_tipo_indicador = 'IP'
    and ise.nu_ajuste is null
)
select
  distinct 
  e.co_equipe "EQUIPE",
  c.co_contrato "CODIGO CONTRATO",
  c.no_contrato "CONTRATO",
  ai.no_sigla_area "AREA",
  com.no_comunidade "COMUNIDADE",
  tg.no_tipo_grupo "GRUPO",
  e.dt_considerar_fns "DATA CONSIDERAR FNS",  
  cct.co_ciclo_trabalho "SPRINT",
  cct.dt_alvo_ciclo_trabalho "DT. ALVO SPRINT",
  s.co_solicitacao "HISTORIA/ITEM DE BACKLOG",
  s.de_tipo_solicitacao "TIPO",
  s.de_situacao_solicitacao "SITUACAO",
  SUBSTR(
    REGEXP_REPLACE(s.no_solicitacao, '[[:cntrl:]]', ' ', 'g'),
    1, 50
  ) AS "DESCRICAO",
  e.dt_considerar_fns "DT. CONSIDERAR FNS",
  f.de_fatura "FATURA",
  f.nu_fatura::varchar "COD. FATURA",
  f.dt_inicio_fatura "DT. INICIO FATURA",
  f.dt_final_fatura "DT. FINAL FATURA",
  s.dh_inicio_desenvolvimento "DT. INICIO",
  s.dh_prevista "DT. PREVISTA",
  s.dh_efetiva "DT. EFETIVA",
  se.nu_tamanho_servico "CONTAGEM PF"
from
  cte
  inner join gct.gcttb264_amsta_equipe e on (
    e.dt_referencia = cte.dt_referencia
    and e.nu_contrato = cte.nu_contrato
    and e.nu_equipe = cte.nu_equipe
  )
  INNER JOIN gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
  inner join gct.gcttb102_fatura f on f.nu_fatura = cte.nu_fatura
  inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
  inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
  inner join gct.gcttb266_amsta_slctco_equipe se on (
    se.dt_referencia = cte.dt_referencia
    and se.nu_contrato = cte.nu_contrato
    and se.nu_equipe = cte.nu_equipe
  )
  inner join gct.gcttb267_amsta_ciclo_trabalho cct on (
    cct.dt_referencia = se.dt_referencia
    and cct.nu_contrato = se.nu_contrato
    and cct.nu_equipe = se.nu_equipe
    and cct.nu_ciclo_trabalho = se.nu_ciclo_trabalho
    and cct.dt_alvo_ciclo_trabalho :: date between cte.dt_inicio_fatura and cte.dt_final_fatura
  )
  inner join gct.gcttb265_amsta_solicitacao s on (
    se.dt_referencia = s.dt_referencia
    and se.nu_equipe = s.nu_equipe
    and se.nu_contrato = s.nu_contrato
    and se.nu_solicitacao = s.nu_solicitacao
  )
where
  1=1
  --and e.co_equipe = 'BRE202500210'
  --and f.nu_fatura = 1154
order by
  c.no_contrato,
  e.co_equipe,
  f.dt_final_fatura