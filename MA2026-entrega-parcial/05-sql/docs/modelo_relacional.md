# Modelo relacional – notetrack.db (SQLite)

Origem: MA2026-entrega-parcial/02-powerquery/NoteTrack_02_PowerQuery.xlsx, exportada em csv/ (fAnuncios, dModelo, dCPU, dRAM, dGPU). Mais dois CSVs da entrega final: preco_eua.csv (cadastro de referência, com a fonte de cada preço) e cambio_ptax.csv (gerado pela API PTAX na Etapa 6, script 03-api-web/coleta_ptax.py). Nenhum dado é digitado no banco.

Scripts, na ordem: notetrack_ddl.sql -> (importar os 7 CSVs nas tabelas stg_*) -> notetrack_diagnostico.sql -> notetrack_carga.sql -> notetrack_views.sql -> notetrack_consultas.sql -> notetrack_conferencia.sql. O montar_banco.py faz tudo isso de uma vez.


## Tabelas

| Tabela | Papel | Grão (1 linha =) | PK | FKs | Linhas |
|---|---|---|---|---|---|
| modelo | dimensão | um modelo analisado | cod_modelo | – | 6 |
| processador | dimensão | um processador | cpu | – | 10 |
| memoria_ram | dimensão | uma quantidade de RAM | ram | – | 4 |
| placa_video | dimensão | uma placa de vídeo | gpu | – | 4 |
| calendario | dimensão de tempo | um dia de 01/01 a 31/12/2026 | data | – | 365 |
| anuncio | fato | um anúncio válido | id_anuncio | cod_modelo, cpu, ram, gpu, data_coleta | 76 |
| preco_referencia_eua | fato do "esperado" | um modelo | cod_modelo | cod_modelo | 6 |
| cambio_diario | dado externo (Etapa 6) | um dia útil | data_ref | – (ligação por consulta) | 182 |

Mais 7 tabelas de staging (stg_anuncios, stg_modelo, stg_cpu, stg_ram, stg_gpu, stg_preco_eua, stg_cambio), só com colunas TEXT, que recebem os CSVs exatamente como vieram.

Índices: ix_anuncio_modelo, ix_anuncio_cpu, ix_anuncio_ram, ix_anuncio_gpu, ix_anuncio_data e ix_calendario_mes.


## Restrições

Todas têm nome: pk_ (chave primária), fk_ (chave estrangeira), uq_ (valor único) e ck_ (regra de validade).

- ck_anuncio_preco: preço maior que zero.
- ck_anuncio_id: o código do anúncio começa com MLB.
- ck_anuncio_armaz: armazenamento vazio ou maior que zero.
- uq_anuncio_url: a mesma página de produto não entra duas vezes.
- ck_modelo_marca e ck_processador_fabricante: só as marcas e os fabricantes do recorte.
- ck_modelo_gpu_tipo e ck_placa_video_tipo: Integrada, Dedicada (e Não identificado, na placa).
- ck_memoria_ram_gb: RAM vazia ("Não identificado") ou entre 4 e 128 GB.
- ck_preco_eua_valor e ck_cambio_valores: valores maiores que zero, e PTAX de venda maior ou igual à de compra.


## Por que estas tabelas, e não só as três da versão anterior

- A versão de 01/11 tinha modelo, processador e anuncio. Agora o banco tem as mesmas dimensões da estrela da Etapa 3 (dModelo, dCPU, dRAM, dGPU e dCalendario), e o calendário passa a existir também no banco, ligado ao anúncio pela data da coleta.
- gpu_tipo e ram_gb saíram da tabela anuncio. O tipo de GPU depende do modelo, e os GB dependem da RAM, não do anúncio. Repetir essas colunas em cada anúncio deixaria o banco aceitar contradições, como um Predator com GPU "Integrada". É a 3ª forma normal. A conferência K3 prova que o GPU_Tipo e o RAM_GB do CSV são iguais aos do cadastro, e a view fato_anuncios devolve as duas colunas ao Power BI.
- preco_referencia_eua faz o papel da meta do Projeto Modelo: é o valor "esperado", aqui o preço oficial de partida de cada modelo nos EUA, em dólar.
- cambio_diario faz o papel do clima do Projeto Modelo: é o dado externo, vindo de uma API (PTAX do Banco Central), que se cruza com a fato pela data. Fica sem FK declarada, porque a API só tem dias úteis e o calendário tem todos os dias.


## Views para o Power BI (Etapa 7)

| View | Igual a (Etapa 3) | Grão | Observação |
|---|---|---|---|
| dim_modelo | dModelo | modelo | nome vira modelo |
| dim_cpu | dCPU | processador | |
| dim_ram | dRAM | RAM | ordem_ram para ordenar 16 GB antes de 32 GB, "Não identificado" por último |
| dim_gpu | dGPU | placa de vídeo | |
| dim_tempo | dCalendario | dia | |
| dim_cambio | (nova) | dia útil | PTAX de compra e venda |
| fato_anuncios | fAnuncios | anúncio | traz de volta ram_gb e gpu_tipo; acrescenta preco_usd e faixa_preco |
| fato_referencia_eua | (nova) | modelo | preço EUA em US$ e fonte |


## Correspondência Etapa 3 -> banco -> Power BI

| Etapa 3 (Power Pivot) | Tabela do banco | View / tabela no Power BI |
|---|---|---|
| fAnuncios[ID_Anuncio] | anuncio.id_anuncio | fato_anuncios[id_anuncio] |
| fAnuncios[Preco_BRL] | anuncio.preco_brl | fato_anuncios[preco_brl] |
| fAnuncios[CPU_Padrao] | anuncio.cpu | fato_anuncios[cpu] |
| fAnuncios[RAM] / [RAM_GB] | anuncio.ram / memoria_ram.ram_gb | fato_anuncios[ram] / [ram_gb] |
| fAnuncios[GPU_Padrao] | anuncio.gpu | fato_anuncios[gpu] |
| fAnuncios[GPU_Tipo] | modelo.gpu_tipo | fato_anuncios[gpu_tipo] |
| fAnuncios[Data_Coleta] | anuncio.data_coleta | fato_anuncios[data_coleta] |
| dModelo[Modelo] | modelo.nome | dim_modelo[modelo] |
| dCPU[Fabricante] | processador.fabricante | dim_cpu[fabricante] |
| dRAM[RAM_GB] | memoria_ram.ram_gb | dim_ram[ram_gb] |
| dGPU[Tipo_da_GPU] | placa_video.tipo_gpu | dim_gpu[tipo_gpu] |
| dCalendario[Data] | calendario.data | dim_tempo[data] |
| – | preco_referencia_eua.preco_usd | fato_referencia_eua[preco_usd] |
| – | cambio_diario.ptax_venda | dim_cambio[ptax_venda] |

![Diagrama entidade-relacionamento](diagrama_er.png)
