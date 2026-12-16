-- FNS - DESENVOLVIMENTO
--
select distinct
  e.co_equipe "EQUIPE",
  c.co_contrato "CODIGO CONTRATO",
  c.no_contrato "CONTRATO",
  ai.no_sigla_area "AREA",
  com.no_comunidade "COMUNIDADE",
  tg.no_tipo_grupo "GRUPO",
  f.de_fatura "FATURA",
  f.nu_fatura::varchar "COD. FATURA",
  f.dt_inicio_fatura "DT. INICIO FATURA",
  f.dt_final_fatura "DT. FINAL FATURA",
  e.dt_considerar_fns "DATA CONSIDERAR FNS",   
  ti.sg_tipo_indicador AS "INDICADOR",
  (
    select vie1.vr_faixa_fns
    from gct.gcttb172_valor_indicador_equipe vie1
    where vie1.nu_equipe = vie.nu_equipe
    and vie1.nu_fatura = vie.nu_fatura
    and vie1.nu_tipo_indicador = 36
  ) as "IE",
  (
    select vie1.vr_faixa_fns
    from gct.gcttb172_valor_indicador_equipe vie1
    where vie1.nu_equipe = vie.nu_equipe
    and vie1.nu_fatura = vie.nu_fatura
    and vie1.nu_tipo_indicador = 38
  ) as "IP",
  (
    select vie1.vr_faixa_fns
    from gct.gcttb172_valor_indicador_equipe vie1
    where vie1.nu_equipe = vie.nu_equipe
    and vie1.nu_fatura = vie.nu_fatura
    and vie1.nu_tipo_indicador = 39
  ) as "IQ",
  (
    select vie1.vr_faixa_fns
    from gct.gcttb172_valor_indicador_equipe vie1
    where vie1.nu_equipe = vie.nu_equipe
    and vie1.nu_fatura = vie.nu_fatura
    and vie1.nu_tipo_indicador = 40
  ) as "IT",
  vie.vr_calculo_indicador "FNS APLICADO"
from
  gct.gcttb087_equipe e
  inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
  inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
  inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
  inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
  inner join gct.gcttb170_termo_equipe te on (
    te.nu_equipe = e.nu_equipe
    and te.nu_tipo_termo = 21
    and te.nu_situacao_termo in (1, 3)
  )
  inner join gct.gcttb102_fatura f on f.nu_fatura = te.nu_fatura_gerada
  inner join gct.gcttb172_valor_indicador_equipe vie on (
    vie.nu_equipe = e.nu_equipe
    and vie.nu_fatura = f.nu_fatura
  )
  inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = vie.nu_tipo_indicador
  left join gct.gcttb293_insumos_indicador_equipe ise on (
    ise.nu_equipe = vie.nu_equipe
    and ise.nu_tipo_indicador = vie.nu_tipo_indicador
    and ise.nu_fatura = vie.nu_fatura
  )
where
  1 = 1
  and tg.no_tipo_grupo = 'Desenvolvimento'
  and ti.sg_tipo_indicador IN ('FNS')
  and ise.nu_ajuste is null
  --and e.co_equipe = 'BRE202500237'
  --and f.dt_final_fatura = '2026-06-20'
  --and ise.dh_geracao_indicador_equipe is null
  --and e.nu_contrato = 202
order by
  f.dt_final_fatura;
