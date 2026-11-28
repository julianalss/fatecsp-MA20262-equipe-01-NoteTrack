-- =============================================================
-- notetrack_conferencia.sql -- o banco reproduz a Etapa 2 e a Etapa 3? (Etapa 5)
-- Regra de ouro: o banco não cria nem perde anúncio nem real.
-- K1: diferença 0 em todas as linhas | K2: nenhuma linha
-- K3: todas as ocorrências 0         | K4 e K5: iguais à aba Validacao/Conferencia da Etapa 3
-- =============================================================

-- K1) Batimento de linhas e de valores: staging (CSV) x tabelas finais
SELECT 'Linhas de anúncios' AS indicador,
       (SELECT COUNT(*) FROM stg_anuncios) AS staging,
       (SELECT COUNT(*) FROM anuncio)      AS banco,
       (SELECT COUNT(*) FROM anuncio) - (SELECT COUNT(*) FROM stg_anuncios) AS diferenca
UNION ALL
SELECT 'Anúncios distintos',
       (SELECT COUNT(DISTINCT TRIM(ID_Anuncio)) FROM stg_anuncios),
       (SELECT COUNT(DISTINCT id_anuncio) FROM anuncio),
       (SELECT COUNT(DISTINCT id_anuncio) FROM anuncio)
     - (SELECT COUNT(DISTINCT TRIM(ID_Anuncio)) FROM stg_anuncios)
UNION ALL
SELECT 'Soma dos preços (R$)',
       (SELECT ROUND(SUM(CAST(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(Preco_BRL),
               'R$', ''), ' ', ''), '.', ''), ',', '.') AS DECIMAL(10,2))), 2) FROM stg_anuncios),
       (SELECT ROUND(SUM(preco_brl), 2) FROM fato_anuncios),
       ROUND((SELECT SUM(preco_brl) FROM fato_anuncios)
           - (SELECT SUM(CAST(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(Preco_BRL),
               'R$', ''), ' ', ''), '.', ''), ',', '.') AS DECIMAL(10,2))) FROM stg_anuncios), 2)
UNION ALL
SELECT 'Modelos', (SELECT COUNT(*) FROM stg_modelo), (SELECT COUNT(*) FROM modelo),
       (SELECT COUNT(*) FROM modelo) - (SELECT COUNT(*) FROM stg_modelo)
UNION ALL
SELECT 'Processadores', (SELECT COUNT(*) FROM stg_cpu), (SELECT COUNT(*) FROM processador),
       (SELECT COUNT(*) FROM processador) - (SELECT COUNT(*) FROM stg_cpu)
UNION ALL
SELECT 'Memórias RAM', (SELECT COUNT(*) FROM stg_ram), (SELECT COUNT(*) FROM memoria_ram),
       (SELECT COUNT(*) FROM memoria_ram) - (SELECT COUNT(*) FROM stg_ram)
UNION ALL
SELECT 'Placas de vídeo', (SELECT COUNT(*) FROM stg_gpu), (SELECT COUNT(*) FROM placa_video),
       (SELECT COUNT(*) FROM placa_video) - (SELECT COUNT(*) FROM stg_gpu)
UNION ALL
SELECT 'Preços de referência EUA', (SELECT COUNT(*) FROM stg_preco_eua),
       (SELECT COUNT(*) FROM preco_referencia_eua),
       (SELECT COUNT(*) FROM preco_referencia_eua) - (SELECT COUNT(*) FROM stg_preco_eua)
UNION ALL
SELECT 'Cotações PTAX (dias úteis)', (SELECT COUNT(*) FROM stg_cambio),
       (SELECT COUNT(*) FROM cambio_diario),
       (SELECT COUNT(*) FROM cambio_diario) - (SELECT COUNT(*) FROM stg_cambio)
UNION ALL
SELECT 'Dias no calendário', 365, (SELECT COUNT(*) FROM calendario),
       (SELECT COUNT(*) FROM calendario) - 365
UNION ALL
SELECT 'Linhas da view fato_anuncios', (SELECT COUNT(*) FROM anuncio),
       (SELECT COUNT(*) FROM fato_anuncios),
       (SELECT COUNT(*) FROM fato_anuncios) - (SELECT COUNT(*) FROM anuncio);

-- K2) Integridade referencial: não deve devolver NENHUMA linha
PRAGMA foreign_key_check;

