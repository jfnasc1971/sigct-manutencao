-- Function: gct.gctfn436_pesquisa_descr_acao_equipe(p_nu_equipe numeric, p_nu_acao numeric)
-- ERROR: syntax error at end of input

CREATE OR REPLACE FUNCTION gct.gctfn436_pesquisa_descr_acao_equipe(p_nu_equipe numeric, p_nu_acao numeric)
 RETURNS text
 LANGUAGE plpgsql
AS $function$

/*

RELEASE NOTES

RTC 21071947 - SIGCT - Evoluir Repactuação dos Contratos Ágeis - Alteração de Repactuação Tradicional e Ágil

*/

DECLARE

  v_inicio text;
  v_final text;
  v_nome_campo text;
  v_descricao text;
  v_perfil text;
  v_sprint text;
  v_cod_sol text;
  v_ic_dist text; 
  v_tp_atendimento text; 
  v_tamanho text; 
  v_fatura text; 
  
begin

case 
	when p_nu_acao = 166 then	
		v_nome_campo = 'Data de Início de Atendimento';
	when (p_nu_acao = 182 or p_nu_acao = 181) then
		v_nome_campo = 'Data Início de Vigência de Membros';
	when (p_nu_acao = 174 or p_nu_acao = 175) then
		v_nome_campo = 'Data Prevista';	
	when (p_nu_acao = 189 or p_nu_acao = 190 or p_nu_acao = 191 or p_nu_acao = 192) then
		v_nome_campo = 'Data Prevista';	
	when (p_nu_acao = 193) then
		v_nome_campo = 'Tamanho';		
	
	else
		v_nome_campo = '';
end case;	

select
	 gct.obter_valor_json(de_campo_alterado, v_nome_campo,1),
	 gct.obter_valor_json(de_campo_alterado, v_nome_campo,2),
	 gct.obter_valor_json(de_campo_alterado, 'Perfil',1),
	 gct.obter_valor_json(de_campo_alterado, 'Sprint',1),
	 gct.obter_valor_json(de_campo_alterado, 'Fatura',1),
	 gct.obter_valor_json(de_campo_alterado, 'Código da Solicitação',1)
into
	v_inicio, v_final, v_perfil, v_sprint,v_fatura, v_cod_sol, v_tamanho
from
	gct.gcttb308_historico_equipe ghe
where
	nu_equipe = p_nu_equipe
	and nu_acao_historico = p_nu_acao
order by
	nu_historico_equipe desc limit 1;
 
select
	gc.ic_distribui_profissional 
into
	v_ic_dist
from
	gct.gcttb010_contrato gc
	inner join gct.gcttb087_equipe ge on ge.nu_contrato = gc.nu_contrato 
where
	ge.nu_equipe = p_nu_equipe;
	
select
	ic_tipo_atendimento
into
	v_tp_atendimento	
from
	gct.gcttb033_grupo_contrato ggc
inner join gct.gcttb010_contrato gc on	gc.nu_contrato = ggc.nu_contrato
inner join gct.gcttb087_equipe ge on ge.nu_contrato  = gc.nu_contrato 
where ge.nu_equipe = p_nu_equipe  and ge.nu_tipo_grupo = ggc.nu_tipo_grupo;	
			


case 
	when p_nu_acao = 166 then	
		v_descricao = 'A data de início de atendimento da equipe alterada de ' || v_inicio || ' para ' || v_final;
	
	when p_nu_acao = 168 then
		v_descricao = 'A data de conclusão da equipe informada está compreendida dentro de um período de faturamento já fechado';
	
	when (p_nu_acao = 182 or p_nu_acao = 181) then
	
		case v_ic_dist
			when 'G' then
				v_descricao = 'A data ' || v_inicio || ' referente ao início da nova vigência de membros informada para equipe está compreendida dentro de um período de faturamento já fechado';
			when 'D' then
				v_descricao = 'A data ' || v_inicio || ' referente ao início da nova vigência de membros para o perfil profissional ' || v_perfil || ' informada para equipe está compreendida dentro de um período de faturamento já fechado';
			
		end case;

	 when (p_nu_acao = 174 or p_nu_acao = 175) then
		 v_descricao = 'Alterada a data alvo de ' || v_inicio || ' para ' || v_final  ||' da Sprint ' || v_sprint;
		
	when (p_nu_acao = 176) then
		 v_descricao = 'Excluída a sprint '  || v_sprint;	

	when p_nu_acao = 192 then
		v_descricao = 'Vinculação da solicitação '  || v_cod_sol || ' na sprint ' || v_sprint;
	 
	when p_nu_acao = 193 then
		v_descricao = 'Alterado o tamanho de '  || v_inicio || ' para ' || v_final || ' na sprint ' || v_sprint;
	
	when p_nu_acao = 194 then
		v_descricao = 'Desvinculação da solicitação '  || v_cod_sol || ' na sprint ' || v_sprint;
	
	when p_nu_acao = 195 then
		v_descricao = 'Vinculada nova solicitação '  || v_cod_sol || 'na equipe cuja data prevista é igual a ' || v_inicio || ' e está compreendida dentro de um período de faturamento já fechado';
	 
	when p_nu_acao = 193 then
		v_descricao = 'Alterada a data prevista de '  || v_inicio || ' para ' || v_final || ' da solicitação '  || v_cod_sol ||  ;
	
	when p_nu_acao = 196 then
		v_descricao = 'Desvinculada solicitação '  || v_cod_sol || ' da equipe cuja data pre compreendida dentro de um período de faturamento já fechado';
	
	when p_nu_acao = 189 then
		v_descricao = 'Vinculada nova solicitação manual'  || v_cod_sol || 'na equipe cuja data prevista é igual a ' || v_inicio || ' e está compreendida dentro de um período de faturamento já fechado';
	 
	when p_nu_acao = 190 then
		v_descricao = 'Alterada a data prevista de '  || v_inicio || ' para ' || v_final || ' da solicitação '  || v_cod_sol;
	
	when p_nu_acao = 191 then
		v_descricao = 'Desvinculada solicitação manual '  || v_cod_sol || ' da equipe cuja data pre compreendida dentro de um período de faturamento já fechado';	
		
	when p_nu_acao = 197 then
		v_descricao = 'Definido falha por culpa Caixa para a sprint '  || v_sprint || ' já concluída.';			

	when p_nu_acao = 198 then
		v_descricao = 'Cancelada a falha por culpa Caixa da sprint '  || v_sprint ;	

	when p_nu_acao = 172 then
		v_descricao = 'Definido falha por culpa Caixa para a solicitação '  || v_cod_sol || ' já concluída.';		

	when p_nu_acao = 173 then
		v_descricao = 'Cancelada a falha por culpa Caixa da solicitação '  || v_cod_sol ;				
		
	when p_nu_acao = 170 then
		case v_ic_dist
			when 'G' then
				v_descricao = 'Cadastrada  Ausência/Serviço Extraordinário para o período de faturamento ' || v_fatura;
			when 'D' then
				v_descricao = 'Cadastrada  Ausência/Serviço Extraordinário para o período de faturamento ' || v_fatura ||' para o perfil profissional.';
		end case;		
				
	when p_nu_acao = 205 then
		case v_ic_dist
			when 'G' then
				v_descricao = 'Excluída a Ausência/Serviço Extraordinário para o período de faturamento ' || v_fatura;
			when 'D' then
				v_descricao = ':Excluída a Ausência/Serviço Extraordinário para o período de faturamento ' || v_fatura  || ' para o perfil profissional.';			
		end case;
	else
		v_descricao = '';
end case;


return v_descricao;

END;
$function$;
