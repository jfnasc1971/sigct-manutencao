-- Function: gct.calcular_md5(p_texto text, p_ic_converter_para_minuscula boolean)
-- ERROR: function gct.normalizar_texto(text, boolean) does not exist
-- HINT: No function matches the given name and argument types. You might need to add explicit type casts.

CREATE OR REPLACE FUNCTION gct.calcular_md5(p_texto text, p_ic_converter_para_minuscula boolean DEFAULT false)
 RETURNS text
 LANGUAGE plpgsql
AS $function$

declare
  
  v_result text;

begin
  select md5(gct.normalizar_texto(p_texto, p_ic_converter_para_minuscula)) into v_result;
  return v_result;
end;  

$function$;
