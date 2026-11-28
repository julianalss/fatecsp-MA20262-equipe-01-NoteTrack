// fato_referencia_eua -- view fato_referencia_eua: preço oficial nos EUA (o "esperado"). Grão: um modelo
// Lê o banco notetrack.db pela DSN do parâmetro pConexaoODBC. Nenhuma regra de limpeza aqui.
let
    Fonte = Odbc.Query(pConexaoODBC, "SELECT cod_modelo, preco_usd, configuracao, tipo_fonte, fonte_url, data_consulta FROM fato_referencia_eua"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"cod_modelo", type text},
        {"preco_usd", Currency.Type},
        {"configuracao", type text},
        {"tipo_fonte", type text},
        {"fonte_url", type text},
        {"data_consulta", type date}}, "en-US")
in
    Tipos
