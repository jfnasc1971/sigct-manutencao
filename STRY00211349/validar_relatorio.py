#!/usr/bin/env python3
"""Valida relatórios XLS (ou ZIP com XLS) de Prévia de Indicadores (Contrato Unificado) contra o banco."""

import argparse
import glob
import os
import re
import subprocess
import sys
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

import xlrd

BASE_DIR = Path(__file__).resolve().parent
XML_PATH = BASE_DIR / "src/Fontes/sigct/sigct-core/src/main/resources/META-INF/query/relatorio_indicadores_contrato_unificado.xml"
ENV_PATH = Path("/projetos/caixa/sigct/bin/.env")

EXPECTED_9_COLS = [
    "EQUIPE",
    "CONTRATO",
    "AREA",
    "COMUNIDADE",
    "GRUPO",
    "FATURA",
    "DT. INICIO FATURA",
    "DT. FINAL FATURA",
    "DT. INICIO FNS",
]

EXPECTED_10_COLS = EXPECTED_9_COLS + ["INDICADOR"]

# Abas de indicadores / consolidadas (1 linha por EQUIPE)
INDICADOR_SHEET_CONFIGS = [
    (
        "Dashboard",
        "INDICADOR_CO_UNIFICADO.99_DASHBOARD",
        [
            ("VR. IE", "vr_ie"),
            ("FAIXA FNS IE", "faixa_fns_ie"),
            ("VR. IP", "vr_ip"),
            ("VR. IQ", "vr_iq"),
            ("FAIXA FNS IQ", "faixa_fns_iq"),
            ("VR. IT", "vr_it"),
            ("FAIXA FNS IT", "faixa_fns_it"),
            ("VR. FNS APLICADO", "vr_fns_aplicado"),
        ],
        EXPECTED_9_COLS,
    ),
    (
        "IE(Desenvolvimento)",
        "INDICADOR_CO_UNIFICADO.01_DESENVOLVIMENTO_V7_IE",
        [
            ("QT. ENTREGUES", "qt_itens_entregues"),
            ("QT. CONTRATADOS", "qt_itens_contratados"),
            ("VALOR INDICADOR", "vr_calculo_indicador"),
            ("FAIXA FNS", "vr_faixa_fns"),
        ],
        EXPECTED_10_COLS,
    ),
    (
        "IP(Desenvolvimento)",
        "INDICADOR_CO_UNIFICADO.02_DESENVOLVIMENTO_V7_IP",
        [
            ("TAMANHO SPRINTS", "nu_tamanho_sprints"),
            ("QT. MEMBROS", "qt_membros"),
            ("QT. DIAS TRABALHO", "qt_dias_trabalho"),
            ("QT. DEFEITOS", "qt_defeitos"),
            ("VALOR INDICADOR", "vr_calculo_indicador"),
            ("VALOR INDICADOR AJUSTADO", "vr_indicador_ajustado"),
        ],
        EXPECTED_10_COLS,
    ),
    (
        "IQ(Desenvolvimento)",
        "INDICADOR_CO_UNIFICADO.03_DESENVOLVIMENTO_V7_IQ",
        [
            ("QT. DEFEITOS CORRIGIDOS ANTERIOR", "qt_defeitos_corrigidos_anterior"),
            ("QT. DEFEITOS ABERTOS ANTERIOR", "qt_defeitos_abertos_anterior"),
            ("QT. DEFEITOS CORRIGIDOS", "qt_defeitos_corrigidos"),
            ("QT. DEFEITOS ABERTOS", "qt_defeitos_abertos"),
            ("IQRD", "vr_iqrd"),
            ("IQNP", "vr_iqnp"),
            ("VALOR CALCULO INDICADOR", "vr_calculo_indicador"),
        ],
        EXPECTED_10_COLS,
    ),
    (
        "IT(Desenvolvimento)",
        "INDICADOR_CO_UNIFICADO.04_DESENVOLVIMENTO_V7_IT",
        [
            ("QT. PERFIL CONTRATADOS", "qt_perfil_contratados"),
            ("QT. DESLIGAMENTO PERFIS", "qt_desligamento_perfis"),
            ("VALOR CALCULO INDICADOR", "vr_calculo_indicador"),
            ("FAIXA FNS", "vr_faixa_fns"),
        ],
        EXPECTED_10_COLS,
    ),
    (
        "FNS(Desenvolvimento)",
        "INDICADOR_CO_UNIFICADO.05_DESENVOLVIMENTO_V6_FNS",
        [
            ("IE", "vr_ie"),
            ("IP", "vr_ip"),
            ("IQ", "vr_iq"),
            ("IT", "vr_it"),
            ("FAIXA FNS", "vr_fns_aplicado"),
        ],
        EXPECTED_10_COLS,
    ),
    (
        "IE(Suporte)",
        "INDICADOR_CO_UNIFICADO.07_SUPORTE_V2_IE",
        [
            ("QT. ENTREGUES", "qt_itens_entregues"),
            ("QT. CONTRATADOS", "qt_itens_contratados"),
            ("VALOR INDICADOR", "vr_calculo_indicador"),
            ("FAIXA FNS", "vr_faixa_fns"),
        ],
        EXPECTED_10_COLS,
    ),
    (
        "IT(Suporte)",
        "INDICADOR_CO_UNIFICADO.08_SUPORTE_V2_IT",
        [
            ("QT. PERFIL CONTRATADOS", "qt_perfil_contratados"),
            ("QT. DESLIGAMENTO PERFIS", "qt_desligamento_perfis"),
            ("VALOR CALCULO INDICADOR", "vr_calculo_indicador"),
            ("FAIXA FNS", "vr_faixa_fns"),
        ],
        EXPECTED_10_COLS,
    ),
    (
        "FNS(Suporte)",
        "INDICADOR_CO_UNIFICADO.09_SUPORTE_V1_FNS",
        [
            ("IE", "vr_indicador_ie"),
            ("IT", "vr_indicador_it"),
            ("FAIXA FNS", "vr_fns_aplicado"),
        ],
        EXPECTED_10_COLS,
    ),
]

