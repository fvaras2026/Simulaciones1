select *
  from v_resumen_terreno
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/analisis/rsm_terreno.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select *
  from v_resumen_construccion
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/analisis/rsm_construccion.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select *
  from v_resumen_predio
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/analisis/rsm_predio.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select *
  from v_resumen_contrib
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/analisis/rsm_contribucion.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select *
  from v_resumen_contrib_factores_iguales
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/analisis/rsm_contribucion_factores_iguales.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select a.rol,
       a.cuota1,
       a.cuota2,
       i.cuota2 cuota2_inf
  from sim_contribuciones2 a
  join sim_contribuciones2 i
        on i.id_simulacion = 34
       and i.rol = a.rol
 where a.id_simulacion = 37
   and a.cuota1 > 0
   and i.cuota1 = 0
 order by a.cuota1 desc,
       a.rol
 limit 100
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/analisis/contribuciones.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';
 