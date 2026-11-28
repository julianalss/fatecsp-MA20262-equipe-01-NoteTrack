// dim_cambio -- view dim_cambio: PTAX do Banco Central (Etapa 6)
// Lê o banco notetrack.db pela DSN do parâmetro pConexaoODBC. Nenhuma regra de limpeza aqui.
let
    Fonte = Odbc.Query(pConexaoODBC, "SELECT data_ref, ptax_compra, ptax_venda, fonte FROM dim_cambio"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"data_ref", type date},
        {"ptax_compra", type number},
        {"ptax_venda", type number},
        {"fonte", type text}}, "en-US")
in
    Tipos
