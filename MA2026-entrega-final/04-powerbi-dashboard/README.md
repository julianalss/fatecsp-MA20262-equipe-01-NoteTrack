Etapa 7 – Painel no Power BI

O painel junta tudo o que foi feito nas etapas anteriores e responde à pergunta do projeto em três páginas: quanto custa cada modelo, como processador, RAM e placa de vídeo mudam o preço, e quanto o Brasil paga a mais pelo mesmo notebook em relação aos EUA.

Nada é digitado no Power BI. Ele lê o banco da Etapa 5 (notetrack.db), e cada número do painel é conferido contra as consultas SQL e as medidas da Etapa 3.


Arquivos

- NoteTrack_Dashboard.pbix: o painel.
- NoteTrack_Dashboard.pdf: as páginas do painel exportadas em PDF (as três páginas e o Detalhe do Modelo; as páginas ocultas não entram na exportação).
- NoteTrack_Dashboard.pbip, NoteTrack_Dashboard.Report/ e NoteTrack_Dashboard.SemanticModel/: o mesmo painel em formato de projeto do Power BI (texto). O modelo fica em TMDL e as páginas em JSON, e dá para ver no repositório o que mudou de uma versão para outra. Abrir o .pbip no Power BI Desktop é o mesmo que abrir o .pbix.
- dax/medidas_finais.dax: todas as medidas, com a explicação de cada uma.
- dax/validacao.dax: as consultas DAX que conferem o painel contra as consultas SQL.
- m/: o código M de cada consulta do Power Query.
- tema/tema_notetrack.json: as cores e fontes do painel.
- docs/: o modelo do painel (modelo_powerbi.md) e o diagrama (diagrama_modelo.png).
- evidencias/: capturas das páginas (pagina1 a pagina4 e a página oculta de conferência), o resultado da validação (validacao_resultados.md) e a grade de cada consulta DAX (validacao_dax/).
- NoteTrack_Slides_Final.pdf: os slides da apresentação final.
- NoteTrack_Relatorio_Final.pdf: o relatório final.


De onde vêm os dados

O painel lê as views do banco notetrack.db (pasta MA2026-entrega-parcial/05-sql) por ODBC, a forma padrão do Windows para um programa ler um banco de dados.

- Banco: ../../MA2026-entrega-parcial/05-sql/notetrack.db (SQLite).
- Driver: SQLite3 ODBC Driver, 64 bits (ch-werner.de/sqliteodbc).
- Fonte de dados: DSN de usuário chamada notetrack, apontando para o notetrack.db. O único lugar do arquivo que diz onde estão os dados é o parâmetro pConexaoODBC, com o valor dsn=notetrack.
- Tabelas importadas: as views dim_modelo, dim_cpu, dim_ram, dim_gpu, dim_tempo, dim_cambio, fato_anuncios e fato_referencia_eua.
- Modo: Importar.

A versão de 01/11 lia o arquivo Excel da Etapa 2. Agora a fonte é o banco, como pede o guia da etapa. Assim o painel e as consultas SQL usam exatamente os mesmos dados.


Como abrir em outro computador

1. Instale o SQLite3 ODBC Driver de 64 bits (sqliteodbc_w64.exe).
2. Abra "Fontes de Dados ODBC (64 bits)" → DSN de Usuário → Adicionar → SQLite3 ODBC Driver. Data Source Name: notetrack. Database Name: o caminho do notetrack.db no seu computador. Marque No Creat, se existir. OK.
3. Abra o .pbix (ou o .pbip) e clique em Página Inicial → Atualizar. Se o Power BI perguntar sobre "consulta de banco de dados nativa", clique em Executar. Se pedir credenciais do ODBC, escolha Padrão ou Personalizado, sem usuário e senha.

Feche o DB Browser antes de atualizar o painel. Com alterações pendentes no DB Browser, o arquivo fica bloqueado ("database is locked").


O modelo

São oito tabelas, mais a tabela _Medidas:

- fato_anuncios: um anúncio por linha (76).
- fato_referencia_eua: o preço oficial de cada modelo nos EUA (6), o valor "esperado".
- dim_modelo (6), dim_cpu (10), dim_ram (4), dim_gpu (4): os cadastros.
- dim_tempo (365): o calendário, marcado como tabela de datas, com a hierarquia Calendário (ano, trimestre, mês, dia).
- dim_cambio (182): o câmbio PTAX de cada dia útil, vindo da API do Banco Central (Etapa 6).

Ligações (todas de muitos para um, com o filtro indo da dimensão para a fato):

