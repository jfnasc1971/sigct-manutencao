select
  e.co_equipe "EQUIPE",
  c.co_contrato "CODIGO CONTRATO",
  c.no_contrato "CONTRATO",
  ai.no_sigla_area "AREA",
  com.no_comunidade "COMUNIDADE",
  tg.no_tipo_grupo "GRUPO",
  f.de_fatura "FATURA",
  f.nu_fatura :: varchar "COD. FATURA",
  f.dt_inicio_fatura "DT. INICIO FATURA",
  f.dt_final_fatura "DT. FINAL FATURA",
  e.dt_considerar_fns "DATA CONSIDERAR FNS",
  ti.sg_tipo_indicador as "INDICADOR",
  ic.dt_inicio_indicador as "DT. INICIO TRIMESTRE",
  ic.dt_final_indicador as "DT. FIM TRIMESTRE",
  ic.qt_desligamento_perfis "QT. DESLIGAMENTOS (TRIMESTRE)",
  ic.qt_perfil_contratados "QT. CONTRATADOS (TRIMESTRE)",
  vie.vr_calculo_indicador "VALOR INDICADOR",
  vie.vr_faixa_fns "FAIXA FNS"
FROM
  gct.gcttb170_termo_equipe te
  inner join gct.gcttb102_fatura f on f.nu_fatura = te.nu_fatura_gerada
  inner join gct.gcttb087_equipe e on (
    te.nu_equipe = e.nu_equipe
    and te.nu_tipo_termo = 21
    and te.nu_situacao_termo in (1, 3)
  )
  inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
  inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
  inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
  inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  inner join gct.gcttb033_grupo_contrato gc on (
    gc.nu_tipo_grupo = e.nu_tipo_grupo
    and gc.nu_contrato = e.nu_contrato
    and gc.nu_tipo_grupo = 10
  )
  inner join gct.gcttb172_valor_indicador_equipe vie on (
    vie.nu_equipe = te.nu_equipe
    and vie.nu_fatura = te.nu_fatura_gerada
    and vie.nu_tipo_indicador = 40
  )
  inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = vie.nu_tipo_indicador
  inner join gct.gcttb293_insumos_indicador_equipe i on (
    i.nu_equipe = vie.nu_equipe
    and i.nu_tipo_indicador = vie.nu_tipo_indicador
    and i.nu_fatura = vie.nu_fatura
  )
  inner join gct.gcttb295_insumos_indicador_contratada ic on (
    i.nu_contrato = ic.nu_contrato
    and i.nu_tipo_indicador = ic.nu_tipo_indicador
    and i.dt_inicio_indicador = ic.dt_inicio_indicador
  )
where
  1 = 1 
  --and vie.nu_equipe = 7064
order by
  vie.nu_fatura