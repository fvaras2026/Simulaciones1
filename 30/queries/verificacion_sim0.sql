-- 24/07/2024

-- comparacion con simulacion anterior, no tiene sentido!
create table avaluo30.dif as
select a.rol,
       'dif en avaluo_lineas_construccion' diferencia
  from av30_proceso.proceso s
  join av30_proceso.proceso s0
        on s0.eac = '18' and s0.simulacion = 0
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id_avaluo 
       and a0.rol = a.rol
       and a0.avaluo <> a.avaluo
       and coalesce(a0.avaluo_lineas_construccion, 0) <> coalesce(a.avaluo_lineas_construccion, 0)
 where s.eac = '17' and s.es_final = 1;

-- entendiendo los datos...
select a.rol,
       a.avaluo_calc,
       a0.avaluo_calc 
  from av30_proceso.proceso s
  join av30_proceso.proceso s0
        on s0.eac = '18' and s0.simulacion = 0
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id_avaluo 
       and a0.rol = a.rol
       and a0.avaluo <> a.avaluo
       and coalesce(a0.avaluo_lineas_construccion, 0) = coalesce(a.avaluo_lineas_construccion, 0)
       and coalesce(a0.avaluo_lineas_terreno, 0) = coalesce(a.avaluo_lineas_terreno, 0)
       and coalesce(a0.avaluo_bienes_comunes, 0) = coalesce(a.avaluo_bienes_comunes, 0)
       -- and coalesce(a0.avaluo_construccion, 0) <> coalesce(a.avaluo_construccion, 0)
 where s.eac = '17' and s.es_final = 1;

select l0.cod_clase,
       cc.descripcion clase,
       count(*)
  from avaluo30.dif d 
  join av30_proceso.proceso s
        on s.eac = '17' and s.es_final = 1
  join av30_proceso.proceso s0
        on s0.eac = '18' and s0.simulacion = 0
  join av30_catastro.linea l0
        on l0.id_catastro = s0.id_catastro 
       and l0.rol = d.rol
       and l0.tipo_construccion = 1
  left join av30_param_construccion.clase_construccion cc 
        on cc.cod_clase = l0.cod_clase
  left join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = d.rol
       and l.tipo_construccion = 1
       and l.num_linea = l0.num_linea
 where l.rol is null
 group by 1, 2
 order by 1;

-- 25/07/2024

-- diferencias en avaluo
 select count(*)
  from av30_proceso.proceso s0
  join av30_catastro.predio p
        on p.id_catastro = s0.id_catastro 
  join av30_simulacion.predio_avaluo a0
        on a0.id_proceso = s0.id_avaluo 
       and a0.rol = p.rol
       and a0.avaluo <> p.avaluo
 where s0.eac = '18' 
   and s0.simulacion = 0;

-- comparacion factor depreciacion
select l.rol,
       l.num_linea,
       l.factor_depreciacion,
       c0.factor_depreciacion 
  from av30_proceso.proceso s0
  join av30_catastro.predio p
        on p.id_catastro = s0.id_catastro 
  join av30_catastro.linea l 
        on l.id_catastro = s0.id_catastro 
       and l.rol = p.rol 
       and l.tipo_construccion = 1
  join av30_simulacion.linea l0
        on l0.id_proceso = s0.id_avaluo 
       and l0.rol = p.rol 
       and l0.tipo_construccion = 1
       and l0.num_linea = l.num_linea 
  join av30_simulacion.linea_avaluo a0
        on a0.id_proceso = s0.id_avaluo 
       and a0.rol = p.rol 
       and a0.tipo_construccion = 1
       and a0.num_linea = l.num_linea 
       and a0.avaluo <> l.avaluo
  join av30_simulacion.linea_construccion c0
        on c0.id_proceso = s0.id_avaluo 
       and c0.rol = p.rol 
       and c0.num_linea = l.num_linea 
       and c0.factor_depreciacion <> l.factor_depreciacion 
 where s0.eac = '18' 
   and s0.simulacion = 0
 limit 100;
