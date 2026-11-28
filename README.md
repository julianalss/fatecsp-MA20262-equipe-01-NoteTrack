NoteTrack

Projeto da equipe 01 de Microinformática Aplicada (Fatec SP, 2º semestre de 2026, Prof. Veríssimo). Tema: Varejo e E-commerce.


O que a gente quer descobrir

Quanto custa, em média, um notebook lançado em 2025 no Mercado Livre, e quanto esse preço muda conforme o modelo, o processador, a memória RAM e a placa de vídeo.

Para isso coletamos 367 anúncios do Mercado Livre em 23/09/2026, usando a GeckoAPI, uma API que faz a busca no site e devolve os anúncios prontos. Buscamos 12 modelos lançados em 2025, de Dell, Lenovo, ASUS, Acer e Apple.

A coleta veio bem bagunçada. A busca devolveu muito modelo antigo, anúncio repetido e recondicionado, e as colunas de processador, RAM e placa de vídeo vieram vazias. Boa parte do trabalho foi limpar isso.


Quais anúncios entram na conta

Só entra o anúncio que:

- é do modelo que a gente pesquisou;
- é de um modelo lançado em 2025 (o MacBook Pro com M5 Pro ou M5 Max, que é de 2026, fica fora);
- é novo (recondicionado e caixa aberta ficam fora);
- não está repetido;
- tem um preço razoável, no máximo 40% acima ou abaixo da média daquele modelo.

Além disso, só analisamos modelos com pelo menos 5 anúncios, para a média não depender de um ou dois preços. No fim sobraram 76 anúncios de 6 modelos.


O que descobrimos

O preço médio geral é de R$ 11.253,97. Por modelo, do mais caro para o mais barato:

- Acer Predator Helios Neo 16 AI: R$ 16.621,86 (7 anúncios)
- Apple MacBook Pro 14 M5: R$ 16.385,78 (9 anúncios)
- Lenovo ThinkPad T14 Gen 6: R$ 11.850,00 (9 anúncios)
- Apple MacBook Air 13 M4: R$ 11.511,46 (13 anúncios)
- Dell Pro 14: R$ 9.446,80 (5 anúncios)
- ASUS Zenbook A14: R$ 8.725,58 (33 anúncios)

O modelo é o que mais pesa: o Predator custa quase o dobro do Zenbook.

Notebook com placa de vídeo dedicada sai cerca de 55% mais caro (R$ 16.621,86 contra R$ 10.709,41). Mas só o Predator tem placa dedicada, então parte dessa diferença é do próprio modelo.

Os notebooks com processador Apple ou Intel ficam bem acima dos que usam Snapdragon, que é o processador do Zenbook.

Com 32 GB de RAM a média é maior que com 16 GB. Com 24 GB a média é a mais alta, mas são só 3 anúncios.

Todos os modelos custam bem mais aqui do que o preço oficial nos EUA. Convertendo o preço dos EUA pelo dólar do dia da coleta (PTAX de R$ 5,1414, da API do Banco Central), o preço médio no Mercado Livre fica 72,8% acima. O MacBook Air 13 M4 é o que mais muda (124,1% acima) e o Dell Pro 14 o que menos muda (20,6%). Naquele dia o dólar estava perto da média do ano, então a diferença não vem de um câmbio fora do normal.


Como o trabalho está dividido

Cada etapa usa o resultado da anterior, e cada pasta tem um README explicando o que foi feito nela.

Entrega parcial (pasta MA2026-entrega-parcial):

- 01-excel: Etapa 1. Organiza a coleta com fórmulas e anota cada problema encontrado.
- 02-powerquery: Etapa 2. Faz a mesma limpeza de forma automática.
- 03-powerpivot: Etapa 3. Liga as tabelas e cria os cálculos, como o preço médio.
- 04-documentacao: relatório e slides da primeira apresentação.
- 05-sql: Etapa 5. Banco de dados com cadastros, calendário, câmbio e preço dos EUA, 8 consultas de análise e o script de conferência com as Etapas 2 e 3. Fica na entrega parcial, como pedem os guias da Etapa 5 e do Power BI.

Entrega final (pasta MA2026-entrega-final):

- 01-vba: Etapa 4. Um botão que gera um resumo de preços em PDF.
- 03-api-web: Etapa 6. O script da coleta dos anúncios pela GeckoAPI e o script que busca o câmbio PTAX na API do Banco Central.
- 04-powerbi-dashboard: Etapa 7. O painel final, que lê o banco da Etapa 5 (05-sql), os slides da apresentação final e o relatório final.

Todas as etapas chegam aos mesmos números. Usamos isso para conferir se estava tudo certo: o banco tem um script de conferência (K1 a K5) e o painel tem uma página oculta de conferência e consultas DAX que reproduzem as consultas SQL.

A entrega final seguiu os guias da Etapa 5 (banco de dados) e da Etapa 7 (Power BI) do professor, enviados em novembro de 2026.

Também testamos duas coisas. Primeiro, se a mesma coleta enviada duas vezes entra em dobro: não entra, as cópias saem como repetidas. Segundo, se uma mudança na Etapa 1 chega sozinha até o Power Pivot: chega. Os detalhes estão nos READMEs das Etapas 2 e 3.


Onde fica a coleta original

O arquivo Notebooks 2025.csv fica fora do repositório, na pasta NoteTrack/dados_brutos/anuncios, ao lado dele.

Os arquivos do Excel guardam o caminho dessa pasta e dos arquivos das etapas anteriores em parâmetros (pPastaAnuncios, pArquivoEtapa1 e pArquivoEtapa2). Em outro computador, é só ajustar esses caminhos e atualizar.

O Power BI lê o banco notetrack.db por ODBC, por uma fonte de dados chamada notetrack. Em outro computador, é preciso instalar o driver SQLite ODBC e criar essa fonte apontando para o notetrack.db (passo a passo no README da Etapa 7).


Prazos

- Entrega parcial (Etapas 1 a 3): 07/11/2026
- Entrega final (banco de dados e Power BI): 27/11/2026


Equipe e quem fez o quê

Cada integrante ficou com a parte do trabalho ligada ao papel que assumiu na proposta técnica.

- Juliana Lucia dos Santos Silva (líder), RA 20482523074. Papel: Engenharia de Dados / Excel. Fez a Etapa 1: organizou a coleta com fórmulas, montou os cadastros e anotou os 881 problemas na auditoria.
- Larissa Ayumi Taira (líder), RA 20482523041. Papel: Modelagem Power Query / DAX. Fez a Etapa 2 (consultas que limpam a coleta) e a Etapa 3 (modelo de dados e medidas DAX).
- Gustavo Santos Silva, RA 20482523063. Papel: Programador API. Fez a coleta dos 367 anúncios pela GeckoAPI, com o script em Python (Etapa 6).
- Jorge Lucas Alves da Silva, RA 20482523068. Papel: Automação VBA e APIs. Fez a Etapa 4 (botão que gera o resumo de preços em PDF) e as macros que montam as Etapas 2 e 3.
- Diego Sandri Guerreiro, RA 20482523056. Papel: Banco de Dados SQL / Power BI. Fez a Etapa 5 (banco de dados e consultas SQL) e a Etapa 7 (painel no Power BI).
- Pedro Mitsuo Yamauchi, RA 20482523072. Papel: Gerente do Projeto. Cuidou do cronograma, da organização do repositório, dos READMEs, do relatório e dos slides.
- Tiago Muratori Dias, RA 20482523043. Papel: Qualidade (QA). Conferiu os números entre as etapas e fez o teste de reenvio da coleta e o teste de linhagem.
