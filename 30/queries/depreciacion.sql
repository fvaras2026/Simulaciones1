-- 1.041 lineas construccion
--   933 diferencias en avaluo
--    41 diferencias en depreciacion
select l.rol,
       l.num_linea,
       l.factor_depreciacion,
       lc.factor_depreciacion 
  from v_ultima_simulacion_sne s
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.tipo_construccion = 1
  join av30_simulacion.linea_construccion lc 
        on lc.id_proceso = s.id_avaluo
       and lc.rol = l.rol 
       and lc.num_linea = l.num_linea
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where coalesce(lc.factor_comuna, 1) <> coalesce(l.factor_comuna, 1);

-- 41 diferencias en depreciacion
select l.rol,
       p.eac_base,
       l.num_linea,
       l.cod_clase,
       l.ano_construccion,
       l.factor_depreciacion,
       lc.factor_depreciacion, 
       lc.factor_depreciacion / l.factor_depreciacion
  from v_ultima_simulacion_sne s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.rol = p.rol
       and l.tipo_construccion = 1
  join av30_simulacion.linea_construccion lc 
        on lc.id_proceso = s.id_avaluo
       and lc.rol = l.rol 
       and lc.num_linea = l.num_linea
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where coalesce(lc.factor_depreciacion, 1) <> coalesce(l.factor_depreciacion , 1)
 order by p.eac_base, l.cod_clase, p.rol, l.num_linea ;

select p.eac_base,
       l.cod_clase,
       count(*)
  from v_ultima_simulacion_sne s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.rol = p.rol
       and l.tipo_construccion = 1
  join av30_simulacion.linea_construccion lc 
        on lc.id_proceso = s.id_avaluo
       and lc.rol = l.rol 
       and lc.num_linea = l.num_linea
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where coalesce(lc.factor_depreciacion, 1) = coalesce(l.factor_depreciacion , 1)
 group by 1, 2
 order by 1, 2;

select * from v_ultima_simulacion_sne;
select factor_depreciacion(171, '052050000790002', 1);