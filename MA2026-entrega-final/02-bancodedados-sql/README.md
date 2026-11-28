Etapa 5 – Banco de dados (SQL)

Aqui os anúncios tratados na Etapa 2 foram para um banco de dados relacional, e as perguntas do projeto viraram consultas SQL. O banco também guarda o câmbio do dia da coleta, que vem da API do Banco Central (Etapa 6), e o preço oficial de cada modelo nos EUA. Com esses dois dados, dá para saber quanto o Brasil paga a mais pelo mesmo notebook.

A regra principal da etapa é que o banco não cria nem perde anúncio nem real. Os 76 anúncios e a soma de R$ 855.302,00 da Etapa 2 têm de aparecer iguais no banco. O script de conferência prova isso.


Arquivos

- notetrack_ddl.sql: cria as tabelas, as restrições, os índices e as tabelas de staging.
- notetrack_carga.sql: passa os dados das tabelas de staging para as tabelas finais. Não tem nenhum dado digitado.
- notetrack_views.sql: cria as views em estrela que o Power BI lê.
- notetrack_consultas.sql: as 8 consultas de análise (C1 a C8).
- notetrack_conferencia.sql: as conferências K1 a K5, que batem o banco com a Etapa 2 e a Etapa 3.
- notetrack_diagnostico.sql: consultas que mostram qual linha do CSV o banco vai recusar, se a carga der erro.
- montar_banco.py: monta o banco do zero e grava as evidências, tudo de uma vez.
- notetrack.db: o banco pronto, em SQLite.
- csv/: os arquivos que entram no banco.
- docs/: o modelo relacional (modelo_relacional.md) e o diagrama (diagrama_er.png).
- evidencias/: o resultado de cada consulta e de cada conferência, em CSV, o plano de execução (plano_c8.txt) e as capturas de tela do DB Browser: estrutura.png (aba Estrutura do Banco de Dados), plano_c8.png (EXPLAIN QUERY PLAN da C8) e k1_batimento.png (conferência K1).


De onde vêm os dados

Nada é digitado no banco. Tudo vem de CSV:

- fAnuncios.csv, dModelo.csv, dCPU.csv, dRAM.csv e dGPU.csv: as tabelas da Etapa 2, salvas como CSV (pasta dados_limpos da Etapa 2). São UTF-8, com ponto e vírgula, e o preço vem com vírgula decimal ("9932,0").
- cambio_ptax.csv: o câmbio PTAX de todos os dias úteis de 01/01 a 23/09/2026, gravado pelo script 03-api-web/coleta_ptax.py (Etapa 6).
- preco_eua.csv: o preço oficial de partida de cada modelo nos EUA, em dólar, com o link da fonte e a data da consulta.

Se um número do banco estiver errado, a correção é feita na etapa de origem (Etapa 1 ou 2), o CSV é exportado de novo e a carga é refeita.


As tabelas

- modelo, processador, memoria_ram e placa_video: os cadastros, iguais às dimensões da Etapa 3.
- calendario: um dia por linha, de 01/01 a 31/12/2026, com as mesmas colunas e feriados do calendário da Etapa 3.
- anuncio: um anúncio por linha. Liga-se a modelo, processador, memoria_ram, placa_video e calendario.
- preco_referencia_eua: o preço oficial de cada modelo nos EUA, o valor "esperado".
- cambio_diario: o câmbio PTAX de cada dia útil, o dado externo.

As restrições têm nome (pk_, fk_, uq_, ck_). Por exemplo, o banco recusa preço zero ou negativo (ck_anuncio_preco), anúncio sem modelo cadastrado (fk_anuncio_modelo) e a mesma URL duas vezes (uq_anuncio_url).

O tipo de GPU e os GB de RAM não ficam na tabela anuncio. Eles dependem do modelo e da RAM, e não do anúncio (3ª forma normal). Assim o banco não deixa um anúncio contradizer o cadastro. A view fato_anuncios junta tudo de volta para o Power BI.

Os detalhes estão em docs/modelo_relacional.md, e o diagrama em docs/diagrama_er.png.


Como montar o banco

Jeito rápido: com o Python instalado, rode python montar_banco.py dentro desta pasta. Ele apaga e recria tudo e grava as evidências.

Jeito manual, no DB Browser for SQLite (sqlitebrowser.org):

