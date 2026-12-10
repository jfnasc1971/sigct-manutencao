-- DDL PostgreSQL 18: gct.gctfn004_atualiza_fatores_termo
-- AVISO LEGADO/CATALOGO: Referencia a tabela inexistente gct.demandas_migradas (legado de migracao).

CREATE OR REPLACE FUNCTION gct.gctfn004_atualiza_fatores_termo()
 RETURNS void
 LANGUAGE plpgsql
AS $function$
		begin

		------------------------------------------Atualizar a descrição da Fatura -----------------------------------------------------
--		update gct.gcttb102_fatura
--		set de_fatura = to_char(dt_final_fatura, 'TMMonth/YYYY');



		-----------------------------------------------Inclui etapas na contratação não incluídas pelo mapa --------------------------------
		insert into gct.gcttb025_etapa_contratacao 
			select os.nu_ordem_servico,te.nu_tipo_etapa,te.nu_tipo_etapa,os.nu_mtrca_cdsto,now() 
			from gct.gcttb023_ordem_servico os
			inner join gct.gcttb021_demanda d on (d.nu_demanda = os.nu_demanda)
			inner join gct.gcttb046_contrato_demanda cd on (cd.nu_demanda = d.nu_demanda)
			inner join gct.gcttb019_forma_etapa fe on (fe.nu_tipo_forma = os.nu_tipo_forma)
			inner join gct.gcttb020_tipo_etapa te on (te.nu_tipo_etapa = fe.nu_tipo_etapa)
			where exists (select 1 from gct.demandas_migradas dm where dm.co_demanda = d.co_demanda)
			and not exists(
				select 1 from gct.gcttb025_etapa_contratacao ec 
				where ec.nu_ordem_servico = os.nu_ordem_servico
				and ec.nu_tipo_etapa = fe.nu_tipo_etapa
			)
			order by fe.nu_ordem;
		
		------------------------------------- Atualiza a data de acionamento das entregas---------------------------------------------------
		update gct.gcttb026_entrega
		set dh_acionamento = dh_prevista_inicio_atendimento
		where dh_acionamento > dh_prevista_inicio_atendimento;
		----------------------------------------Corrigir Distribuição Serviço Forma--------------------------------------------------
		
			update gct.gcttb051_quantidade_ordem_serv qosx
			set qt_solicitacao = T.vr_calc
			from 
			(
			select qos.nu_ordem_servico,qos.nu_solicitacao,qos.nu_demanda,d.co_demanda,os.qt_ordem_servico,sd.pc_atendimento_slcto,qos.qt_solicitacao, (os.qt_ordem_servico * sd.pc_atendimento_slcto)/100 as vr_calc
			from gct.gcttb021_demanda d
			inner join gct.gcttb046_contrato_demanda cd on (cd.nu_demanda = d.nu_demanda)
			inner join gct.gcttb010_contrato c on (cd.nu_contrato = c.nu_contrato)
			inner join gct.gcttb023_ordem_servico os on (os.nu_demanda= cd.nu_demanda and os.nu_contrato = cd.nu_contrato)
			inner join gct.gcttb015_tipo_servico ts on (ts.nu_tipo_servico = os.nu_tipo_servico)
			inner join gct.gcttb016_tipo_forma tf on (tf.nu_tipo_forma = os.nu_tipo_forma)
			inner join gct.gcttb017_servico_forma sf on (sf.nu_tipo_servico = ts.nu_tipo_servico and sf.nu_tipo_forma = os.nu_tipo_forma)
			inner join gct.gcttb022_solicitacao_demanda sd on (sd.nu_demanda = d.nu_demanda)
			inner join gct.gcttb005_solicitacao s on (s.nu_solicitacao = sd.nu_solicitacao)
			inner join gct.gcttb051_quantidade_ordem_serv qos on (qos.nu_ordem_servico = os.nu_ordem_servico and qos.nu_demanda = sd.nu_demanda and qos.nu_solicitacao = sd.nu_solicitacao)
			where exists (select 1 from gct.demandas_migradas dm where dm.co_demanda = d.co_demanda)
			and ts.no_tipo_servico 
			in ('Documentação de Sistemas',
			'Manutenção Adaptativa',
			'Manutenção Perfectiva',
			'Migração de Base de Dados',
			'Novo Desenvolvimento')
			and (tf.de_tipo_forma like '%Disciplina%' or
			tf.de_tipo_forma like '%Estruturada%' or
			tf.de_tipo_forma like '%Iterativa%' or
			tf.de_tipo_forma like '%Fase%' or
			tf.de_tipo_forma like '%Pacote%' 
			)
			order by d.co_demanda,os.nu_ordem_servico
			)as T where (qosx.nu_ordem_servico = T.nu_ordem_servico
				and qosx.nu_solicitacao =  T.nu_solicitacao
				and qosx.nu_demanda = T.nu_demanda);


