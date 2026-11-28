# Modelo do Power BI – NoteTrack_Dashboard

Fonte: views do banco ../../../MA2026-entrega-parcial/05-sql/notetrack.db, lidas por ODBC (DSN de usuário notetrack, parâmetro pConexaoODBC). Cada consulta usa Odbc.Query com as colunas listadas (nada de SELECT *) e converte os tipos com a localidade en-US, para o ponto decimal do SQLite não ser lido como separador de milhar. O código de cada consulta está em ../m/.

## Tabelas

| Tabela | Origem (view) | Igual a (Etapa 3) | Grão | Linhas | Colunas visíveis |
|---|---|---|---|---|---|
| fato_anuncios | fato_anuncios | fAnuncios | anúncio | 76 | id_anuncio, titulo, url, gpu_tipo, faixa_preco |
| fato_referencia_eua | fato_referencia_eua | (nova) | modelo | 6 | configuracao, tipo_fonte, fonte_url, data_consulta |
| dim_modelo | dim_modelo | dModelo | modelo | 6 | marca, modelo, cpu_ref, ram_ref, gpu_ref, gpu_tipo |
| dim_cpu | dim_cpu | dCPU | processador | 10 | cpu, fabricante |
| dim_ram | dim_ram | dRAM | RAM | 4 | ram, ram_gb |
| dim_gpu | dim_gpu | dGPU | placa de vídeo | 4 | gpu, tipo_gpu |
| dim_tempo | dim_tempo | dCalendario | dia de 2026 | 365 | hierarquia Calendário, data, nome_mes, ano_mes, nome_dia, fim_de_semana, feriado |
| dim_cambio | dim_cambio | (nova, Etapa 6) | dia útil | 182 | data_ref, fonte |
| _Medidas | – | – | – | 0 | só as 40 medidas |

Colunas de chave e colunas numéricas da fato (preco_brl, preco_usd, ram_gb, armaz_gb) ficam ocultas: os números do painel vêm sempre de medidas. Todas as colunas estão com "Não resumir".

Ordenação: dim_tempo[nome_mes] e [mes_abrev] por [mes]; dim_tempo[nome_dia] por [dia_semana]; dim_ram[ram] por [ordem_ram] (16 GB, 24 GB, 32 GB e "Não identificado" por último).

dim_tempo está marcada como tabela de datas (coluna data). A data/hora automática do Power BI está desligada.

## Relacionamentos

| Id | De (lado N) | Para (lado 1) | Etapa 3 | Observação |
|---|---|---|---|---|
| R1 | fato_anuncios[cod_modelo] | dim_modelo[cod_modelo] | ligação 1 | muitos para um, direção única |
| R2 | fato_anuncios[cpu] | dim_cpu[cpu] | ligação 2 | idem |
| R3 | fato_anuncios[ram] | dim_ram[ram] | ligação 3 | idem |
| R4 | fato_anuncios[gpu] | dim_gpu[gpu] | ligação 4 | idem |
| R5 | fato_anuncios[data_coleta] | dim_tempo[data] | ligação 5 | idem |
| R6 | fato_anuncios[data_coleta] | dim_cambio[data_ref] | nova | o câmbio do dia da coleta |
| R7 | fato_referencia_eua[cod_modelo] | dim_modelo[cod_modelo] | nova | o filtro de modelo chega ao preço dos EUA |

dim_cambio não se liga a dim_tempo, para não criar dois caminhos entre o calendário e os anúncios. As duas fatos não se ligam entre si: a medida [Preço EUA em R$] busca o preço de cada anúncio com LOOKUPVALUE pelo código do modelo.

## Correspondência de nomes: Etapa 3 → banco → Power BI

| Etapa 3 (Power Pivot) | Banco (tabela.coluna) | Power BI |
|---|---|---|
| fAnuncios[ID_Anuncio] | anuncio.id_anuncio | fato_anuncios[id_anuncio] |
| fAnuncios[Preco_BRL] | anuncio.preco_brl | fato_anuncios[preco_brl] |
| fAnuncios[CPU_Padrao] | anuncio.cpu | fato_anuncios[cpu] |
| fAnuncios[RAM] | anuncio.ram | fato_anuncios[ram] |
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

| Medida da Etapa 3 | Medida no Power BI |
|---|---|
| Soma Preços, Qtd Anúncios, Preço Médio, Preço Mínimo, Preço Máximo, Preço Médio Geral, Variação vs Média Geral %, Qtd Modelos | mesmos nomes, sobre fato_anuncios |
| RAM Total (GB), Preço por GB de RAM | mesmos nomes, com dim_ram |
| Preço Médio GPU Dedicada, % Anúncios GPU Dedicada | mesmos nomes |
| Conf ... | Conf ..., com as tabelas novas (câmbio, preço EUA) |

![Diagrama do modelo](diagrama_modelo.png)
