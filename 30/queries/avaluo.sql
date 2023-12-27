-- # diferencias en avaluo de terreno en sim 0, por tipo
select p.eac_base,
       p.tipo,
       sum(case when l.avaluo =  a.avaluo then 1 else 0 end) iguales,
       sum(case when l.avaluo <> a.avaluo then 1 else 0 end) distintos,
       count(*)
  from v_ultima_simulacion_sne s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro 
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro 
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo  
       and a.rol = p.rol 
       and a.tipo = l.tipo 
       and a.num_linea = l.num_linea 
 group by 1, 2
 order by 1, 2;

-- detalle diferencias en avaluo de lineas
select c.nombre comuna,
       p.rol,
       l.num_linea,
       l.avaluo,
       a.avaluo,
       (a.avaluo / l.avaluo - 1) * 100 as variacion
  from v_ultima_simulacion_sne s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea 
 order by a.avaluo / l.avaluo,
       c.nombre,
       p.rol
 limit 20;

-- terreno
select c.nombre comuna,
       p.rol,
       p.tipo,
       l.num_linea,
       l.avaluo,
       a.avaluo,
       (a.avaluo / l.avaluo - 1) * 100 as variacion,
       (lt.factor_corrector_terreno / l.factor_corrector_terreno - 1) * 100 as variacion_factor,
       -- l.factor_altura,
       -- ls.factor_altura,
       -- l.factor_ah,
       -- lt.factor_ah,
       -- l.factor_excepcion,
       -- lt.factor_excepcion  
       l.factor_corrector_terreno,
       lt.factor_corrector_terreno,
       l.factor_superficie,
       lt.factor_superficie 
  from v_ultima_simulacion_sne s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo
       and ls.rol = p.rol 
       and ls.tipo = l.tipo
       and ls.num_linea = l.num_linea 
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo
       and lt.rol = p.rol 
       and lt.num_linea = l.num_linea 
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea 
 where l.avaluo <> a.avaluo
   and coalesce(l.factor_frente_fondo, 1) = 1
  -- and l.factor_altura <> ls.factor_altura
  -- and coalesce(l.factor_ah, 1) <> coalesce(lt.factor_ah, 1)
   and coalesce(l.factor_corrector_terreno, 1) <> coalesce(lt.factor_corrector_terreno, 1)
  -- and coalesce(l.factor_excepcion, 1) <> coalesce(lt.factor_excepcion, 1) -- 11 casos, no parece explicar diferencias
 order by a.avaluo / l.avaluo desc,
       c.nombre,
       p.rol
 limit 20;

-- construccion
select c.nombre comuna,
       p.rol,
       p.tipo,
       l.num_linea,
       l.avaluo,
       a.avaluo,
       (a.avaluo / l.avaluo - 1) * 100 as variacion
       -- (lt.factor_corrector_terreno / l.factor_corrector_terreno - 1) * 100 as variacion_factor,
       -- l.factor_altura,
       -- ls.factor_altura,
       -- l.factor_ah,
       -- lt.factor_ah,
       -- l.factor_excepcion,
       -- lt.factor_excepcion  
       -- l.factor_corrector_terreno,
       -- lt.factor_corrector_terreno,
       -- l.factor_superficie,
       -- lt.factor_superficie 
  from v_ultima_simulacion_sne s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.rol = p.rol 
       and l.tipo_construccion = 1
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo
       and ls.rol = p.rol 
       and ls.tipo = l.tipo
       and ls.num_linea = l.num_linea 
  /* join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo
       and lt.rol = p.rol 
       and lt.num_linea = l.num_linea */
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where l.avaluo <> a.avaluo
  -- and coalesce(l.factor_frente_fondo, 1) = 1
  -- and l.factor_altura <> ls.factor_altura
  -- and coalesce(l.factor_ah, 1) <> coalesce(lt.factor_ah, 1)
  -- and coalesce(l.factor_corrector_terreno, 1) <> coalesce(lt.factor_corrector_terreno, 1)
  -- and coalesce(l.factor_excepcion, 1) <> coalesce(lt.factor_excepcion, 1) -- 11 casos, no parece explicar diferencias
 order by a.avaluo / l.avaluo desc,
       c.nombre,
       p.rol
 limit 20;
