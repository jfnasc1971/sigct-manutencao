"""Gera os DDLs das functions para PostgreSQL 18 em sql/18/functions/NOME_FUNCTION_DDL.sql."""

import glob
import re
from pathlib import Path


BASE_DIR = Path(__file__).resolve().parent.parent
SRC_DIR = BASE_DIR / "sql" / "9.1" / "functions"
DST_DIR = BASE_DIR / "sql" / "18" / "functions"

# Functions que dependem de objetos/colunas/assinaturas inexistentes no gctschema atual
LEGACY_NOTES = {
    "gctfn004_atualiza_fatores_termo": "Referencia a tabela inexistente gct.demandas_migradas (legado de migracao).",
    "gctfn008_iae": "Cast de nu_entrega corrigido, mas referencia coluna removida i.nu_tipo_faixa_fns em gcttb112_tipo_indicador.",
    "gctfn009_ite": "Cast de nu_entrega corrigido, mas referencia coluna removida nu_tipo_agrupador_indicador em gcttb122_situacao_entrega_indicador.",
    "gctfn010_iee": "Referencia a coluna inexistente nu_tipo_agrupador_indicador em gcttb122_situacao_entrega_indicador.",
    "gctfn011_ipp": "Casts de nu_entrega e interval corrigidos, mas referencia coluna removida i.nu_tipo_faixa_fns em gcttb112_tipo_indicador.",
    "gctfn012_iqp": "Cast de nu_entrega corrigido, mas referencia coluna removida i.nu_tipo_faixa_fns em gcttb112_tipo_indicador.",
    "gctfn017_iaev2": "Cast de nu_entrega corrigido, mas referencia coluna removida i.nu_tipo_faixa_fns em gcttb112_tipo_indicador.",
    "gctfn018_itev2": "Cast de nu_entrega corrigido, mas referencia coluna removida nu_tipo_agrupador_indicador em gcttb122_situacao_entrega_indicador.",
    "gctfn019_ieev2": "Referencia a coluna inexistente nu_tipo_agrupador_indicador em gcttb122_situacao_entrega_indicador.",
    "gctfn020_ippv2": "Casts de nu_entrega e interval corrigidos, mas referencia coluna removida i.nu_tipo_faixa_fns em gcttb112_tipo_indicador.",
    "gctfn021_iqpv2": "Cast de nu_entrega corrigido, mas referencia coluna removida i.nu_tipo_faixa_fns em gcttb112_tipo_indicador.",
    "gctfn025_fra": "Casts de nu_entrega e interval corrigidos, mas referencia coluna removida i.nu_tipo_faixa_fns em gcttb112_tipo_indicador.",
    "gctfn026_fra_contrato": "Casts de nu_entrega e interval corrigidos, mas referencia coluna removida i.nu_tipo_faixa_fns em gcttb112_tipo_indicador.",
    "gctfn031_calcular_indicador_sistema": "Referencia a coluna inexistente ti.nu_tipo_faixa_fns em gcttb112_tipo_indicador.",
    "gctfn036_calcular_indicador": "Referencia a coluna inexistente ti.nu_tipo_faixa_fns em gcttb112_tipo_indicador.",
    "gctfn068_config_permissao_contratacao": "INSERT original inclui 4 colunas removidas de gcttb149_permissao_contratacao (nu_contrato, nu_tipo_grupo, nu_tipo_servico, nu_tipo_forma).",
    "gctfn069_cntrle_stco_ordem_servico": "INSERT original inclui 4 colunas removidas de gcttb153_cntrle_stco_ordem_servico (nu_contrato, nu_tipo_grupo, nu_tipo_servico, nu_tipo_forma).",
    "gctfn070_cntrle_stco_entrega": "INSERT original inclui 4 colunas removidas de gcttb150_cntrle_stco_entrega (nu_contrato, nu_tipo_grupo, nu_tipo_servico, nu_tipo_forma).",
    "gctfn086_calc_vr_participacao_equipe_empenho": "Tabela corrigida para gcttb710_participacao_slctco_empenho, mas a coluna qt_dia_trabalho_ciclo nao existe na tabela.",
    "gctfn111_processar_indicadores": "Usa RECORD dinamico (FOR equipe IN EXECUTE v_sql); aviso estatico esperado do plpgsql_check.",
    "gctfn130_consolidar_dstrbco_custos_demanda": "Referencia coluna inexistente nu_fatura em gcttb600_dstrbco_custo.",
    "gctfn201_ordem_pagamento": "Chama gctfn200_gerar_ordem_pagamento(numeric), mas a assinatura atual exige (numeric, numeric).",
    "gctfn202_ordem_pagamento": "Chama gctfn200_gerar_ordem_pagamento(numeric), mas a assinatura atual exige (numeric, numeric).",
}


