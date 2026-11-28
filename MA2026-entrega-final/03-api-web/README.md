Etapa 6 – APIs

O projeto usa duas APIs:

1. GeckoAPI, que trouxe os 367 anúncios do Mercado Livre. É a origem dos dados do projeto (script coleta_geckoapi.py).
2. PTAX do Banco Central, que traz o câmbio do dólar. É a fonte externa que se cruza com os anúncios: com ela, o preço de cada notebook vira dólar e pode ser comparado com o preço oficial nos EUA (script coleta_ptax.py).


Parte 1 – Coleta dos anúncios (GeckoAPI)

Em vez de copiar anúncio por anúncio do site do Mercado Livre, usamos a GeckoAPI, um serviço que faz a busca no Mercado Livre e devolve o resultado em JSON.

Quem fez a coleta foi o Gustavo, com o script coleta_geckoapi.py, que está nesta pasta. A coleta foi feita em 23/09/2026.


Como a coleta funciona

O script é em Python e usa duas bibliotecas: requests, para chamar a API, e csv, para gravar o arquivo.

Para cada um dos 12 modelos lançados em 2025, ele manda um pedido (POST) para https://api.geckoapi.com.br/v1/extract com estas opções:

- target: mercadolivre.com.br, o site onde buscar;
- type: plp, a página de resultados de busca, a mesma lista que aparece quando a gente pesquisa no site;
- keyword: o nome do modelo, por exemplo "Apple MacBook Air 13 M4";
- page: 1, só a primeira página de resultados;
- powerSeller: true, só vendedores com boa reputação no Mercado Livre.

O acesso é por token, enviado no cabeçalho Authorization (Bearer). O token é pessoal, então no arquivo daqui ele aparece como SEU_TOKEN_GECKO_AQUI. Para rodar de novo, é preciso trocar pelo token de uma conta da GeckoAPI e instalar o requests (pip install requests).

A API devolve uma lista de itens. O script guarda só os que o Mercado Livre classifica como notebook (domainId igual a MLB-NOTEBOOKS), o que já tira capa, carregador e outros acessórios que aparecem na busca. De cada item ficam o modelo pesquisado, o título do anúncio, o preço, o domainId e o link.

Se um pedido der erro, o script mostra o modelo e o código do erro e passa para o próximo, sem parar a coleta.


O que veio da coleta

O arquivo que entrou no trabalho é o Notebooks 2025.csv, com 367 anúncios. Ele fica fora do repositório, na pasta NoteTrack/dados_brutos/anuncios.

O arquivo tem sete colunas: Modelo_Pesquisado, Titulo_Anuncio, Preco_BRL, CPU, RAM, GPU e URL_Produto. O preço está escrito em reais (por exemplo, R$ 17.990,00). Depois da coleta, o Gustavo acrescentou as colunas CPU, RAM e GPU para guardar essas informações, mas elas ficaram vazias, porque a API não as traz.

Anúncios por modelo pesquisado:

- Dell Pro 14: 48
- Apple MacBook Air 13 M4: 48
- ASUS Zenbook A14: 46
- Apple MacBook Pro 14 M5: 45
- Apple MacBook Air 15 M4: 43
- Lenovo ThinkPad T14 Gen 6: 39
- Dell Pro 14 Premium: 35
- Alienware 16 Area-51: 24
- Acer Swift Edge 14 AI: 12
- Acer Predator Helios Neo 16 AI: 12
- ASUS ROG Zephyrus G14 2025: 10
- Lenovo Legion Pro 5 Gen 10: 5

Total: 367 anúncios.


Limites da coleta

- Só a primeira página de cada busca. Modelos com muitos anúncios podem ter ficado com parte deles de fora.
- Só vendedores com boa reputação (powerSeller). Isso tira anúncios duvidosos, mas também alguns preços baixos legítimos.
- A busca por nome devolve muito modelo parecido ou antigo. Por exemplo, a busca "Dell Pro 14 Premium" trouxe Dell Latitude de 2018 e até um Dell 3400 recondicionado. Por isso a Etapa 1 confere se o título é mesmo do modelo pesquisado.
- A API não informa processador, memória e placa de vídeo. Essas informações foram tiradas do título do anúncio nas Etapas 1 e 2. Quando o título não diz, aparece "Não identificado".
- A coleta é uma foto do dia 23/09/2026. Os preços do Mercado Livre mudam todo dia, então uma coleta nova pode dar outra média. As Etapas 2 e 3 já estão prontas para isso: basta colocar o arquivo novo na pasta de anúncios e atualizar.


