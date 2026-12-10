-- Function: gct.gctfn130_consolidar_dstrbco_custos_demanda(p_dt_referencia date, p_nu_contrato numeric, p_nu_mtrca_responsavel numeric)
-- ERROR: column "nu_fatura" does not exist
-- HINT: Perhaps you meant to reference the column "gcttb600_dstrbco_custo.de_fatura".

CREATE OR REPLACE FUNCTION gct.gctfn130_consolidar_dstrbco_custos_demanda(p_dt_referencia date, p_nu_contrato numeric, p_nu_mtrca_responsavel numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$

/*

RELEASE NOTES

STRY00023299: SIGCT - Adaptação de relatórios e indicadores para o Service Now ( RTC 25313232 )
RTC 22637212 - SIGCT - Melhoria da Funcionalidade Distribuição de Custos
RTC 20971481 - [SIGCT] GT60 VITEC - Calcular Custo por Unidade Gestora

*/

DECLARE
  
  v_nu_dstrbco_custo numeric;
  v_result numeric;
  v_qt_solicitacoes numeric;
  empenho record;
  distribuicao record;

BEGIN

  v_nu_dstrbco_custo := nextval('gct.gctsq600_nu_dstrbco_custo');

  for empenho in (
    select
      fo.no_fornecedor,
      a.nu_empenho,
      f.nu_fatura,
      f.dt_mes_ano_referencia,
      f.dt_final_fatura,
      c.nu_contrato,
      c.no_contrato,
      c.co_contrato,
      c.ic_tipo_contratacao,
      current_timestamp dh_geracao
    from
      gct.gcttb700_empenho a
      inner join gct.gcttb010_contrato c on c.nu_contrato = a.nu_contrato
      inner join gct.gcttb011_fornecedor fo on fo.nu_fornecedor = c.nu_fornecedor
      inner join gct.gcttb102_fatura f on f.nu_fatura = a.nu_fatura
      inner join gct.gcttb103_faturamento fat on fat.nu_faturamento = f.nu_faturamento
    where
      a.nu_situacao_empenho = 1
      and c.ic_tipo_contratacao = 'D'
      and f.dt_mes_ano_referencia = p_dt_referencia
      and a.nu_contrato = p_nu_contrato
	  and f.nu_situacao_fatura = 5
  )
  loop

    update 
      gct.gcttb600_dstrbco_custo 
    set 
      nu_tipo_stco_dstrbco_custo = 2
    where 
      nu_fatura = empenho.nu_fatura
      and nu_contrato = empenho.nu_contrato;
    
    raise notice 'DISTRIBUICAO DE CUSTOS - CONTRATO: % % EMPENHO: % FATURA: % % CODIGO DISTRIBUICAO: % REGISTRANDO A DISTRIBUICAO...', 
      empenho.nu_contrato, empenho.co_contrato, empenho.nu_empenho, empenho.nu_fatura, empenho.dt_final_fatura, v_nu_dstrbco_custo;

    insert into gct.gcttb600_dstrbco_custo (
      nu_dstrbco_custo,
      nu_empenho,
      nu_contrato,
      nu_fatura,
      dt_mes_ano_referencia,
      co_contrato,
      no_contrato,
      nu_fornecedor,
      no_fornecedor,
      nu_tipo_stco_dstrbco_custo,
      ic_tipo_contratacao,
      nu_mtrca_responsavel,
      dh_geracao
    )
    select 
      v_nu_dstrbco_custo, 
      a.nu_empenho,
      c.nu_contrato, 
      f.nu_fatura, 
      f.dt_final_fatura as dt_mes_ano_referencia, 
      c.co_contrato,
      c.no_contrato, 
      fo.nu_fornecedor, 
      fo.no_fornecedor,
      1, -- gerado 
      c.ic_tipo_contratacao, 
      p_nu_mtrca_responsavel,
      current_timestamp dh_geracao
    from 
      gct.gcttb700_empenho a
      inner join gct.gcttb010_contrato c on c.nu_contrato = a.nu_contrato
      inner join gct.gcttb011_fornecedor fo on fo.nu_fornecedor = c.nu_fornecedor
      inner join gct.gcttb102_fatura f on f.nu_fatura = a.nu_fatura
      inner join gct.gcttb103_faturamento fat on fat.nu_faturamento = f.nu_faturamento
    where 
      c.ic_tipo_contratacao = 'D'
      and a.nu_situacao_empenho = 1
      and a.nu_fatura = empenho.nu_fatura
      and a.nu_contrato = empenho.nu_contrato
    order by 
      fat.no_faturamento, f.co_sitio, c.no_contrato;

    raise notice 'DISTRIBUICAO DE CUSTOS - CONTRATO: % % EMPENHO: % FATURA: % % CODIGO DISTRIBUICAO: % REGISTRANDO AS CONTRATACOES...', 
      empenho.nu_contrato, empenho.co_contrato, empenho.nu_empenho, empenho.nu_fatura, empenho.dt_final_fatura, v_nu_dstrbco_custo;

    insert into gct.gcttb601_dstrbco_custo_contratacao (
      nu_dstrbco_custo,
      nu_empenho,
      nu_contrato,
      nu_fatura,
      nu_contratacao,
      co_contratacao,
      nu_ordem_servico,
      co_ordem_servico,
      nu_item_portfolio,
      no_item_portfolio,
      no_sigla_sistema,
      nu_modulo,
      no_modulo,
      nu_comunidade,
      no_comunidade,
      nu_area,
      sg_area,
      nu_tipo_grupo,
      no_tipo_grupo,
      nu_tipo_servico,
      no_tipo_servico,
      nu_rubrica,
      co_rubrica,
      nu_unidade_custo,
      sg_unidade_custo,
      vr_custo_contratacao
    )
    select distinct
      v_nu_dstrbco_custo,
      a.nu_empenho,
      a.nu_contrato,
      a.nu_fatura,
      nu_demanda as nu_contratacao,
      co_demanda as co_contratacao,
      nu_ordem_servico,
      co_ordem_servico,
      nu_item_portfolio,
      no_item_portfolio,
      no_sigla_sistema,
      nu_modulo,
      no_modulo,
      nu_comunidade,
      no_comunidade,
      nu_area_interna nu_area,
      no_sigla_area sg_area,
      t.nu_tipo_grupo,
      t.no_tipo_grupo,
      t.nu_tipo_servico,
      t.no_tipo_servico,
      nu_rubrica,
      case when t.ic_centro_custo_solicitacao = 'N' then co_rubrica else null end,
      case when t.ic_centro_custo_solicitacao = 'N' then nu_unidade_custo else null end,
      case when t.ic_centro_custo_solicitacao = 'N' then sg_unidade_custo else null end,
      null::numeric vr_custo_contratacao
    from 
      gct.gcttb700_empenho a
      inner join gct.gcttb010_contrato c on c.nu_contrato = a.nu_contrato
      inner join gct.gcttb730_empenho_termo t on a.nu_empenho = t.nu_empenho
    where 
      c.ic_tipo_contratacao = 'D'
      and a.nu_fatura = empenho.nu_fatura
      and a.nu_contrato = empenho.nu_contrato
      and a.nu_situacao_empenho = 1;

    raise notice 'DISTRIBUICAO DE CUSTOS - CONTRATO: % % EMPENHO: % FATURA: % % CODIGO DISTRIBUICAO: % REGISTRANDO AS SOLICITACOES...', 
      empenho.nu_contrato, empenho.co_contrato, empenho.nu_empenho, empenho.nu_fatura, empenho.dt_final_fatura, v_nu_dstrbco_custo;

    insert into gct.gcttb602_dstrbco_custo_solicitacao(
      nu_dstrbco_custo,
      nu_empenho,
      nu_contrato,
      nu_fatura,
      nu_contratacao,
      nu_solicitacao,
      co_solicitacao,
      co_servicenow,
      nu_ordem_servico,
      nu_item_portfolio,
      no_item_portfolio,
      no_sigla_sistema,
      nu_modulo,
      no_modulo,
      no_squad,
      nu_situacao_solicitacao,
      de_situacao_solicitacao,
      ic_bef,
      nu_rubrica,
      co_rubrica,
      nu_unidade_custo,
      sg_unidade_custo,
      pc_participacao_solicitacao,
      vr_financeiro,
      vr_custo_solicitacao
    )
    select
      v_nu_dstrbco_custo, 
      ts.nu_empenho,
      ts.nu_contrato,
      ts.nu_fatura,
      t.nu_demanda as nu_contratacao,
      ts.nu_solicitacao,
      ts.co_solicitacao,
      ts.co_servicenow,
      t.nu_ordem_servico,
      t.nu_item_portfolio,
      t.no_item_portfolio,
      t.no_sigla_sistema,
      t.nu_modulo,
      t.no_modulo,
      ts.no_squad,
      ts.nu_situacao_solicitacao,
      ts.de_situacao_solicitacao,
      ts.ic_bef,
      t.nu_rubrica,
      t.co_rubrica,
      t.nu_unidade_custo,
      t.sg_unidade_custo,
      st.pc_atendimento_solicitacao,
      sum(ts.vr_financeiro) as vr_financeiro,
      sum(ts.vr_financeiro_liquido) as vr_custo_solicitacao
    from
      gct.gcttb700_empenho e
      inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
      inner join gct.gcttb730_empenho_termo t on (
        e.nu_empenho = t.nu_empenho
        and e.nu_contrato = t.nu_contrato
        and e.nu_fatura = t.nu_fatura
      )
      inner join gct.gcttb732_empenho_termo_solicitacao ts on (
        ts.nu_empenho = t.nu_empenho
        and ts.nu_contrato = t.nu_contrato
        and ts.nu_fatura = t.nu_fatura
        and ts.nu_termo = t.nu_termo
      )
      left join (
          select
            st1.nu_empenho,
            st1.nu_contrato,
            st1.nu_fatura,
            st1.nu_termo,
            st1.nu_solicitacao,
            sum(st1.pc_solicitacao_entrega) pc_solicitacao_entrega,
            st1.pc_atendimento_solicitacao
          from 
            gct.gcttb733_empenho_solicitacao_termo st1
          where  
            st1.nu_empenho = empenho.nu_empenho
            and st1.nu_contrato = empenho.nu_contrato
            and st1.nu_fatura = empenho.nu_fatura
          group by
            st1.nu_empenho,
            st1.nu_contrato,
            st1.nu_fatura,
            st1.nu_termo,
            st1.nu_solicitacao,
            st1.pc_atendimento_solicitacao            
      ) st on (
        ts.nu_empenho = st.nu_empenho
        and ts.nu_contrato = st.nu_contrato
        and ts.nu_fatura = st.nu_fatura
        and ts.nu_termo = st.nu_termo
        and ts.nu_solicitacao = st.nu_solicitacao
      )         
    where
      e.nu_empenho = empenho.nu_empenho
      and e.nu_contrato = empenho.nu_contrato
      and e.nu_fatura = empenho.nu_fatura
    group by
      ts.nu_empenho,
      ts.nu_contrato,
      ts.nu_fatura,
      t.nu_demanda,
      ts.nu_solicitacao,
      ts.co_solicitacao,
      ts.co_servicenow,
      t.nu_ordem_servico,
      t.nu_item_portfolio,
      t.no_item_portfolio,
      t.no_sigla_sistema,
      t.nu_modulo,
      t.no_modulo,
      ts.no_squad,
      ts.nu_situacao_solicitacao,
      ts.de_situacao_solicitacao,
      ts.ic_bef,
      c.ic_tipo_contratacao,
      t.nu_rubrica,
      t.co_rubrica,
      t.nu_unidade_custo,
      t.sg_unidade_custo,
      st.pc_atendimento_solicitacao;

    raise notice 'DISTRIBUICAO DE CUSTOS - CONTRATO: % % EMPENHO: % FATURA: % % CODIGO DISTRIBUICAO: % TOTALIZANDO...', 
      empenho.nu_contrato, empenho.co_contrato, empenho.nu_empenho, empenho.nu_fatura, empenho.dt_final_fatura, v_nu_dstrbco_custo;

    for distribuicao in (
      select 
        dc.nu_dstrbco_custo, 
        dc.nu_empenho, 
        dc.nu_contrato, 
        dc.nu_fatura, 
        dc.nu_contratacao,
        count(ds.nu_solicitacao) qt_solicitacoes
      from 
        gct.gcttb601_dstrbco_custo_contratacao dc 
        left join gct.gcttb602_dstrbco_custo_solicitacao ds on (
          ds.nu_dstrbco_custo = dc.nu_dstrbco_custo
          and ds.nu_empenho = dc.nu_empenho 
          and ds.nu_contrato = dc.nu_contrato
          and ds.nu_fatura = dc.nu_fatura
          and ds.nu_contratacao = dc.nu_contratacao
        )
      where 
        dc.nu_dstrbco_custo = v_nu_dstrbco_custo
      group by
        dc.nu_dstrbco_custo, 
        dc.nu_empenho, 
        dc.nu_contrato, 
        dc.nu_fatura, 
        dc.nu_contratacao
      having
        count(ds.nu_solicitacao) = 0
    )
    loop

      update 
        gct.gcttb601_dstrbco_custo_contratacao t1 
      set 
        vr_custo_contratacao = t2.vr_custo_contratacao 
      from (
        select
          v_nu_dstrbco_custo as nu_dstrbco_custo, 
          nu_demanda, 
          nu_ordem_servico,
          sum(vr_financeiro_termo) vr_custo_contratacao 
        from 
          gct.gcttb700_empenho a
          inner join gct.gcttb010_contrato c on c.nu_contrato = a.nu_contrato
          inner join gct.gcttb730_empenho_termo t on a.nu_empenho = t.nu_empenho
        where 
          c.ic_tipo_contratacao = 'D'
          and a.nu_fatura = empenho.nu_fatura
          and a.nu_contrato = empenho.nu_contrato
          and a.nu_situacao_empenho = 1
        group by
          v_nu_dstrbco_custo, 
          nu_demanda, 
          nu_ordem_servico
      ) t2
      where
        t1.nu_dstrbco_custo = t2.nu_dstrbco_custo
        and t1.nu_contratacao = t2.nu_demanda
        and t1.nu_ordem_servico = t2.nu_ordem_servico;

    end loop;

    -- --
    -- --
    -- --
    -- update 
    --   gct.gcttb601_dstrbco_custo_contratacao t1 
    -- set 
    --   vr_custo_contratacao = t2.vr_custo_contratacao 
    -- from (
    --   select
    --     v_nu_dstrbco_custo as nu_dstrbco_custo,
    --     a.nu_contrato,
    --     nu_demanda as nu_contratacao,
    --     nu_ordem_servico,
    --     sum(vr_financeiro_termo) vr_custo_contratacao
    --   from
    --     gct.gcttb700_empenho a
    --     inner join gct.gcttb010_contrato c on c.nu_contrato = a.nu_contrato
    --     inner join gct.gcttb730_empenho_termo t on a.nu_empenho = t.nu_empenho
    --   where
    --     c.ic_tipo_contratacao = 'D'
    --     and a.nu_fatura = empenho.nu_fatura
    --     and a.nu_contrato = empenho.nu_contrato
    --     and a.nu_situacao_empenho = 1
    --     and not exists (
    --       select
    --         null
    --       from
    --         gct.gcttb732_empenho_termo_solicitacao ts
    --       where
    --         ts.nu_empenho = t.nu_empenho
    --         and ts.nu_contrato = t.nu_contrato
    --         and ts.nu_fatura = t.nu_fatura
    --         and ts.nu_termo = t.nu_termo
    --     )
    --   group by
    --     a.nu_contrato,
    --     nu_demanda,
    --     nu_ordem_servico
    -- ) t2
    -- where
    --   t1.nu_dstrbco_custo = t2.nu_dstrbco_custo
    --   and t1.nu_contrato = t2.nu_contrato
    --   and t1.nu_contratacao = t2.nu_contratacao
    --   and t1.nu_ordem_servico = t2.nu_ordem_servico;        

    -- update 
    --   gct.gcttb601_dstrbco_custo_contratacao t1 
    -- set 
    --   vr_custo_contratacao = coalesce(vr_custo_contratacao,0::numeric) + t2.vr_custo_solicitacao 
    -- from (
    --   select
    --     nu_dstrbco_custo,
    --     nu_contrato,
    --     nu_contratacao,
    --     nu_ordem_servico,
    --     sum(coalesce(vr_financeiro, 0 :: numeric)) - sum(coalesce(vr_custo_solicitacao, 0 :: numeric)) as vr_custo_solicitacao
    --   from
    --     gct.gcttb602_dstrbco_custo_solicitacao dcs
    --   where
    --     dcs.nu_dstrbco_custo = v_nu_dstrbco_custo
    --   group by
    --     nu_dstrbco_custo,
    --     nu_contrato,
    --     nu_contratacao,
    --     nu_ordem_servico
    -- ) t2
    -- where
    --   t1.nu_dstrbco_custo = t2.nu_dstrbco_custo
    --   and t1.nu_contrato = t2.nu_contrato
    --   and t1.nu_contratacao = t2.nu_contratacao
    --   and t1.nu_ordem_servico = t2.nu_ordem_servico; 

  end loop;
  
  return v_result;

END;
$function$;
