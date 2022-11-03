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

select count(*)
  from proceso s
  join eac on eac.eac = s.eac
  join predio sp 
        on sp.id_proceso = s.id
       and sp.ano_vigencia_desde < eac.ano
  join eac_base e on e.id_proceso = s.id and e.eac_base = sp.eac_base
  left join comuna c on c.cod_comuna = sp.cod_comuna
  left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d on d.cod_destino = sp.cod_destino
  left join caso_excepcional ce on ce.cod_excepcion = sp.cod_excepcion
  left join contribucion sc on sc.id_proceso = s.id and sc.rol = sp.rol 
 where s.id = 303;
 
select count(*)
  from proceso ss
  join proceso s
        on s.id = ss.id_catastro
  join eac on eac.eac = s.eac
  join predio ssp 
        on ssp.id_proceso = ss.id
       and ssp.ano_vigencia_desde < eac.ano
  join predio sp 
        on sp.id_proceso = s.id
       and sp.rol = ssp.rol
  left join eac_base e on e.id_proceso = ss.id and e.eac_base = sp.eac_base
  left join comuna c on c.cod_comuna = sp.cod_comuna
  left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d on d.cod_destino = sp.cod_destino
  left join caso_excepcional ce on ce.cod_excepcion = sp.cod_excepcion
  left join contribucion sc on sc.id_proceso = ss.id and sc.rol = sp.rol 
  where ss.id = 303;
