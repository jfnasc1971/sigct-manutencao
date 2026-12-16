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
  ic.qt_perfil_contratados,
  ic.qt_desligamento_perfis,
  ise.dt_inicio_indicador,
  ise.dt_final_indicador,
  vie.vr_calculo_indicador,
  vie.vr_faixa_fns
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
    and vie.nu_tipo_indicador = 40
  )
  inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = vie.nu_tipo_indicador
  inner join gct.gcttb331_insumos_indcdr_eqpe_previa ise on (
    ise.nu_equipe = vie.nu_equipe
    and ise.nu_fatura = vie.nu_fatura
    and ise.nu_tipo_grupo = vie.nu_tipo_grupo
    and ise.nu_contrato = vie.nu_contrato
    and ise.nu_tipo_indicador = vie.nu_tipo_indicador
  )
  left join gct.gcttb295_insumos_indicador_contratada ic on (
    ic.nu_contrato = ise.nu_contrato
    and ic.dt_inicio_indicador = ise.dt_inicio_indicador
  )
where
  vie.nu_contrato = 201
  and e.nu_tipo_grupo = 10
order by
  c.no_contrato,
  e.co_equipe;
