-- Function: gct.gctfn129_consolidar_dstrbco_custos(p_de_fatura character varying, p_nu_mtrca_responsavel numeric, p_nu_contrato numeric)
-- ERROR: function gct.gctfn129_consolidar_dstrbco_custos(date, numeric, numeric) does not exist
-- HINT: No function matches the given name and argument types. You might need to add explicit type casts.

CREATE OR REPLACE FUNCTION gct.gctfn129_consolidar_dstrbco_custos(p_de_fatura character varying, p_nu_mtrca_responsavel numeric, p_nu_contrato numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$

/*

RELEASE NOTES

RTC 21768581 - SIGCT - Correção da regra do BEF
RTC 21695172 - SIGCT - SIGCT - Corrigir inconsistências encontradas no Relatório de Distribuição de Custos referentes ao faturamento 02/2024
RTC 20971481 - [SIGCT] GT60 VITEC - Calcular Custo por Unidade Gestora

*/

DECLARE
  
  faturamento record;

BEGIN
  
  for faturamento in (
    select distinct
      a.nu_contrato,
      c.ic_tipo_contratacao,
      f.dt_mes_ano_referencia
    from
      gct.gcttb700_empenho a
      inner join gct.gcttb010_contrato c on c.nu_contrato = a.nu_contrato
      inner join gct.gcttb102_fatura f on f.nu_fatura = a.nu_fatura
    where
      a.nu_situacao_empenho = 1
      and f.de_fatura = p_de_fatura
      and a.nu_contrato = p_nu_contrato
  )
  loop

    perform gct.gctfn129_consolidar_dstrbco_custos(faturamento.dt_mes_ano_referencia, p_nu_mtrca_responsavel, faturamento.nu_contrato);

  end loop;

  return 0;

END;
$function$;
