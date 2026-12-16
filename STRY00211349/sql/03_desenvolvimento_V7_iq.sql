select *
from (
  select
    base.*,
    case
      when base."VALOR IQRD" is not null and base."VALOR IQNP" is not null
        then base."VALOR IQRD" * base."PESO IQRD" + base."VALOR IQNP" * base."PESO IQNP"
      when base."VALOR IQRD" is not null then base."VALOR IQRD"
      when base."VALOR IQNP" is not null then base."VALOR IQNP"
      else null
    end as "VALOR INDICADOR"
  from (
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
      ti.sg_tipo_indicador  AS "INDICADOR",   
      coalesce(rd.qt_itens_entregues_anterior,0) "DEFEITOS CORRIGIDOS PERIODO ANTERIOR",
      coalesce(rd.qt_itens_contratados_anterior,0) "DEFEITOS ABERTOS PERIODO ANTERIOR",
      coalesce(rd.qt_itens_entregues,0) "DEFEITOS CORRIGIDOS",
      coalesce(rd.qt_itens_contratados,0) "DEFEITOS ABERTOS",
      rd.vr_calculo_indicador "RAZAO IQRD",
      case
        when coalesce(rd.qt_itens_entregues,0) > 0
         and coalesce(rd.qt_itens_contratados_anterior,0) = 0
         and coalesce(rd.qt_itens_contratados,0) = 0
        then 1.00
        else v43.vr_faixa_fns
      end as "VALOR IQRD",
      0.60 as "PESO IQRD",
      nullif(np.vr_soma_notas,0) "SOMA NOTAS",
      coalesce(np.qt_itens_entregues,0) "QT. SIGLAS",
      case when nullif(np.vr_soma_notas,0) is not null then np.vr_calculo_indicador end "NOTA MEDIA IQNP",
      case when nullif(np.vr_soma_notas,0) is not null then v44.vr_faixa_fns end as "VALOR IQNP",
      0.40 as "PESO IQNP",
      vie.vr_calculo_indicador "VALOR INDICADOR GRAVADO",
      vie.vr_faixa_fns "FAIXA FNS GRAVADA"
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
      left join gct.gcttb293_insumos_indicador_equipe rd on (
        rd.nu_equipe = vie.nu_equipe and rd.nu_fatura = vie.nu_fatura
        and rd.nu_tipo_indicador = 43 and rd.nu_ajuste is null
      )
      left join gct.gcttb293_insumos_indicador_equipe np on (
        np.nu_equipe = vie.nu_equipe and np.nu_fatura = vie.nu_fatura
        and np.nu_tipo_indicador = 44 and np.nu_ajuste is null
      )
      left join gct.gcttb172_valor_indicador_equipe v43 on (
        v43.nu_equipe = vie.nu_equipe and v43.nu_fatura = vie.nu_fatura
        and v43.nu_tipo_indicador = 43 and v43.nu_ajuste is null
      )
      left join gct.gcttb172_valor_indicador_equipe v44 on (
        v44.nu_equipe = vie.nu_equipe and v44.nu_fatura = vie.nu_fatura
        and v44.nu_tipo_indicador = 44 and v44.nu_ajuste is null
      )
    where
      1 = 1
      and tg.no_tipo_grupo = 'Desenvolvimento'
      and ti.sg_tipo_indicador = 'IQ'
      and ise.nu_ajuste is null
      --and e.co_equipe = 'BRE202500237'
      --and f.dt_final_fatura = '2025-10-20'
      --and e.nu_contrato = 202
  ) base
) x
order by x."DT. FINAL FATURA";