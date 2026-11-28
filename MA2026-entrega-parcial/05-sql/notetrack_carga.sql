-- =============================================================
-- notetrack_carga.sql -- carga dos dados tratados (Etapa 5)
-- Pré-requisito: notetrack_ddl.sql executado e as 7 tabelas de
-- staging importadas dos CSVs da pasta csv/ (README, passo 2):
--   stg_anuncios  <- csv/fAnuncios.csv   (Etapa 2)
--   stg_modelo    <- csv/dModelo.csv     (Etapa 2)
--   stg_cpu       <- csv/dCPU.csv        (Etapa 2)
--   stg_ram       <- csv/dRAM.csv        (Etapa 2)
--   stg_gpu       <- csv/dGPU.csv        (Etapa 2)
--   stg_preco_eua <- csv/preco_eua.csv   (cadastro de referência)
--   stg_cambio    <- csv/cambio_ptax.csv (Etapa 6, API PTAX)
-- Nenhum dado é digitado aqui: tudo vem das staging (INSERT ... SELECT).
-- O script pode ser reexecutado: ele esvazia as tabelas antes.
-- =============================================================

PRAGMA foreign_keys = ON;

-- 0) Limpeza para reexecução (ordem inversa das FKs)
DELETE FROM anuncio;
DELETE FROM preco_referencia_eua;
DELETE FROM cambio_diario;
DELETE FROM modelo;
DELETE FROM processador;
DELETE FROM memoria_ram;
DELETE FROM placa_video;
DELETE FROM calendario;

-- 1) calendario: um dia por linha, de 01/01 a 31/12/2026
--    (mesmas regras de dCalendario da Etapa 3)
INSERT INTO calendario
  (data, ano, mes, nome_mes, mes_abrev, ano_mes, mes_inicio, trimestre,
   dia_semana, nome_dia, fim_de_semana, feriado)
WITH RECURSIVE dias(d) AS (
  SELECT DATE('2026-01-01')
  UNION ALL
  SELECT DATE(d, '+1 day') FROM dias WHERE d < '2026-12-31'
),
meses(d, nome_mes) AS (
  SELECT d,
         CASE CAST(SUBSTR(d, 6, 2) AS INT)
           WHEN 1 THEN 'Janeiro'  WHEN 2 THEN 'Fevereiro' WHEN 3 THEN 'Março'
           WHEN 4 THEN 'Abril'    WHEN 5 THEN 'Maio'      WHEN 6 THEN 'Junho'
           WHEN 7 THEN 'Julho'    WHEN 8 THEN 'Agosto'    WHEN 9 THEN 'Setembro'
           WHEN 10 THEN 'Outubro' WHEN 11 THEN 'Novembro' ELSE 'Dezembro' END
  FROM dias
)
SELECT
  d,
  CAST(SUBSTR(d, 1, 4) AS INT),
  CAST(SUBSTR(d, 6, 2) AS INT),
  nome_mes,
  SUBSTR(nome_mes, 1, 3),
  SUBSTR(d, 1, 7),
  SUBSTR(d, 1, 7) || '-01',
  'T' || ((CAST(SUBSTR(d, 6, 2) AS INT) + 2) / 3),
  (CAST(STRFTIME('%w', d) AS INT) + 6) % 7 + 1,
  CASE CAST(STRFTIME('%w', d) AS INT)
    WHEN 0 THEN 'domingo'      WHEN 1 THEN 'segunda-feira'
    WHEN 2 THEN 'terça-feira'  WHEN 3 THEN 'quarta-feira'
    WHEN 4 THEN 'quinta-feira' WHEN 5 THEN 'sexta-feira'
    ELSE 'sábado' END,
  CASE WHEN STRFTIME('%w', d) IN ('0', '6') THEN 'Sim' ELSE 'Não' END,
  -- feriados nacionais de 2026 (os mesmos de lst_Feriados da Etapa 3)
  CASE WHEN d IN ('2026-01-01', '2026-04-03', '2026-04-21', '2026-05-01',
                  '2026-09-07', '2026-10-12', '2026-11-02', '2026-11-15',
                  '2026-11-20', '2026-12-25')
       THEN 'Sim' ELSE 'Não' END