# Abas de detalhamento/auxiliares (múltiplas linhas)
DETAIL_SHEET_CONFIGS = [
    (
        "Backlog (Desenvolvimento)",
        "INDICADOR_CO_UNIFICADO.35_BACKLOG_DESENVOLVIMENTO",
        EXPECTED_9_COLS + [
            "COD. CICLO TRABALHO", "DT. ALVO CICLO", "DT. FINAL CICLO", "SOLICITACAO",
            "COMPOE FNS", "RUBRICA", "SERVICENOW", "SOLICITACAO", "SISTEMA",
            "TIPO SOLICITACAO", "SITUACAO", "DT. PREVISTA", "DT. INICIO DES.",
            "DT. EFETIVA", "DT. RESOLUCAO",
        ],
        True,
    ),
    (
        "Situações Solicitação",
        "INDICADOR_CO_UNIFICADO.11_SITUACOES_SOLICITACAO",
        ["CONTRATO", "GRUPO", "INDICADOR", "AGRUPADOR", "SITUACAO"],
        False,
    ),
    (
        "Backlog (Suporte)",
        "INDICADOR_CO_UNIFICADO.10_BACKLOG_SUPORTE",
        EXPECTED_9_COLS + [
            "SOLICITACAO", "COMPOE FNS", "RUBRICA", "SERVICENOW", "SOLICITACAO",
            "SISTEMA", "TIPO SOLICITACAO", "SITUACAO", "DT. PREVISTA",
            "DT. INICIO DES.", "DT. EFETIVA", "DT. RESOLUCAO",
        ],
        True,
    ),
    (
        "Sem data efetiva",
        "INDICADOR_CO_UNIFICADO.30_SUPORTE_V1_HISTORIAS_PRONTO_CONCLUIDO_SEM_DATA_EFETIVA_REGISTRADA",
        EXPECTED_9_COLS + [
            "SOLICITACAO", "TIPO SOLICITACAO", "SITUACAO", "SOLICITACAO",
            "COD. CICLO TRABALHO", "DT. ALVO CICLO", "DT. INICIO DES.",
            "DT. PREVISTA", "DT. EFETIVA",
        ],
        True,
    ),
    (
        "Sem data início",
        "INDICADOR_CO_UNIFICADO.31_SUPORTE_V1_HISTORIAS_PRONTO_CONCLUIDO_SEM_DATA_INICIO_REGISTRADA",
        EXPECTED_9_COLS + [
            "SOLICITACAO", "TIPO SOLICITACAO", "SITUACAO", "SOLICITACAO",
            "DT. INICIO DES.", "DT. PREVISTA", "DT. EFETIVA",
        ],
        True,
    ),
    (
        "Concluídos sem Contagem",
        "INDICADOR_CO_UNIFICADO.32_SUPORTE_V1_HISTORIAS_PRONTO_CONCLUIDO_SEM_PF_REGISTRADO",
        EXPECTED_9_COLS + [
            "SOLICITACAO", "TIPO SOLICITACAO", "SITUACAO", "SOLICITACAO",
            "COD. CICLO TRABALHO", "DT. INICIO DES.", "DT. PREVISTA",
            "DT. EFETIVA", "TAMANHO SERVICO",
        ],
        True,
    ),
    (
        "Sem Contagem",
        "INDICADOR_CO_UNIFICADO.33_SOLICITACOES_NAO_CONTABILIZADAS_IP",
        EXPECTED_9_COLS + [
            "SOLICITACAO", "TIPO SOLICITACAO", "TAMANHO SERVICO", "MOTIVO",
        ],
        True,
    ),
    (
        "Vigência Membros",
        "INDICADOR_CO_UNIFICADO.37_VIGENCIA_MEMBROS",
        [
            "EQUIPE", "GRUPO", "AREA", "COMUNIDADE", "PERFIL",
            "MATRICULA", "MEMBRO", "DT. INICIO MEMBRO", "DT. FIM MEMBRO", "TURNOVER",
        ],
        True,
    ),
    (
        "Ausências Registradas",
        "INDICADOR_CO_UNIFICADO.38_AUSENCIAS",
        [
            "EQUIPE", "GRUPO", "AREA", "COMUNIDADE", "FATURA",
            "DT. FINAL FATURA", "PERFIL", "QT. DIA AUSENCIA", "JUSTIFICATIVA",
        ],
        True,
    ),
]