------------------------------------- Atualiza a quantidade solicitação das OS zerando as quantidades exceto Mensalidade---------------------------------------------------
		update gct.gcttb023_ordem_servico set qt_ordem_servico = 0 
where nu_ordem_servico in( select  os.nu_ordem_servico
				from gct.gcttb021_demanda d 
				inner join gct.gcttb046_contrato_demanda cd on (cd.nu_demanda = d.nu_demanda)
				inner join gct.gcttb010_contrato c on (c.nu_contrato = cd.nu_contrato)
				inner join gct.gcttb023_ordem_servico os on(os.nu_contrato = cd.nu_contrato and os.nu_demanda = cd.nu_demanda)
				inner join gct.gcttb013_forma_contrato tf on (os.nu_tipo_forma = tf.nu_tipo_forma and c.nu_contrato = tf.nu_contrato)
				where tf.ic_ordem_servico_acionamento = 'S'
				and exists (select 1 from gct.demandas_migradas dm where dm.co_demanda = d.co_demanda)
				);		


update gct.gcttb051_quantidade_ordem_serv set qt_solicitacao = 0 
where nu_ordem_servico in( select os.nu_ordem_servico
				from gct.gcttb021_demanda d 
				inner join gct.gcttb046_contrato_demanda cd on (cd.nu_demanda = d.nu_demanda)
				inner join gct.gcttb010_contrato c on (c.nu_contrato = cd.nu_contrato)
				inner join gct.gcttb023_ordem_servico os on(os.nu_contrato = cd.nu_contrato and os.nu_demanda = cd.nu_demanda)
				inner join gct.gcttb013_forma_contrato tf on (os.nu_tipo_forma = tf.nu_tipo_forma and c.nu_contrato = tf.nu_contrato)
				where tf.ic_ordem_servico_acionamento = 'S'
				and exists (select 1 from gct.demandas_migradas dm where dm.co_demanda = d.co_demanda)
						
				and tf.nu_tipo_forma = 13
			 );

		--------------------------------------------------------- update faf servico ----------------------------------------------------------------
		
UPDATE gct.gcttb026_entrega a

SET PC_ENTREGA = 

(100/

(SELECT
    --aa.nu_ordem_servico,
      count (*)::numeric QTD

FROM
      gct.gcttb026_entrega aa
      inner join gct.gcttb023_ordem_servico bb
		on aa.nu_ordem_servico = bb.nu_ordem_servico
      inner join gct.gcttb021_demanda cc
                on bb.nu_demanda = cc.nu_demanda
	where

            nu_situacao_entrega not in (14)
	    and nu_tipo_servico = 5
            and a.nu_ordem_servico = aa.nu_ordem_servico
            and a.nu_etapa_contratacao = aa.nu_etapa_contratacao 
            and exists (select 1 from gct.demandas_migradas dm where dm.co_demanda = cc.co_demanda)

group by
            aa.nu_ordem_servico, aa.nu_etapa_contratacao))
where
            nu_situacao_entrega not in (14)
            and a.nu_ordem_servico in (SELECT distinct aa.nu_ordem_servico 
						FROM gct.gcttb026_entrega aa
							inner join gct.gcttb023_ordem_servico bb
								on aa.nu_ordem_servico = bb.nu_ordem_servico
							inner join gct.gcttb021_demanda cc
								on bb.nu_demanda = cc.nu_demanda

where
   nu_situacao_entrega not in (14)
   and nu_tipo_servico = 5                                    
   and exists (select 1 from gct.demandas_migradas dm where dm.co_demanda = cc.co_demanda)
group by
   aa.nu_ordem_servico, aa.nu_etapa_contratacao);
