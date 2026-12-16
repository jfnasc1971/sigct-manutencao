--
-- IDE - INDICADOR DE DESENVOLVIMENTO DE SOFTWARE
--
with cte as (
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
      select
        vie1.vr_faixa_fns
      from
        gct.gcttb172_valor_indicador_equipe vie1
      where
        vie1.nu_equipe = vie.nu_equipe
        and vie1.nu_tipo_indicador = 36 -- IE
        and vie1.nu_fatura = vie.nu_fatura
    ) "IE",
    (
      select
        gi.vr_peso_tipo_indicador
      from
        gct.gcttb115_grupo_indicador gi
      where
        gi.nu_contrato = e.nu_contrato
        and gi.nu_tipo_grupo = e.nu_tipo_grupo
        and gi.nu_tipo_indicador = 36
    ) "IE (PESO)",
    (
      select
        vie1.vr_faixa_fns
      from
        gct.gcttb172_valor_indicador_equipe vie1
      where
        vie1.nu_equipe = vie.nu_equipe
        and vie1.nu_tipo_indicador = 38
        and vie1.nu_fatura = vie.nu_fatura
    ) "IP",
    (
      select
        gi.vr_peso_tipo_indicador
      from
        gct.gcttb115_grupo_indicador gi
      where
        gi.nu_contrato = e.nu_contrato
        and gi.nu_tipo_grupo = e.nu_tipo_grupo
        and gi.nu_tipo_indicador = 38
    ) "IP (PESO)",
    (
      select
        vie1.vr_faixa_fns
      from
        gct.gcttb172_valor_indicador_equipe vie1
      where
        vie1.nu_equipe = vie.nu_equipe
        and vie1.nu_tipo_indicador = 39
        and vie1.nu_fatura = vie.nu_fatura
    ) "IQ",
    (
      select
        gi.vr_peso_tipo_indicador
      from
        gct.gcttb115_grupo_indicador gi
      where
        gi.nu_contrato = e.nu_contrato
        and gi.nu_tipo_grupo = e.nu_tipo_grupo
        and gi.nu_tipo_indicador = 39
    ) "IQ (PESO)",
    vie.vr_faixa_fns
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
  where
    1 = 1
    and tg.no_tipo_grupo = 'Desenvolvimento'
    and ti.sg_tipo_indicador = 'IDE' 
    --and e.co_equipe = 'BRE202500237'
)
select
  "EQUIPE",
  "CODIGO CONTRATO",
  "CONTRATO",
  "AREA",
  "COMUNIDADE",
  "GRUPO",
  "DT. FINAL FATURA",
  "FATURA",
  "COD. FATURA",
  "DATA CONSIDERAR FNS",
  "INDICADOR",
  cte."IE" AS "IE",
  cte."IE (PESO)",
  cte."IE" * cte."IE (PESO)" AS "IE * PESO",
  --
  cte."IQ" AS "IQ",
  cte."IQ (PESO)",
  cte."IQ" * cte."IQ (PESO)" AS "IQ * PESO",
  --	
  cte."IP" AS "IP",
  cte."IP (PESO)",
  cte."IP" * cte."IP (PESO)" AS "IP * PESO",
  cte.vr_faixa_fns as "VALOR INDICADOR"
from
  cte
order by
  "EQUIPE",
  "DT. FINAL FATURA";