1. Arquivo → Novo Banco de Dados → notetrack.db, nesta pasta. Feche a janela de criar tabela.
2. Aba Executar SQL: abra e rode notetrack_ddl.sql. Clique em Escrever Alterações (Ctrl + S).
3. Arquivo → Importar → Tabela de arquivo CSV, uma vez para cada CSV de csv/. Use o nome da tabela de staging, marque "Nome das colunas na primeira linha", separador ponto e vírgula e codificação UTF-8. Quando o programa avisar que a tabela já existe, confirme para acrescentar os dados.
   - fAnuncios.csv → stg_anuncios
   - dModelo.csv → stg_modelo
   - dCPU.csv → stg_cpu
   - dRAM.csv → stg_ram
   - dGPU.csv → stg_gpu
   - preco_eua.csv → stg_preco_eua
   - cambio_ptax.csv → stg_cambio
4. Rode notetrack_diagnostico.sql. Todas as consultas devem voltar vazias.
5. Rode notetrack_carga.sql, depois notetrack_views.sql, e clique em Escrever Alterações.
6. Rode notetrack_conferencia.sql e notetrack_consultas.sql. Para rodar só uma consulta, selecione o trecho e aperte Ctrl + Enter (ou Shift + F5).

A carga pode ser rodada quantas vezes for preciso: ela esvazia as tabelas antes. Testamos rodar duas vezes seguidas, e os números não mudam.

SGBD usado: SQLite 3.54.1 (SELECT sqlite_version();). O DB Browser 3.13 usa a versão do SQLite que vem com ele, e os scripts funcionam igual.


Conferência

K1 compara as tabelas de staging (o CSV) com as tabelas finais. Todas as diferenças dão 0:

- Linhas de anúncios: 76 e 76.
- Anúncios distintos: 76 e 76.
- Soma dos preços: R$ 855.302,00 e R$ 855.302,00.
- Modelos 6, processadores 10, RAM 4, placas de vídeo 4, preços EUA 6, cotações PTAX 182, dias no calendário 365.

K2 (PRAGMA foreign_key_check) não devolve nenhuma linha. K3 procura anúncios sem cadastro, sem data, sem câmbio e contradições com o cadastro: tudo 0.

K4 e K5 batem com a Etapa 3:

| Indicador | Etapa 3 (Power Pivot) | Banco (SQL) | Diferença |
|---|---|---|---|
| Anúncios | 76 | 76 | 0 |
| Soma dos preços | R$ 855.302,00 | R$ 855.302,00 | 0 |
| Preço médio geral | R$ 11.253,97 | R$ 11.253,97 | 0 |
| Modelos | 6 | 6 | 0 |
| Preço médio GPU dedicada | R$ 16.621,86 | R$ 16.621,86 | 0 |
| % anúncios com GPU dedicada | 9,2% | 9,2% | 0 |
| Preço por GB de RAM | R$ 591,56 | R$ 591,56 | 0 |
| Preço médio por modelo (6 linhas) | aba Validacao | K4 | 0 em todas |

Os resultados estão em evidencias/k1_batimento.csv até k5_kpis.csv.


As consultas e o que elas mostram

1. Ranking dos modelos: o Predator Helios Neo 16 AI é o mais caro (R$ 16.621,86) e o Zenbook A14 o mais barato (R$ 8.725,58).
2. Por processador: o Core Ultra 9 lidera (R$ 18.339,00, com 4 anúncios), seguido do Apple M5 (R$ 16.385,78). O Snapdragon X é o mais barato (R$ 8.348,71).
3. Por RAM: 16 GB R$ 10.633,82 (44 anúncios), 24 GB R$ 17.962,33 (3) e 32 GB R$ 12.657,40 (10). Por GB, a RAM de 32 GB é a que sai mais barata: R$ 395,54 por GB.
4. Por placa de vídeo: entre as dedicadas, a RTX 5070 Ti fica em R$ 21.799,00 e a RTX 5070 em R$ 14.551,00.
5. Modelos acima da média geral (R$ 11.253,97): Predator, MacBook Pro 14 M5, ThinkPad T14 e MacBook Air 13. A consulta usa HAVING para filtrar os grupos, e não os anúncios.
6. Por marca: Acer 47,7% acima da média geral, Apple 20,0% acima, Lenovo 5,3% acima, Dell 16,1% abaixo e ASUS 22,5% abaixo.
7. Cruzamento com o câmbio: com a PTAX de 23/09/2026 (R$ 5,1414 por dólar), o preço médio vai de US$ 1.697,12 (Zenbook A14) a US$ 3.232,94 (Predator).
8. Comparação com o preço oficial nos EUA: todos os modelos custam mais aqui. O MacBook Air 13 M4 sai 124,1% mais caro que o preço de lançamento nos EUA convertido em reais. O Dell Pro 14 é o que menos muda (20,6%).

