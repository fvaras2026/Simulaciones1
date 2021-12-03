-- diferencias
select l.rol,
       l.rol_actual,
       l.num_linea,
       l.factor_depreciacion_1,
       l.factor_depreciacion_2
  from sim_linea_comp l
 where l.factor_depreciacion_1 != l.factor_depreciacion_2
   and l.tipo_construccion = 1
 order by abs(l.factor_depreciacion_1 - l.factor_depreciacion_2) desc
 limit 100;

-- diferencias
select -- eac.ano,
       lin_a.rol,
       lin_a.num_linea,
       lin_a.ano_construccion,
       lin_a.cod_clase,
       cl.depreciacion,
       cl.max_depreciacion,
       lin_a.factor_depreciacion depreciacion_a,
       lin_i.factor_depreciacion depreciacion_i
  from sim_linea lin_a
  join sim_linea lin_i
        on lin_i.id_simulacion = 34
       and lin_i.rol = lin_a.rol
       and lin_i.tipo_construccion = 1
       and lin_i.num_linea = lin_a.num_linea 
       and lin_i.factor_depreciacion != lin_a.factor_depreciacion
  join simulacion s
        on s.id = lin_a.id_simulacion
  join eac
        on eac.eac = s.eac
  join clase cl
        on cl.id_simulacion = lin_a.id_simulacion
       and cl.cod_clase = lin_a.cod_clase
 where lin_a.id_simulacion = 37
   and lin_a.tipo_construccion = 1
   and lin_a.ano_construccion > 0
   and lin_a.factor_depreciacion != lin_i.factor_depreciacion
 order by lin_a.rol,
       lin_a.num_linea
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/out_depreciacion.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';