-------------------------------------------------------------------------------------------------------------------------------------------------------------------

		update gct.gcttb100_termo t
		set nu_faixa_faf_servico = sc.nu_tipo_faixa_faf
		from gct.gcttb100_termo t2 
		inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = t2.nu_ordem_servico)
		inner join gct.gcttb010_contrato c on (c.nu_contrato = t2.nu_contrato)
		inner join gct.gcttb055_servico_contrato sc on (sc.nu_contrato = c.nu_contrato and sc.nu_tipo_servico = os.nu_tipo_servico)
		inner join gct.gcttb021_demanda d on (d.nu_demanda = t2.nu_demanda)
		where os.nu_ordem_servico = t.nu_ordem_servico
		and c.nu_contrato = t.nu_contrato
		and (sc.nu_contrato = c.nu_contrato and sc.nu_tipo_servico = os.nu_tipo_servico)
		and t.nu_tipo_termo <> 2
		and d.nu_demanda = t.nu_demanda
		and  exists (select 1 from gct.demandas_migradas dm where dm.co_demanda = d.co_demanda);
		---------------------------------------------------------------------------------------------------------------------------------------------

		--------------------------------------------------------- update faf e faq forma ----------------------------------------------------------------
		update gct.gcttb100_termo t
		set nu_faixa_faf_forma = fc.nu_tipo_faixa_faf,
		nu_faixa_faq_forma = fc.nu_tipo_faixa_faq
		from gct.gcttb100_termo t2 
		inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = t2.nu_ordem_servico)
		inner join gct.gcttb016_tipo_forma tf on (tf.nu_tipo_forma = os.nu_tipo_forma)
		inner join gct.gcttb010_contrato c on (c.nu_contrato = t2.nu_contrato)
		inner join gct.gcttb013_forma_contrato fc on (fc.nu_contrato = c.nu_contrato and fc.nu_tipo_forma = tf.nu_tipo_forma)
		inner join gct.gcttb021_demanda d on (d.nu_demanda = t2.nu_demanda)
		where os.nu_ordem_servico = t.nu_ordem_servico
		and c.nu_contrato = t.nu_contrato
		and (fc.nu_contrato = c.nu_contrato and fc.nu_tipo_forma = tf.nu_tipo_forma)
		and t.nu_tipo_termo <> 2
		and d.nu_demanda = t.nu_demanda
		and exists (select 1 from gct.demandas_migradas dm where d.co_demanda = d.co_demanda);
		--------------------------------------------------------- update faf e faq etapa ----------------------------------------------------------------
		update gct.gcttb100_termo t
		set nu_faixa_faf_etapa = ec.nu_tipo_faixa_faf,
		nu_faixa_faq_etapa = ec.nu_tipo_faixa_faq
		from gct.gcttb100_termo t2 
		inner join gct.gcttb023_ordem_servico os on (os.nu_ordem_servico = t2.nu_ordem_servico)
		inner join gct.gcttb010_contrato c on (c.nu_contrato = t2.nu_contrato)
		inner join gct.gcttb025_etapa_contratacao econ on (econ.nu_ordem_servico = os.nu_ordem_servico)
		inner join gct.gcttb020_tipo_etapa te on (te.nu_tipo_etapa = econ.nu_tipo_etapa)
		inner join gct.gcttb034_etapa_contrato ec on (ec.nu_contrato = c.nu_contrato and ec.nu_tipo_etapa = te.nu_tipo_etapa)
		inner join gct.gcttb021_demanda d on (d.nu_demanda = t2.nu_demanda)
		where os.nu_ordem_servico = t2.nu_ordem_servico
		and c.nu_contrato = t.nu_contrato
		and econ.nu_ordem_servico = os.nu_ordem_servico
		and te.nu_tipo_etapa = econ.nu_tipo_etapa
		and (ec.nu_contrato = c.nu_contrato and ec.nu_tipo_etapa = te.nu_tipo_etapa)
		and d.nu_demanda = t.nu_demanda
		and t.nu_tipo_termo <> 2
		and d.nu_demanda = t.nu_demanda
		and exists (select 1 from gct.demandas_migradas dm where dm.co_demanda = d.co_demanda);
		---------------------------------------------------------------------------------------------------------------------------------------------
	end;
	$function$;
