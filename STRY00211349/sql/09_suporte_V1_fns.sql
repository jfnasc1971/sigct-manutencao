with cte as (
  select
    row_number() over() as id,
    e.co_equipe,
    c.nu_contrato,
    c.co_contrato,
    c.no_contrato,
    ai.no_sigla_area,
    com.no_comunidade,
    tg.nu_tipo_grupo,
    tg.no_tipo_grupo,
    f.de_fatura,
    f.nu_fatura,
    f.dt_inicio_fatura,
    f.dt_final_fatura,
    e.dt_considerar_fns,
    ti.sg_tipo_indicador,
    ti.no_tipo_indicador,
    vie.vr_calculo_indicador,
    vie.vr_faixa_fns,
    (
      select
        vie1.vr_faixa_fns
      from
        gct.gcttb330_valor_indcdr_eqpe_previa vie1
      where
        vie1.nu_equipe = vie.nu_equipe
        and vie1.nu_fatura = vie.nu_fatura
        and vie1.nu_tipo_indicador = 37
    ) as vr_indicador_ie,
    (
      select
        vie1.vr_faixa_fns
      from
        gct.gcttb330_valor_indcdr_eqpe_previa vie1
      where
        vie1.nu_equipe = vie.nu_equipe
        and vie1.nu_fatura = vie.nu_fatura
        and vie1.nu_tipo_indicador = 40
    ) as vr_indicador_it
  from
    gct.gcttb087_equipe e
    inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
    inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
    inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
    inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
    inner join gct.gcttb102_fatura f on (
      f.nu_faturamento = c.nu_faturamento
      and f.co_sitio = ai.co_sitio
      and f.nu_situacao_fatura = 2
    )
    inner join gct.gcttb330_valor_indcdr_eqpe_previa vie on (
      vie.nu_equipe = e.nu_equipe
      and vie.nu_fatura = f.nu_fatura
      and vie.nu_tipo_grupo = tg.nu_tipo_grupo
      and vie.nu_contrato = c.nu_contrato
    )
    inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = vie.nu_tipo_indicador
    left join gct.gcttb331_insumos_indcdr_eqpe_previa ise on (
      ise.nu_equipe = vie.nu_equipe
      and ise.nu_tipo_indicador = vie.nu_tipo_indicador
      and ise.nu_fatura = vie.nu_fatura
    )
  where
    1 = 1
    and tg.no_tipo_grupo = 'Suporte'
    and ti.sg_tipo_indicador IN ('FNS')
    and ise.nu_ajuste is null
    and e.nu_contrato = 202 --:nuContrato
  order by
    f.dt_final_fatura
)
select
  *,
  (vr_indicador_ie + vr_indicador_it) / 2 as vr_fns_aplicado
from
  cte