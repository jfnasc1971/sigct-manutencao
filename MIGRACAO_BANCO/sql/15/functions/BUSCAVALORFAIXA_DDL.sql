-- DDL PostgreSQL 18: gct.buscavalorfaixa
-- FIX: Substituido identificador inexistente qt_dia_atraso pelo parametro quantidade

CREATE OR REPLACE FUNCTION gct.buscavalorfaixa(quantidade numeric, tipo_faixa numeric)
 RETURNS numeric
 LANGUAGE plpgsql
AS $function$
	DECLARE	
		vr_faixa numeric;
		DESCOMPOSTA RECORD;
		sobra numeric;
		finalFaixaAnterior numeric;
		ch_tipo_faixa character;

	BEGIN

		--RAISE NOTICE 'TIPO FAIXA %', tipo_faixa;
		--RAISE NOTICE 'VALOR INT FAIXA %', quantidade;

		SELECT 
			IC_FORMA_BUSCA INTO ch_tipo_faixa 
		FROM 
			GCT.GCTTB056_TIPO_FAIXA
		WHERE
			NU_TIPO_FAIXA = tipo_faixa;

		IF ch_tipo_faixa = 'D' THEN

			--RAISE NOTICE 'BUSCA FAIXA %', 'DIRETA';
			
			SELECT 
				VR_FATOR_FAIXA INTO vr_faixa 
			FROM 
				GCT.GCTTB057_VALOR_FAIXA
			WHERE
				NU_TIPO_FAIXA = tipo_faixa
				AND ( QT_INICIO_FAIXA <= quantidade 
					AND QT_FINAL_FAIXA >= quantidade );
			
		ELSE
			--RAISE NOTICE 'BUSCA FAIXA %', 'DECOMPOSTA';

			finalFaixaAnterior = 0;
			
			FOR DESCOMPOSTA IN
				SELECT 
					* 
				FROM 
					GCT.GCTTB057_VALOR_FAIXA
				WHERE
					NU_TIPO_FAIXA = tipo_faixa
				ORDER BY QT_FINAL_FAIXA ASC
			LOOP

				--RAISE NOTICE 'FINAL %', DESCOMPOSTA.QT_FINAL_FAIXA;

				sobra = quantidade - DESCOMPOSTA.QT_FINAL_FAIXA;

				--RAISE NOTICE 'sobra %', sobra;

				IF quantidade >= DESCOMPOSTA.QT_FINAL_FAIXA THEN

					vr_faixa = vr_faixa + ( ( DESCOMPOSTA.QT_FINAL_FAIXA - COALESCE(finalFaixaAnterior,0) ) * DESCOMPOSTA.VR_FATOR_FAIXA ); 

					--RAISE NOTICE '1 - fatorRedutorAtraso %', fatorRedutorAtraso;

				ELSE

					IF sobra < 0 THEN

						vr_faixa = vr_faixa + ( ( quantidade - COALESCE(finalFaixaAnterior,0) ) * DESCOMPOSTA.VR_FATOR_FAIXA );

						--RAISE NOTICE '2 - fatorRedutorAtraso %', fatorRedutorAtraso;
						
					ELSE

						vr_faixa = vr_faixa + ( sobra * DESCOMPOSTA.VR_FATOR_FAIXA );

						--RAISE NOTICE '3 - fatorRedutorAtraso %', fatorRedutorAtraso;

					END IF;

					EXIT;

				END IF;


				finalFaixaAnterior = DESCOMPOSTA.QT_FINAL_FAIXA;

			END LOOP;

		END IF;

		IF vr_faixa = 0 THEN
			vr_faixa = 1;
		END IF;

		vr_faixa = COALESCE(vr_faixa,1);

		--RAISE NOTICE 'RESULTADO FAIXA %', vr_faixa;
		
		return vr_faixa;
	END;
$function$;