| Modelo | Preço EUA | Preço EUA em R$ | Preço médio no ML | Prêmio Brasil |
|---|---|---|---|---|
| Apple MacBook Air 13 M4 | US$ 999,00 | R$ 5.136,26 | R$ 11.511,46 | 124,1% |
| Apple MacBook Pro 14 M5 | US$ 1.599,00 | R$ 8.221,10 | R$ 16.385,78 | 99,3% |
| Lenovo ThinkPad T14 Gen 6 | US$ 1.300,00 | R$ 6.683,82 | R$ 11.850,00 | 77,3% |
| Acer Predator Helios Neo 16 AI | US$ 1.899,99 | R$ 9.768,61 | R$ 16.621,86 | 70,2% |
| ASUS Zenbook A14 | US$ 1.099,99 | R$ 5.655,49 | R$ 8.725,58 | 54,3% |
| Dell Pro 14 | US$ 1.523,00 | R$ 7.830,35 | R$ 9.446,80 | 20,6% |

Cuidados ao ler a consulta 8: o preço dos EUA é o da configuração de entrada e não inclui o imposto sobre vendas americano. Já os anúncios do Mercado Livre misturam configurações e incluem os impostos brasileiros. Então o prêmio mostra quanto se paga a mais no Brasil, mas não é só imposto. Para o Dell Pro 14 e o ThinkPad T14 não há preço oficial de lançamento publicado, e usamos o preço da loja oficial nos EUA (links em csv/preco_eua.csv).

O plano de execução da consulta 8 (evidencias/plano_c8.txt e plano_c8.png) mostra o SQLite usando as chaves primárias para achar o modelo, o câmbio e o preço dos EUA de cada anúncio (SEARCH ... USING INDEX), sem índice automático.


Decisões registradas

- Os cadastros de RAM e GPU viraram tabelas, como na Etapa 3, e o calendário foi para o banco.
- gpu_tipo e ram_gb saíram da tabela anuncio (3ª forma normal), e K3 confere que o CSV não contradiz o cadastro.
- cambio_diario fica sem FK para o calendário: a API só tem dias úteis. A conferência K3 garante que todo anúncio tem câmbio no dia da coleta.
- O preço oficial nos EUA entrou como CSV com fonte (preco_eua.csv), e não pela Etapa 1, porque é uma referência externa consultada em 24/11/2026, depois do fechamento das Etapas 1 a 3.
- A pasta da etapa segue os guias do professor (Etapa 5 e Power BI): MA2026-entrega-parcial/05-sql. Ela ficava antes em MA2026-entrega-final/02-bancodedados-sql, como no enunciado, e foi movida em 25/11/2026 sem mudar nenhum arquivo.


Pendências herdadas da Etapa 2

- 19 anúncios sem RAM e 61 sem GPU identificada no título ficam como "Não identificado".
- Alguns grupos têm poucos anúncios (Dell Pro 14 com 5, RAM de 24 GB com 3), então essas médias servem só de indicação.


Teste de linhagem

Para provar que o banco não tem dado digitado, uma mudança na Etapa 1 tem de chegar até ele. É o mesmo teste da Etapa 3:

1. Na Etapa 1, mude o mínimo de anúncios por modelo de 5 para 2. Atualize e salve a Etapa 2.
2. Exporte de novo fAnuncios, dModelo, dCPU, dRAM e dGPU para csv/ e rode python montar_banco.py.
3. O Dell Pro 14 Premium (2 anúncios) entra: K1 mostra 78 anúncios dos dois lados, soma de R$ 887.123,00 e diferença 0. K5 mostra preço médio de R$ 11.373,37, igual ao da Etapa 3 no mesmo teste.
4. K3 acusa 1 modelo sem preço de referência dos EUA. É o esperado: a conferência mostra na hora que o modelo novo não tem esse preço.
5. Volte o mínimo para 5 e refaça os passos 1 e 2. Tudo volta a 76 anúncios e R$ 11.253,97.

O resultado do teste está registrado em evidencias/linhagem.md.


SQLite x MySQL

Os comandos de tabelas, views e consultas são SQL padrão. No MySQL 8, mudam só estas linhas:

- Tire as linhas PRAGMA (no MySQL, a verificação de FK já vem ligada).
- No calendário, troque STRFTIME('%w', d) por DAYOFWEEK(d) - 1 e DATE(d, '+1 day') por DATE_ADD(d, INTERVAL 1 DAY), e troque o || por CONCAT().
- Para importar os CSVs, use LOAD DATA LOCAL INFILE (ou o assistente de importação do MySQL Workbench) nas mesmas tabelas stg_*.