def load_env(env_path: Path) -> dict:
    env = os.environ.copy()
    if env_path.exists():
        for line in env_path.read_text(encoding="utf-8").splitlines():
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            k, v = line.split("=", 1)
            env[k.strip()] = v.strip().strip('"').strip("'")
    env["PGOPTIONS"] = "-c default_transaction_read_only=on"
    return env


def run_query(sql: str, env: dict) -> list:
    """Executa SQL somente leitura via db.py (se disponível) ou psql."""
    try:
        sys.path.insert(0, "/projetos/caixa/sigct/bin")
        import db  # type: ignore

        with db.readonly_cursor(dict_cursor=True) as cur:
            cur.execute(sql)
            return [dict(r) for r in cur.fetchall()]
    except Exception:
        pass

    proc = subprocess.run(
        ["psql", "-q", "-A", "-F", "\x1f", "-v", "ON_ERROR_STOP=1"],
        input=sql,
        text=True,
        capture_output=True,
        env=env,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"Erro ao executar SQL via psql:\n{proc.stderr}")

    lines = [ln for ln in proc.stdout.splitlines() if ln.strip()]
    if len(lines) < 2:
        return []
    if re.match(r"^\(\d+ rows?\)$", lines[-1].strip()):
        lines = lines[:-1]
    if len(lines) < 2:
        return []
    headers = lines[0].split("\x1f")
    rows = []
    for ln in lines[1:]:
        vals = ln.split("\x1f")
        rows.append(dict(zip(headers, vals)))
    return rows


def load_xml_queries(xml_path: Path) -> dict:
    tree = ET.parse(xml_path)
    root = tree.getroot()
    ns = {"orm": "http://java.sun.com/xml/ns/persistence/orm"}
    queries = {}
    for q in root.findall("orm:named-native-query", ns):
        name = q.attrib["name"]
        query_el = q.find("orm:query", ns)
        if query_el is not None and query_el.text:
            queries[name] = query_el.text.strip()
    return queries


def fnum(val) -> float:
    if val is None or val == "":
        return 0.0
    return float(val)


