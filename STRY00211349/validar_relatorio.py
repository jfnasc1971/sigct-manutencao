#!/usr/bin/env python3
"""Valida relatórios XLSX/XLS de Prévia de Indicadores (Contrato Unificado) contra o banco."""

import argparse
import glob
import os
import re
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

import xlrd

BASE_DIR = Path(__file__).resolve().parent
XML_PATH = BASE_DIR / "src/Fontes/sigct/sigct-core/src/main/resources/META-INF/query/relatorio_indicadores_contrato_unificado.xml"
ENV_PATH = Path("/projetos/caixa/sigct/bin/.env")

EXPECTED_10_COLS = [
    "EQUIPE",
    "CONTRATO",
    "AREA",
    "COMUNIDADE",
    "GRUPO",
    "FATURA",
    "DT. INICIO FATURA",
    "DT. FINAL FATURA",
    "DATA CONSIDERAR FNS",
    "INDICADOR",
]

SHEET_CONFIGS = [
    (
        "IE(Desenvolvimento)",
        "INDICADOR_CO_UNIFICADO.01_DESENVOLVIMENTO_V7_IE",
        [
            ("QT. ENTREGUES", "qt_itens_entregues"),
            ("QT. CONTRATADOS", "qt_itens_contratados"),
            ("VALOR INDICADOR", "vr_calculo_indicador"),
            ("FAIXA FNS", "vr_faixa_fns"),
        ],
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
    ),
    (
        "FNS(Desenvolvimento)",
        "INDICADOR_CO_UNIFICADO.05_DESENVOLVIMENTO_V6_FNS",
        [
            ("VR. IE", "vr_ie"),
            ("VR. IP", "vr_ip"),
            ("VR. IQ", "vr_iq"),
            ("VR. IT", "vr_it"),
            ("VR. FNS APLICADO", "vr_fns_aplicado"),
        ],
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
    ),
    (
        "FNS(Suporte)",
        "INDICADOR_CO_UNIFICADO.09_SUPORTE_V1_FNS",
        [
            ("VR. IE", "vr_indicador_ie"),
            ("VR. IT", "vr_indicador_it"),
            ("VR. FNS APLICADO", "vr_fns_aplicado"),
        ],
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
    # Remove footer "(N rows)"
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


def load_xls_sheets(xls_path: Path) -> dict:
    wb = xlrd.open_workbook(str(xls_path))
    result = {}
    for name in wb.sheet_names():
        sh = wb.sheet_by_name(name)
        title = str(sh.cell_value(1, 0)).strip() if sh.nrows > 1 else ""
        info = str(sh.cell_value(3, 0)).strip() if sh.nrows > 3 else ""
        headers = [sh.cell_value(5, c) for c in range(sh.ncols)] if sh.nrows > 5 else []
        rows = {}
        for r in range(6, sh.nrows):
            vals = [sh.cell_value(r, c) for c in range(sh.ncols)]
            if any(str(v).strip() for v in vals):
                rec = dict(zip(headers, vals))
                eq = str(rec.get("EQUIPE", "")).strip()
                if eq:
                    rows[eq] = rec
        result[name] = {"title": title, "info": info, "headers": headers, "rows": rows}
    return result


def detect_nu_contrato(sheets: dict, env: dict) -> int:
    for sdata in sheets.values():
        for rec in sdata["rows"].values():
            contrato_str = str(rec.get("CONTRATO", "")).strip()
            if " - " in contrato_str:
                co_contrato = contrato_str.split(" - ", 1)[0].strip()
                rows = run_query(
                    f"select nu_contrato from gct.gcttb010_contrato where co_contrato = '{co_contrato}' limit 1;",
                    env,
                )
                if rows:
                    return int(rows[0]["nu_contrato"])
    raise ValueError("Não foi possível identificar nu_contrato a partir da planilha.")


def validate_file(xls_path: Path, queries: dict, env: dict, nu_contrato_arg: int = None) -> bool:
    print(f"\n============================================================")
    print(f"Arquivo: {xls_path}")
    sheets = load_xls_sheets(xls_path)
    nu_contrato = nu_contrato_arg or detect_nu_contrato(sheets, env)
    print(f"Contrato (nu_contrato): {nu_contrato}")

    ok = True
    for sheet_name, query_name, col_checks in SHEET_CONFIGS:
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
        if sdata["headers"][:10] != EXPECTED_10_COLS:
            errors.append(f"10 primeiras colunas divergem: {sdata['headers'][:10]}")

        for eq, rec in sdata["rows"].items():
            ind = str(rec.get("INDICADOR", ""))
            if "  " in ind or ind != ind.strip():
                errors.append(f"Espaços extras em INDICADOR ({eq}): {ind!r}")

        sql = queries[query_name].replace(":nuContrato", str(nu_contrato))
        db_rows = {str(r["co_equipe"]).strip(): r for r in run_query(sql, env)}
        xls_rows = sdata["rows"]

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

    return ok


def main() -> int:
    parser = argparse.ArgumentParser(description="Valida relatórios XLS de prévia de indicadores contra o banco.")
    parser.add_argument("arquivos", nargs="*", help="Arquivos .xls para validar (padrão: docs/*.xls)")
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
        print("Nenhum arquivo .xls encontrado para validar.", file=sys.stderr)
        return 1

    env = load_env(ENV_PATH)
    queries = load_xml_queries(XML_PATH)

    all_ok = True
    for f in files:
        if not validate_file(f, queries, env, args.contrato):
            all_ok = False

    print("\n============================================================")
    print("RESULTADO GERAL:", "APROVADO (0 divergências)" if all_ok else "COM DIVERGÊNCIAS")
    return 0 if all_ok else 1


if __name__ == "__main__":
    sys.exit(main())
