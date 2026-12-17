with cte as (
  select
    distinct c.co_contrato || ' - ' || c.no_contrato as no_contrato,
    tg.no_tipo_grupo,
    ti.sg_tipo_indicador,
    ti.no_tipo_indicador,
    cast('Entregues' as varchar) as no_agrupador,
    sa.no_situacao_atendimento
  from
    gct.gcttb191_servico_entregue se
    inner join gct.gcttb092_situacao_atendimento sa on sa.nu_situacao_atendimento = se.nu_situacao_atendimento
    inner join gct.gcttb010_contrato c on c.nu_contrato = se.nu_contrato
    inner join gct.gcttb032_tipo_grupo tg on se.nu_tipo_grupo = tg.nu_tipo_grupo
    inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = se.nu_tipo_indicador
  where
    se.nu_contrato = 201
  union
  select
    distinct c.co_contrato || ' - ' || c.no_contrato as no_contrato,
    tg.no_tipo_grupo,
    ti.sg_tipo_indicador,
    ti.no_tipo_indicador,
    cast('Contratados' as varchar) as no_agrupador,
    sa.no_situacao_atendimento
  from
    gct.gcttb192_servico_contratado se
    inner join gct.gcttb092_situacao_atendimento sa on sa.nu_situacao_atendimento = se.nu_situacao_atendimento
    inner join gct.gcttb010_contrato c on c.nu_contrato = se.nu_contrato
    inner join gct.gcttb032_tipo_grupo tg on se.nu_tipo_grupo = tg.nu_tipo_grupo
    inner join gct.gcttb112_tipo_indicador ti on ti.nu_tipo_indicador = se.nu_tipo_indicador
  where
    se.nu_contrato = 201
)
select
  row_number() over() as id,
  cte.*
from
  cte
order by
  no_agrupador,
  no_tipo_grupo,
  sg_tipo_indicador,
  no_situacao_atendimento