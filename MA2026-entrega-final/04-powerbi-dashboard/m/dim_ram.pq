// dim_ram -- view dim_ram (= dRAM)
// Lê o banco notetrack.db pela DSN do parâmetro pConexaoODBC. Nenhuma regra de limpeza aqui.
let
    Fonte = Odbc.Query(pConexaoODBC, "SELECT ram, ram_gb, ordem_ram FROM dim_ram"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"ram", type text},
        {"ram_gb", Int64.Type},
        {"ordem_ram", Int64.Type}}, "en-US")
in
    Tipos
