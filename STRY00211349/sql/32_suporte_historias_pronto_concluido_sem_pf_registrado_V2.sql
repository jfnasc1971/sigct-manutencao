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
  s.co_solicitacao,
  s.de_tipo_solicitacao,
  s.de_situacao_solicitacao,
  SUBSTR(s.no_solicitacao,0,35) "no_solicitacao",
  cct.co_ciclo_trabalho,
  s.dh_inicio_desenvolvimento,
  s.dh_prevista,
  s.dh_efetiva,
  se.nu_tamanho_servico
from
  gct.gcttb087_equipe e
  inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
  inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
  inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
  inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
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
  inner join gct.gcttb102_fatura f on (
    f.nu_faturamento = c.nu_faturamento
    and f.co_sitio = ai.co_sitio
    and f.nu_situacao_fatura = 2
  )
where
  upper(s.de_situacao_solicitacao) in ('PRONTO','CONCLUÍDO','CONCLUIDO','IMPLANTADO')
  and upper(s.de_tipo_solicitacao) NOT in ('MANUTENÇÃO CORRETIVA','MANUTENCAO CORRETIVA','DEFEITO','SERVIÇO TÉCNICO ESPECIALIZADO','SERVICO TECNICO ESPECIALIZADO')
  and coalesce(se.nu_tamanho_servico,0) = 0
  and e.nu_contrato = 201
  and exists (
    select 1
    from gct.gcttb330_valor_indcdr_eqpe_previa vie
    left join gct.gcttb331_insumos_indcdr_eqpe_previa ise on (
      ise.nu_equipe = vie.nu_equipe
      and ise.nu_tipo_indicador = vie.nu_tipo_indicador
      and ise.nu_fatura = vie.nu_fatura
    )
    where vie.nu_equipe = e.nu_equipe
      and vie.nu_fatura = f.nu_fatura
      and vie.nu_tipo_grupo = tg.nu_tipo_grupo
      and vie.nu_contrato = c.nu_contrato
      and ise.nu_ajuste is null
  )
order by
  e.co_equipe,
  s.co_solicitacao;