Etapa 4 – VBA

Arquivos: NoteTrack_04_VBA.xlsm e o código da macro em ResumoPrecos.bas.

Sem a macro, para ter um resumo de preços a gente precisaria montar tabelas dinâmicas à mão a cada coleta. Com ela, um botão faz isso sozinho.


O que o botão faz

Na aba Painel tem o botão Gerar resumo de preços. Ao clicar:

1. Ele pergunta se deve atualizar os dados antes, o que é útil quando chega uma coleta nova.
2. Lê os anúncios direto do modelo de dados da Etapa 3. A macro não copia nem redigita dados.
3. Cria uma aba nova chamada Resumo_ com a data do dia. Se já existir uma com esse nome, ela é refeita.
4. Escreve quantos anúncios e modelos foram analisados e o preço médio geral.
5. Lista o preço médio de cada modelo, do mais caro para o mais barato, com quantidade, mínimo, máximo e quanto cada um fica acima ou abaixo da média.
6. Pinta de vermelho os modelos acima da média e de verde os que ficam abaixo, e destaca o mais caro e o mais barato.
7. Mostra o preço médio por processador e por tipo de placa de vídeo.
8. Se você quiser, salva o resumo em PDF na pasta relatorios/.

O resumo gerado em 24/10/2026 está em relatorios/Resumo_24-10-2026.pdf.


Como montar

O .xlsm é uma cópia do arquivo da Etapa 3 salva com macros. Para refazer, salve a Etapa 3 como .xlsm, importe ResumoPrecos.bas (Alt + F11 → Arquivo → Importar arquivo) e rode CriarBotaoPainel uma vez para criar o botão.

Se o Excel bloquear as macros ao abrir, clique em Habilitar Conteúdo.


Resultado com a coleta atual

O preço médio geral é de R$ 11.253,97, com 76 anúncios. Por modelo:

- Acer Predator Helios Neo 16 AI: R$ 16.621,86 (7 anúncios), em vermelho.
- Apple MacBook Pro 14 M5: R$ 16.385,78 (9 anúncios), em vermelho.
- Lenovo ThinkPad T14 Gen 6: R$ 11.850,00 (9 anúncios), em vermelho.
- Apple MacBook Air 13 M4: R$ 11.511,46 (13 anúncios), em vermelho.
- Dell Pro 14: R$ 9.446,80 (5 anúncios), em verde.
- ASUS Zenbook A14: R$ 8.725,58 (33 anúncios), em verde.


Para explicar na apresentação

A macro busca os dados com uma consulta DAX ao modelo da Etapa 3 e traz tudo de uma vez para a memória, em vez de ler célula por célula.

Para agrupar por modelo, processador e placa de vídeo, ela usa um Dictionary, que faz o papel de um GROUP BY. Para cada grupo, guarda quantidade, soma, mínimo e máximo.

Para recriar a aba sem o Excel pedir confirmação, ela desliga os avisos (DisplayAlerts = False) antes de apagar a aba antiga.

Na demonstração ao vivo: clique no botão, mostre a aba criada, apague a aba e rode de novo para mostrar que é automático.
