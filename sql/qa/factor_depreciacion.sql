-- 2632
select count(*)
  from v_linea_cia l
  join sim_linea s
        on s.id_simulacion = 29
       and s.rol = l.rol
       and s.tipo_construccion = 1
       and s.num_linea = l.num_linea
       and s.ano_construccion > 0
  join clase cl
        on cl.id_simulacion = 29
       and cl.cod_clase = s.cod_clase
 where l.f_depreciacion_i != l.f_depreciacion_a
   and l.f_depreciacion_i = 1
   and l.f_depreciacion_a != 0.99;

-- diferencias
select l.rol,
       -- l.rol_actual,
       l.num_linea,
       s.ano_construccion,
       s.cod_clase,
       cl.depreciacion,
       cl.max_depreciacion,
       l.f_depreciacion_a,
       l.f_depreciacion_i
  from v_linea_cia l
  join sim_linea s
        on s.id_simulacion = 29
       and s.rol = l.rol
       and s.tipo_construccion = 1
       and s.num_linea = l.num_linea
       and s.ano_construccion > 0
  join clase cl
        on cl.id_simulacion = 29
       and cl.cod_clase = s.cod_clase
 where l.f_depreciacion_i != l.f_depreciacion_a
   -- and l.f_depreciacion_i = 1
   -- and l.f_depreciacion_a = 0.99
   /* and l.rol != l.rol_actual
   and exists (select 1
                 from factor_superficie fs
                where fs.id_simulacion = 29
                  and fs.cod_comuna = substr(l.rol_actual, 1, 5)
                  and fs.cod_ah = l.ah_a) */
 ;