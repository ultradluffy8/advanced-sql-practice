"""Run every query file against a fresh in-memory SQLite DB, verify no errors, save results to results/*.md"""
import sqlite3, pathlib, re, sys
import pandas as pd

ROOT = pathlib.Path(__file__).parent
schema = (ROOT / "schema.sql").read_text()
(ROOT / "results").mkdir(exist_ok=True)
failed = 0

for f in sorted((ROOT / "queries").glob("*.sql")):
    con = sqlite3.connect(":memory:"); con.executescript(schema)
    md, buf, n = [f"# {f.stem}\n"], "", 0
    for line in f.read_text().splitlines():
        buf += line + "\n"
        if not sqlite3.complete_statement(buf):
            continue
        labels = re.findall(r"^-- (Q\d+:.*)$", buf, flags=re.M)
        label = labels[-1] if labels else "query"
        sql = buf.strip(); buf = ""; n += 1
        md.append(f"## {label}\n```sql\n{sql}\n```")
        try:
            cur = con.execute(sql)
            if cur.description:
                df = pd.DataFrame(cur.fetchall(), columns=[c[0] for c in cur.description])
                md.append(df.to_markdown(index=False) + "\n")
            else:
                md.append(f"_Statement executed ({max(cur.rowcount, 0)} rows affected)._\n")
        except Exception as e:
            failed += 1; md.append(f"**ERROR:** {e}\n"); print(f"  FAIL {f.name} {label}: {e}")
    (ROOT / "results" / f"{f.stem}.md").write_text("\n".join(md))
    print(f"OK  {f.name}: {n} statements")
sys.exit(1 if failed else 0)
