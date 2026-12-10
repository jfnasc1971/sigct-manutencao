-- Function: gct.gctfn202_ordem_pagamento()
-- ERROR: function gct.gctfn200_gerar_ordem_pagamento(numeric) does not exist
-- HINT: No function matches the given name and argument types. You might need to add explicit type casts.

CREATE OR REPLACE FUNCTION gct.gctfn202_ordem_pagamento()
 RETURNS void
 LANGUAGE plpgsql
AS $function$	
		declare
			fatura	RECORD;
			nu_op NUMERIC;
		BEGIN

			FOR fatura IN
				select distinct o.nu_fatura from gct.gcttb105_ordem_pagamento o
				inner join gct.gcttb108_amsta_termo_ordm_pgmno t on t.nu_ordem_pagamento = o.nu_ordem_pagamento
				where o.nu_area_pagamento <> t.nu_area_pagamento and nu_situacao_ordem_pagamento in (1,3)
			LOOP
				DELETE FROM gct.gcttb108_amsta_termo_ordm_pgmno where nu_ordem_pagamento in (
					SELECT distinct nu_ordem_pagamento FROM gct.gcttb105_ordem_pagamento
					 WHERE nu_fatura = fatura.nu_fatura
				);
				DELETE FROM gct.gcttb105_ordem_pagamento o where o.nu_fatura = fatura.nu_fatura;
				PERFORM gct.gctfn200_gerar_ordem_pagamento(fatura.nu_fatura);
			END LOOP;
		END;

	$function$;
