begin;

--
-- STRY00211349: SIGCT - Relatório de Indicadores contrato unificado  
--

--
-- INICIO
--

delete from gct.gcttb331_insumos_indcdr_eqpe_previa;
delete from gct.gcttb330_valor_indcdr_eqpe_previa;
--
-- FIM
--
insert into gct.gcttb900_hstco_objetos_bd(no_objeto) values ('STRY00211349_RETORNO_03_DML.sql');

commit;
