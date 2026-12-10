"""Extrai o DDL das functions e triggers com erro em relatorio_functions_triggers.csv."""

import csv
import re
from collections import defaultdict
from pathlib import Path
from bin.db import readonly_cursor


BASE_DIR = Path(__file__).resolve().parent.parent
CSV_FILE = BASE_DIR / "relatorio_functions_triggers.csv"
FUNCS_DIR = BASE_DIR / "sql" / "functions"
TRIGS_DIR = BASE_DIR / "sql" / "triggers"

FN9_PATTERN = re.compile(r"fn9\d{3}", re.IGNORECASE)


def is_fn9xxx(name: str) -> bool:
    return bool(FN9_PATTERN.search(name))


def main() -> None:
    FUNCS_DIR.mkdir(parents=True, exist_ok=True)
    TRIGS_DIR.mkdir(parents=True, exist_ok=True)

    with CSV_FILE.open("r", encoding="utf-8-sig", newline="") as f:
        rows = list(csv.DictReader(f, delimiter=";"))

    func_entries: dict[tuple[str, str], list[dict]] = defaultdict(list)
    trig_entries: dict[tuple[str, str], list[dict]] = defaultdict(list)
    skipped_fn9 = 0

    for row in rows:
        target = row["function"].strip()
        m_trig = re.match(r"^([a-zA-Z0-9_]+)\s+\(([^)]+)\)$", target)
        if m_trig and " " not in m_trig.group(2):
            fn_name, tbl_name = m_trig.group(1), m_trig.group(2)
            if is_fn9xxx(fn_name):
                skipped_fn9 += 1
                continue
            trig_entries[(fn_name, tbl_name)].append(row)
        else:
            m_fn = re.match(r"^([a-zA-Z0-9_]+)\((.*)\)$", target)
            if m_fn:
                fn_name, fn_args = m_fn.group(1), m_fn.group(2)
            else:
                fn_name, fn_args = target.split("(")[0].strip(), ""
            if is_fn9xxx(fn_name):
                skipped_fn9 += 1
                continue
            func_entries[(fn_name, fn_args)].append(row)

    # Verifica se ha sobrecarga de nomes em func_entries
    name_counts: dict[str, int] = defaultdict(int)
    for fn_name, _ in func_entries:
        name_counts[fn_name] += 1

    saved_funcs = 0
    saved_trigs = 0
    not_found = []

    with readonly_cursor() as cur:
        # 1. Functions
        for (fn_name, fn_args), errs in sorted(func_entries.items()):
            cur.execute(
                """
                SELECT p.oid,
                       pg_get_function_identity_arguments(p.oid) AS args,
                       pg_get_functiondef(p.oid) AS ddl
                FROM pg_proc p
                JOIN pg_namespace n ON n.oid = p.pronamespace
                WHERE n.nspname = 'gct'
                  AND p.proname = %s
                  AND pg_get_function_identity_arguments(p.oid) = %s;
                """,
                (fn_name, fn_args),
            )
            res = cur.fetchone()
            if not res:
                not_found.append(f"FUNCTION {fn_name}({fn_args})")
                continue

            filename = (
                f"{fn_name}__{res['oid']}.sql"
                if name_counts[fn_name] > 1
                else f"{fn_name}.sql"
            )
            out_path = FUNCS_DIR / filename
            header = [f"-- Function: gct.{fn_name}({fn_args})"]
            for e in errs:
                header.append(f"-- ERROR: {e['descricao_erro']}")
                if e.get("hint"):
                    header.append(f"-- HINT: {e['hint']}")
            content = "\n".join(header) + "\n\n" + res["ddl"].rstrip() + ";\n"
            out_path.write_text(content, encoding="utf-8")
            saved_funcs += 1

        # 2. Triggers
        for (fn_name, tbl_name), errs in sorted(trig_entries.items()):
            cur.execute(
                """
                SELECT t.tgname,
                       pg_get_triggerdef(t.oid, true) AS trig_ddl,
                       pg_get_functiondef(t.tgfoid) AS func_ddl
                FROM pg_trigger t
                JOIN pg_proc p ON p.oid = t.tgfoid
                JOIN pg_namespace n ON n.oid = p.pronamespace
                WHERE n.nspname = 'gct'
                  AND p.proname = %s
                  AND t.tgrelid = %s::regclass
                  AND NOT t.tgisinternal
                ORDER BY t.tgname;
                """,
                (fn_name, tbl_name),
            )
            res_list = cur.fetchall()
            if not res_list:
                not_found.append(f"TRIGGER {fn_name} ON {tbl_name}")
                continue

            tbl_short = tbl_name.split(".")[-1]
            out_path = TRIGS_DIR / f"{fn_name}__{tbl_short}.sql"
            header = [f"-- Trigger function: gct.{fn_name} ON {tbl_name}"]
            for e in errs:
                header.append(f"-- ERROR: {e['descricao_erro']}")
                if e.get("hint"):
                    header.append(f"-- HINT: {e['hint']}")

            parts = ["\n".join(header), res_list[0]["func_ddl"].rstrip() + ";"]
            for item in res_list:
                parts.append(f"-- Trigger: {item['tgname']}\n{item['trig_ddl'].rstrip()};")

            out_path.write_text("\n\n".join(parts) + "\n", encoding="utf-8")
            saved_trigs += 1

    print(
        f"Extraidos: {saved_funcs} functions em sql/functions, "
        f"{saved_trigs} triggers em sql/triggers, "
        f"ignorados fn9xxx={skipped_fn9}, nao encontrados={len(not_found)}"
    )
    if not_found:
        print("Nao encontrados:", not_found)


if __name__ == "__main__":
    main()