-- K3) Órfãs e inconsistências, uma a uma: todas devem ser 0
SELECT 'Anúncios sem modelo' AS teste, COUNT(*) AS ocorrencias
FROM anuncio a LEFT JOIN modelo m ON m.cod_modelo = a.cod_modelo
WHERE m.cod_modelo IS NULL
UNION ALL
SELECT 'Anúncios sem processador', COUNT(*)
FROM anuncio a LEFT JOIN processador p ON p.cpu = a.cpu
WHERE p.cpu IS NULL
UNION ALL
SELECT 'Anúncios sem RAM no cadastro', COUNT(*)
FROM anuncio a LEFT JOIN memoria_ram r ON r.ram = a.ram
WHERE r.ram IS NULL
UNION ALL
SELECT 'Anúncios sem GPU no cadastro', COUNT(*)
FROM anuncio a LEFT JOIN placa_video g ON g.gpu = a.gpu
WHERE g.gpu IS NULL
UNION ALL
SELECT 'Anúncios fora do calendário', COUNT(*)
FROM anuncio a LEFT JOIN calendario cal ON cal.data = a.data_coleta
WHERE cal.data IS NULL
UNION ALL
SELECT 'Anúncios sem cotação PTAX no dia', COUNT(*)
FROM anuncio a LEFT JOIN cambio_diario c ON c.data_ref = a.data_coleta
WHERE c.data_ref IS NULL
UNION ALL
SELECT 'Modelos sem preço de referência EUA', COUNT(*)
FROM modelo m LEFT JOIN preco_referencia_eua r ON r.cod_modelo = m.cod_modelo
WHERE r.cod_modelo IS NULL
UNION ALL
SELECT 'Modelos sem anúncio', COUNT(*)
FROM modelo m LEFT JOIN anuncio a ON a.cod_modelo = m.cod_modelo
WHERE a.cod_modelo IS NULL
UNION ALL
SELECT 'GPU_Tipo do CSV diferente do modelo (3FN)', COUNT(*)
FROM stg_anuncios s JOIN modelo m ON m.cod_modelo = TRIM(s.Cod_Modelo)
WHERE TRIM(s.GPU_Tipo) <> m.gpu_tipo
UNION ALL
SELECT 'RAM_GB do CSV diferente do cadastro (3FN)', COUNT(*)
FROM stg_anuncios s JOIN memoria_ram r ON r.ram = TRIM(s.RAM)
WHERE COALESCE(CAST(NULLIF(TRIM(s.RAM_GB), '') AS INT), -1) <> COALESCE(r.ram_gb, -1);

-- K4) Batimento com a Etapa 3 (aba Validacao): anúncios, soma e preço médio por modelo
SELECT m.modelo,
       COUNT(*)                     AS qtd_anuncios,
       ROUND(SUM(v.preco_brl), 2)   AS soma_precos,
       ROUND(AVG(v.preco_brl), 2)   AS preco_medio,
       MIN(v.preco_brl)             AS preco_minimo,
       MAX(v.preco_brl)             AS preco_maximo
FROM fato_anuncios v
JOIN dim_modelo m ON m.cod_modelo = v.cod_modelo
GROUP BY m.modelo
UNION ALL
SELECT 'TOTAL',
       COUNT(*), ROUND(SUM(preco_brl), 2), ROUND(AVG(preco_brl), 2),
       MIN(preco_brl), MAX(preco_brl)
FROM fato_anuncios;

-- K5) KPIs: devem ser iguais às medidas da Etapa 3
--     Etapa 3: 76 | 6 | 11.253,97 | 16.621,86 | 9,2% | 591,56
SELECT COUNT(DISTINCT v.id_anuncio)                                        AS qtd_anuncios,
       COUNT(DISTINCT v.cod_modelo)                                        AS qtd_modelos,
       ROUND(AVG(v.preco_brl), 2)                                          AS preco_medio_geral,
       ROUND(AVG(CASE WHEN v.gpu_tipo = 'Dedicada' THEN v.preco_brl END), 2)
                                                                           AS preco_medio_gpu_dedicada,
       ROUND(100.0 * SUM(CASE WHEN v.gpu_tipo = 'Dedicada' THEN 1 ELSE 0 END)
             / COUNT(*), 1)                                                AS pct_anuncios_gpu_dedicada,
       ROUND(1.0 * SUM(CASE WHEN v.ram_gb > 0 THEN v.preco_brl END) / SUM(v.ram_gb), 2)
                                                                           AS preco_por_gb_ram
FROM fato_anuncios v;
