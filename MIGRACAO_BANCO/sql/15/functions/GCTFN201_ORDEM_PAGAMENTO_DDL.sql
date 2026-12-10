-- DDL PostgreSQL 18: gct.gctfn201_ordem_pagamento
-- AVISO LEGADO/CATALOGO: Chama gctfn200_gerar_ordem_pagamento(numeric), mas a assinatura atual exige (numeric, numeric).

CREATE OR REPLACE FUNCTION gct.gctfn201_ordem_pagamento()
 RETURNS void
 LANGUAGE plpgsql
AS $function$	
		declare
			fatura	RECORD;
			nu_op NUMERIC;
		BEGIN

			FOR fatura IN
				select distinct nu_fatura
				from  gct.gcttb102_fatura    
				where nu_situacao_fatura = 5
				and nu_faturamento not in(16,17)
				and nu_fatura not in (
					SELECT DISTINCT nu_fatura FROM gct.gcttb105_ordem_pagamento
				)
			LOOP
				
				PERFORM gct.gctfn200_gerar_ordem_pagamento(fatura.nu_fatura);
			END LOOP;
		END;

	$function$;
