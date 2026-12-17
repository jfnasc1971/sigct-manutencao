select
  e.co_equipe,
  tg.no_tipo_grupo,
  ai.no_sigla_area,
  com.no_comunidade,
  f.de_fatura,
  f.dt_final_fatura,
  pp.de_perfil,
  a.qt_dia_ausencia,
  a.de_justificativa_alteracao
from
  gct.gcttb010_contrato c
  inner join gct.gcttb087_equipe e on e.nu_contrato = c.nu_contrato
  inner join gct.gcttb001_area_interna ai on e.nu_area_interna = ai.nu_area_interna
  inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
  inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  inner join gct.gcttb166_ausencia_servico_extra a on a.nu_equipe = e.nu_equipe
  inner join gct.gcttb521_perfil_profissional pp on pp.nu_perfil = a.nu_perfil_ausencia
  inner join gct.gcttb102_fatura f on f.nu_fatura = a.nu_fatura
where
  c.nu_contrato = 201
order by
  e.co_equipe,
  tg.no_tipo_grupo,
  f.dt_final_fatura,
  pp.de_perfil