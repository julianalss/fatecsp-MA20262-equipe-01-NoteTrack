-- =============================================================
-- notetrack_ddl.sql -- estrutura do banco notetrack (Etapa 5)
-- Projeto NoteTrack -- Equipe 01 -- Microinformática Aplicada (ILP590)
-- Fatec São Paulo -- 2º semestre de 2026
-- SGBD de referência: SQLite 3 (DB Browser for SQLite).
-- Compatível com MySQL 8 (ver README, "SQLite x MySQL").
-- Ordem: primeiro as tabelas "pai" (sem FK), depois as "filhas".
-- =============================================================

PRAGMA foreign_keys = ON;   -- SQLite: liga a verificação de FK

-- Recriação limpa: apaga na ordem inversa das dependências
DROP TABLE IF EXISTS anuncio;
DROP TABLE IF EXISTS preco_referencia_eua;
DROP TABLE IF EXISTS cambio_diario;
DROP TABLE IF EXISTS modelo;
DROP TABLE IF EXISTS processador;
DROP TABLE IF EXISTS memoria_ram;
DROP TABLE IF EXISTS placa_video;
DROP TABLE IF EXISTS calendario;
DROP TABLE IF EXISTS stg_anuncios;
DROP TABLE IF EXISTS stg_modelo;
DROP TABLE IF EXISTS stg_cpu;
DROP TABLE IF EXISTS stg_ram;
DROP TABLE IF EXISTS stg_gpu;
DROP TABLE IF EXISTS stg_preco_eua;
DROP TABLE IF EXISTS stg_cambio;

-- -------------------------------------------------------------
-- 1) Dimensões / cadastros (vêm da Etapa 2: dModelo, dCPU, dRAM, dGPU)
-- -------------------------------------------------------------
CREATE TABLE modelo (
  cod_modelo  CHAR(3)       NOT NULL,
  marca       VARCHAR(20)   NOT NULL,
  nome        VARCHAR(60)   NOT NULL,
  cpu_ref     VARCHAR(120),
  ram_ref     VARCHAR(60),
  gpu_ref     VARCHAR(80),
  gpu_tipo    VARCHAR(10)   NOT NULL,   -- tipo de GPU do modelo (cadastro da Etapa 1)
  CONSTRAINT pk_modelo PRIMARY KEY (cod_modelo),
  CONSTRAINT uq_modelo_nome UNIQUE (nome),
  CONSTRAINT ck_modelo_marca
    CHECK (marca IN ('Acer', 'Apple', 'ASUS', 'Dell', 'Lenovo')),
  CONSTRAINT ck_modelo_gpu_tipo
    CHECK (gpu_tipo IN ('Integrada', 'Dedicada'))
);

CREATE TABLE processador (
  cpu         VARCHAR(40)   NOT NULL,
  fabricante  VARCHAR(20)   NOT NULL,
  CONSTRAINT pk_processador PRIMARY KEY (cpu),
  CONSTRAINT ck_processador_fabricante
    CHECK (fabricante IN ('AMD', 'Apple', 'Intel', 'Qualcomm', 'Não identificado'))
);

CREATE TABLE memoria_ram (
  ram         VARCHAR(20)   NOT NULL,   -- '16 GB' ou 'Não identificado'
  ram_gb      INT,                      -- NULL quando o título não diz a RAM
  CONSTRAINT pk_memoria_ram PRIMARY KEY (ram),
  CONSTRAINT ck_memoria_ram_gb CHECK (ram_gb IS NULL OR ram_gb BETWEEN 4 AND 128)
);

CREATE TABLE placa_video (
  gpu         VARCHAR(40)   NOT NULL,
  tipo_gpu    VARCHAR(20)   NOT NULL,
  CONSTRAINT pk_placa_video PRIMARY KEY (gpu),
  CONSTRAINT ck_placa_video_tipo
    CHECK (tipo_gpu IN ('Integrada', 'Dedicada', 'Não identificado'))
);

CREATE TABLE calendario (
  data          DATE        NOT NULL,
  ano           INT         NOT NULL,
  mes           INT         NOT NULL,
  nome_mes      VARCHAR(10) NOT NULL,
  mes_abrev     CHAR(3)     NOT NULL,
  ano_mes       CHAR(7)     NOT NULL,   -- '2026-09'
  mes_inicio    DATE        NOT NULL,
  trimestre     CHAR(2)     NOT NULL,
  dia_semana    INT         NOT NULL,   -- 1 = segunda ... 7 = domingo
  nome_dia      VARCHAR(15) NOT NULL,
  fim_de_semana CHAR(3)     NOT NULL,   -- 'Sim' / 'Não'
  feriado       CHAR(3)     NOT NULL,   -- 'Sim' / 'Não'
  CONSTRAINT pk_calendario PRIMARY KEY (data),
  CONSTRAINT ck_calendario_mes CHECK (mes BETWEEN 1 AND 12),
  CONSTRAINT ck_calendario_dia CHECK (dia_semana BETWEEN 1 AND 7)
);

