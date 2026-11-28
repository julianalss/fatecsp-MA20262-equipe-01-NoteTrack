# coleta_ptax.py -- Etapa 6: fonte externa (câmbio PTAX do Banco Central)
# Projeto NoteTrack - Equipe 01 - Microinformática Aplicada (ILP590) - Fatec SP - 2º/2026
#
# Busca na API PTAX do Banco Central (Olinda/OData, gratuita e sem token) a cotação
# do dólar comercial em cada dia útil do período e grava o resultado em CSV, no mesmo
# padrão dos CSVs da Etapa 2 (UTF-8 com BOM, separador ";", vírgula decimal).
# O CSV vai para MA2026-entrega-parcial/05-sql/csv/ e entra no banco pela carga (tabela cambio_diario).
#
# Uso:  python coleta_ptax.py                       (período padrão: 01/01/2026 a 23/09/2026)
#       python coleta_ptax.py 2026-01-01 2026-09-23 (período escolhido, datas aaaa-mm-dd)
#
# Só usa a biblioteca padrão do Python (urllib, json, csv): não precisa instalar nada.

import csv
import json
import sys
import urllib.parse
import urllib.request
from datetime import date
from pathlib import Path

URL_BASE = ("https://olinda.bcb.gov.br/olinda/servico/PTAX/versao/v1/odata/"
            "CotacaoDolarPeriodo(dataInicial=@dataInicial,dataFinalCotacao=@dataFinalCotacao)")

# O período cobre o recorte do projeto até a data da coleta dos anúncios (23/09/2026)
INICIO_PADRAO = "2026-01-01"
FIM_PADRAO = "2026-09-23"

PASTA_SAIDA = Path(__file__).resolve().parent.parent.parent / "MA2026-entrega-parcial" / "05-sql" / "csv"
ARQUIVO_SAIDA = PASTA_SAIDA / "cambio_ptax.csv"


def data_api(texto_iso):
    """'2026-09-23' -> '09-23-2026' (a API PTAX usa mês-dia-ano)."""
    d = date.fromisoformat(texto_iso)
    return d.strftime("%m-%d-%Y")


def buscar_ptax(inicio, fim):
    parametros = {
        "@dataInicial": f"'{data_api(inicio)}'",
        "@dataFinalCotacao": f"'{data_api(fim)}'",
        "$format": "json",
        "$select": "cotacaoCompra,cotacaoVenda,dataHoraCotacao",
        "$orderby": "dataHoraCotacao",
        "$top": "1000",
    }
    url = URL_BASE + "?" + urllib.parse.urlencode(parametros, safe="@'$,")
    pedido = urllib.request.Request(url, headers={"User-Agent": "NoteTrack-ILP590/1.0"})
    with urllib.request.urlopen(pedido, timeout=30) as resposta:
        if resposta.status != 200:
            raise RuntimeError(f"A API respondeu com o código {resposta.status}")
        return json.load(resposta)["value"]


def numero_br(valor):
    """5.1414 -> '5,1414' (mesmo padrão de número dos CSVs da Etapa 2)."""
    return f"{valor:.4f}".replace(".", ",")


def main():
    inicio = sys.argv[1] if len(sys.argv) > 1 else INICIO_PADRAO
    fim = sys.argv[2] if len(sys.argv) > 2 else FIM_PADRAO
    print(f"Buscando PTAX de {inicio} a {fim}...")
    cotacoes = buscar_ptax(inicio, fim)

    # A API pode trazer mais de um boletim no mesmo dia: fica o último (fechamento)
    por_dia = {}
    for c in cotacoes:
        dia = c["dataHoraCotacao"][:10]
        por_dia[dia] = c

    PASTA_SAIDA.mkdir(parents=True, exist_ok=True)
    with open(ARQUIVO_SAIDA, "w", encoding="utf-8-sig", newline="") as arq:
        escritor = csv.writer(arq, delimiter=";", lineterminator="\r\n")
        escritor.writerow(["Data_Ref", "PTAX_Compra", "PTAX_Venda", "Data_Hora_Cotacao", "Fonte"])
        for dia in sorted(por_dia):
            c = por_dia[dia]
            escritor.writerow([dia, numero_br(c["cotacaoCompra"]), numero_br(c["cotacaoVenda"]),
                               c["dataHoraCotacao"][:19], "BCB PTAX (olinda.bcb.gov.br)"])

    print(f"{len(por_dia)} dias úteis gravados em {ARQUIVO_SAIDA}")
    if fim in por_dia:
        print(f"PTAX de venda em {fim}: R$ {por_dia[fim]['cotacaoVenda']:.4f}")
    else:
        print(f"Atenção: sem cotação em {fim} (fim de semana ou feriado).")


if __name__ == "__main__":
    main()
