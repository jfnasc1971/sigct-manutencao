select
  e.co_equipe,
  tg.no_tipo_grupo,
  ai.no_sigla_area,
  com.no_comunidade,
  pp.de_perfil,
  'f' || lpad(cast(m.nu_matricula as varchar), 6, '0') co_matricula,
  coalesce(m.no_membro, 'N/A') no_membro,
  vme.dt_inicio_membro,
  vme.dt_fim_membro,
  vme.ic_membro_turnover
from
  gct.gcttb010_contrato c
  inner join gct.gcttb087_equipe e on e.nu_contrato = c.nu_contrato
  inner join gct.gcttb001_area_interna ai on e.nu_area_interna = ai.nu_area_interna
  inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
  inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  inner join gct.gcttb419_vigencia_membros_equipe vme on vme.nu_equipe = e.nu_equipe
  inner join gct.gcttb418_membros m on m.nu_membro = vme.nu_membro
  inner join gct.gcttb521_perfil_profissional pp on pp.nu_perfil = vme.nu_perfil
where
  c.nu_contrato = 201
order by
  e.co_equipe,
  tg.no_tipo_grupo,
  pp.de_perfil,
  m.nu_matricula,
  vme.dt_inicio_membro desc