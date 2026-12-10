-- Function: gct.gctfn104_calc_tamanho_total_equipe(p_nu_fatura numeric, p_nu_equipe numeric)
-- ERROR: relation "gct.gctvw047_equipe_ciclos_trabalho_empenho" does not exist

CREATE OR REPLACE FUNCTION gct.gctfn104_calc_tamanho_total_equipe(p_nu_fatura numeric, p_nu_equipe numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$
DECLARE
  
  v_tamanho_equipe numeric;

BEGIN

  --
  -- tamanho da sprint
  --
  select
    sum(a.nu_tamanho_servico) into v_tamanho_equipe
  from
    gct.gctvw047_equipe_ciclos_trabalho_empenho a
  where
    a.nu_fatura = p_nu_fatura
    and a.nu_equipe = p_nu_equipe;

  return coalesce(v_tamanho_equipe,0);

END;
$function$;