FROM meses;

-- 2) modelo
INSERT INTO modelo (cod_modelo, marca, nome, cpu_ref, ram_ref, gpu_ref, gpu_tipo)
SELECT TRIM(Cod_Modelo),
       TRIM(Marca),
       TRIM(Modelo),
       NULLIF(TRIM(CPU_Ref), ''),
       NULLIF(TRIM(RAM_Ref), ''),
       NULLIF(TRIM(GPU_Ref), ''),
       TRIM(GPU_Tipo)
FROM stg_modelo;

-- 3) processador
INSERT INTO processador (cpu, fabricante)
SELECT TRIM(CPU_Padrao), TRIM(Fabricante)
FROM stg_cpu;

-- 4) memoria_ram  (RAM_GB vazio vira NULL: "Não identificado")
INSERT INTO memoria_ram (ram, ram_gb)
SELECT TRIM(RAM),
       CAST(NULLIF(TRIM(RAM_GB), '') AS INT)
FROM stg_ram;

-- 5) placa_video
INSERT INTO placa_video (gpu, tipo_gpu)
SELECT TRIM(GPU_Padrao), TRIM(Tipo_da_GPU)
FROM stg_gpu;

-- 6) anuncio  (preço vem com vírgula decimal: "9932,0" ou "R$ 9.932,00")
--    gpu_tipo e ram_gb ficam de fora: vêm de modelo e de memoria_ram (3FN).
--    A conferência K3 prova que o GPU_Tipo do CSV é o mesmo do modelo.
INSERT INTO anuncio (id_anuncio, cod_modelo, titulo, preco_brl, cpu, ram, gpu,
                     armaz_gb, url, data_coleta, arquivo_origem, linha_origem)
SELECT TRIM(ID_Anuncio),
       TRIM(Cod_Modelo),
       TRIM(Titulo_Anuncio),
       CAST(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(Preco_BRL),
            'R$', ''), ' ', ''), '.', ''), ',', '.') AS DECIMAL(10,2)),
       TRIM(CPU_Padrao),
       TRIM(RAM),
       TRIM(GPU_Padrao),
       CAST(NULLIF(TRIM(Armaz_GB), '') AS INT),
       TRIM(URL_Produto),
       TRIM(Data_Coleta),             -- já vem como aaaa-mm-dd
       TRIM(Arquivo_Origem),
       CAST(TRIM(Linha_Origem) AS INT)
FROM stg_anuncios;

-- 7) preco_referencia_eua  (US$ com vírgula decimal: "1599,00")
INSERT INTO preco_referencia_eua (cod_modelo, preco_usd, configuracao,
                                  tipo_fonte, fonte_url, data_consulta)
SELECT TRIM(Cod_Modelo),
       CAST(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(Preco_USD),
            'US$', ''), ' ', ''), '.', ''), ',', '.') AS DECIMAL(8,2)),
       TRIM(Configuracao),
       TRIM(Tipo_Fonte),
       TRIM(Fonte_URL),
       TRIM(Data_Consulta)
FROM stg_preco_eua;

-- 8) cambio_diario  (PTAX com vírgula decimal e 4 casas: "5,1414")
INSERT INTO cambio_diario (data_ref, ptax_compra, ptax_venda, data_hora_cotacao, fonte)
SELECT TRIM(Data_Ref),
       CAST(REPLACE(TRIM(PTAX_Compra), ',', '.') AS DECIMAL(8,4)),
       CAST(REPLACE(TRIM(PTAX_Venda),  ',', '.') AS DECIMAL(8,4)),
       TRIM(Data_Hora_Cotacao),
       TRIM(Fonte)
FROM stg_cambio;
