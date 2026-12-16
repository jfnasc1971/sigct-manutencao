select distinct
  c.no_contrato "CONTRATO",
  e.co_equipe "EQUIPE",
  f.de_fatura "FATURA",
  tg.no_tipo_grupo "GRUPO",
  ai.no_sigla_area "AREA",
  com.no_comunidade "COMUNIDADE",
  s.co_solicitacao "HISTORIA/ITEM DE BACKLOG",
  s.de_tipo_solicitacao "TIPO",
  s.de_situacao_solicitacao "SITUACAO",
  SUBSTR(s.no_solicitacao,0,50) "DESCRICAO",
  e.dt_considerar_fns "DT. CONSIDERAR FNS",
  f.dt_final_fatura "DT. INICIO FATURA",
  f.dt_final_fatura "DT. FINAL FATURA",
  s.dh_inicio_desenvolvimento "DT. INICIO",
  s.dh_prevista "DT. PREVISTA",
  s.dh_efetiva "DT. EFETIVA"
from
  gct.gcttb087_equipe e
  inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
  inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
  inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
  inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  inner join gct.gcttb086_solicitacao_equipe se on se.nu_equipe = e.nu_equipe
  inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
  inner join gct.gcttb170_termo_equipe te on (
    te.nu_equipe = e.nu_equipe
    and te.nu_tipo_termo = 21
    and te.nu_situacao_termo in (1, 3)
    and e.nu_tipo_grupo = 10
  )
  inner join gct.gcttb102_fatura f on (
    f.nu_fatura = te.nu_fatura_gerada
    and s.dh_prevista::date between f.dt_inicio_fatura and f.dt_final_fatura
  )
where
  1=1
  --and e.co_equipe = 'BRE202500237'
order by
  c.no_contrato, e.co_equipe, f.dt_final_fatura, s.co_solicitacao;