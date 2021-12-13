select id as id_simulacion,
       concat(origen, lpad(simulacion, 3, '0')) as simulacion,
       1 as activo
  from simulacion
 where id = 37
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/simulaciones.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';

select *
  from sal_predio
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/predios.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';

select *
  from sal_linea
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/lineas.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';
