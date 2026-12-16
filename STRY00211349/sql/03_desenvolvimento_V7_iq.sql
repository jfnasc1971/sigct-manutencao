select *
from (
  select
    base.*,
    case
      when base.vr_iqrd is not null and base.vr_iqnp is not null
        then base.vr_iqrd * base.vr_peso_iqrd + base.vr_iqnp * base.vr_peso_iqnp
      when base.vr_iqrd is not null then base.vr_iqrd
      when base.vr_iqnp is not null then base.vr_iqnp
      else null
    end as vr_calculo_indicador
  from (
    select
      row_number() over() as id,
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
      ti.sg_tipo_indicador,
      ti.no_tipo_indicador,
      coalesce(rd.qt_itens_entregues_anterior,0) as qt_defeitos_corrigidos_anterior,
      coalesce(rd.qt_itens_contratados_anterior,0) as qt_defeitos_abertos_anterior,
      coalesce(rd.qt_itens_entregues,0) as qt_defeitos_corrigidos,
      coalesce(rd.qt_itens_contratados,0) as qt_defeitos_abertos,
      rd.vr_calculo_indicador as vr_razao_iqrd,
      case
        when coalesce(rd.qt_itens_entregues,0) > 0
         and coalesce(rd.qt_itens_contratados_anterior,0) = 0
         and coalesce(rd.qt_itens_contratados,0) = 0
        then 1.00
        else v43.vr_faixa_fns
      end as vr_iqrd,
      0.60 as vr_peso_iqrd,
      nullif(np.vr_soma_notas,0) as vr_soma_notas,
      coalesce(np.qt_itens_entregues,0) as qt_siglas,
      case when nullif(np.vr_soma_notas,0) is not null then np.vr_calculo_indicador end as vr_nota_media_iqnp,
      case when nullif(np.vr_soma_notas,0) is not null then v44.vr_faixa_fns end as vr_iqnp,
      0.40 as vr_peso_iqnp,
      vie.vr_calculo_indicador as vr_indicador_gravado,
      vie.vr_faixa_fns as vr_faixa_fns_gravada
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
      left join gct.gcttb331_insumos_indcdr_eqpe_previa rd on (
        rd.nu_equipe = vie.nu_equipe and rd.nu_fatura = vie.nu_fatura
        and rd.nu_tipo_indicador = 43 and rd.nu_ajuste is null
      )
      left join gct.gcttb331_insumos_indcdr_eqpe_previa np on (
        np.nu_equipe = vie.nu_equipe and np.nu_fatura = vie.nu_fatura
        and np.nu_tipo_indicador = 44 and np.nu_ajuste is null
      )
      left join gct.gcttb330_valor_indcdr_eqpe_previa v43 on (
        v43.nu_equipe = vie.nu_equipe and v43.nu_fatura = vie.nu_fatura
        and v43.nu_tipo_indicador = 43 and v43.nu_ajuste is null
      )
      left join gct.gcttb330_valor_indcdr_eqpe_previa v44 on (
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
order by x.dt_final_fatura;
