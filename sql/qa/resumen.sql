select *
  from v_resumen_terreno
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/out_terreno.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select *
  from v_resumen_construccion
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/out_construccion.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select *
  from v_resumen_predio
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/out_predio.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';
