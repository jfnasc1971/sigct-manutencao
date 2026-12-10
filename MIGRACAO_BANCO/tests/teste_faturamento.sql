begin;

update gct.gcttb170_termo_equipe set nu_situacao_termo = 6 where nu_tipo_termo=11;

select gct.gctfn300_fechar_faturamento('2025-09-21',749);--,2507); --, <IN numeric p_nu_contrato>, <IN numeric p_nu_equipe>)}
select gct.gctfn300_fechar_faturamento('2025-10-21',749);--,2507); --, <IN numeric p_nu_contrato>, <IN numeric p_nu_equipe>)}
select gct.gctfn300_fechar_faturamento('2025-11-21',749);--,2507); --, <IN numeric p_nu_contrato>, <IN numeric p_nu_equipe>)}
select gct.gctfn300_fechar_faturamento('2025-12-21',749);--,2507); --, <IN numeric p_nu_contrato>, <IN numeric p_nu_equipe>)}
select gct.gctfn300_fechar_faturamento('2026-01-21',749);--,2507); --, <IN numeric p_nu_contrato>, <IN numeric p_nu_equipe>)}
select gct.gctfn300_fechar_faturamento('2026-02-21',749);--,2507); --, <IN numeric p_nu_contrato>, <IN numeric p_nu_equipe>)}
select gct.gctfn300_fechar_faturamento('2026-03-21',749);--,2507); --, <IN numeric p_nu_contrato>, <IN numeric p_nu_equipe>)}
select gct.gctfn300_fechar_faturamento('2026-04-21',749);--,2507); --, <IN numeric p_nu_contrato>, <IN numeric p_nu_equipe>)}

rollback;