def parse_workbook(wb) -> dict:
    result = {}
    for name in wb.sheet_names():
        sh = wb.sheet_by_name(name)
        title = ""
        info = ""
        header_row = None

        for r in range(min(sh.nrows, 10)):
            c0 = str(sh.cell_value(r, 0)).strip()
            if c0 == "PRÉVIA DE INDICADORES" and not title:
                title = c0
            elif c0.startswith("Apenas informativo.") and not info:
                info = c0
            elif c0 in ("EQUIPE", "CONTRATO") and header_row is None:
                header_row = r
                break

        headers = []
        rows = []
        if header_row is not None:
            headers = [str(sh.cell_value(header_row, c)).strip() for c in range(sh.ncols)]
            while headers and headers[-1] == "":
                headers.pop()
            for r in range(header_row + 1, sh.nrows):
                vals = [sh.cell_value(r, c) for c in range(len(headers))]
                first = str(vals[0]).strip() if vals else ""
                if first == "Nenhum registro encontrado":
                    continue
                if any(str(v).strip() for v in vals):
                    rows.append(dict(zip(headers, vals)))

        result[name] = {"title": title, "info": info, "headers": headers, "rows": rows}
    return result


def detect_nu_contrato(sheets: dict, env: dict, label: str = "") -> int:
    for sdata in sheets.values():
        for rec in sdata["rows"]:
            contrato_str = str(rec.get("CONTRATO", "")).strip()
            if " - " in contrato_str:
                co_contrato = contrato_str.split(" - ", 1)[0].strip()
                rows = run_query(
                    f"select nu_contrato from gct.gcttb010_contrato where co_contrato = '{co_contrato}' limit 1;",
                    env,
                )
                if rows:
                    return int(rows[0]["nu_contrato"])
    m = re.search(r"INDICADORES_(\d+_\d+)_", label)
    if m:
        co_contrato = m.group(1).replace("_", "/")
        rows = run_query(
            f"select nu_contrato from gct.gcttb010_contrato where co_contrato = '{co_contrato}' limit 1;",
            env,
        )
        if rows:
            return int(rows[0]["nu_contrato"])
    raise ValueError("Não foi possível identificar nu_contrato a partir da planilha.")


def validate_workbook(label: str, wb, queries: dict, env: dict, nu_contrato_arg: int = None) -> bool:
    print(f"\n============================================================")
    print(f"Arquivo: {label}")
    sheets = parse_workbook(wb)
    nu_contrato = nu_contrato_arg or detect_nu_contrato(sheets, env, label)
    print(f"Contrato (nu_contrato): {nu_contrato}")

    ok = True

    # 1. Abas de indicadores / consolidadas (1 linha por equipe)
    for sheet_name, query_name, col_checks, expected_prefix in INDICADOR_SHEET_CONFIGS:
        if sheet_name not in sheets:
            print(f"  [FALHA] Aba ausente: {sheet_name}")
            ok = False
            continue

        sdata = sheets[sheet_name]
        errors = []

        if sdata["title"] != "PRÉVIA DE INDICADORES":
            errors.append(f"Título inválido: {sdata['title']!r}")
        if not sdata["info"].startswith("Apenas informativo."):
            errors.append(f"Aviso informativo ausente/inválido: {sdata['info']!r}")
        if sdata["headers"][:len(expected_prefix)] != expected_prefix:
            errors.append(f"Colunas iniciais divergem: {sdata['headers'][:len(expected_prefix)]}")

        xls_rows = {}
        for rec in sdata["rows"]:
            eq = str(rec.get("EQUIPE", "")).strip()
            if "INDICADOR" in rec:
                ind = str(rec.get("INDICADOR", ""))
                if "  " in ind or ind != ind.strip():
                    errors.append(f"Espaços extras em INDICADOR ({eq}): {ind!r}")
            if eq:
                xls_rows[eq] = rec

        sql = queries[query_name].replace(":nuContrato", str(nu_contrato))
        db_rows = {str(r["co_equipe"]).strip(): r for r in run_query(sql, env)}

        if set(xls_rows) != set(db_rows):
            missing_db = sorted(set(xls_rows) - set(db_rows))
            missing_xls = sorted(set(db_rows) - set(xls_rows))
            errors.append(
                f"Conjunto de equipes diverge (XLS={len(xls_rows)}, BD={len(db_rows)}, "
                f"só XLS={missing_db[:3]}, só BD={missing_xls[:3]})"
            )

        for eq, xrec in xls_rows.items():
            drec = db_rows.get(eq)
            if not drec:
                continue
            for xcol, dcol in col_checks:
                xv = fnum(xrec.get(xcol))
                dv = fnum(drec.get(dcol))
                if abs(xv - dv) > 1e-6:
                    errors.append(f"{eq} [{xcol}]: XLS={xv} != BD={dv}")

        if errors:
            ok = False
            print(f"  [FALHA] {sheet_name} ({len(xls_rows)} linhas): {len(errors)} erro(s)")
            for err in errors[:5]:
                print(f"          - {err}")
        else:
            print(f"  [OK]    {sheet_name} ({len(xls_rows)} linhas, 0 divergências)")

    # 2. Abas auxiliares / backlog (múltiplas linhas)
    for sheet_name, query_name, expected_headers, check_equipes in DETAIL_SHEET_CONFIGS:
        if sheet_name not in sheets:
            print(f"  [FALHA] Aba ausente: {sheet_name}")
            ok = False
            continue

        sdata = sheets[sheet_name]
        errors = []

        if sdata["title"] != "PRÉVIA DE INDICADORES":
            errors.append(f"Título inválido: {sdata['title']!r}")
        if not sdata["info"].startswith("Apenas informativo."):
            errors.append(f"Aviso informativo ausente/inválido: {sdata['info']!r}")
        if sdata["headers"] != expected_headers:
            errors.append(f"Cabeçalhos divergem: XLS={sdata['headers']} != ESPERADO={expected_headers}")

        sql = queries[query_name].replace(":nuContrato", str(nu_contrato))
        db_list = run_query(sql, env)
        xls_list = sdata["rows"]

        if len(xls_list) != len(db_list):
            errors.append(f"Quantidade de linhas diverge: XLS={len(xls_list)} != BD={len(db_list)}")

        if check_equipes:
            xls_eqs = {str(r.get("EQUIPE", "")).strip() for r in xls_list if str(r.get("EQUIPE", "")).strip()}
            db_eqs = {str(r.get("co_equipe", "")).strip() for r in db_list if str(r.get("co_equipe", "")).strip()}
            if xls_eqs != db_eqs:
                errors.append(
                    f"Equipes divergem (só XLS={sorted(xls_eqs - db_eqs)[:3]}, só BD={sorted(db_eqs - xls_eqs)[:3]})"
                )

        if errors:
            ok = False
            print(f"  [FALHA] {sheet_name} ({len(xls_list)} linhas): {len(errors)} erro(s)")
            for err in errors[:5]:
                print(f"          - {err}")
        else:
            print(f"  [OK]    {sheet_name} ({len(xls_list)} linhas, 0 divergências)")

    return ok


