select 'comuna',
       'cod_comuna',
       'manzana',
       'predio',
       'linea',
       'area_homogenea',
       'cod_excepcion',
       'factor_excepcion',
       'factor_guia_terreno'
 union all 
select * from (
select c.nombre comuna,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       coalesce(l0.num_linea, ''),
       l0.cod_ah,
       l0.cod_excepcion,
       l0.factor_excepcion,
       l0.factor_guia_terreno
  from av30_proceso.proceso s0
  join av30_proceso.proceso s1
        on s1.id = 207
  join av30_catastro.predio p
        on p.id_proceso = s0.id_catastro
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_param_terreno.datos_linea l0
        on l0.id_proceso = s0.id_avaluo
       and l0.rol = p.rol 
  left join av30_param_terreno.datos_linea l1
        on l1.id_proceso = s1.id_avaluo
       and l1.rol = p.rol
       and coalesce(l1.num_linea, 0) = coalesce(l0.num_linea, 0)
 where s0.id = 206
   and l1.id_proceso is null
 order by c.nombre,
       p.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/datos_predio_antiguos.csv' 
fields terminated by ';' 
 lines terminated by '\n';

select 'comuna',
       'cod_comuna',
       'manzana',
       'predio',
       'linea',
       'area_homogenea',
       'cod_excepcion',
       'factor_excepcion',
       'factor_guia_terreno'
 union all 
select * from (
select c.nombre comuna,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       coalesce(l0.num_linea, ''),
       l0.cod_ah,
       l0.cod_excepcion,
       l0.factor_excepcion,
       l0.factor_guia_terreno
  from av30_proceso.proceso s0
  join av30_proceso.proceso s1
        on s1.id = 206
  join av30_catastro.predio p
        on p.id_proceso = s0.id_catastro
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_param_terreno.datos_linea l0
        on l0.id_proceso = s0.id_avaluo
       and l0.rol = p.rol 
  left join av30_param_terreno.datos_linea l1
        on l1.id_proceso = s1.id_avaluo
       and l1.rol = p.rol
       and coalesce(l1.num_linea, 0) = coalesce(l0.num_linea, 0)
 where s0.id = 207
   and l1.id_proceso is null
 order by c.nombre,
       p.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/datos_predio_nuevos.csv' 
fields terminated by ';' 
 lines terminated by '\n';

select 'comuna',
       'cod_comuna',
       'manzana',
       'predio',
       'linea',
       'area_homogenea_anterior',
       'area_homogenea_nueva'
 union all 
select * from (
select c.nombre comuna,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       coalesce(l0.num_linea, ''),
       l0.cod_ah,
       l1.cod_ah cod_ah_nueva
  from av30_proceso.proceso s0
  join av30_proceso.proceso s1
        on s1.id = 207
  join av30_catastro.predio p
        on p.id_proceso = s0.id_catastro
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_param_terreno.datos_linea l0
        on l0.id_proceso = s0.id_avaluo
       and l0.rol = p.rol 
  join av30_param_terreno.datos_linea l1
        on l1.id_proceso = s1.id_avaluo
       and l1.rol = p.rol
       and coalesce(l1.num_linea, 0) = coalesce(l0.num_linea, 0)
       and l0.cod_ah <> l1.cod_ah
            -- l0.cod_excepcion <> l1.cod_excepcion or
            -- l0.factor_excepcion <> l1.factor_excepcion or
            -- l0.factor_guia_terreno <> l1.factor_guia_terreno
 where s0.id = 206
 order by c.nombre,
       p.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/datos_predio_cambia_ah.csv' 
fields terminated by ';' 
 lines terminated by '\n';

select 'comuna',
       'cod_comuna',
       'manzana',
       'predio',
       'linea',
       'cod_excepcion_anterior',
       'cod_excepcion_nuevo',
       'factor_excepcion_anterior',
       'factor_excepcion_nuevo'
 union all 
select * from (
select c.nombre comuna,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       coalesce(l0.num_linea, ''),
       coalesce(l0.cod_excepcion, ''),
       coalesce(l0.factor_excepcion, ''),
       coalesce(l1.cod_excepcion, '') cod_excepcion_nuevo,
       coalesce(l1.factor_excepcion, '') factor_excepcion_nuevo
  from av30_proceso.proceso s0
  join av30_proceso.proceso s1
        on s1.id = 207
  join av30_catastro.predio p
        on p.id_proceso = s0.id_catastro
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_param_terreno.datos_linea l0
        on l0.id_proceso = s0.id_avaluo
       and l0.rol = p.rol 
  join av30_param_terreno.datos_linea l1
        on l1.id_proceso = s1.id_avaluo
       and l1.rol = p.rol
       and coalesce(l1.num_linea, 0) = coalesce(l0.num_linea, 0)
       and coalesce(l0.factor_excepcion, 1) <> coalesce(l1.factor_excepcion, 1)
            -- l0.cod_excepcion <> l1.cod_excepcion or
            -- l0.factor_excepcion <> l1.factor_excepcion or
            -- l0.factor_guia_terreno <> l1.factor_guia_terreno
 where s0.id = 206
 order by c.nombre,
       p.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/datos_predio_cambia_excepcion.csv' 
fields terminated by ';' 
 lines terminated by '\n';
