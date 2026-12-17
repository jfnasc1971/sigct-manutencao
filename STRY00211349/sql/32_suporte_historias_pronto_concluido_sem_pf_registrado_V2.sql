select
  row_number() over() as id,
  c.no_contrato,
  e.co_equipe,
  tg.no_tipo_grupo,
  ai.no_sigla_area,
  com.no_comunidade,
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
where
  upper(s.de_situacao_solicitacao) in ('PRONTO','CONCLUÍDO','CONCLUIDO','IMPLANTADO')
  and upper(s.de_tipo_solicitacao) NOT in ('MANUTENÇÃO CORRETIVA','MANUTENCAO CORRETIVA','DEFEITO','SERVIÇO TÉCNICO ESPECIALIZADO','SERVICO TECNICO ESPECIALIZADO')
  and coalesce(se.nu_tamanho_servico,0) = 0
  --and e.co_equipe = 'BRE202500268'
order by
  1,2,3;