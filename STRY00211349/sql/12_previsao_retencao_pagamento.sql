select
  *
from
  (
    select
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
      e.dt_inicio_atendimento,
      se1.no_situacao_equipe,
      e.dt_final_atendimento,
      CAST(
        (
          select
            count(*)
          from
            gct.gcttb086_solicitacao_equipe se
            inner join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
          where
            se.nu_equipe = e.nu_equipe
            and s.dh_inicio <= f.dt_final_fatura
            and s.dh_prevista >= f.dt_inicio_fatura
        ) AS bigint
      ) as qt_atendimentos,
      CAST(null AS bigint) as sprint_pendentes
    from
      gct.gcttb087_equipe e
      inner join gct.gcttb085_situacao_equipe se1 on se1.nu_situacao_equipe = e.nu_situacao_equipe
      inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
      inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
      inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
      inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
      inner join gct.gcttb033_grupo_contrato gc on (
        gc.nu_contrato = e.nu_contrato
        and gc.nu_tipo_grupo = e.nu_tipo_grupo
        and gc.ic_preve_retencao_pagamento = 'S'
      )
      inner join gct.gcttb102_fatura f on (
        f.nu_faturamento = c.nu_faturamento
        and f.co_sitio = ai.co_sitio
        and f.nu_situacao_fatura = 2
      )
    where
      (
        e.nu_situacao_equipe = 1
        or (
          e.nu_situacao_equipe = 2
          and e.dt_final_atendimento between f.dt_inicio_fatura
          and f.dt_final_fatura
        )
      )
      and gc.ic_tipo_atendimento = 'A'
      and c.nu_contrato = 202
    union
    select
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
      e.dt_inicio_atendimento,
      se1.no_situacao_equipe,
      e.dt_final_atendimento,
      CAST(
        (
          select
            count(*)
          from
            gct.gcttb088_ciclo_trabalho cct
            inner join gct.gcttb086_solicitacao_equipe se on cct.nu_equipe = se.nu_equipe
            and cct.nu_ciclo_trabalho = se.nu_ciclo_trabalho
          where
            cct.nu_equipe = e.nu_equipe
            and cct.nu_situacao_ciclo_trabalho in (1, 2, 14)
            and cct.dt_inicio_ciclo_trabalho <= f.dt_final_fatura
            and cct.dt_alvo_ciclo_trabalho >= f.dt_inicio_fatura
        ) AS bigint
      ) as qt_atendimentos,
      CAST(null AS bigint) as sprint_pendentes
    from
      gct.gcttb087_equipe e
      inner join gct.gcttb085_situacao_equipe se1 on se1.nu_situacao_equipe = e.nu_situacao_equipe
      inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
      inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
      inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
      inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
      inner join gct.gcttb033_grupo_contrato gc on (
        gc.nu_contrato = e.nu_contrato
        and gc.nu_tipo_grupo = e.nu_tipo_grupo
        and gc.ic_preve_retencao_pagamento = 'S'
      )
      inner join gct.gcttb102_fatura f on (
        f.nu_faturamento = c.nu_faturamento
        and f.co_sitio = ai.co_sitio
        and f.nu_situacao_fatura = 2
      )
    where
      (
        e.nu_situacao_equipe = 1
        or (
          e.nu_situacao_equipe = 2
          and e.dt_final_atendimento between f.dt_inicio_fatura
          and f.dt_final_fatura
        )
      )
      and gc.ic_tipo_atendimento = 'S'
      and c.nu_contrato = 202
    union
    select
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
      e.dt_inicio_atendimento,
      se1.no_situacao_equipe,
      e.dt_final_atendimento,
      CAST(null AS bigint) as qt_atendimentos,
      CAST(
        (
          select
            count(*)
          from
            gct.gcttb088_ciclo_trabalho cct
          where
            cct.nu_equipe = e.nu_equipe
            and cct.nu_situacao_ciclo_trabalho in (5)
        ) AS bigint
      ) as sprint_pendentes
    from
      gct.gcttb087_equipe e
      inner join gct.gcttb085_situacao_equipe se1 on se1.nu_situacao_equipe = e.nu_situacao_equipe
      inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
      inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
      inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
      inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
      inner join gct.gcttb033_grupo_contrato gc on (
        gc.nu_contrato = e.nu_contrato
        and gc.nu_tipo_grupo = e.nu_tipo_grupo
        and gc.ic_preve_retencao_pagamento = 'S'
      )
      inner join gct.gcttb102_fatura f on (
        f.nu_faturamento = c.nu_faturamento
        and f.co_sitio = ai.co_sitio
        and f.nu_situacao_fatura = 2
      )
    where
      gc.ic_tipo_atendimento = 'S'
      and c.nu_contrato = 202
  ) tb
where
  1 = 1