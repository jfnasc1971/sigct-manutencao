--
-- Historias em situação Pronto ou Concluído, sem data efetiva registrada.
-- Extração simplificada contendo todas as histórias em situação Pronto ou Concluído, sem data efetiva registrada.
--
select
  c.no_contrato "CONTRATO",
  e.co_equipe "EQUIPE",
  tg.no_tipo_grupo "GRUPO",
  ai.no_sigla_area "AREA",
  com.no_comunidade "COMUNIDADE",
  s.co_solicitacao "HISTORIA/ITEM DE BACKLOG",
  s.de_tipo_solicitacao "TIPO",
  s.de_situacao_solicitacao "SITUACAO",
  SUBSTR(s.no_solicitacao,0,35) "DESCRICAO",
  s.dh_inicio_desenvolvimento "DT. INICIO",
  s.dh_prevista "DT. PREVISTA",
  s.dh_efetiva "DT. EFETIVA"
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
where
  upper(trim(s.de_situacao_solicitacao)) in ('PRONTO', 'CONCLUIDO', 'CONCLUÍDO')
  --and upper(s.de_tipo_solicitacao) NOT in ('MANUTENÇÃO CORRETIVA','MANUTENCAO CORRETIVA','DEFEITO','SERVIÇO TÉCNICO ESPECIALIZADO','SERVICO TECNICO ESPECIALIZADO')
  and s.dh_efetiva is null
  --and e.co_equipe = 'BRE202500237'
order by
  1,2,3;