- R1: fato_anuncios[cod_modelo] → dim_modelo[cod_modelo]
- R2: fato_anuncios[cpu] → dim_cpu[cpu]
- R3: fato_anuncios[ram] → dim_ram[ram]
- R4: fato_anuncios[gpu] → dim_gpu[gpu]
- R5: fato_anuncios[data_coleta] → dim_tempo[data]
- R6: fato_anuncios[data_coleta] → dim_cambio[data_ref]
- R7: fato_referencia_eua[cod_modelo] → dim_modelo[cod_modelo]

As duas fatos não se ligam diretamente. Elas se encontram por dim_modelo, e a medida do preço dos EUA busca o preço de cada anúncio pelo código do modelo.

A data/hora automática está desligada, para o Power BI não criar calendários escondidos, e o arquivo não aceita medidas implícitas: todo número do painel vem de uma medida com nome e fórmula.

Detalhes em docs/modelo_powerbi.md e no diagrama docs/diagrama_modelo.png.


As medidas

São 40 medidas, em cinco pastas da tabela _Medidas. As fórmulas estão em dax/medidas_finais.dax.

| Pasta | Medidas | Formato |
|---|---|---|
| 01 Preço | Soma Preços, Qtd Anúncios, Preço Médio, Preço Mínimo, Preço Máximo, Preço Médio Geral, Variação vs Média Geral %, Qtd Modelos, Ranking Modelo, Cor Variação | R$ com 2 casas; quantidades inteiras; % com 1 casa |
| 02 Hardware | RAM Total (GB), Preço por GB de RAM, Preço Médio GPU Dedicada, Preço Médio GPU Integrada, Diferença GPU Dedicada %, % Anúncios GPU Dedicada | R$ com 2 casas; % com 1 casa |
| 03 Câmbio e EUA | PTAX Coleta, PTAX Média, Preço Médio US$, Preço EUA (US$), Preço EUA em R$, Prêmio Brasil %, Prêmio Brasil (R$), Cor Prêmio | PTAX com 4 casas; US$ e R$ com 2 casas; % com 1 casa |
| 04 Rótulos | Título Modelo, Data da Coleta, Aviso Amostra | texto |
| 99 Conferência | 13 medidas Conf | inteiro; diferença em US$ |

As medidas da Etapa 3 foram recriadas com os nomes do banco (fAnuncios virou fato_anuncios, dModelo virou dim_modelo, e assim por diante). As novas são as de câmbio e preço dos EUA. Por exemplo:

- Preço Médio US$: a média de cada preço dividido pela PTAX do dia da coleta.
- Preço EUA em R$: o preço oficial nos EUA de cada anúncio (pelo modelo) vezes a PTAX do dia.
- Prêmio Brasil %: quanto o preço médio daqui fica acima do preço dos EUA em reais.


As páginas

Página 1 – Quanto custa cada modelo?

- Cartão com preço médio (R$ 11.253,97), anúncios (76), modelos (6), mais barato (R$ 5.861,00) e mais caro (R$ 22.499,00).
- Barras com o preço médio por modelo, vermelhas acima da média geral e verdes abaixo, com a linha tracejada da média geral.
- Tabela com quantidade, mínimo, médio, máximo e variação contra a média, com fundo do verde ao vermelho.
- Colunas com o preço médio por marca e com a quantidade de anúncios por faixa de preço.
- Filtros de marca e de modelo.

Página 2 – Como o hardware muda o preço?

- Barras com o preço médio por processador, com a linha da média geral.
- Colunas com o preço médio por RAM (ordenada por GB) e por tipo de placa de vídeo.
- Matriz com fabricante e processador nas linhas e RAM nas colunas. Dá para descer de fabricante para processador (drill-down).
- Cartão com preço por GB de RAM (R$ 591,56), preço médio com GPU dedicada (R$ 16.621,86), quanto a GPU dedicada encarece (55,2%) e a parte dos anúncios com GPU dedicada (9,2%).
- Filtros de marca e de fabricante.

Página 3 – Quanto o Brasil paga a mais?

- Cartão com a PTAX do dia da coleta (R$ 5,1414), o preço médio em dólar (US$ 2.188,89), o preço dos EUA em reais (R$ 6.514,19) e o prêmio Brasil (72,8%).
- Barras com o prêmio Brasil de cada modelo, do maior (MacBook Air 13 M4, 124,1%) ao menor (Dell Pro 14, 20,6%).
- Colunas comparando, para cada modelo, o preço médio aqui e o preço dos EUA em reais.
- Linha com a PTAX de cada dia de 2026 até a coleta. No dia da coleta o dólar estava perto da média do ano (R$ 5,1467), entre a mínima de R$ 4,8973 e a máxima de R$ 5,4372. Ou seja, o prêmio não vem de um dólar fora do normal naquele dia.
- Tabela com o preço dos EUA de cada modelo e o link da fonte.

