-- Trigger function: gct.gctfn001_alter_web_service ON gct.gcttb067_solicita_altera_preco
-- ERROR: record "old" has no field "nu_demanda"

CREATE OR REPLACE FUNCTION gct.gctfn001_alter_web_service()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
		declare
			no_tabela varchar;
			ic_tabela varchar;
			nu_tabela numeric(10,0);
		begin
			no_tabela := TG_ARGV[0];

			if (no_tabela = 'gcttb023') then
				if (tg_op = 'DELETE') then
					nu_tabela := OLD.nu_demanda;
				elsif (tg_op != 'DELETE') then
					nu_tabela := NEW.nu_demanda;
				end if;
			elsif (no_tabela = 'gcttb021') then
				if (tg_op = 'DELETE') then
					nu_tabela := OLD.nu_demanda;
				elsif (tg_op != 'DELETE') then
					nu_tabela := NEW.nu_demanda;
				end if;
			elsif (no_tabela = 'gcttb046') then
				if (tg_op = 'DELETE') then
					nu_tabela := OLD.nu_demanda;
				elsif (tg_op != 'DELETE') then
					nu_tabela := NEW.nu_demanda;
				end if;
			elsif (no_tabela = 'gcttb022') then
				if (tg_op = 'DELETE') then
					nu_tabela := OLD.nu_demanda;
				elsif (tg_op != 'DELETE') then
					nu_tabela := NEW.nu_demanda;
				end if;
			elsif (no_tabela = 'gcttb026') then
				if (tg_op = 'DELETE') then
				   SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb026_entrega entrega_
					JOIN gct.gcttb023_ordem_servico ordem_ on entrega_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE entrega_.nu_entrega = OLD.nu_entrega LIMIT 1 OFFSET 0;
				elsif (tg_op != 'DELETE') then
				    SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb026_entrega entrega_
					JOIN gct.gcttb023_ordem_servico ordem_ on entrega_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE entrega_.nu_entrega = NEW.nu_entrega LIMIT 1 OFFSET 0;
				end if;
			elsif (no_tabela = 'gcttb027') then
				if (tg_op = 'DELETE') then
				    SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb027_movimento_entrega mov_
					JOIN gct.gcttb026_entrega entrega_ on mov_.nu_entrega = entrega_.nu_entrega
					JOIN gct.gcttb023_ordem_servico ordem_ on entrega_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE entrega_.nu_entrega = OLD.nu_entrega LIMIT 1 OFFSET 0;
				elsif (tg_op != 'DELETE') then
				    SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb027_movimento_entrega mov_
					JOIN gct.gcttb026_entrega entrega_ on mov_.nu_entrega = entrega_.nu_entrega
					JOIN gct.gcttb023_ordem_servico ordem_ on entrega_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE entrega_.nu_entrega = NEW.nu_entrega LIMIT 1 OFFSET 0;
				end if;
			elsif (no_tabela = 'gcttb048') then
				if (tg_op = 'DELETE') then
				    SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb048_avaliacao_entrega ava_
					JOIN gct.gcttb026_entrega entrega_ on ava_.nu_entrega = entrega_.nu_entrega
					JOIN gct.gcttb023_ordem_servico ordem_ on entrega_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE entrega_.nu_entrega = OLD.nu_entrega LIMIT 1 OFFSET 0;
				elsif (tg_op != 'DELETE') then
				    SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb048_avaliacao_entrega ava_
					JOIN gct.gcttb026_entrega entrega_ on ava_.nu_entrega = entrega_.nu_entrega
					JOIN gct.gcttb023_ordem_servico ordem_ on entrega_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE entrega_.nu_entrega = NEW.nu_entrega LIMIT 1 OFFSET 0;
				end if;
			elsif (no_tabela = 'gcttb051') then
				if (tg_op = 'DELETE') then
				    SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb051_quantidade_ordem_serv qtd_
					JOIN gct.gcttb023_ordem_servico ordem_ on qtd_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE ordem_.nu_ordem_servico = OLD.nu_ordem_servico LIMIT 1 OFFSET 0;
				elsif (tg_op != 'DELETE') then
				    SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb051_quantidade_ordem_serv qtd_
					JOIN gct.gcttb023_ordem_servico ordem_ on qtd_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE ordem_.nu_ordem_servico = NEW.nu_ordem_servico LIMIT 1 OFFSET 0;
				end if;
			elsif (no_tabela = 'gcttb058') then
				if (tg_op = 'DELETE') then
				    SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb058_pendencia_entrega pend_
					JOIN gct.gcttb026_entrega entrega_ on pend_.nu_entrega = entrega_.nu_entrega
					JOIN gct.gcttb023_ordem_servico ordem_ on entrega_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE entrega_.nu_entrega = OLD.nu_entrega LIMIT 1 OFFSET 0;
				elsif (tg_op != 'DELETE') then
				    SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb058_pendencia_entrega pend_
					JOIN gct.gcttb026_entrega entrega_ on pend_.nu_entrega = entrega_.nu_entrega
					JOIN gct.gcttb023_ordem_servico ordem_ on entrega_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE entrega_.nu_entrega = NEW.nu_entrega LIMIT 1 OFFSET 0;
				end if;
			elsif (no_tabela = 'gcttb066') then
				if (tg_op = 'DELETE') then
				    SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb066_avaliacao_os ava_
					JOIN gct.gcttb023_ordem_servico ordem_ on ava_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE ordem_.nu_ordem_servico = OLD.nu_ordem_servico LIMIT 1 OFFSET 0;
				elsif (tg_op != 'DELETE') then
				    SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb066_avaliacao_os ava_
					JOIN gct.gcttb023_ordem_servico ordem_ on ava_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE ordem_.nu_ordem_servico = NEW.nu_ordem_servico LIMIT 1 OFFSET 0;
				end if;
			elsif (no_tabela = 'gcttb067') then
				if (tg_op = 'DELETE') then
				    SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb067_solicita_altera_preco sol_
					JOIN gct.gcttb026_entrega entrega_ on sol_.nu_entrega = entrega_.nu_entrega
					JOIN gct.gcttb023_ordem_servico ordem_ on entrega_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE entrega_.nu_entrega = OLD.nu_entrega LIMIT 1 OFFSET 0;
				elsif (tg_op != 'DELETE') then
				    SELECT ordem_.nu_demanda into nu_tabela
					FROM gct.gcttb067_solicita_altera_preco sol_
					JOIN gct.gcttb026_entrega entrega_ on sol_.nu_entrega = entrega_.nu_entrega
					JOIN gct.gcttb023_ordem_servico ordem_ on entrega_.nu_ordem_servico = ordem_.nu_ordem_servico 
					WHERE entrega_.nu_entrega = NEW.nu_entrega LIMIT 1 OFFSET 0;
				end if;
							
			end if;
			
			SELECT demanda_.ic_consumo_web_service into ic_tabela FROM gct.gcttb021_demanda demanda_ WHERE nu_demanda = nu_tabela;

			if (ic_tabela = 'N') then
				UPDATE gct.gcttb021_demanda SET ic_consumo_web_service='S' WHERE nu_demanda = nu_tabela;
			end if;
			RETURN NEW;
		end;
	  $function$;

-- Trigger: ati_gcttb067_1
CREATE TRIGGER ati_gcttb067_1 AFTER INSERT OR DELETE OR UPDATE ON gct.gcttb067_solicita_altera_preco FOR EACH ROW EXECUTE FUNCTION gct.gctfn001_alter_web_service('gcttb067');
