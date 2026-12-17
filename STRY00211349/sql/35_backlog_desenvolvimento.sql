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
  cct.co_ciclo_trabalho,
  cct.dt_alvo_ciclo_trabalho,
  cct.dt_final_ciclo_trabalho,
  s.co_solicitacao,
  sc.ic_servico_compoe_calculo_fns,
  ru.co_rubrica,
  coalesce(s.co_servicenow,'N/A') co_servicenow,
  s.no_solicitacao,
  s.no_sigla_sistema,
  s.de_tipo_solicitacao,
  s.de_situacao_solicitacao,
  se.nu_tamanho_servico,
  case when s.ic_bef = 'S' then 'Sim' else 'Não' end ic_capex,
  s.dh_prevista,
  s.dh_inicio_desenvolvimento,
  s.dh_efetiva,
  s.dh_resolucao
from
  gct.gcttb087_equipe e
  inner join gct.gcttb088_ciclo_trabalho cct on cct.nu_equipe = e.nu_equipe
  inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
  inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
  inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
  inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  inner join gct.gcttb102_fatura f on (
    f.nu_faturamento = c.nu_faturamento
    and f.co_sitio = ai.co_sitio
    and f.nu_situacao_fatura = 2
  )
  inner join gct.gcttb086_solicitacao_equipe se on (
    se.nu_equipe = e.nu_equipe
    and se.nu_ciclo_trabalho = cct.nu_ciclo_trabalho
    and cast(cct.dt_alvo_ciclo_trabalho as date) between f.dt_inicio_fatura and f.dt_final_fatura
  )
  inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
  left join gct.gcttb055_servico_contrato sc on (
    sc.nu_contrato = e.nu_contrato
    and sc.nu_tipo_grupo = e.nu_tipo_grupo
    and sc.nu_tipo_servico = se.nu_tipo_servico
  )
  left join gct.gcttb071_rubrica ru on ru.nu_rubrica = sc.nu_rubrica
where
  tg.nu_tipo_grupo = 10
  and c.nu_contrato = 202
order by
  e.co_equipe;
