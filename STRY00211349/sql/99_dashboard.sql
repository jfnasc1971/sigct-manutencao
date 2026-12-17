with indicadores_previa as (
  select
    vie.nu_contrato,
    vie.nu_equipe,
    vie.nu_fatura,
    vie.nu_tipo_grupo,
    max(case when ti.sg_tipo_indicador = 'IE' then vie.vr_calculo_indicador end) as vr_ie,
    max(case when ti.sg_tipo_indicador = 'IE' then vie.vr_faixa_fns end) as faixa_fns_ie,
    max(case when ti.sg_tipo_indicador = 'IP' then vie.vr_calculo_indicador end) as vr_ip,
    max(case when ti.sg_tipo_indicador = 'IQ' then vie.vr_calculo_indicador end) as vr_iq,
    max(case when ti.sg_tipo_indicador = 'IQ' then vie.vr_faixa_fns end) as faixa_fns_iq,
    max(case when ti.sg_tipo_indicador = 'IT' then vie.vr_calculo_indicador end) as vr_it,
    max(case when ti.sg_tipo_indicador = 'IT' then vie.vr_faixa_fns end) as faixa_fns_it,
    max(case when ti.sg_tipo_indicador = 'FNS' then vie.vr_calculo_indicador end) as vr_fns_aplicado
  from
    gct.gcttb330_valor_indcdr_eqpe_previa vie
    inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = vie.nu_tipo_indicador
    left join gct.gcttb331_insumos_indcdr_eqpe_previa ise on (
      ise.nu_equipe = vie.nu_equipe
      and ise.nu_tipo_indicador = vie.nu_tipo_indicador
      and ise.nu_fatura = vie.nu_fatura
    )
  where
    ise.nu_ajuste is null
  group by
    vie.nu_contrato,
    vie.nu_equipe,
    vie.nu_fatura,
    vie.nu_tipo_grupo
),
sem_data_efetiva as (
  select
    e.nu_equipe,
    count(*) as qt_sem_data_efetiva
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb033_grupo_contrato gc on (
      gc.nu_tipo_grupo = e.nu_tipo_grupo
      and gc.nu_contrato = e.nu_contrato
      and gc.nu_tp_frma_calculo_pgto = 4
    )
    inner join gct.gcttb086_solicitacao_equipe se on se.nu_equipe = e.nu_equipe
    inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
  where
    upper(trim(s.de_situacao_solicitacao)) in ('PRONTO', 'CONCLUIDO', 'CONCLUÍDO')
    and s.dh_efetiva is null
  group by
    e.nu_equipe
),
sem_data_inicio as (
  select
    e.nu_equipe,
    count(*) as qt_sem_data_inicio
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb033_grupo_contrato gc on (
      gc.nu_tipo_grupo = e.nu_tipo_grupo
      and gc.nu_contrato = e.nu_contrato
      and gc.nu_tp_frma_calculo_pgto = 4
    )
    inner join gct.gcttb086_solicitacao_equipe se on se.nu_equipe = e.nu_equipe
    inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
  where
    s.dh_inicio_desenvolvimento is null
    and upper(s.de_tipo_solicitacao) in ('MANUTENÇÃO CORRETIVA', 'MANUTENCAO CORRETIVA', 'DEFEITO')
  group by
    e.nu_equipe
),
sem_pf as (
  select
    e.nu_equipe,
    count(*) as qt_concluidos_sem_pf
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb033_grupo_contrato gc on (
      gc.nu_tipo_grupo = e.nu_tipo_grupo
      and gc.nu_contrato = e.nu_contrato
      and gc.nu_tp_frma_calculo_pgto = 4
    )
    inner join gct.gcttb088_ciclo_trabalho cct on cct.nu_equipe = e.nu_equipe
    inner join gct.gcttb086_solicitacao_equipe se on (
      se.nu_equipe = e.nu_equipe
      and se.nu_ciclo_trabalho = cct.nu_ciclo_trabalho
    )
    inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
  where
    upper(s.de_situacao_solicitacao) in ('PRONTO', 'CONCLUÍDO', 'CONCLUIDO', 'IMPLANTADO')
    and upper(s.de_tipo_solicitacao) not in ('MANUTENÇÃO CORRETIVA', 'MANUTENCAO CORRETIVA', 'DEFEITO', 'SERVIÇO TÉCNICO ESPECIALIZADO', 'SERVICO TECNICO ESPECIALIZADO')
    and coalesce(se.nu_tamanho_servico, 0) = 0
  group by
    e.nu_equipe
),
ausencias as (
  select
    a.nu_equipe,
    a.nu_fatura,
    sum(a.qt_dia_ausencia) as qt_dias_ausencia
  from
    gct.gcttb166_ausencia_servico_extra a
  group by
    a.nu_equipe,
    a.nu_fatura
),
turnover as (
  select
    vme.nu_equipe,
    count(*) as qt_membros_turnover
  from
    gct.gcttb419_vigencia_membros_equipe vme
  where
    vme.ic_membro_turnover = 'S'
  group by
    vme.nu_equipe
)
select
  row_number() over() as id,
  c.nu_contrato,
  c.co_contrato,
  c.no_contrato,
  e.co_equipe,
  ai.no_sigla_area,
  com.no_comunidade,
  tg.no_tipo_grupo,
  f.de_fatura,
  f.dt_inicio_fatura,
  f.dt_final_fatura,
  e.dt_considerar_fns,
  ip.vr_ie,
  ip.faixa_fns_ie,
  ip.vr_ip,
  ip.vr_iq,
  ip.faixa_fns_iq,
  ip.vr_it,
  ip.faixa_fns_it,
  ip.vr_fns_aplicado,
  case
    when coalesce(ip.vr_fns_aplicado, 1) < 1
      or coalesce(ip.faixa_fns_ie, 1) < 1
      or coalesce(ip.faixa_fns_iq, 1) < 1
      or coalesce(ip.faixa_fns_it, 1) < 1
    then 'S'
    else 'N'
  end as ic_alerta_fns,
  coalesce(sde.qt_sem_data_efetiva, 0) as qt_sem_data_efetiva,
  coalesce(sdi.qt_sem_data_inicio, 0) as qt_sem_data_inicio,
  coalesce(spf.qt_concluidos_sem_pf, 0) as qt_concluidos_sem_pf,
  coalesce(aus.qt_dias_ausencia, 0) as qt_dias_ausencia,
  coalesce(trn.qt_membros_turnover, 0) as qt_membros_turnover
from
  indicadores_previa ip
  inner join gct.gcttb087_equipe e on e.nu_equipe = ip.nu_equipe
  inner join gct.gcttb010_contrato c on c.nu_contrato = ip.nu_contrato
  inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
  inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
  inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = ip.nu_tipo_grupo
  inner join gct.gcttb102_fatura f on f.nu_fatura = ip.nu_fatura
  left join sem_data_efetiva sde on sde.nu_equipe = e.nu_equipe
  left join sem_data_inicio sdi on sdi.nu_equipe = e.nu_equipe
  left join sem_pf spf on spf.nu_equipe = e.nu_equipe
  left join ausencias aus on aus.nu_equipe = e.nu_equipe and aus.nu_fatura = f.nu_fatura
  left join turnover trn on trn.nu_equipe = e.nu_equipe
where
  c.nu_contrato = 201
order by
  ic_alerta_fns desc,
  coalesce(ip.vr_fns_aplicado, 999) asc,
  e.co_equipe;
