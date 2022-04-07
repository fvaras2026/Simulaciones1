select id as id_simulacion,
       concat(origen, lpad(simulacion, 3, '0')) as simulacion,
       1 as activo
  from simulacion
 where id >= 40
  into outfile 'export/simulaciones.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';

source sql/salida/crea_salida_contribuciones.sql;
source sql/salida/crea_salida_lineas.sql;
source sql/salida/crea_salida_predios.sql;
