-- DDL PostgreSQL 18: gct.calcular_md5
-- FIX: Corrigida chamada gct.normalizar_texto -> gct.normalizar

CREATE OR REPLACE FUNCTION gct.calcular_md5(p_texto text, p_ic_converter_para_minuscula boolean DEFAULT false)
 RETURNS text
 LANGUAGE plpgsql
AS $function$

declare
  
  v_result text;

begin
  select md5(gct.normalizar(p_texto, p_ic_converter_para_minuscula)) into v_result;
  return v_result;
end;  

$function$;
