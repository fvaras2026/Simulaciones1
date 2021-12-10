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