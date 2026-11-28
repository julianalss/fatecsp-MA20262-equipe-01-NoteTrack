-- =============================================================
-- notetrack_diagnostico.sql -- diagnóstico das staging ANTES da carga (Etapa 5)
-- Use quando a carga der erro de PK, UNIQUE, FK ou CHECK: cada consulta
-- aponta a linha do CSV que o banco vai recusar. Todas devem devolver 0 linhas.
-- A correção é sempre feita na Etapa 1 ou 2, nunca aqui.
-- =============================================================

-- D1) Anúncio repetido (mesmo código MLB em duas linhas)
SELECT TRIM(ID_Anuncio) AS id_anuncio, COUNT(*) AS vezes
FROM stg_anuncios
GROUP BY TRIM(ID_Anuncio)
HAVING COUNT(*) > 1;

-- D2) URL repetida (a mesma página de produto em dois anúncios)
SELECT TRIM(URL_Produto) AS url, COUNT(*) AS vezes
FROM stg_anuncios
GROUP BY TRIM(URL_Produto)
HAVING COUNT(*) > 1;

-- D3) Códigos das vendas que não existem nos cadastros
SELECT 'modelo' AS tipo, TRIM(s.Cod_Modelo) AS codigo
FROM stg_anuncios s LEFT JOIN stg_modelo m ON TRIM(m.Cod_Modelo) = TRIM(s.Cod_Modelo)
WHERE m.Cod_Modelo IS NULL
UNION
SELECT 'processador', TRIM(s.CPU_Padrao)
FROM stg_anuncios s LEFT JOIN stg_cpu c ON TRIM(c.CPU_Padrao) = TRIM(s.CPU_Padrao)
WHERE c.CPU_Padrao IS NULL
UNION
SELECT 'ram', TRIM(s.RAM)
FROM stg_anuncios s LEFT JOIN stg_ram r ON TRIM(r.RAM) = TRIM(s.RAM)
WHERE r.RAM IS NULL
UNION
SELECT 'gpu', TRIM(s.GPU_Padrao)
FROM stg_anuncios s LEFT JOIN stg_gpu g ON TRIM(g.GPU_Padrao) = TRIM(s.GPU_Padrao)
WHERE g.GPU_Padrao IS NULL;

-- D4) Datas de coleta que não viram um dia do calendário (rodar depois da carga do calendário)
SELECT TRIM(ID_Anuncio) AS id_anuncio, Data_Coleta
FROM stg_anuncios
WHERE TRIM(Data_Coleta) NOT IN (SELECT data FROM calendario);

-- D5) Preço vazio, zero ou negativo (o CHECK ck_anuncio_preco recusaria)
SELECT TRIM(ID_Anuncio) AS id_anuncio, Preco_BRL
FROM stg_anuncios
WHERE CAST(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(Preco_BRL),
      'R$', ''), ' ', ''), '.', ''), ',', '.') AS DECIMAL(10,2)) <= 0;

-- D6) Data de coleta sem cotação PTAX (fim de semana, feriado ou API não rodada)
SELECT DISTINCT TRIM(s.Data_Coleta) AS data_coleta
FROM stg_anuncios s LEFT JOIN stg_cambio c ON TRIM(c.Data_Ref) = TRIM(s.Data_Coleta)
WHERE c.Data_Ref IS NULL;
