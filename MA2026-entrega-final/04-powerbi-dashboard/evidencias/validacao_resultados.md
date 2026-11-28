# Resultado da validação (dax/validacao.dax)

Status: Concluído em 25/11/2026.

Como foi feito: o painel foi aberto no Power BI Desktop (versão 2.160, novembro de 2026), atualizado pelo ODBC (DSN notetrack, banco MA2026-entrega-parcial/05-sql/notetrack.db) e cada bloco de dax/validacao.dax foi executado no modelo carregado. A grade de cada consulta está em validacao\_dax/ (V-K4.csv até V-CONF.csv), com ponto decimal, no mesmo formato dos CSVs da Etapa 5.

|Consulta|Compara com|Esperado|Obtido no Power BI|Diferença|
|-|-|-|-|-|
|V-K4|k4\_por\_modelo.csv|6 modelos; total 76 / 855.302,00|6 modelos, mesmas quantidades, somas, médias, mínimos e máximos (76 anúncios, soma 855.302)|0|
|V-K5|k5\_kpis.csv|76 / 6 / 11.253,97 / 16.621,86 / 9,2 / 591,56|76 / 6 / 11.253,97 / 16.621,86 / 9,2 / 591,56|0|
|V-C1|c1\_ranking\_modelos.csv|Predator 16.621,86 ... Zenbook 8.725,58|mesma ordem e mesmos valores (Predator 16.621,86 ... Zenbook 8.725,58)|0|
|V-C2|c2\_processador.csv|Core Ultra 9 18.339,00 ... Snapdragon X 8.348,71|10 linhas iguais (Core Ultra 9 18.339,00 ... Snapdragon X 8.348,71)|0|
|V-C3|c3\_ram.csv|16 GB 10.633,82 / 664,61 ...|16 GB 10.633,82 / 664,61; 24 GB 17.962,33 / 748,43; 32 GB 12.657,40 / 395,54; Não identificado 10.892,26|0|
|V-C4|c4\_gpu.csv|RTX 5070 Ti 21.799,00 ...|RTX 5070 Ti 21.799,00; RTX 5070 14.551,00; Apple GPU 16.054,50; Não identificado 10.008,41|0|
|V-C5|c5\_acima\_media.csv|4 modelos|4 modelos (Predator, MacBook Pro 14 M5, ThinkPad T14, MacBook Air 13 M4)|0|
|V-C6|c6\_marca.csv|Acer 47,7 ... ASUS -22,5|Acer 47,7; Apple 20,0; Lenovo 5,3; Dell -16,1; ASUS -22,5|0|
|V-C7|c7\_preco\_usd.csv|Predator US$ 3.232,94 ... Zenbook US$ 1.697,12|PTAX 5,1414; Predator US$ 3.232,94 ... Zenbook US$ 1.697,12|0|
|V-C8|c8\_premio\_brasil.csv|MacBook Air 124,1 ... Dell Pro 14 20,6|MacBook Air 124,1; MacBook Pro 99,3; ThinkPad 77,3; Predator 70,2; Zenbook 54,3; Dell Pro 14 20,6|0|
|V-CONF|–|76 / 6 / 182 e todas as demais 0|76 / 6 / 182 e as outras 10 medidas Conf = 0|0|

Todas as diferenças são 0: o painel reproduz, linha a linha, as consultas SQL da Etapa 5.

Capturas das páginas (exportadas do Power BI): pagina1\_quanto\_custa\_cada\_modelo.png, pagina2\_como\_o\_hardware\_muda\_o\_preco.png, pagina3\_quanto\_o\_brasil\_paga\_a\_mais.png, pagina4\_detalhe\_do\_modelo.png e pagina\_oculta\_conferencia.png.

Data: 25/11/2026
Quem fez: Diego Sandri Guerreiro 
Quality Assurance:Tiago Muratori Dias 