-- -------------------------------------------------------------
-- 2) Fato: um anúncio por linha (sem itens: uma única tabela de fato basta)
--    gpu_tipo e ram_gb NÃO ficam aqui: dependem do modelo e da RAM, não
--    do anúncio (3ª forma normal). A view fato_anuncios remonta essas colunas.
-- -------------------------------------------------------------
CREATE TABLE anuncio (
  id_anuncio     VARCHAR(20)   NOT NULL,   -- código MLB do Mercado Livre
  cod_modelo     CHAR(3)       NOT NULL,
  titulo         VARCHAR(300)  NOT NULL,
  preco_brl      DECIMAL(10,2) NOT NULL,
  cpu            VARCHAR(40)   NOT NULL,
  ram            VARCHAR(20)   NOT NULL,
  gpu            VARCHAR(40)   NOT NULL,
  armaz_gb       INT,                      -- NULL quando o título não diz
  url            VARCHAR(300)  NOT NULL,
  data_coleta    DATE          NOT NULL,
  arquivo_origem VARCHAR(100)  NOT NULL,
  linha_origem   INT           NOT NULL,
  CONSTRAINT pk_anuncio PRIMARY KEY (id_anuncio),
  CONSTRAINT uq_anuncio_url UNIQUE (url),
  CONSTRAINT fk_anuncio_modelo FOREIGN KEY (cod_modelo)
    REFERENCES modelo (cod_modelo),
  CONSTRAINT fk_anuncio_processador FOREIGN KEY (cpu)
    REFERENCES processador (cpu),
  CONSTRAINT fk_anuncio_ram FOREIGN KEY (ram)
    REFERENCES memoria_ram (ram),
  CONSTRAINT fk_anuncio_gpu FOREIGN KEY (gpu)
    REFERENCES placa_video (gpu),
  CONSTRAINT fk_anuncio_calendario FOREIGN KEY (data_coleta)
    REFERENCES calendario (data),
  CONSTRAINT ck_anuncio_preco CHECK (preco_brl > 0),
  CONSTRAINT ck_anuncio_armaz CHECK (armaz_gb IS NULL OR armaz_gb > 0),
  CONSTRAINT ck_anuncio_id CHECK (id_anuncio LIKE 'MLB%')
);

-- -------------------------------------------------------------
-- 3) O "esperado": preço oficial de partida de cada modelo nos EUA (US$)
--    Cadastro de referência, com a fonte de cada valor.
-- -------------------------------------------------------------
CREATE TABLE preco_referencia_eua (
  cod_modelo     CHAR(3)        NOT NULL,
  preco_usd      DECIMAL(8,2)   NOT NULL,
  configuracao   VARCHAR(150)   NOT NULL,
  tipo_fonte     VARCHAR(40)    NOT NULL,
  fonte_url      VARCHAR(300)   NOT NULL,
  data_consulta  DATE           NOT NULL,
  CONSTRAINT pk_preco_referencia_eua PRIMARY KEY (cod_modelo),
  CONSTRAINT fk_preco_eua_modelo FOREIGN KEY (cod_modelo)
    REFERENCES modelo (cod_modelo),
  CONSTRAINT ck_preco_eua_valor CHECK (preco_usd > 0)
);

-- -------------------------------------------------------------
-- 4) Dados externos (Etapa 6): câmbio PTAX do Banco Central
--    Ligação com o anúncio por consulta (data_ref = data_coleta),
--    sem FK declarada, como a tabela de clima do Projeto Modelo.
-- -------------------------------------------------------------
CREATE TABLE cambio_diario (
  data_ref           DATE          NOT NULL,
  ptax_compra        DECIMAL(8,4)  NOT NULL,
  ptax_venda         DECIMAL(8,4)  NOT NULL,
  data_hora_cotacao  VARCHAR(19)   NOT NULL,
  fonte              VARCHAR(60)   NOT NULL,
  CONSTRAINT pk_cambio_diario PRIMARY KEY (data_ref),
  CONSTRAINT ck_cambio_valores
    CHECK (ptax_compra > 0 AND ptax_venda > 0 AND ptax_venda >= ptax_compra)
);

-- -------------------------------------------------------------
-- 5) Índices nas chaves estrangeiras (JOINs mais rápidos)
-- -------------------------------------------------------------
CREATE INDEX ix_anuncio_modelo ON anuncio (cod_modelo);
CREATE INDEX ix_anuncio_cpu    ON anuncio (cpu);
CREATE INDEX ix_anuncio_ram    ON anuncio (ram);
CREATE INDEX ix_anuncio_gpu    ON anuncio (gpu);
CREATE INDEX ix_anuncio_data   ON anuncio (data_coleta);
CREATE INDEX ix_calendario_mes ON calendario (ano_mes);

-- -------------------------------------------------------------
-- 6) Staging: recebem os CSVs exatamente como vieram (só TEXT)
--    Mesmos nomes e mesma ordem das colunas dos CSVs de csv/.
-- -------------------------------------------------------------
CREATE TABLE stg_anuncios (
  ID_Anuncio TEXT, Cod_Modelo TEXT, Titulo_Anuncio TEXT, Preco_BRL TEXT,
  CPU_Padrao TEXT, RAM TEXT, RAM_GB TEXT, Armaz_GB TEXT, GPU_Padrao TEXT,
  GPU_Tipo TEXT, URL_Produto TEXT, Data_Coleta TEXT,
  Arquivo_Origem TEXT, Linha_Origem TEXT
);
CREATE TABLE stg_modelo (
  Cod_Modelo TEXT, Marca TEXT, Modelo TEXT, CPU_Ref TEXT, RAM_Ref TEXT,
  GPU_Ref TEXT, GPU_Tipo TEXT
);
CREATE TABLE stg_cpu (
  CPU_Padrao TEXT, Fabricante TEXT
);
CREATE TABLE stg_ram (
  RAM TEXT, RAM_GB TEXT
);
CREATE TABLE stg_gpu (
  GPU_Padrao TEXT, Tipo_da_GPU TEXT
);
CREATE TABLE stg_preco_eua (
  Cod_Modelo TEXT, Modelo TEXT, Preco_USD TEXT, Configuracao TEXT,
  Tipo_Fonte TEXT, Fonte_URL TEXT, Data_Consulta TEXT
);
CREATE TABLE stg_cambio (
  Data_Ref TEXT, PTAX_Compra TEXT, PTAX_Venda TEXT, Data_Hora_Cotacao TEXT, Fonte TEXT
);
