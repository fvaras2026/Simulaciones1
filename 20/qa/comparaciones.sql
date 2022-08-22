select id, 
       tipo, 
       eac, 
       descripcion, 
       simulacion, 
       id_catastro,
       factor_linea_terreno
  from avaluo20.proceso 
 order by id;

-- # predios
select p.id_proceso,
       count(*)
  from avaluo20.predio p
 where p.id_proceso in (305, 307)
 group by p.id_proceso
 order by 1;

-- # diferencias en avaluo predios
select count(*)
  from avaluo20.predio p1
  join avaluo20.predio p2
        on p2.id_proceso = 307
       and p2.rol = p1.rol                        -- 130.401
       and p2.avaluo_total != p1.avaluo_total     -- 130.390
       and p2.avaluo_terreno != p1.avaluo_terreno -- 130.128
  /* left join qa.diferencia d
        on d.id_proceso_2 = 306
       and d.rol = p1.rol */
 where p1.id_proceso = 305
   -- and d.id_proceso_2 is null
   ;

-- # lineas
select l.id_proceso,
       count(*)
  from avaluo20.linea l
 where l.id_proceso in (305, 307)
 group by l.id_proceso
 order by 1;
 
-- # diferencias en avaluo lineas
select l1.tipo,
       count(*)
  from avaluo20.linea l1
  join avaluo20.linea l2
        on l2.id_proceso = 307
       and l2.rol = l1.rol
       and l2.tipo = l1.tipo
       and l2.num_linea = l1.num_linea
       and l2.avaluo > l1.avaluo
 where l1.id_proceso = 305
   and l1.tipo = 'TN'
 group by l1.tipo
 order by 1;

select *
  from qa.diferencia
 where id_proceso_2 = 306;
  
insert into qa.diferencia(
       id_proceso_1,
       id_proceso_2,
       rol,
       tipo_linea,
       num_linea,
       monto_diferencia,
       situacion,
       dif_terreno)
select 305 p1,
       306 p2,
       l1.rol,
       l1.tipo,
       l1.num_linea,
       l2.avaluo - l1.avaluo dif,
       'dif avaluo frente fondo',
       1
  from avaluo20.linea l1
  join avaluo20.linea l2
        on l2.id_proceso = 306
       and l2.rol = l1.rol
       and l2.tipo = l1.tipo
       and l2.num_linea = l1.num_linea
       and l2.avaluo != l1.avaluo
 where l1.id_proceso = 305;

select *
  from avaluo20.factor_frente_fondo;