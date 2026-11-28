# coleta_geckoapi.py - coleta dos anúncios de notebooks no Mercado Livre pela GeckoAPI
# Projeto NoteTrack - Equipe 01 - Microinformática Aplicada - Fatec SP - 2º/2026
# Coleta feita em 23/09/2026. Para rodar: pip install requests e trocar o token abaixo.
# O token é pessoal e não deve ser publicado no repositório.

import requests
import csv

API_URL = "https://api.geckoapi.com.br/v1/extract"
API_TOKEN = "SEU_TOKEN_GECKO_AQUI"

headers = {
    "Authorization": f"Bearer {API_TOKEN}",
    "Content-Type": "application/json"
}

# Os 12 modelos lançados em 2025 que entraram na busca
modelos_2025 = [
    "Dell Pro 14 Premium",
    "Dell Pro 14",
    "Alienware 16 Area-51",
    "Lenovo ThinkPad T14 Gen 6",
    "Lenovo Legion Pro 5 Gen 10",
    "ASUS ROG Zephyrus G14 2025",
    "ASUS Zenbook A14",
    "Acer Swift Edge 14 AI",
    "Acer Predator Helios Neo 16 AI",
    "Apple MacBook Air 13 M4",
    "Apple MacBook Air 15 M4",
    "Apple MacBook Pro 14 M5"
]

nome_ficheiro = "notebooks_2025_atualizado.csv"

with open(nome_ficheiro, mode="w", newline="", encoding="utf-8") as file:
    writer = csv.writer(file, delimiter=";")
    writer.writerow(["Modelo_Pesquisado", "Titulo_Anuncio", "Preco_BRL", "Domain_ID", "URL_Produto"])

    for modelo in modelos_2025:
        payload = {
            "target": "mercadolivre.com.br",
            "type": "plp",
            "page": 1,
            "keyword": modelo,
            "powerSeller": True
        }

        try:
            response = requests.post(API_URL, headers=headers, json=payload)

            if response.status_code == 200:
                data_json = response.json()
                items = data_json.get("data", {}).get("items", [])

                for item in items:
                    # só guarda o que o Mercado Livre classifica como notebook
                    if item.get("domainId") == "MLB-NOTEBOOKS":
                        writer.writerow([
                            modelo,
                            item.get("name", "Sem título"),
                            item.get("price", 0),
                            item.get("domainId", ""),
                            item.get("url", "")
                        ])
            else:
                print(f"Erro na requisição para {modelo}: Status {response.status_code}")

        except Exception as e:
            print(f"Erro de conexão no modelo {modelo}: {e}")
