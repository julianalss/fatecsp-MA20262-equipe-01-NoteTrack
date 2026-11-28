// dim_cpu -- view dim_cpu (= dCPU)
// Lê o banco notetrack.db pela DSN do parâmetro pConexaoODBC. Nenhuma regra de limpeza aqui.
let
    Fonte = Odbc.Query(pConexaoODBC, "SELECT cpu, fabricante FROM dim_cpu"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"cpu", type text},
        {"fabricante", type text}}, "en-US")
in
    Tipos
