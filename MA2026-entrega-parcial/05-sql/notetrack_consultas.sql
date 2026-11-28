-- =============================================================
-- notetrack_consultas.sql -- consultas de análise (Etapa 5)
-- Pergunta central: "Como o preço médio dos notebooks lançados em 2025
-- no Mercado Livre varia de acordo com o modelo, o tipo de processador,
-- a quantidade de memória RAM e a GPU utilizada?"
-- Preço médio = AVG(preco_brl): a mesma regra da medida [Preço Médio]
-- da Etapa 3 (Soma Preços / Qtd Anúncios).
--
-- Tipos de consulta (Apêndice F do guia):
--   ranking ................................ C1
--   razão por segmento ..................... C2, C3, C4, C6
--   exceções (HAVING) ...................... C5
--   cruzamento com o fator externo (PTAX) .. C7
--   comparação com o esperado (preço EUA) .. C8
-- =============================================================

-- C1) Ranking dos modelos pelo preço médio (do mais caro para o mais barato)
SELECT m.marca,
       m.nome                         AS modelo,
       COUNT(*)                       AS anuncios,
       ROUND(AVG(a.preco_brl), 2)     AS preco_medio,
       MIN(a.preco_brl)               AS preco_minimo,
       MAX(a.preco_brl)               AS preco_maximo
FROM anuncio a
JOIN modelo m ON m.cod_modelo = a.cod_modelo
GROUP BY m.marca, m.nome
ORDER BY preco_medio DESC, m.nome;

-- C2) Preço médio por fabricante e processador
SELECT p.fabricante,
       p.cpu,
       COUNT(*)                       AS anuncios,
       ROUND(AVG(a.preco_brl), 2)     AS preco_medio
FROM anuncio a
JOIN processador p ON p.cpu = a.cpu
GROUP BY p.fabricante, p.cpu
ORDER BY preco_medio DESC, p.cpu;

-- C3) Preço médio e preço por GB por quantidade de memória RAM
--     ("Não identificado" fica por último e sem preço por GB)
SELECT r.ram,
       COUNT(*)                                           AS anuncios,
       ROUND(AVG(a.preco_brl), 2)                         AS preco_medio,
       ROUND(1.0 * SUM(a.preco_brl) / SUM(r.ram_gb), 2)   AS preco_por_gb
FROM anuncio a
JOIN memoria_ram r ON r.ram = a.ram
GROUP BY r.ram, r.ram_gb
ORDER BY r.ram_gb IS NULL, r.ram_gb;

-- C4) Preço médio por tipo de GPU (do modelo) e por GPU identificada no título
SELECT m.gpu_tipo,
       a.gpu,
       COUNT(*)                       AS anuncios,
       ROUND(AVG(a.preco_brl), 2)     AS preco_medio
FROM anuncio a
JOIN modelo m ON m.cod_modelo = a.cod_modelo
GROUP BY m.gpu_tipo, a.gpu
ORDER BY m.gpu_tipo, preco_medio DESC;

-- C5) Exceções: modelos com preço médio ACIMA da média geral (HAVING + subconsulta)
--     O HAVING filtra os grupos (modelos), e não os anúncios.
SELECT m.nome                                         AS modelo,
       COUNT(*)                                       AS anuncios,
       ROUND(AVG(a.preco_brl), 2)                     AS preco_medio,
       ROUND((SELECT AVG(preco_brl) FROM anuncio), 2) AS media_geral
FROM anuncio a
JOIN modelo m ON m.cod_modelo = a.cod_modelo
GROUP BY m.nome
HAVING AVG(a.preco_brl) > (SELECT AVG(preco_brl) FROM anuncio)
ORDER BY preco_medio DESC;

-- C6) Preço médio por marca e quanto cada marca fica acima (+) ou abaixo (-) da média geral
SELECT m.marca,
       COUNT(*)                                                         AS anuncios,
       ROUND(AVG(a.preco_brl), 2)                                       AS preco_medio,
       ROUND((AVG(a.preco_brl) / (SELECT AVG(preco_brl) FROM anuncio) - 1) * 100, 1)
                                                                        AS dif_media_geral_pct
FROM anuncio a
JOIN modelo m ON m.cod_modelo = a.cod_modelo
GROUP BY m.marca
ORDER BY preco_medio DESC;

-- C7) Cruzamento com o fator externo: preço médio em dólar de cada modelo,
--     convertido pela PTAX de venda do dia da coleta (API do Banco Central, Etapa 6)
SELECT m.nome                                         AS modelo,
       a.data_coleta,
       c.ptax_venda,
       COUNT(*)                                       AS anuncios,
       ROUND(AVG(a.preco_brl), 2)                     AS preco_medio_brl,
       ROUND(AVG(a.preco_brl / c.ptax_venda), 2)      AS preco_medio_usd
FROM anuncio a
JOIN modelo        m ON m.cod_modelo = a.cod_modelo
JOIN cambio_diario c ON c.data_ref   = a.data_coleta
GROUP BY m.nome, a.data_coleta, c.ptax_venda
ORDER BY preco_medio_usd DESC;

-- C8) Comparação com o esperado: quanto o Brasil paga a mais que o preço oficial
--     de partida nos EUA, já convertido em reais pela PTAX do dia da coleta.
--     premio_brasil_pct = preço médio no Mercado Livre / preço EUA em R$ - 1
SELECT m.nome                                                    AS modelo,
       COUNT(*)                                                  AS anuncios,
       r.preco_usd                                               AS preco_eua_usd,
       ROUND(AVG(r.preco_usd * c.ptax_venda), 2)                 AS preco_eua_brl,
       ROUND(AVG(a.preco_brl), 2)                                AS preco_medio_brl,
       ROUND((AVG(a.preco_brl) / AVG(r.preco_usd * c.ptax_venda) - 1) * 100, 1)
                                                                 AS premio_brasil_pct
FROM anuncio a
JOIN modelo               m ON m.cod_modelo = a.cod_modelo
JOIN preco_referencia_eua r ON r.cod_modelo = a.cod_modelo
JOIN cambio_diario        c ON c.data_ref   = a.data_coleta
GROUP BY m.nome, r.preco_usd
ORDER BY premio_brasil_pct DESC;
