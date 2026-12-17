begin;

--
-- STRY00211349: SIGCT - Relatório de Indicadores contrato unificado  
--

--
-- INICIO
--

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
select 
  dt_referencia, 
  nu_matricula, 
  nu_contrato, 
  gct.gctfn189_processar_indicadores_previa(dt_referencia, nu_matricula, nu_contrato) 
from 
  cte 
order by 
  nu_contrato;.

--
-- FIM
--
insert into gct.gcttb900_hstco_objetos_bd(no_objeto) values ('STRY00211349_03_DML.sql');

commit;
