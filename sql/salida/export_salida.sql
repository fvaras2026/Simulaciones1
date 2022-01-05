select id as id_simulacion,
       concat(origen, lpad(simulacion, 3, '0')) as simulacion,
       1 as activo
  from simulacion
 where id = 37
  into outfile '/export/simulaciones.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';

select *
  from sal_predio
  into outfile 'export/predios.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';

select *
  from sal_linea
  into outfile '/export/lineas.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';
