--
-- Historias em situação Pronto ou Concluído, sem data efetiva registrada.
-- Extração simplificada contendo todas as histórias em situação Pronto ou Concluído, sem data efetiva registrada.
--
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
  ct.co_ciclo_trabalho,
  s.dh_inicio_desenvolvimento,
  s.dh_prevista,
  s.dh_efetiva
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
  inner join gct.gcttb086_solicitacao_equipe se on se.nu_equipe = e.nu_equipe
  inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
  inner join gct.gcttb088_ciclo_trabalho ct
     on ct.nu_equipe = se.nu_equipe
    and ct.nu_ciclo_trabalho = se.nu_ciclo_trabalho
where
  upper(trim(s.de_situacao_solicitacao)) in ('PRONTO', 'CONCLUIDO', 'CONCLUÍDO')
  --and upper(s.de_tipo_solicitacao) NOT in ('MANUTENÇÃO CORRETIVA','MANUTENCAO CORRETIVA','DEFEITO','SERVIÇO TÉCNICO ESPECIALIZADO','SERVICO TECNICO ESPECIALIZADO')
  and s.dh_efetiva is null
  --and e.co_equipe = 'BRE202500237'
order by
  1,2,3;