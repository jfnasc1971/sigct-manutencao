with per as (
	select
		distinct e.nu_equipe,
		e.co_equipe,
		c.co_contrato,
		f.nu_fatura,
		f.de_fatura,
		f.dt_inicio_fatura,
		f.dt_final_fatura
	from
		gct.gcttb087_equipe e
		inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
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
		inner join gct.gcttb112_tipo_indicador ti on (
			ti.nu_tipo_indicador = vie.nu_tipo_indicador
			and ti.sg_tipo_indicador = 'IP'
		)
		left join gct.gcttb331_insumos_indcdr_eqpe_previa ise on (
			ise.nu_equipe = vie.nu_equipe
			and ise.nu_tipo_indicador = vie.nu_tipo_indicador
			and ise.nu_fatura = vie.nu_fatura
		)
	where
		ise.nu_ajuste is null
		and e.nu_contrato = 201
),
det as (
	select
		p.co_equipe,
		p.co_contrato,
		c.no_contrato,
		ai.no_sigla_area,
		com.no_comunidade,
		tg.no_tipo_grupo,
		p.de_fatura,
		p.dt_inicio_fatura,
		p.dt_final_fatura,
		e.dt_considerar_fns,
		coalesce(s.co_solicitacao, se.nu_solicitacao :: varchar) co_sol,
		s.de_tipo_solicitacao,
		se.nu_tamanho_servico,
		concat_ws(
			'; ',
			case
				when s.nu_solicitacao is null then 'Solicitação não encontrada (gcttb005)'
			end,
			case
				when s.nu_solicitacao is not null
				and s.de_tipo_solicitacao is null then 'Tipo de solicitação nulo'
			end,
			case
				when upper(s.de_tipo_solicitacao) in ('DEFEITO', 'MANUTENCAO CORRETIVA') then 'Tipo ' || s.de_tipo_solicitacao || ' não compõe os PF (apenas dias de defeito)'
			end,
			case
				when sc.ic_servico_compoe_calculo_fns is distinct
				from
					'S' then 'Não compõe FNS (ic_servico_compoe_calculo_fns = ' || coalesce(sc.ic_servico_compoe_calculo_fns, 'nulo') || ')'
			end,
			case
				when se.co_falha_solicitacao is distinct
				from
					'NF' then 'Solicitação com falha (' || coalesce(se.co_falha_solicitacao, 'nulo') || ')'
			end,
			case
				when s.nu_solicitacao is not null
				and s.dh_efetiva is null then 'Sem data efetiva'
			end,
			case
				when s.nu_solicitacao is not null
				and se1.nu_situacao_atendimento is null then 'Situação ' || coalesce(s.de_situacao_solicitacao, '?') || ' (' || s.nu_situacao_solicitacao || ') não configurada IP'
			end,
			case
				when coalesce(se.nu_tamanho_servico, 0) = 0 then 'Tamanho de serviço (0 PF)'
			end
		) motivo
	from
		per p
		inner join gct.gcttb087_equipe e on e.nu_equipe = p.nu_equipe
		inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
		inner join gct.gcttb010_contrato c on c.nu_contrato = e.nu_contrato
		inner join gct.gcttb032_tipo_grupo tg on tg.nu_tipo_grupo = e.nu_tipo_grupo
		inner join gct.gcttb405_comunidade com on com.nu_comunidade = ai.nu_comunidade
		inner join gct.gcttb086_solicitacao_equipe se on se.nu_equipe = p.nu_equipe
		inner join gct.gcttb088_ciclo_trabalho cct on (
			cct.nu_equipe = se.nu_equipe
			and cct.nu_ciclo_trabalho = se.nu_ciclo_trabalho
		)
		left join gct.gcttb005_solicitacao s on s.nu_solicitacao = se.nu_solicitacao
		left join gct.gcttb055_servico_contrato sc on (
			sc.nu_contrato = e.nu_contrato
			and sc.nu_tipo_grupo = e.nu_tipo_grupo
			and sc.nu_tipo_servico = se.nu_tipo_servico
		)
		left join gct.gcttb191_servico_entregue se1 on (
			se1.nu_situacao_atendimento = s.nu_situacao_solicitacao
			and se1.nu_contrato = e.nu_contrato
			and se1.nu_tipo_grupo = e.nu_tipo_grupo
			and se1.nu_tipo_indicador = 38
		)
	where
		cct.dt_alvo_ciclo_trabalho :: date between p.dt_inicio_fatura
		and p.dt_final_fatura
		and upper(s.de_situacao_solicitacao) in ('PRONTO', 'CONCLUÍDO', 'CONCLUIDO', 'IMPLANTADO')
		and upper(s.de_tipo_solicitacao) NOT in (
			'MANUTENÇÃO CORRETIVA',
			'MANUTENCAO CORRETIVA',
			'DEFEITO',
			'SERVIÇO TÉCNICO ESPECIALIZADO',
			'SERVICO TECNICO ESPECIALIZADO'
		)
)
select
	row_number() over() as id,
	co_equipe,
	co_contrato,
	no_contrato,
	no_sigla_area,
	no_comunidade,
	no_tipo_grupo,
	de_fatura,
	dt_inicio_fatura,
	dt_final_fatura,
	dt_considerar_fns,
	co_sol,
	de_tipo_solicitacao,
	nu_tamanho_servico,
	motivo
from
	det
where
	motivo <> ''
order by
	id;