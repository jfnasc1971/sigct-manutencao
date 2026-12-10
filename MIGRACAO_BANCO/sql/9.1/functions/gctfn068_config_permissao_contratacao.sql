-- Function: gct.gctfn068_config_permissao_contratacao(p_nu_contrato numeric, p_nu_acao_perfil numeric, p_nu_tipo_solicitacao numeric, p_nu_situacao_solicitacao numeric, p_ic_permite_acao character)
-- ERROR: INSERT has more expressions than target columns

CREATE OR REPLACE FUNCTION gct.gctfn068_config_permissao_contratacao(p_nu_contrato numeric, p_nu_acao_perfil numeric, p_nu_tipo_solicitacao numeric, p_nu_situacao_solicitacao numeric, p_ic_permite_acao character)
 RETURNS void
 LANGUAGE plpgsql
AS $function$

DECLARE

BEGIN

  --
  --
  --
  insert into gct.gcttb149_permissao_contratacao
  select c.nu_contrato, 
         gc.nu_tipo_grupo, 
         sc.nu_tipo_servico, 
         sfo.nu_tipo_forma,
         p_nu_acao_perfil,
         p_nu_tipo_solicitacao,
         p_nu_situacao_solicitacao,
         p_ic_permite_acao
    from gct.gcttb010_contrato c
   inner join gct.gcttb033_grupo_contrato gc on gc.nu_contrato = c.nu_contrato
   inner join gct.gcttb055_servico_contrato sc on sc.nu_contrato = gc.nu_contrato and sc.nu_tipo_grupo = gc.nu_tipo_grupo
   inner join gct.gcttb017_servico_forma sfo on sfo.nu_tipo_servico = sc.nu_tipo_servico
   where c.nu_contrato = p_nu_contrato
   order by c.nu_contrato, gc.nu_tipo_grupo, sc.nu_tipo_servico, sfo.nu_tipo_forma; 

END;
$function$;
