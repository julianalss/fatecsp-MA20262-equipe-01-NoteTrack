-- =============================================================
-- notetrack_views.sql -- camada analítica em estrela (Etapa 5)
-- Estas VIEWS são o que o Power BI importa na Etapa 7.
-- Elas reproduzem, em SQL, o modelo estrela da Etapa 3:
--   dim_modelo (= dModelo)  dim_cpu (= dCPU)  dim_ram (= dRAM)
--   dim_gpu (= dGPU)        dim_tempo (= dCalendario)
--   fato_anuncios (= fAnuncios)
-- e acrescentam as duas tabelas novas da entrega final:
--   fato_referencia_eua (o "esperado": preço oficial nos EUA, grão modelo)
--   dim_cambio          (dado externo: PTAX do dia, grão data)
-- =============================================================

DROP VIEW IF EXISTS fato_referencia_eua;
DROP VIEW IF EXISTS fato_anuncios;
DROP VIEW IF EXISTS dim_cambio;
DROP VIEW IF EXISTS dim_tempo;
DROP VIEW IF EXISTS dim_gpu;
DROP VIEW IF EXISTS dim_ram;
DROP VIEW IF EXISTS dim_cpu;
DROP VIEW IF EXISTS dim_modelo;

CREATE VIEW dim_modelo AS
SELECT cod_modelo, marca, nome AS modelo, cpu_ref, ram_ref, gpu_ref, gpu_tipo
FROM modelo;

CREATE VIEW dim_cpu AS
SELECT cpu, fabricante
FROM processador;

CREATE VIEW dim_ram AS
SELECT ram,
       ram_gb,
       COALESCE(ram_gb, 999) AS ordem_ram   -- "Não identificado" por último
FROM memoria_ram;

CREATE VIEW dim_gpu AS
SELECT gpu, tipo_gpu
FROM placa_video;

CREATE VIEW dim_tempo AS
SELECT data, ano, mes, nome_mes, mes_abrev, ano_mes, mes_inicio, trimestre,
       dia_semana, nome_dia, fim_de_semana, feriado
FROM calendario;

CREATE VIEW dim_cambio AS
SELECT data_ref, ptax_compra, ptax_venda, fonte
FROM cambio_diario;

-- Grão: um anúncio (igual a fAnuncios). gpu_tipo e ram_gb voltam pelos JOINs.
CREATE VIEW fato_anuncios AS
SELECT a.id_anuncio,
       a.cod_modelo,
       a.titulo,
       a.preco_brl,
       a.cpu,
       a.ram,
       r.ram_gb,
       a.gpu,
       m.gpu_tipo,
       a.armaz_gb,
       a.url,
       a.data_coleta,
       ROUND(a.preco_brl / c.ptax_venda, 2)          AS preco_usd,
       CASE WHEN a.preco_brl <  8000 THEN '1 - Até R$ 8 mil'
            WHEN a.preco_brl < 12000 THEN '2 - R$ 8 a 12 mil'
            WHEN a.preco_brl < 16000 THEN '3 - R$ 12 a 16 mil'
            ELSE '4 - Acima de R$ 16 mil' END        AS faixa_preco,
       a.arquivo_origem,
       a.linha_origem
FROM anuncio a
JOIN modelo        m ON m.cod_modelo = a.cod_modelo
JOIN memoria_ram   r ON r.ram        = a.ram
LEFT JOIN cambio_diario c ON c.data_ref = a.data_coleta;

-- Grão: um modelo (o preço "esperado", com a fonte de cada valor)
CREATE VIEW fato_referencia_eua AS
SELECT cod_modelo, preco_usd, configuracao, tipo_fonte, fonte_url, data_consulta
FROM preco_referencia_eua;
