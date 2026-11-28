# montar_banco.py -- monta o notetrack.db do zero e grava as evidências (Etapa 5)
# Projeto NoteTrack - Equipe 01 - Microinformática Aplicada (ILP590) - Fatec SP - 2º/2026
#
# Faz, na ordem, o mesmo que o roteiro manual no DB Browser for SQLite (README):
#   1. notetrack_ddl.sql          cria tabelas, restrições, índices e staging
#   2. importa os CSVs de csv/    para as tabelas stg_* (como "Importar tabela de CSV")
#   3. notetrack_diagnostico.sql  confere as staging (todas as consultas com 0 linhas)
#   4. notetrack_carga.sql        INSERT ... SELECT das staging para as tabelas finais
#   5. notetrack_views.sql        camada em estrela para o Power BI
#   6. notetrack_consultas.sql    C1 a C8  -> evidencias/c*.csv
#   7. notetrack_conferencia.sql  K1 a K5  -> evidencias/k*.csv
#   8. EXPLAIN QUERY PLAN da C8   -> evidencias/plano_c8.txt
#
# Uso: python montar_banco.py     (só biblioteca padrão; Python 3.9 ou superior)

import csv
import re
import sqlite3
import sys
from pathlib import Path

PASTA = Path(__file__).resolve().parent
BANCO = PASTA / "notetrack.db"
CSV = PASTA / "csv"
EVID = PASTA / "evidencias"

# tabela de staging <- arquivo CSV (mesma ordem de colunas)
IMPORTACOES = [
    ("stg_anuncios", "fAnuncios.csv"),
    ("stg_modelo", "dModelo.csv"),
    ("stg_cpu", "dCPU.csv"),
    ("stg_ram", "dRAM.csv"),
    ("stg_gpu", "dGPU.csv"),
    ("stg_preco_eua", "preco_eua.csv"),
    ("stg_cambio", "cambio_ptax.csv"),
]

NOMES_EVIDENCIA = {
    "C1": "c1_ranking_modelos", "C2": "c2_processador", "C3": "c3_ram",
    "C4": "c4_gpu", "C5": "c5_acima_media", "C6": "c6_marca",
    "C7": "c7_preco_usd", "C8": "c8_premio_brasil",
    "K1": "k1_batimento", "K2": "k2_fk_check", "K3": "k3_orfas",
    "K4": "k4_por_modelo", "K5": "k5_kpis",
}


def ler(nome):
    return (PASTA / nome).read_text(encoding="utf-8")


def blocos(script, prefixo):
    """Separa o script nos blocos '-- C1) ...', '-- K2) ...' etc."""
    partes = re.split(rf"^-- ({prefixo}\d+)\)", script, flags=re.M)
    # o resto da linha do título continua sendo comentário: recoloca o "--"
    return [(partes[i], "--" + partes[i + 1]) for i in range(1, len(partes), 2)]


def importar_csv(con, tabela, arquivo):
    cols = [r[1] for r in con.execute(f"PRAGMA table_info({tabela})")]
    with open(CSV / arquivo, encoding="utf-8-sig", newline="") as f:
        leitor = csv.reader(f, delimiter=";")
        cabecalho = next(leitor)
        if cabecalho != cols:
            sys.exit(f"ERRO: colunas de {arquivo} {cabecalho} diferentes de {tabela} {cols}")
        linhas = [l for l in leitor if any(c.strip() for c in l)]
    con.execute(f"DELETE FROM {tabela}")
    marcas = ",".join("?" * len(cols))
    con.executemany(f"INSERT INTO {tabela} VALUES ({marcas})", linhas)
    print(f"  {arquivo:<16} -> {tabela:<14} {len(linhas):>4} linhas")


def gravar_csv(nome, cursor):
    cabecalho = [d[0] for d in cursor.description] if cursor.description else []
    linhas = cursor.fetchall()
    with open(EVID / f"{nome}.csv", "w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f, delimiter=";", lineterminator="\r\n")
        w.writerow(cabecalho)
        w.writerows(linhas)
    return cabecalho, linhas


def main():
    EVID.mkdir(exist_ok=True)
    con = sqlite3.connect(BANCO)
    con.execute("PRAGMA foreign_keys = ON")
    print(f"SQLite {sqlite3.sqlite_version} -- banco {BANCO.name}")

    print("1. DDL"); con.executescript(ler("notetrack_ddl.sql"))
    print("2. Importação dos CSVs")
    for tabela, arquivo in IMPORTACOES:
        importar_csv(con, tabela, arquivo)
    con.commit()

    print("3. Diagnóstico das staging")
    # D4 depende do calendário: roda depois da carga
    for cod, sql in blocos(ler("notetrack_diagnostico.sql"), "D"):
        if cod == "D4":
            continue
        n = len(con.execute(sql).fetchall())
        print(f"  {cod}: {n} linhas")
        if n:
            sys.exit("ERRO: corrija na Etapa 1/2 e exporte os CSVs de novo.")

    print("4. Carga"); con.executescript(ler("notetrack_carga.sql")); con.commit()
    d4 = [b for b in blocos(ler("notetrack_diagnostico.sql"), "D") if b[0] == "D4"][0][1]
    print(f"  D4: {len(con.execute(d4).fetchall())} linhas")
    print("5. Views"); con.executescript(ler("notetrack_views.sql")); con.commit()

    print("6. Consultas de análise")
    for cod, sql in blocos(ler("notetrack_consultas.sql"), "C"):
        _, linhas = gravar_csv(NOMES_EVIDENCIA[cod], con.execute(sql))
        print(f"  {cod}: {len(linhas)} linhas -> evidencias/{NOMES_EVIDENCIA[cod]}.csv")

    print("7. Conferência")
    for cod, sql in blocos(ler("notetrack_conferencia.sql"), "K"):
        cab, linhas = gravar_csv(NOMES_EVIDENCIA[cod], con.execute(sql))
        print(f"  {cod}:")
        if not linhas:
            print("     (nenhuma linha)")
        for l in linhas:
            print("     " + " | ".join(str(v) for v in l))

    print("8. Plano de execução da C8")
    c8 = [b for b in blocos(ler("notetrack_consultas.sql"), "C") if b[0] == "C8"][0][1]
    plano = con.execute("EXPLAIN QUERY PLAN " + c8).fetchall()
    with open(EVID / "plano_c8.txt", "w", encoding="utf-8") as f:
        f.write("EXPLAIN QUERY PLAN da consulta C8 (notetrack_consultas.sql)\n\n")
        for linha in plano:
            f.write(f"{linha[0]:>3} {linha[1]:>3}  {linha[3]}\n")
    for linha in plano:
        print("  " + linha[3])

    # Estrutura do banco (equivale à aba "Estrutura do Banco de Dados" do DB4S)
    with open(EVID / "estrutura.txt", "w", encoding="utf-8") as f:
        f.write(f"SQLite {sqlite3.sqlite_version} -- notetrack.db\n\n")
        for tipo, nome in con.execute(
                "SELECT type, name FROM sqlite_master WHERE name NOT LIKE 'sqlite_%' "
                "ORDER BY CASE type WHEN 'table' THEN 1 WHEN 'index' THEN 2 ELSE 3 END, name"):
            extra = ""
            if tipo in ("table", "view"):
                extra = f"  ({con.execute(f'SELECT COUNT(*) FROM {nome}').fetchone()[0]} linhas)"
            f.write(f"{tipo:<6} {nome}{extra}\n")

    con.execute("VACUUM")
    con.close()
    print("Pronto.")


if __name__ == "__main__":
    main()