Onde a coleta é usada

A data da coleta (23/09/2026) está na tabela Tab_Parametros da Etapa 1 e vai para todos os anúncios, na coluna Data_Coleta.

É por ela que os anúncios se ligam ao calendário no Power Pivot e no Power BI. Ela também está no banco de dados, na coluna data_coleta da tabela anuncio.


Parte 2 – Fonte externa: câmbio PTAX do Banco Central

O preço sozinho não diz se o notebook está caro "para o Brasil". Para isso, comparamos o preço do Mercado Livre com o preço oficial do mesmo modelo nos EUA. Essa comparação precisa do câmbio do dia da coleta, que vem da API PTAX do Banco Central.

O script coleta_ptax.py, nesta pasta, faz a busca. Ele usa só a biblioteca padrão do Python, então não precisa instalar nada. Para rodar: python coleta_ptax.py.

Como funciona:

- Endereço: https://olinda.bcb.gov.br/olinda/servico/PTAX/versao/v1/odata/, serviço CotacaoDolarPeriodo. A API é pública e não pede token.
- Período: de 01/01/2026 até a data da coleta dos anúncios (23/09/2026). Dá para passar outro período: python coleta_ptax.py 2026-01-01 2026-11-24.
- A API devolve, para cada dia útil, a cotação de compra, a de venda e a hora do boletim. Se vier mais de um boletim no mesmo dia, fica o último, que é o de fechamento.
- O resultado é gravado em MA2026-entrega-parcial/05-sql/csv/cambio_ptax.csv, no mesmo formato dos CSVs da Etapa 2 (UTF-8, ponto e vírgula, vírgula decimal).
- Se a API der erro, o script para e mostra o código do erro. O CSV antigo não é apagado.

De lá, o CSV entra no banco pela carga, na tabela cambio_diario, e a view dim_cambio leva o câmbio para o Power BI. O Power BI não chama a API: o câmbio fica no banco para que as consultas SQL e o painel usem a mesma fonte.

Resultado da busca feita em 24/11/2026: 182 dias úteis. PTAX de venda em 23/09/2026: R$ 5,1414 por dólar.


O preço oficial nos EUA

O preço de referência de cada modelo nos EUA está em MA2026-entrega-parcial/05-sql/csv/preco_eua.csv, com o link da fonte e a data da consulta (24/11/2026). Ele foi pesquisado no site do fabricante (anúncio de lançamento ou loja oficial):

- Apple MacBook Air 13 M4: US$ 999,00 (lançamento, 05/03/2025).
- Apple MacBook Pro 14 M5: US$ 1.599,00 (lançamento, 15/10/2025).
- ASUS Zenbook A14: US$ 1.099,99 (lançamento nos EUA, 31/01/2025).
- Acer Predator Helios Neo 16 AI: US$ 1.899,99 (lançamento na América do Norte, abril de 2025).
- Dell Pro 14: US$ 1.523,00 (preço "a partir de" na loja Dell dos EUA).
- Lenovo ThinkPad T14 Gen 6: US$ 1.300,00 (preço aproximado na loja Lenovo dos EUA, citado no review do Notebookcheck).

Limites: é o preço da configuração mais barata e não tem o imposto sobre vendas dos EUA. Os anúncios do Mercado Livre misturam configurações e já têm os impostos brasileiros. Por isso o "prêmio Brasil" mostra quanto se paga a mais aqui, mas não separa quanto disso é imposto.


Onde o câmbio é usado

- Consulta C7 do banco: preço médio de cada modelo em dólar.
- Consulta C8 do banco: prêmio Brasil, o quanto o preço médio no Mercado Livre fica acima do preço dos EUA convertido em reais.
- Página 3 do painel do Power BI: "Quanto o Brasil paga a mais?".
