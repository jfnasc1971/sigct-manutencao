select
  e.co_equipe,
  c.co_contrato,
  c.no_contrato,
  ai.no_sigla_area,
  com.no_comunidade,
  tg.no_tipo_grupo,
  f.de_fatura,
  f.nu_fatura :: varchar,
  f.dt_inicio_fatura,
  f.dt_final_fatura,
  e.dt_considerar_fns,
  ti.sg_tipo_indicador,
  (
    select
      count(*)
    from
      gct.gcttb088_ciclo_trabalho cct
      inner join gct.gcttb086_solicitacao_equipe se on (
        se.nu_equipe = cct.nu_equipe
        and se.nu_ciclo_trabalho = cct.nu_ciclo_trabalho
      )
  )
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
  inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = 36
where
  1 = 1
  and tg.no_tipo_grupo = 'Desenvolvimento'
  and c.nu_contrato = 202
  and e.co_equipe = 'BRE202500500'


select
  e.co_equipe,
  c.co_contrato,
  c.no_contrato,
  ai.no_sigla_area,
  com.no_comunidade,
  tg.no_tipo_grupo,
  f.de_fatura,
  f.nu_fatura::varchar,
  f.dt_inicio_fatura,
  f.dt_final_fatura,
  e.dt_considerar_fns,   
  ti.sg_tipo_indicador,
  sum(ise.qt_itens_entregues),
  sum(ise.qt_itens_contratados),
  ise.vr_calculo_indicador,
  vie.vr_faixa_fns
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
  inner join gct.gcttb112_tipo_indicador ti on ti.sg_tipo_indicador = 'IE'
  inner join gct.gcttb088_ciclo_trabalho cct on cct.nu_equipe = e.nu_equipe
  inner join gct.gcttb086_solicitacao_equipe se on (
    se.nu_equipe = cct.nu_equipe 
    and se.nu_ciclo_trabalho = cct.nu_ciclo_trabalho
    and cast(cct.dt_alvo_ciclo_trabalho as date) between f.dt_inicio_fatura and f.dt_final_fatura
  )
where
  1 = 1
  and tg.no_tipo_grupo = 'Desenvolvimento'
  and c.nu_contrato = 202
  and e.co_equipe = 'BRE202500500'
;
\q  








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
  sum(ise.qt_itens_entregues) as "QT. ITENS COM ENTREGUES",
  sum(ise.qt_itens_contratados) as "QT. ITENS CONTRATADOS",
  ise.vr_calculo_indicador as "VALOR INDICADOR",
  vie.vr_faixa_fns as "FAIXA FNS"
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
  inner join gct.gcttb293_insumos_indicador_equipe ise on (
    ise.nu_equipe = vie.nu_equipe
    and ise.nu_tipo_indicador = vie.nu_tipo_indicador
    and ise.nu_fatura = vie.nu_fatura
  )
where
  1 = 1
  and tg.no_tipo_grupo = 'Desenvolvimento'
  and ti.sg_tipo_indicador = 'IE'
  and ise.nu_ajuste is null
  --and e.co_equipe = 'BRE202500210'
  --and f.nu_fatura = 1154
group by
  e.co_equipe,
  c.co_contrato,
  c.no_contrato,
  ai.no_sigla_area,
  com.no_comunidade,
  tg.no_tipo_grupo,
  f.de_fatura,
  f.nu_fatura,
  f.dt_inicio_fatura,
  f.dt_final_fatura,
  e.dt_considerar_fns,
  ti.sg_tipo_indicador,
  ise.vr_calculo_indicador,
  vie.vr_faixa_fns
order by
  e.co_equipe,
  f.dt_final_fatura;