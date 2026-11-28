// tst_Conexao -- diagnóstico da conexão (não carregar no modelo)
let
    Fonte = Odbc.Query(pConexaoODBC, "SELECT sqlite_version() AS versao, (SELECT COUNT(*) FROM dim_modelo) AS dim_modelo, (SELECT COUNT(*) FROM dim_cpu) AS dim_cpu, (SELECT COUNT(*) FROM dim_ram) AS dim_ram, (SELECT COUNT(*) FROM dim_gpu) AS dim_gpu, (SELECT COUNT(*) FROM dim_tempo) AS dim_tempo, (SELECT COUNT(*) FROM dim_cambio) AS dim_cambio, (SELECT COUNT(*) FROM fato_anuncios) AS fato_anuncios, (SELECT COUNT(*) FROM fato_referencia_eua) AS fato_referencia_eua")
in
    Fonte
