-- diferencias en coef depreciacion (catastro v/s sim 0) (para planilla Google)
select c.nombre as comuna,
       p.manzana,
       p.num_predio,
       p.rol as rol_cnp,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       l.num_linea,
       l.ano_construccion,
       l.cod_clase as cod_clase_construccion,
       cl.descripcion as clase_construccion,
       l.calidad,
       d.depreciacion as depreciacion,
       d.max_depreciacion as max_depreciacion,
       l.factor_depreciacion depreciacion_catastro,
       lc.factor_depreciacion depreciacion_simulacion
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
       and l.rol = p.rol 
       and l.tipo_construccion = 1
  join av30_param_construccion.clase_construccion cl
        on cl.cod_clase = l.cod_clase
  join av30_simulacion.linea l0
        on l0.id_proceso = s.id_avaluo 
       and l0.rol = p.rol 
       and l0.tipo_construccion = 1
       and l0.num_linea = l.num_linea 
  join av30_param_construccion.factor_depreciacion d
        on d.id_param = s.id_param_factor_depreciacion 
       and d.cod_clase = l.cod_clase 
  join av30_simulacion.linea_construccion lc
        on lc.id_proceso = s.id_avaluo 
       and lc.rol = p.rol 
       and lc.num_linea = l.num_linea 
       and coalesce(lc.factor_depreciacion, 1) <> coalesce(l.factor_depreciacion, 1)
 where s.eac = '18' 
   and s.simulacion = 0
 order by 1, 2, 3;

-- resumen
select case when coalesce(lc.factor_depreciacion, 1) = coalesce(l.factor_depreciacion, 1)
           then 'coef depreciacion igual'
           else 'coef depreciacion diferente'
       end as coef_depreciacion,
       case when l.avaluo = a.avaluo
           then 'avaluo igual'
           else 'avaluo diferente'
       end as avaluo,
       count(*)
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
       and l.rol = p.rol 
       and l.tipo_construccion = 1
  join av30_param_construccion.clase_construccion cl
        on cl.cod_clase = l.cod_clase
  join av30_simulacion.linea l0
        on l0.id_proceso = s.id_avaluo 
       and l0.rol = p.rol 
       and l0.tipo_construccion = 1
       and l0.num_linea = l.num_linea 
  join av30_param_construccion.factor_depreciacion d
        on d.id_param = s.id_param_factor_depreciacion 
       and d.cod_clase = l.cod_clase 
  join av30_simulacion.linea_construccion lc
        on lc.id_proceso = s.id_avaluo 
       and lc.rol = p.rol 
       and lc.num_linea = l.num_linea 
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol 
       and a.tipo = l.tipo 
       and a.num_linea = l.num_linea 
 where s.eac = '18' 
   and s.simulacion = 0
 group by 1, 2
 order by 1, 2;

-- *********************** lo que sigue es antiguo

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