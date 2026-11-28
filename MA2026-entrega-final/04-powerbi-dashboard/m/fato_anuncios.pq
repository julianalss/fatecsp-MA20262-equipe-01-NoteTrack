// fato_anuncios -- view fato_anuncios (= fAnuncios). Grão: um anúncio
// Lê o banco notetrack.db pela DSN do parâmetro pConexaoODBC. Nenhuma regra de limpeza aqui.
let
    Fonte = Odbc.Query(pConexaoODBC, "SELECT id_anuncio, cod_modelo, titulo, preco_brl, cpu, ram, ram_gb, gpu, gpu_tipo, armaz_gb, url, data_coleta, preco_usd, faixa_preco, arquivo_origem, linha_origem FROM fato_anuncios"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"id_anuncio", type text},
        {"cod_modelo", type text},
        {"titulo", type text},
        {"preco_brl", Currency.Type},
        {"cpu", type text},
        {"ram", type text},
        {"ram_gb", Int64.Type},
        {"gpu", type text},
        {"gpu_tipo", type text},
        {"armaz_gb", Int64.Type},
        {"url", type text},
        {"data_coleta", type date},
        {"preco_usd", Currency.Type},
        {"faixa_preco", type text},
        {"arquivo_origem", type text},
        {"linha_origem", Int64.Type}}, "en-US")
in
    Tipos