def transform_function(name: str, text: str) -> tuple[str, list[str]]:
    """Aplica correcoes conhecidas para PG 18 e retorna (ddl_corrigido, lista_de_correcoes)."""
    changes: list[str] = []

    # Remove comentarios de erro anteriores no topo e preserva apenas a linha Function:
    lines = text.splitlines()
    body_start = 0
    for idx, ln in enumerate(lines):
        if ln.startswith("CREATE OR REPLACE FUNCTION"):
            body_start = idx
            break
    ddl = "\n".join(lines[body_start:])

    # Grupo A: nu_entrega (gcttb119 varchar vs numeric)
    if name in {
        "gctfn008_iae", "gctfn012_iqp", "gctfn017_iaev2", "gctfn021_iqpv2",
        "gctfn039_iae_1", "gctfn040_iae_2", "gctfn051_iqp_1", "gctfn052_iqp_2",
    }:
        new_ddl, n = re.subn(r"\bt\.nu_entrega\s*=\s*a\.nu_entrega\b", "t.nu_entrega::varchar = a.nu_entrega", ddl)
        if n:
            ddl = new_ddl
            changes.append(f"Cast explicito t.nu_entrega::varchar = a.nu_entrega ({n}x)")

    if name in {
        "gctfn009_ite", "gctfn011_ipp", "gctfn018_itev2", "gctfn020_ippv2",
        "gctfn025_fra", "gctfn026_fra_contrato", "gctfn050_ipp_2",
    }:
        new_ddl, n = re.subn(r"\bpe\.nu_entrega\s*=\s*a\.nu_entrega\b", "pe.nu_entrega::varchar = a.nu_entrega", ddl)
        if n:
            ddl = new_ddl
            changes.append(f"Cast explicito pe.nu_entrega::varchar = a.nu_entrega ({n}x)")

    if name == "gctfn007_captura_amostra_indicador":
        new_ddl, n = re.subn(r"\bnu_entrega\s*=\s*e\.nu_entrega\b", "nu_entrega = e.nu_entrega::varchar", ddl)
        if n:
            ddl = new_ddl
            changes.append(f"Cast explicito nu_entrega = e.nu_entrega::varchar ({n}x)")

    # gctfn043_ite_1 / gctfn050_ipp_2 / gctfn055_fra_1
    if name in {"gctfn043_ite_1", "gctfn050_ipp_2", "gctfn055_fra_1"}:
        new_ddl, n = re.subn(
            r"gct\.gctfn057_calcula_pendencia\(\s*a\.nu_entrega\s*\)",
            "gct.gctfn057_calcula_pendencia(a.nu_entrega::numeric)",
            ddl,
        )
        if n:
            ddl = new_ddl
            changes.append(f"Cast explicito a.nu_entrega::numeric na chamada de gctfn057_calcula_pendencia ({n}x)")

    # Intervalo - integer/bigint em gctfn011_ipp, gctfn020_ippv2, gctfn025_fra, gctfn026_fra_contrato, gctfn055_fra_1
    if name in {"gctfn011_ipp", "gctfn020_ippv2"}:
        new_ddl, n = re.subn(
            r"\(sum\(\(a\.dh_efetiva_entrega\s*-\s*a\.dh_prevista_inicio_atendimento\)\)\s*\*\s*24\)",
            "(extract(epoch from sum(a.dh_efetiva_entrega - a.dh_prevista_inicio_atendimento)) / 3600.0)::numeric",
            ddl,
        )
        if n:
            ddl = new_ddl
            changes.append(f"Convertida diferenca de timestamps para horas numeric via extract(epoch) ({n}x)")

    if name in {"gctfn025_fra", "gctfn026_fra_contrato", "gctfn055_fra_1"}:
        new_ddl, n = re.subn(
            r"\(a\.dh_efetiva_entrega\s*-\s*a\.dh_prevista_entrega\)",
            "(a.dh_efetiva_entrega::date - a.dh_prevista_entrega::date)",
            ddl,
        )
        if n:
            ddl = new_ddl
            changes.append(f"Convertida diferenca de timestamps para dias inteiros (::date - ::date) ({n}x)")

    # Retorno TABLE mismatch em gctfn040_iae_2 e gctfn052_iqp_2
    if name == "gctfn040_iae_2":
        new_ddl, n = re.subn(
            r"SELECT\s+COUNT\(a\.\*\)\s+FROM",
            "SELECT COUNT(a.*)::numeric FROM",
            ddl,
            flags=re.IGNORECASE,
        )
        if n:
            ddl = new_ddl
            changes.append("Cast explicito COUNT(a.*)::numeric para compatibilizar com RETURNS TABLE(contador numeric)")

    if name == "gctfn052_iqp_2":
        new_ddl, n = re.subn(
            r"return\s+query\s+select\s+a\.nu_entrega,",
            "return query select a.nu_entrega::numeric,",
            ddl,
            flags=re.IGNORECASE,
        )
        if n:
            ddl = new_ddl
            changes.append("Cast explicito a.nu_entrega::numeric para compatibilizar com RETURNS TABLE(nu_entrega numeric, ...)")

    if name == "gctfn050_ipp_2":
        new_ddl = ddl.replace(
            "return query select a.nu_entrega, a.dh_prevista_inicio_atendimento, a.dh_efetiva_inicio_atendimento, a.dh_prevista_entrega, a.dh_efetiva_entrega,",
            "return query select a.nu_entrega::numeric, a.dh_prevista_inicio_atendimento::date, a.dh_efetiva_inicio_atendimento::date, a.dh_prevista_entrega::date, a.dh_efetiva_entrega::date,",
        )
        if new_ddl != ddl:
            ddl = new_ddl
            changes.append("Casts explicitos (::numeric e ::date) para compatibilizar com RETURNS TABLE")

    if name == "gctfn055_fra_1":
        new_ddl = ddl.replace(
            "select a.nu_entrega, a.dh_prevista_entrega, a.dh_efetiva_entrega,",
            "select a.nu_entrega::numeric, a.dh_prevista_entrega::date, a.dh_efetiva_entrega::date,",
        )
        if new_ddl != ddl:
            ddl = new_ddl
            changes.append("Casts explicitos (::numeric e ::date) para compatibilizar com RETURNS TABLE")

    # buscavalorfaixa
    if name == "buscavalorfaixa":
        new_ddl, n = re.subn(r"\bqt_dia_atraso\b", "quantidade", ddl)
        if n:
            ddl = new_ddl
            changes.append("Substituido identificador inexistente qt_dia_atraso pelo parametro quantidade")

    # calcular_md5
    if name == "calcular_md5":
        new_ddl, n = re.subn(r"\bgct\.normalizar_texto\b", "gct.normalizar", ddl)
        if n:
            ddl = new_ddl
            changes.append("Corrigida chamada gct.normalizar_texto -> gct.normalizar")

    # gctfn086
    if name == "gctfn086_calc_vr_participacao_equipe_empenho":
        new_ddl, n = re.subn(
            r"\bgct\.gcttb710_participacao_solicitacao_empenho\b",
            "gct.gcttb710_participacao_slctco_empenho",
            ddl,
        )
        if n:
            ddl = new_ddl
            changes.append("Corrigido nome da tabela para gct.gcttb710_participacao_slctco_empenho")

    # gctfn104
    if name == "gctfn104_calc_tamanho_total_equipe":
        new_ddl, n = re.subn(
            r"\bgct\.gctvw047_equipe_ciclos_trabalho_empenho\b",
            "gct.gctvw047_amostra_ciclos_trabalho_empenho",
            ddl,
        )
        if n:
            ddl = new_ddl
            changes.append("Corrigido nome da view para gct.gctvw047_amostra_ciclos_trabalho_empenho")

    # gctfn129
    if name == "gctfn129_consolidar_dstrbco_custos":
        new_ddl, n = re.subn(
            r"perform\s+gct\.gctfn129_consolidar_dstrbco_custos\(\s*faturamento\.dt_mes_ano_referencia\s*,\s*p_nu_mtrca_responsavel\s*,\s*faturamento\.nu_contrato\s*\)",
            "perform gct.gctfn129_consolidar_dstrbco_custos(p_de_fatura, p_nu_mtrca_responsavel, faturamento.nu_contrato, faturamento.ic_tipo_contratacao::varchar)",
            ddl,
            flags=re.IGNORECASE,
        )
        if n:
            ddl = new_ddl
            changes.append("Ajustada chamada interna para a sobrecarga de 4 argumentos (p_de_fatura, p_nu_mtrca_responsavel, nu_contrato, ic_tipo_contratacao)")

    # gctfn406
    if name == "gctfn406_calcular_indicador_retroativo":
        new_ddl = ddl.replace(
            "p_dt_inicio_periodo_consulta, p_dt_final_periodo_consulta",
            "p_dt_inicio_atendimento, v_dt_final_fatura",
        )
        if new_ddl != ddl:
            ddl = new_ddl
            changes.append("Corrigido RAISE NOTICE de p_dt_inicio_periodo_consulta/p_dt_final_periodo_consulta para p_dt_inicio_atendimento/v_dt_final_fatura")

    # gctfn436
    if name == "gctfn436_pesquisa_descr_acao_equipe":
        new_ddl = re.sub(
            r"\|\|\s*v_cod_sol\s*\|\|\s*;",
            "|| v_cod_sol ;",
            ddl,
        )
        # Tambem corrige INTO com 7 variaveis para 6 colunas selecionadas
        new_ddl = new_ddl.replace(
            "v_inicio, v_final, v_perfil, v_sprint,v_fatura, v_cod_sol, v_tamanho",
            "v_inicio, v_final, v_perfil, v_sprint, v_fatura, v_cod_sol",
        )
        if new_ddl != ddl:
            ddl = new_ddl
            changes.append("Removido operador '||' sobrando antes de ';' e ajustado INTO de 7 para 6 variaveis")

    header_lines = [f"-- DDL PostgreSQL 18: gct.{name}"]
    if changes:
        for c in changes:
            header_lines.append(f"-- FIX: {c}")
    if name in LEGACY_NOTES:
        header_lines.append(f"-- AVISO LEGADO/CATALOGO: {LEGACY_NOTES[name]}")

    return "\n".join(header_lines) + "\n\n" + ddl.rstrip() + "\n", changes


def main() -> None:
    DST_DIR.mkdir(parents=True, exist_ok=True)
    files = sorted(glob.glob(str(SRC_DIR / "*.sql")))
    total_fixed = 0
    total_legacy = 0

    for fp in files:
        src_path = Path(fp)
        fn_name = src_path.stem
        out_name = f"{fn_name.upper()}_DDL.sql"
        out_path = DST_DIR / out_name

        raw_text = src_path.read_text(encoding="utf-8")
        new_text, changes = transform_function(fn_name, raw_text)
        out_path.write_text(new_text, encoding="utf-8")

        if changes:
            total_fixed += 1
        if fn_name in LEGACY_NOTES:
            total_legacy += 1

    print(f"Gerados {len(files)} arquivos em {DST_DIR} (corrigidos={total_fixed}, avisos_legado={total_legacy})")


if __name__ == "__main__":
    main()
