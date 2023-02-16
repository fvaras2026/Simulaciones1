source sql/load/load_catastro.sql;
source sql/load/load_simulacion.sql;

call insert_catastro('14');
call insert_simulacion_informatica(98, 'P');

-- leer de archivo de entrada!
-- por ahora, a mano:
/*
update simulacion
   set tasa_menor = 0.893,
       tasa_mayor = 1.042,
       avaluo_exento_hab_indicado  =  47360490,
       avaluo_cambio_tasa_indicado = 169144585
 where simulacion = 98;
*/

-- source sql/salida/export_salida.sql;
