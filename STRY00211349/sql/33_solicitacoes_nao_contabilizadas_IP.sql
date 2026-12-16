with per as (
select
	distinct
    e.nu_equipe,
	e.co_equipe,
	c.co_contrato,
	f.nu_fatura,
	f.de_fatura,
	f.dt_inicio_fatura,
	f.dt_final_fatura,
	(date_trunc('month', f.dt_final_fatura) + interval '1 month' + interval '4 days')::date dt_ref
from
	gct.gcttb087_equipe e
join gct.gcttb010_contrato c on
	c.nu_contrato = e.nu_contrato
join gct.gcttb170_termo_equipe te on
	te.nu_equipe = e.nu_equipe
	and te.nu_tipo_termo = 21
	and te.nu_situacao_termo in (1, 3)
join gct.gcttb102_fatura f on
	f.nu_fatura = te.nu_fatura_gerada
join gct.gcttb172_valor_indicador_equipe vie on
	vie.nu_equipe = e.nu_equipe
	and vie.nu_fatura = f.nu_fatura
	and vie.nu_ajuste is null
join gct.gcttb112_tipo_indicador ti on
	ti.nu_tipo_indicador = vie.nu_tipo_indicador
	and ti.sg_tipo_indicador = 'IP'
),
det as (
select
	p.co_equipe,
	p.co_contrato,
	p.de_fatura,
	p.dt_final_fatura,
	coalesce(s.co_solicitacao, se.nu_solicitacao::varchar) co_sol,
	s.de_tipo_solicitacao,
	se.nu_tamanho_servico,
	concat_ws('; ',
      case when s.nu_solicitacao is null then 'Solicitação não encontrada na amostra (gcttb265)' end,
      case when s.nu_solicitacao is not null and s.de_tipo_solicitacao is null then 'Tipo de solicitação nulo' end,
      case when upper(s.de_tipo_solicitacao) in ('DEFEITO', 'MANUTENCAO CORRETIVA')
           then 'Tipo ' || s.de_tipo_solicitacao || ' não compõe os PF (apenas dias de defeito)' end,
      case when se.ic_solicitacao_compoe_fns is distinct from 'S'
           then 'Não compõe FNS (ic_solicitacao_compoe_fns = ' || coalesce(se.ic_solicitacao_compoe_fns, 'nulo') || ')' end,
      case when se.co_falha_solicitacao is distinct from 'NF'
           then 'Solicitação com falha (' || coalesce(se.co_falha_solicitacao, 'nulo') || ')' end,
      case when s.nu_solicitacao is not null and s.dh_efetiva is null
           then 'Sem data efetiva (dh_efetiva nula)' end,
      case when s.nu_solicitacao is not null and se1.nu_situacao_atendimento is null
           then 'Situação ' || coalesce(s.de_situacao_solicitacao, '?') || ' (' || s.nu_situacao_solicitacao || ') não configurada em gcttb191 para o IP' end,
      case when coalesce(se.nu_tamanho_servico, 0) = 0
           then 'Tamanho de serviço zerado/nulo (0 PF)' end
    ) motivo
from
	per p
join gct.gcttb266_amsta_slctco_equipe se on
	se.dt_referencia = p.dt_ref
	and se.nu_equipe = p.nu_equipe
join gct.gcttb264_amsta_equipe e on
	e.dt_referencia = se.dt_referencia
	and e.nu_contrato = se.nu_contrato
	and e.nu_equipe = se.nu_equipe
join gct.gcttb267_amsta_ciclo_trabalho cct on
	cct.dt_referencia = se.dt_referencia
	and cct.nu_contrato = se.nu_contrato
	and cct.nu_equipe = se.nu_equipe
	and cct.nu_ciclo_trabalho = se.nu_ciclo_trabalho
left join gct.gcttb265_amsta_solicitacao s on
	s.dt_referencia = se.dt_referencia
	and s.nu_contrato = se.nu_contrato
	and s.nu_equipe = se.nu_equipe
	and s.nu_solicitacao = se.nu_solicitacao
left join gct.gcttb191_servico_entregue se1 on
	se1.nu_situacao_atendimento = s.nu_situacao_solicitacao
	and se1.nu_contrato = e.nu_contrato
	and se1.nu_tipo_grupo = e.nu_tipo_grupo
	and se1.nu_tipo_indicador = 38
where
  cct.dt_alvo_ciclo_trabalho::date between p.dt_inicio_fatura and p.dt_final_fatura
  and upper(s.de_situacao_solicitacao) in ('PRONTO','CONCLUÍDO','CONCLUIDO','IMPLANTADO')
  and upper(s.de_tipo_solicitacao) NOT in ('MANUTENÇÃO CORRETIVA','MANUTENCAO CORRETIVA','DEFEITO','SERVIÇO TÉCNICO ESPECIALIZADO','SERVICO TECNICO ESPECIALIZADO')
)
select
	co_equipe "EQUIPE",
	co_contrato "CONTRATO",
	de_fatura "CICLO",
	co_sol "HISTORIA/ITEM DE BACKLOG",
	de_tipo_solicitacao "TIPO SOLICITAÇÃO",
	motivo "MOTIVO",
	nu_tamanho_servico "VALOR CONTAGEM"
from
	det
where
	motivo <> ''
	--and co_equipe = 'BRE202500237'
	--and de_fatura = 'Outubro/2026'
order by
	dt_final_fatura,
	co_equipe,
	co_sol;