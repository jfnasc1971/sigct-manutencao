"""Executa a validação de funções e triggers PL/pgSQL usando plpgsql_check via bin/db.py."""

import csv
from datetime import datetime
from pathlib import Path
from bin.db import readonly_cursor


BASE_DIR = Path(__file__).resolve().parent.parent
OUTPUT_FILE = BASE_DIR / "relatorio_functions_triggers.log"
OUTPUT_CSV = BASE_DIR / "relatorio_functions_triggers.csv"


def _clean_text(value: str | None) -> str:
    if not value:
        return ""
    return " ".join(value.split())


def main() -> None:
    with (
        OUTPUT_FILE.open("w", encoding="utf-8") as out,
        OUTPUT_CSV.open("w", encoding="utf-8-sig", newline="") as csv_out,
    ):
        csv_writer = csv.writer(csv_out, delimiter=";")
        csv_writer.writerow(["function", "descricao_erro", "hint"])

        out.write("=== RELATORIO plpgsql_check (gctschema @ localhost:5434) ===\n")
        out.write(f"Data/Hora: {datetime.now().isoformat(timespec='seconds')}\n\n")

        with readonly_cursor() as cur:
            # 1. Funcoes comuns
            cur.execute(
                """
                SELECT p.oid, p.proname, pg_get_function_identity_arguments(p.oid) AS args
                FROM pg_proc p
                JOIN pg_namespace n ON n.oid = p.pronamespace
                JOIN pg_language l ON l.oid = p.prolang
                WHERE n.nspname = 'gct'
                  AND l.lanname = 'plpgsql'
                  AND p.prorettype <> 'pg_catalog.trigger'::regtype
                ORDER BY p.proname, p.oid;
                """
            )
            funcs = cur.fetchall()
            out.write(f"--- 1. FUNCOES COMUNS (total analisadas: {len(funcs)}) ---\n")
            func_issues = 0
            func_errors = 0

            for f in funcs:
                cur.execute("SAVEPOINT sp_fn;")
                try:
                    cur.execute("SELECT * FROM plpgsql_check_function_tb(%s);", (f["oid"],))
                    rows = cur.fetchall()
                    cur.execute("RELEASE SAVEPOINT sp_fn;")
                except Exception as e:
                    cur.execute("ROLLBACK TO SAVEPOINT sp_fn;")
                    cur.execute("RELEASE SAVEPOINT sp_fn;")
                    func_errors += 1
                    err_msg = _clean_text(str(e))
                    out.write(f"[CHECK_ERROR] {f['proname']}({f['args']}): {err_msg}\n")
                    csv_writer.writerow([f"{f['proname']}({f['args']})", err_msg, ""])
                    continue

                for r in rows:
                    func_issues += 1
                    out.write(
                        f"[{r['level']}] {f['proname']}({f['args']}) "
                        f"linha={r['lineno']} sqlstate={r['sqlstate']}: {r['message']}\n"
                    )
                    if r.get("detail"):
                        out.write(f"    DETAIL: {r['detail']}\n")
                    if r.get("hint"):
                        out.write(f"    HINT: {r['hint']}\n")
                    if r.get("query"):
                        out.write(f"    QUERY: {r['query'][:300]}\n")
                    if r.get("level") == "error":
                        csv_writer.writerow([
                            f"{f['proname']}({f['args']})",
                            _clean_text(r.get("message")),
                            _clean_text(r.get("hint")),
                        ])

            out.write(
                f"\nResumo funcoes comuns: {len(funcs)} analisadas, "
                f"{func_issues} achados, {func_errors} erros ao checar.\n\n"
            )

            # 2. Funcoes de trigger
            cur.execute(
                """
                SELECT p.oid, p.proname, t.tgrelid, t.tgrelid::regclass AS tabela, t.tgname
                FROM pg_trigger t
                JOIN pg_proc p ON p.oid = t.tgfoid
                JOIN pg_namespace n ON n.oid = p.pronamespace
                WHERE n.nspname = 'gct'
                  AND NOT t.tgisinternal
                ORDER BY t.tgrelid::regclass::text, t.tgname;
                """
            )
            trigs = cur.fetchall()
            out.write(f"--- 2. FUNCOES DE TRIGGER (total analisadas: {len(trigs)}) ---\n")
            trig_issues = 0
            trig_errors = 0

            for t in trigs:
                cur.execute("SAVEPOINT sp_tg;")
                try:
                    cur.execute(
                        "SELECT * FROM plpgsql_check_function_tb(%s, %s);",
                        (t["oid"], t["tgrelid"]),
                    )
                    rows = cur.fetchall()
                    cur.execute("RELEASE SAVEPOINT sp_tg;")
                except Exception as e:
                    cur.execute("ROLLBACK TO SAVEPOINT sp_tg;")
                    cur.execute("RELEASE SAVEPOINT sp_tg;")
                    trig_errors += 1
                    err_msg = _clean_text(str(e))
                    out.write(
                        f"[CHECK_ERROR] {t['proname']} ON {t['tabela']} "
                        f"(trigger {t['tgname']}): {err_msg}\n"
                    )
                    csv_writer.writerow([f"{t['proname']} ({t['tabela']})", err_msg, ""])
                    continue

                for r in rows:
                    trig_issues += 1
                    out.write(
                        f"[{r['level']}] {t['proname']} ON {t['tabela']} "
                        f"(trigger {t['tgname']}) linha={r['lineno']} "
                        f"sqlstate={r['sqlstate']}: {r['message']}\n"
                    )
                    if r.get("detail"):
                        out.write(f"    DETAIL: {r['detail']}\n")
                    if r.get("hint"):
                        out.write(f"    HINT: {r['hint']}\n")
                    if r.get("query"):
                        out.write(f"    QUERY: {r['query'][:300]}\n")
                    if r.get("level") == "error":
                        csv_writer.writerow([
                            f"{t['proname']} ({t['tabela']})",
                            _clean_text(r.get("message")),
                            _clean_text(r.get("hint")),
                        ])

            out.write(
                f"\nResumo triggers: {len(trigs)} analisadas, "
                f"{trig_issues} achados, {trig_errors} erros ao checar.\n"
            )

    print(
        f"Done: funcs={len(funcs)} (issues={func_issues}, err={func_errors}), "
        f"trigs={len(trigs)} (issues={trig_issues}, err={trig_errors})"
    )


if __name__ == "__main__":
    main()
