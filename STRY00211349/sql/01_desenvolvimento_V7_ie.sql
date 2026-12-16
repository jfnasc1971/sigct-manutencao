with equipes as (
select
  row_number() over() as id,
  e.co_equipe,
  c.nu_contrato,
  c.co_contrato,
  c.no_contrato,
  ai.no_sigla_area,
  com.no_comunidade,
  tg.nu_tipo_grupo,
  tg.no_tipo_grupo,
  f.de_fatura,
  f.nu_fatura,
  f.dt_inicio_fatura,
  f.dt_final_fatura,
  e.dt_considerar_fns,   
  ti.sg_tipo_indicador,
  ti.no_tipo_indicador,    
  cct.co_ciclo_trabalho,
  cct.dt_alvo_ciclo_trabalho,
  (
    select
      cast(count(*) as numeric)
    from
      gct.gcttb086_solicitacao_equipe se
      inner join gct.gcttb005_solicitacao s  on (
        se.nu_equipe = cct.nu_equipe
        and se.nu_ciclo_trabalho = cct.nu_ciclo_trabalho
        and s.nu_solicitacao = se.nu_solicitacao
      )
    where
      (s.dh_efetiva is not null and s.dh_efetiva <= f.dt_final_fatura)
      and exists (
        select null
        from gct.gcttb191_servico_entregue se1
        where se1.nu_situacao_atendimento = s.nu_situacao_solicitacao
        and se1.nu_contrato = e.nu_contrato
        and se1.nu_tipo_grupo = e.nu_tipo_grupo
        and se1.nu_tipo_indicador = ti.nu_tipo_indicador
      )
  ) as qt_itens_entregues,
  (
    select
      cast(count(*) as numeric)
    from
      gct.gcttb086_solicitacao_equipe se
      inner join gct.gcttb005_solicitacao s  on (
        se.nu_equipe = cct.nu_equipe
        and se.nu_ciclo_trabalho = cct.nu_ciclo_trabalho
        and s.nu_solicitacao = se.nu_solicitacao
      )
    where
      exists (
        select null
        from gct.gcttb192_servico_contratado se1
        where se1.nu_situacao_atendimento = s.nu_situacao_solicitacao
        and se1.nu_contrato = e.nu_contrato
        and se1.nu_tipo_grupo = e.nu_tipo_grupo
        and se1.nu_tipo_indicador = ti.nu_tipo_indicador
      )
  ) as qt_itens_contratados  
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
  inner join gct.gcttb088_ciclo_trabalho cct on (
    cct.nu_equipe = e.nu_equipe
    and cct.nu_situacao_ciclo_trabalho in (1,2)
    and cast(cct.dt_alvo_ciclo_trabalho as date) between f.dt_inicio_fatura and f.dt_final_fatura
  )
where
  1 = 1
  and tg.nu_tipo_grupo = 10
  and c.nu_contrato = 202
),
atendimentos as (
  select 
    id,
    co_equipe,
    nu_contrato,
    co_contrato,
    no_contrato,
    no_sigla_area,
    no_comunidade,
    nu_tipo_grupo,
    no_tipo_grupo,
    de_fatura,
    dt_inicio_fatura,
    dt_final_fatura,
    dt_considerar_fns,   
    sg_tipo_indicador,
    no_tipo_indicador,
    count(co_ciclo_trabalho) as qt_ciclo_trabalho,
    sum(qt_itens_entregues) as qt_itens_entregues,
    sum(qt_itens_contratados) as qt_itens_contratados,
    (qt_itens_entregues / qt_itens_contratados) as vr_calculo_indicador
  from 
    equipes
  group by
    id,
    co_equipe,
    nu_contrato,
    co_contrato,
    no_contrato,
    no_sigla_area,
    no_comunidade,
    nu_tipo_grupo,
    no_tipo_grupo,
    de_fatura,
    dt_inicio_fatura,
    dt_final_fatura,
    dt_considerar_fns,   
    sg_tipo_indicador,
    no_tipo_indicador,
    qt_itens_entregues,
    qt_itens_contratados    
)
select
  id,
  co_equipe,
  co_contrato,
  no_contrato,
  no_sigla_area,
  no_comunidade,
  no_tipo_grupo,
  de_fatura,
  dt_inicio_fatura,
  dt_final_fatura,
  dt_considerar_fns,   
  sg_tipo_indicador,
  no_tipo_indicador,
  qt_itens_entregues,
  qt_itens_contratados,
  vr_calculo_indicador/qt_ciclo_trabalho as vr_calculo_indicador,
  gct.gctfn120_recuperar_valor_faixa(
    nu_contrato, 
    nu_tipo_grupo,
    36, 
    cast(vr_calculo_indicador/qt_ciclo_trabalho as numeric)
  ) vr_faixa_fns 
from 
  atendimentos
order by
  co_equipe;