// dim_modelo -- view dim_modelo da Etapa 5 (= dModelo da Etapa 3)
// Lê o banco notetrack.db pela DSN do parâmetro pConexaoODBC. Nenhuma regra de limpeza aqui.
let
    Fonte = Odbc.Query(pConexaoODBC, "SELECT cod_modelo, marca, modelo, cpu_ref, ram_ref, gpu_ref, gpu_tipo FROM dim_modelo"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"cod_modelo", type text},
        {"marca", type text},
        {"modelo", type text},
        {"cpu_ref", type text},
        {"ram_ref", type text},
        {"gpu_ref", type text},
        {"gpu_tipo", type text}}, "en-US")
in
    Tipos
