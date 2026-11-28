// dim_gpu -- view dim_gpu (= dGPU)
// Lê o banco notetrack.db pela DSN do parâmetro pConexaoODBC. Nenhuma regra de limpeza aqui.
let
    Fonte = Odbc.Query(pConexaoODBC, "SELECT gpu, tipo_gpu FROM dim_gpu"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"gpu", type text},
        {"tipo_gpu", type text}}, "en-US")
in
    Tipos
