# Teste de linhagem: uma mudança na Etapa 1 chega ao banco e ao painel

Status: A FAZER na sessão do Windows (precisa do Excel para atualizar as Etapas 1 e 2).

É o mesmo teste feito na Etapa 3 em 01/11/2026: na Tab_Parametros da Etapa 1, o mínimo de anúncios por modelo passa de 5 para 2, só como teste. O Dell Pro 14 Premium, que tem 2 anúncios, deve entrar sozinho em todas as etapas, sem nada digitado.

| Passo | Onde | Esperado | Obtido |
|---|---|---|---|
| 1 | Etapa 2, Conf_Reconciliacao | 78 aceitas + 289 rejeitadas = 367 lidas, diferença 0 | |
| 2 | Exportar fAnuncios, dModelo, dCPU, dRAM e dGPU para csv/ e rodar python montar_banco.py | sem erro | |
| 3 | Banco, K1 | 78 / 78 anúncios, soma R$ 887.123,00, 7 modelos, diferença 0 | |
| 4 | Banco, K5 | preço médio geral R$ 11.373,37 | |
| 5 | Banco, K3 | "Modelos sem preço de referência EUA" = 1 (o Dell Pro 14 Premium não tem preço dos EUA cadastrado) | |
| 6 | Power BI, depois de Atualizar | cartão: 78 anúncios, 7 modelos, R$ 11.373,37; Dell Pro 14 Premium R$ 15.910,50; Conf Modelos sem Preço EUA = 1 | |
| 7 | Desfazer (mínimo de volta para 5), exportar os CSVs, montar o banco e atualizar o Power BI | 76 anúncios, 6 modelos, R$ 11.253,97 e todas as Conf em 0 | |

O passo 5 não é erro: mostra que a conferência pega na hora um modelo novo sem o preço de referência. Na página 3 do painel, o Dell Pro 14 Premium aparece sem prêmio Brasil.

Data do teste:
Quem fez:
