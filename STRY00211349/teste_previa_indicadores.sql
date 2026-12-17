-- \i 'src/Objetos_BD/Functions/GCTFN189_PROCESSAR_INDICADORES_PREVIA_DDL.sql'
-- \i 'src/Objetos_BD/Functions/GCTFN190_INDCDR_EFTVDDE_SUPORTE_PREVIA_DDL.sql'
-- \i 'src/Objetos_BD/Functions/GCTFN191_INDCDR_TURNOVER_EQUIPE_PREVIA_DDL.sql'
-- \i 'src/Objetos_BD/Functions/GCTFN192_CALCULAR_FATOR_NIVEL_SERVICO_PREVIA_DDL.sql'
-- \i 'src/Objetos_BD/Functions/GCTFN193_INDCDR_EFIVDDE_PREVIA_DDL.sql'
-- \i 'src/Objetos_BD/Functions/GCTFN194_INDCDR_PRDTVDDE_PREVIA_DDL.sql'
-- \i 'src/Objetos_BD/Functions/GCTFN195_INDCDR_REDUCAO_DEFEITOS_PREVIA_DDL.sql'
-- \i 'src/Objetos_BD/Functions/GCTFN196_INDICADOR_NOTA_CODIGO_PREVIA_DDL.sql'
-- \i 'src/Objetos_BD/Functions/GCTFN197_INDICADOR_QUALIDADE_PREVIA_DDL.sql'
-- \i 'src/Objetos_BD/Functions/GCTFN198_CALCULAR_FATOR_NIVEL_SERVICO_PREVIA_DDL.sql'
-- \i 'src/Objetos_BD/Functions/GCTFN199_REGISTRAR_VALOR_INDCDR_EQPE_PREVIA_DDL.sql'

begin;

--select gct.gctfn189_processar_indicadores_previa(current_date, 1, 201); --, p_nu_equipe numeric DEFAULT NULL::numeric);

with cte as(
select
  distinct current_date dt_referencia,
  nu_contrato,
  1 nu_matricula
from
  gct.gcttb033_grupo_contrato gc
where
  gc.nu_tp_frma_calculo_pgto = 4
)
select dt_referencia, nu_matricula, nu_contrato, 
gct.gctfn189_processar_indicadores_previa(dt_referencia, nu_matricula, nu_contrato) 
from cte order by nu_contrato;

commit;