def validate_path(path: Path, queries: dict, env: dict, nu_contrato_arg: int = None) -> bool:
    if path.suffix.lower() == ".zip":
        all_ok = True
        with zipfile.ZipFile(path, "r") as zf:
            xls_names = sorted(n for n in zf.namelist() if n.lower().endswith(".xls"))
            if not xls_names:
                print(f"Nenhum .xls encontrado dentro de {path}", file=sys.stderr)
                return False
            for name in xls_names:
                wb = xlrd.open_workbook(file_contents=zf.read(name))
                if not validate_workbook(f"{path.name}!{name}", wb, queries, env, nu_contrato_arg):
                    all_ok = False
        return all_ok
    wb = xlrd.open_workbook(str(path))
    return validate_workbook(str(path), wb, queries, env, nu_contrato_arg)


def main() -> int:
    parser = argparse.ArgumentParser(description="Valida relatórios XLS/ZIP de prévia de indicadores contra o banco.")
    parser.add_argument("arquivos", nargs="*", help="Arquivos .xls ou .zip para validar (padrão: docs/*.xls)")
    parser.add_argument("--contrato", type=int, default=None, help="nu_contrato explícito (opcional)")
    args = parser.parse_args()

    files = []
    if args.arquivos:
        for pattern in args.arquivos:
            matched = sorted(glob.glob(pattern))
            files.extend(Path(p) for p in (matched if matched else [pattern]))
    else:
        files = sorted((BASE_DIR / "docs").glob("*.xls"))

    if not files:
        print("Nenhum arquivo .xls/.zip encontrado para validar.", file=sys.stderr)
        return 1

    env = load_env(ENV_PATH)
    queries = load_xml_queries(XML_PATH)

    all_ok = True
    for f in files:
        if not validate_path(f, queries, env, args.contrato):
            all_ok = False

    print("\n============================================================")
    print("RESULTADO GERAL:", "APROVADO (0 divergências)" if all_ok else "COM DIVERGÊNCIAS")
    return 0 if all_ok else 1


if __name__ == "__main__":
    sys.exit(main())
