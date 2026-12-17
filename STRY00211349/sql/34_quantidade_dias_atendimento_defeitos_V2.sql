select
  row_number() over() as id,
  e.co_equipe,
  c.co_contrato,
  c.no_contrato,
  ai.no_sigla_area,
  com.no_comunidade,
  tg.no_tipo_grupo,
  f.dt_final_fatura,
  f.de_fatura,
  f.nu_fatura,
  e.dt_considerar_fns,
  s.co_solicitacao,
  ha.de_situacao_solicitacao,
  ha.dh_inicio_desenvolvimento,
  ha.dh_efetiva,
  ha.dh_apropriacao::date "dh_apropriacao"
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
  id,
  e.co_equipe,
  f.dt_final_fatura,
  s.co_solicitacao;