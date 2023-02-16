source sql/load/load_catastro.sql;
call insert_catastro('14');

source sql/load/load_parametros.sql;

call procesa_simulacion(
        '14',
        'A',
        'P',
        'simulacion avaluaciones',
        @simulacion,
        @id_simulacion);