Páginas de apoio:

- Detalhe do Modelo: página de detalhamento (drill-through). Botão direito em qualquer modelo → Detalhamento → Detalhe do Modelo. Mostra os números daquele modelo, os processadores, a RAM, as faixas de preço e a lista dos anúncios com link. Tem botão para voltar.
- Dica Modelo (oculta): ao passar o mouse sobre um modelo, aparece um cartão com preço médio, anúncios, variação contra a média e prêmio Brasil.
- Conferência (oculta): as 13 medidas de conferência e a tabela por modelo, que deve ser igual à K4 do banco.

Padrões seguidos em todas as páginas: o mesmo tema (tema_notetrack.json), título de cada visual em forma de pergunta, no máximo seis visuais de dados por página, filtro de marca sincronizado nas três páginas, navegador de páginas e botão "Limpar filtros" (no Power BI Desktop, Ctrl + clique).


Interações

- Página 1: clicar em uma barra de modelo filtra a tabela, as marcas e as faixas de preço.
- Página 2: clicar em um processador filtra a RAM, a placa de vídeo e a matriz.
- Página 3: clicar em um modelo filtra a comparação e a tabela de fontes. A linha do câmbio não muda, porque o câmbio é do dia e não do modelo.


Conferência

Os números do painel foram comparados com o banco (Etapa 5) e com a Etapa 3. A consulta de cada linha está em dax/validacao.dax, e o resultado em evidencias/validacao_resultados.md.

| Indicador | Etapa 3 (Power Pivot) | Etapa 5 (SQL) | Power BI | Diferença |
|---|---|---|---|---|
| Anúncios | 76 | K5 76 | 76 | 0 |
| Soma dos preços | R$ 855.302,00 | K4 855302.0 | R$ 855.302,00 | 0 |
| Preço médio geral | R$ 11.253,97 | K5 11253.97 | R$ 11.253,97 | 0 |
| Preço médio por modelo (6) | aba Validacao | K4 / C1 | V-K4 / V-C1 | 0 |
| Preço médio GPU dedicada | R$ 16.621,86 | K5 16621.86 | R$ 16.621,86 | 0 |
| % anúncios com GPU dedicada | 9,2% | K5 9.2 | 9,2% | 0 |
| Preço por GB de RAM | R$ 591,56 | K5 591.56 | R$ 591,56 | 0 |
| Preço médio em US$ por modelo | – | C7 | V-C7 | 0 |
| Prêmio Brasil por modelo | – | C8 | V-C8 | 0 |

A coluna Power BI foi preenchida rodando o validacao.dax no painel atualizado, em 25/11/2026: as 11 consultas deram diferença 0 (evidencias/validacao_resultados.md e evidencias/validacao_dax/).


Decisões registradas

- A fonte do painel passou a ser o banco, por ODBC. Se o driver não puder ser instalado, a alternativa do guia é ler o Excel da Etapa 2. Não foi preciso usá-la.
- O câmbio fica no banco, e não é buscado pelo Power BI direto na API: assim as consultas SQL (C7 e C8) e o painel usam a mesma fonte.
- O preço dos EUA é o da configuração de entrada, sem imposto sobre vendas. O painel mostra esse aviso na página 3.
- Ranking Modelo usa DENSE: empates ficam na mesma posição.
- O relationships.tmdl não tem comentários (///) antes das relações: no TMDL eles viram a propriedade description, que relações não aceitam, e o Power BI recusava abrir o projeto. A lista R1 a R7 fica neste README e em docs/modelo_powerbi.md.


Teste de linhagem

O teste da Etapa 3 (mínimo de anúncios de 5 para 2 na Etapa 1) passa por todas as etapas até o painel: o Dell Pro 14 Premium aparece no cartão (78 anúncios, 7 modelos, R$ 11.373,37) só com Atualizar. O roteiro e o resultado estão em ../../MA2026-entrega-parcial/05-sql/evidencias/linhagem.md.


O que mostrar na apresentação

1. Página 1: clicar na barra do Predator. A tabela e os gráficos passam a mostrar só ele.
2. Botão direito no Predator → Detalhamento → Detalhe do Modelo, e mostrar os anúncios.
3. Página 2: descer na matriz de fabricante para processador.
4. Página 3: mostrar que o MacBook Air custa 124,1% a mais que nos EUA, e que no dia da coleta o dólar estava na média do ano.
5. Lembrar que alguns grupos têm poucos anúncios (Dell Pro 14 com 5, RAM de 24 GB com 3).
