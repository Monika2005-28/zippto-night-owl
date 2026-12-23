"""Builds the database, answers the 12 questions and exports dashboard data."""
import re, duckdb, pandas as pd

con = duckdb.connect()
con.execute(open("sql/01_cleaning.sql").read())

answers = []
for f in ["sql/02_business_questions.sql", "sql/03_data_quality.sql", "sql/04_experiment.sql"]:
    for block in re.split(r"(?m)^-- (?=Q\d)", open(f).read())[1:]:
        title, query = block.split("\n", 1)
        res = con.execute(query).df()
        print("\n", title, "\n", res.to_string(index=False))
        answers.append((title, res.to_csv(index=False).strip(), query.strip()))
pd.DataFrame(answers, columns=["question", "answer", "query"]).to_csv("outputs/answers.csv", index=False)

exports = open("sql/05_dashboard_exports.sql").read()
for block in re.split(r"(?m)^-- FILE: ", exports)[1:]:
    name, query = block.split("\n", 1)
    res = con.execute(query).df()
    res.to_csv(f"outputs/{name.strip()}.csv", index=False)
    print("\n", name, "\n", res.to_string(index=False, max_rows=40))
