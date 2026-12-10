-- Trigger function: gct.gctfn424_gravar_hstro_equipe_epzdo ON gct.gcttb250_equipe_epzdo
-- ERROR: invalid input syntax for type numeric: ""

CREATE OR REPLACE FUNCTION gct.gctfn424_gravar_hstro_equipe_epzdo()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$

/*

RELEASE NOTES

RTC 22669503 - SIGCT - Especializado - Melhoria na funcionalidade parametrização  "Contrato"

*/

declare
        
  --
  out_json text;

  --            

  v_co_equipe           text; 
  v_no_agrupamento      text;
  v_no_tipo_agrupamento text; 
  v_no_sigla_area       text;   
  v_no_tipo_agrupamento_old text; 
  houve_alteracao       boolean;
        
begin

  houve_alteracao = false;

  out_json = null;

  select
    e.co_equipe_epzdo,
    ga.no_agrupamento,
    gta.no_tipo_agrupamento,
    ai.no_sigla_area into v_co_equipe,
    v_no_agrupamento,
    v_no_tipo_agrupamento,
    v_no_sigla_area
  from
    gct.gcttb250_equipe_epzdo e
    inner join gct.gcttb258_agrupamento ga on ga.nu_agrupamento = e.nu_agrupamento
    inner join gct.gcttb257_tipo_agrupamento gta on gta.nu_tipo_agrupamento = ga.nu_tipo_agrupamento
    left join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
  where
    e.nu_equipe_epzdo = NEW.nu_equipe_epzdo;        

  if (tg_op = 'INSERT') then


      out_json = '{';

      out_json = out_json ||'"Código da Squad":["' || coalesce(NEW.co_equipe_epzdo, '') || '"]'; 
      out_json = out_json ||', "Agrupamento":["' || coalesce(v_no_agrupamento, '') || '"]';
      out_json = out_json ||', "Tipo Agrupamento":["' || coalesce(v_no_tipo_agrupamento, '') || '"]';
      out_json = out_json ||', "Área":["' || coalesce(v_no_sigla_area, '') || '"]';

      if trim(coalesce(NEW.de_equipe_epzdo, '')) <> '' then
        out_json = out_json ||', "Descrição da Squad":["' || coalesce(NEW.de_equipe_epzdo, '') || '"]';
      end if;

      out_json = out_json ||', "Data de Início de Atendimento":["' || coalesce(to_char(NEW.dt_inicio_atendimento,   'DD/MM/YYYY HH24:MI'), '') || '"]';

      if trim(coalesce(NEW.dt_final_atendimento::text, '')) <> '' then
        out_json = out_json ||', "Data Final de Atendimento":["' || coalesce(to_char(NEW.dt_final_atendimento,    'DD/MM/YYYY HH24:MI'), '') || '"]';
      end if;

      out_json = out_json ||', "Situação da Equipe":["Ativa"]'; 
      out_json = out_json || '}';

      houve_alteracao = true;  

  end if;

  if( tg_op = 'UPDATE' ) then

    raise notice '%', 'UPDATE';

    -- open json    
    out_json = '{';
      
    if(NEW.nu_acao_historico = 259 or NEW.nu_acao_historico = 260) then

      select 
        ga.no_agrupamento
        into 
        v_no_tipo_agrupamento_old 
      from
        gct.gcttb250_equipe_epzdo e 
        inner join gct.gcttb258_agrupamento ga on ga.nu_agrupamento = e.nu_agrupamento
        inner join gct.gcttb257_tipo_agrupamento gta on gta.nu_tipo_agrupamento = ga.nu_tipo_agrupamento
        left join gct.gcttb001_area_interna ai on ai.nu_area_interna = e.nu_area_interna
      where
        e.nu_equipe_epzdo = OLD.nu_equipe_epzdo;
            
        out_json = out_json ||'"Código da Equipe":["' || coalesce(NEW.co_equipe_epzdo, '') || '"],';

        --SE EXISTE ALTERAÇÃO NA SITUAÇÃO DA EQUIPE
        IF(OLD.nu_situacao_atendimento <> NEW.nu_situacao_atendimento) THEN
          out_json = out_json ||'"Situação da Equipe":["' || case when OLD.nu_situacao_atendimento = 1 then 'Em Atendimento' else 'Concluída' end  
                              || '","' 
                              || case when NEW.nu_situacao_atendimento = 1 then 'Em Atendimento' else 'Concluída' end || '"],';
          houve_alteracao = true;
        END IF;
    
        --SE EXISTE ALTERAÇÃO DESCRIÇÃO DA EQUIPE
        IF(OLD.de_equipe_epzdo <> NEW.de_equipe_epzdo) THEN
          out_json = out_json ||'"Descrição da Equipe":["' || coalesce(OLD.de_equipe_epzdo, '')  
                              || '","' 
                              || coalesce(NEW.de_equipe_epzdo, '') || '"],';
          houve_alteracao = true;                    
        END IF;
        
        
        --SE EXISTE ALTERAÇÃO DATA DE INÍCIO DO ATENDIMENTO
        IF(to_char(OLD.dt_inicio_atendimento, 'DD/MM/YYYY HH24:MI') <> to_char(NEW.dt_inicio_atendimento, 'DD/MM/YYYY HH24:MI')) THEN
          out_json = out_json ||'"Data de Início de Atendimento":["' 
                              || coalesce(to_char(OLD.dt_inicio_atendimento, 'DD/MM/YYYY HH24:MI'),'')  
                              || '","' 
                              || coalesce(to_char(NEW.dt_inicio_atendimento, 'DD/MM/YYYY HH24:MI'),'') || '"],';
          houve_alteracao = true;                    
        END IF;

        --SE EXISTE ALTERAÇÃO DATA FINAL ATENDIMENTO
        IF(to_char(OLD.dt_inicio_atendimento, 'DD/MM/YYYY HH24:MI') <> to_char(NEW.dt_final_atendimento, 'DD/MM/YYYY HH24:MI')) THEN
          out_json = out_json ||'"Data Final Atendimento":["' 
                              || coalesce(to_char(OLD.dt_final_atendimento, 'DD/MM/YYYY HH24:MI'),'')  
                              || '","' 
                              || coalesce(to_char(NEW.dt_final_atendimento, 'DD/MM/YYYY HH24:MI'),'') || '"],';
          houve_alteracao = true;                    
        END IF;        

        --SE EXISTE ALTERAÇÃO AGR DA EQUIPE
        IF(OLD.nu_agrupamento <> NEW.nu_agrupamento) THEN
          out_json = out_json ||'"Agrupamento":["' || coalesce(v_no_tipo_agrupamento_old, '')  
                              || '","' 
                              || coalesce(v_no_tipo_agrupamento, '') || '"],';
          houve_alteracao = true;                    
        END IF;

          --SE EXISTE ALTERAÇÃO VALOR PREVISTO
        IF(OLD.vr_previsto <> NEW.vr_previsto) THEN
          out_json = out_json ||'"Agrupamento da Squad":["' || coalesce(OLD.vr_previsto, '')  
                              || '","' 
                              || coalesce(NEW.vr_previsto, '') || '"],';
          houve_alteracao = true;                    
        END IF;        

      end if;

      out_json = substr(out_json, 0, length(out_json)) || '}';

  end if;

  raise notice '%', out_json;

  if houve_alteracao and (out_json like '{%}' and length(out_json) > 2) then

    INSERT INTO
      gct.gcttb360_hstrco_equipe_epzdo (
        nu_hstrco_equipe_epzdo,
        nu_acao_hstrco,
        nu_mtrca_acao_hstro,
        dh_acao_hstrco,
        de_campo_alterado,
        nu_equipe_epzdo 
      )
    VALUES
      (
        NEXTVAL('gct.gctsq360_nu_hstrco_equipe_epzdo'),
        NEW.nu_acao_historico,
        NEW.nu_mtrca_acao_hstro,
        now(),
        out_json :: text,
        NEW.nu_equipe_epzdo 
      );

  end if;

  RETURN NULL;

end;
$function$;

-- Trigger: ati_gcttb250_1
CREATE TRIGGER ati_gcttb250_1 AFTER INSERT OR UPDATE ON gct.gcttb250_equipe_epzdo FOR EACH ROW EXECUTE FUNCTION gct.gctfn424_gravar_hstro_equipe_epzdo();
