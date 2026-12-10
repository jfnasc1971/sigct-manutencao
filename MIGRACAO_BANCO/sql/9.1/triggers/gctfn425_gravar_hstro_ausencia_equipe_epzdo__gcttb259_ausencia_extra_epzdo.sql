-- Trigger function: gct.gctfn425_gravar_hstro_ausencia_equipe_epzdo ON gct.gcttb259_ausencia_extra_epzdo
-- ERROR: column me.nu_equipe_epzdo does not exist

CREATE OR REPLACE FUNCTION gct.gctfn425_gravar_hstro_ausencia_equipe_epzdo()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$

/*

RELEASE NOTES

RTC 23164417 - SIGCT - Contratos Especializados - Ajustes e correções pós-implantação

*/

    declare
        
        --
        out_json text;

        --            

        v_co_equipe 			  text;
		v_no_contrato 		      text; 
		v_nu_contrato             numeric(6);
		v_nu_matricula            text;
		v_nu_matricula_old        text;
		v_no_membro 		      text; 
		v_no_membro_old 		  text; 
		v_no_perfil 		      text; 
		v_no_perfil_old		      text; 
		
        houve_alteracao           boolean;
		
		v_nu_tipo_grupo           numeric(6);
        
    begin



		if (tg_op = 'INSERT' OR tg_op = 'UPDATE') then
		
		
				houve_alteracao = false;

				out_json = null;
				
				select
					e.co_equipe_epzdo ,
					gc.no_contrato , 
					gc.nu_contrato
				into
					v_co_equipe,
					v_no_contrato, 
					v_nu_contrato					
				from
						gct.gcttb250_equipe_epzdo e 
					inner join gct.gcttb252_equipe_epzdo_cntro geec on geec.nu_equipe_epzdo = e.nu_equipe_epzdo
					inner join gct.gcttb010_contrato gc on gc.nu_contrato = geec.nu_contrato
					inner join gct.gcttb258_agrupamento ga on ga.nu_agrupamento = e.nu_agrupamento
					inner join gct.gcttb257_tipo_agrupamento gta on gta.nu_tipo_agrupamento = ga.nu_tipo_agrupamento
					inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna 
					where
					e.nu_equipe_epzdo = NEW.nu_equipe_epzdo;
					
				select 
					m.no_membro,
					m.nu_matricula
				into 
					v_no_membro,
					v_nu_matricula
				from gct.gcttb418_membros m
				where m.nu_membro = NEW.nu_membro;	
				
				select p.de_perfil 
				into v_no_perfil		
				from gct.gcttb521_perfil_profissional  p
				where nu_perfil = NEW.nu_perfil;
				
				select me.nu_tipo_grupo
				into v_nu_tipo_grupo
				from gct.gcttb251_vgnca_mbro_eqpe_epzdo me
				where me.nu_membro = NEW.nu_membro AND me.nu_perfil = NEW.nu_perfil AND me.nu_equipe_epzdo = NEW.nu_equipe_epzdo  AND me.nu_contrato = v_nu_contrato;	
			

					
				if (tg_op = 'INSERT') then
		 
					out_json = '{';

					out_json = out_json ||'"Código da Squad":["' || coalesce(v_co_equipe, '') || '"]';
					out_json = out_json ||', "Contrato":["' || coalesce(v_no_contrato, '') || '"]'; 
		 
					
					if trim(coalesce(NEW.dh_lancamento::text, '')) <> '' then
					  out_json = out_json ||', "Data de Lançamento":["' || coalesce(to_char(NEW.dh_lancamento,    'DD/MM/YYYY HH24:MI'), '') || '"]';
					end if;
					
					if trim(coalesce(NEW.nu_membro::text, '')) <> '' then
					  out_json = out_json ||', "Matrícula":["' || coalesce(v_nu_matricula, '') || '"]';
					end if;
					
					if trim(coalesce(NEW.nu_membro::text, '')) <> '' then
					  out_json = out_json ||', "Nome do Membro":["' || coalesce(v_no_membro, '') || '"]';
					end if;
					
					if trim(coalesce(NEW.nu_perfil::text, '')) <> '' then
					  out_json = out_json ||', "Perfil":["' || coalesce(v_no_perfil, '') || '"]';
					end if;			
					
					if trim(coalesce(NEW.co_sitio::text, '')) <> '' then
					  out_json = out_json ||', "Site":["' || coalesce(NEW.co_sitio, '') || '"]';
					end if;
					
					if trim(coalesce(NEW.dh_modificacao::text, '')) <> '' then
					  out_json = out_json ||', "Data de Modifição":["' || coalesce(to_char(NEW.dh_modificacao,    'DD/MM/YYYY HH24:MI'), '') || '"]';
					end if;			
		 
					out_json = out_json || '}';

					houve_alteracao = true;  

				end if;

				if( tg_op = 'UPDATE') then

					if(NEW.nu_acao_historico = 258 or NEW.nu_acao_historico = 256 or NEW.nu_acao_historico = 257) then
				
						select 
							m.no_membro,
							m.nu_matricula
						into 
							v_no_membro_old,
							v_nu_matricula_old
						from gct.gcttb418_membros m
						where m.nu_membro = OLD.nu_membro;			

						select p.de_perfil 
						into v_no_perfil_old		
						from gct.gcttb521_perfil_profissional  p
						where nu_perfil = OLD.nu_perfil;			

						select me.nu_tipo_grupo
						into v_nu_tipo_grupo
						from gct.gcttb251_vgnca_mbro_eqpe_epzdo me
						where me.nu_membro = OLD.nu_membro AND me.nu_perfil = OLD.nu_perfil AND me.nu_equipe_epzdo = OLD.nu_equipe_epzdo  AND me.nu_contrato = v_nu_contrato;	
						
						-- open json    
						out_json = '{';
						


						out_json = out_json ||'"Código da Equipe":["' || coalesce(v_co_equipe, '') || '"]';
						out_json = out_json ||', "Contrato":["' || coalesce(v_no_contrato, '') || '"]'; 
									
						IF(to_char(OLD.dh_lancamento, 'DD/MM/YYYY HH24:MI') <> to_char(NEW.dh_lancamento, 'DD/MM/YYYY HH24:MI')) THEN
						  out_json = out_json ||', "Data de Lançamento":["' 
											  || coalesce(to_char(OLD.dh_lancamento, 'DD/MM/YYYY HH24:MI'),'')  
											  || '","' 
											  || coalesce(to_char(NEW.dh_lancamento, 'DD/MM/YYYY HH24:MI'), '') || '"]';
						  houve_alteracao = true;                    
						END IF;

						IF(OLD.nu_membro <> NEW.nu_membro) THEN
						  out_json = out_json ||', "Matrícula":["' || coalesce(v_nu_matricula_old::text, '')
											  || '","'
											  || coalesce(v_nu_matricula::text, '') || '"]';
						  houve_alteracao = true;
						END IF;
		 
						IF(OLD.nu_membro <> NEW.nu_membro) THEN
						  out_json = out_json ||', "Nome do Membro":["' || coalesce(v_no_membro_old::text, '')  
											  || '","' 
											  || coalesce(v_no_membro::text, '') || '"]';
						  houve_alteracao = true;
						END IF;
					
						 IF(OLD.nu_perfil <> NEW.nu_perfil) THEN
						  out_json = out_json ||', "Perfil":["' || coalesce(v_no_perfil_old::text, '')  
											  || '","' 
											  || coalesce(v_no_perfil::text, '') || '"]';
						  houve_alteracao = true;
						END IF;   
						
						 IF(OLD.co_sitio <> NEW.co_sitio) THEN
						  out_json = out_json ||', "Site":["' || coalesce(old.co_sitio::text, '')  
											  || '","' 
											  || coalesce(new.co_sitio::text, '') || '"]';
						  houve_alteracao = true;
						END IF;  				

						IF(to_char(OLD.dh_lancamento, 'DD/MM/YYYY HH24:MI') <> to_char(NEW.dh_modificacao, 'DD/MM/YYYY HH24:MI')) THEN
						  out_json = out_json ||', "Data de Modificação":["' 
											  || coalesce(to_char(OLD.dh_modificacao, 'DD/MM/YYYY HH24:MI'),'')  
											  || '","' 
											  || coalesce(to_char(NEW.dh_modificacao, 'DD/MM/YYYY HH24:MI'), '') || '"]';
						  houve_alteracao = true;                    
						END IF;	            
			 

						
						out_json = substr(out_json, 0, length(out_json)) || '}';
						
					end if;
				 
				end if;
				
				
				if houve_alteracao and (out_json like '{%}' and length(out_json) > 2) then

								INSERT INTO gct.gcttb360_hstrco_equipe_epzdo (
												nu_hstrco_equipe_epzdo, 
												nu_acao_hstrco, 
												nu_mtrca_acao_hstro, 
												dh_acao_hstrco, 
												de_campo_alterado, 
												nu_equipe_epzdo,
												nu_contrato,
												nu_tipo_grupo)
												
								VALUES (
												NEXTVAL('gct.gctsq360_nu_hstrco_equipe_epzdo'), 
												NEW.nu_acao_historico, 
												NEW.nu_mtrca_acao_hstro, 
												now(), 
												out_json::text, 
												NEW.nu_equipe_epzdo,
												v_nu_contrato,
												v_nu_tipo_grupo);	
				end if;									
			
		end if;	
		
		if( tg_op = 'DELETE' ) then
		
			select
				e.co_equipe_epzdo ,
				gc.no_contrato , 
				gc.nu_contrato
			into
				v_co_equipe,
				v_no_contrato, 
				v_nu_contrato					
			from
					gct.gcttb250_equipe_epzdo e 
				inner join gct.gcttb252_equipe_epzdo_cntro geec on geec.nu_equipe_epzdo = e.nu_equipe_epzdo
				inner join gct.gcttb010_contrato gc on gc.nu_contrato = geec.nu_contrato
				inner join gct.gcttb258_agrupamento ga on ga.nu_agrupamento = e.nu_agrupamento
				inner join gct.gcttb257_tipo_agrupamento gta on gta.nu_tipo_agrupamento = ga.nu_tipo_agrupamento
				inner join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna 
				where
				e.nu_equipe_epzdo = OLD.nu_equipe_epzdo;		
		
			select 
				m.no_membro,
				m.nu_matricula
			into 
				v_no_membro_old,
				v_nu_matricula_old
			from gct.gcttb418_membros m
			where m.nu_membro = OLD.nu_membro;			

			select p.de_perfil 
			into v_no_perfil_old		
			from gct.gcttb521_perfil_profissional  p
			where nu_perfil = OLD.nu_perfil;	 

			select me.nu_tipo_grupo
			into v_nu_tipo_grupo
			from gct.gcttb251_vgnca_mbro_eqpe_epzdo me
			where me.nu_membro = OLD.nu_membro AND me.nu_perfil = OLD.nu_perfil AND me.nu_equipe_epzdo = OLD.nu_equipe_epzdo  AND me.nu_contrato = v_nu_contrato;	
					
			out_json = '{';

			out_json = out_json ||'"Código da Squad":["' || coalesce(v_co_equipe, '') || '"]';
			out_json = out_json ||', "Contrato":["' || coalesce(v_no_contrato, '') || '"]'; 
 
			
			if trim(coalesce(OLD.dh_lancamento::text, '')) <> '' then
			  out_json = out_json ||', "Data de Lançamento":["' || coalesce(to_char(OLD.dh_lancamento,    'DD/MM/YYYY HH24:MI'), '') || '"]';
			end if;
			
			if trim(coalesce(OLD.nu_membro::text, '')) <> '' then
			  out_json = out_json ||', "Matrícula":["' || coalesce(v_nu_matricula_old, '') || '"]';
			end if;
			
			if trim(coalesce(OLD.nu_membro::text, '')) <> '' then
			  out_json = out_json ||', "Nome do Membro":["' || coalesce(v_no_membro_old, '') || '"]';
			end if;
			
			if trim(coalesce(OLD.nu_perfil::text, '')) <> '' then
			  out_json = out_json ||', "Perfil":["' || coalesce(v_no_perfil_old, '') || '"]';
			end if;			
			
			if trim(coalesce(OLD.co_sitio::text, '')) <> '' then
			  out_json = out_json ||', "Site":["' || coalesce(OLD.co_sitio, '') || '"]';
			end if;
			
			if trim(coalesce(OLD.dh_modificacao::text, '')) <> '' then
			  out_json = out_json ||', "Data de Modificação":["' || coalesce(to_char(OLD.dh_modificacao,    'DD/MM/YYYY HH24:MI'), '') || '"]';
			end if;			
 
			out_json = out_json ||', "Situação":["Excluído."]'; 
			
			out_json = out_json || '}';

			houve_alteracao = true;  
			
			out_json = substr(out_json, 0, length(out_json)) || '}';

			if houve_alteracao and (out_json like '{%}' and length(out_json) > 2) then

							INSERT INTO gct.gcttb360_hstrco_equipe_epzdo (
											nu_hstrco_equipe_epzdo, 
											nu_acao_hstrco, 
											nu_mtrca_acao_hstro, 
											dh_acao_hstrco, 
											de_campo_alterado, 
											nu_equipe_epzdo,
											nu_contrato,
											nu_tipo_grupo)
											
							VALUES (
											NEXTVAL('gct.gctsq360_nu_hstrco_equipe_epzdo'), 
											OLD.nu_acao_historico, 
											OLD.nu_mtrca_acao_hstro, 
											now(), 
											out_json::text, 
											OLD.nu_equipe_epzdo,
											v_nu_contrato,
											v_nu_tipo_grupo);			
			end if;
		 
		end if;		

  
        RETURN NULL;
    end;
$function$;

-- Trigger: ati_gcttb259_1
CREATE TRIGGER ati_gcttb259_1 AFTER INSERT OR DELETE OR UPDATE ON gct.gcttb259_ausencia_extra_epzdo FOR EACH ROW EXECUTE FUNCTION gct.gctfn425_gravar_hstro_ausencia_equipe_epzdo();
