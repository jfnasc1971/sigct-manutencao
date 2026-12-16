select
  e.co_equipe "EQUIPE",
  c.co_contrato "CODIGO CONTRATO",
  c.no_contrato "CONTRATO",
  ai.no_sigla_area "AREA",
  com.no_comunidade "COMUNIDADE",
  tg.no_tipo_grupo "GRUPO",
  f.dt_final_fatura "DT. FINAL FATURA",
  f.de_fatura "FATURA",
  f.nu_fatura "COD. FATURA",
  e.dt_considerar_fns "DATA CONSIDERAR FNS",
  --
  s.co_solicitacao "HISTORIA/ITEM DE BACKLOG",
  ha.de_situacao_solicitacao "SITUACAO",
  ha.dh_inicio_desenvolvimento "DT. INICIO",
  ha.dh_efetiva "DT. EFETIVA",
  ha.dh_apropriacao::date "DT. APROPRIACAO"
from
  gct.gcttb328_hstro_atendimento_defeito ha
  inner join gct.gcttb087_equipe e on e.nu_equipe = ha.nu_equipe
  inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
  inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
  inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
  inner join gct.gcttb102_fatura f on f.nu_fatura = ha.nu_fatura
  inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = ha.nu_solicitacao
order by
  e.co_equipe,
  f.dt_final_fatura,
  s.co_solicitacao