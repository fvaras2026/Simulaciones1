-- correccion de datos
update linea
   set factor_excepcion_ext = 1
 where id_proceso = 438
   and cod_excepcion_catastro = '00' 
   and factor_excepcion_catastro = 0;

create table qa.dif(
    situacion varchar(100),
    rol varchar(15) not null,
    tipo varchar(5) not null,
    primary key (situacion, rol)
);

-- # lineas: 135.763
select l1.tipo,
       count(*),
       sum(l0.avaluo) avaluo_catastro,
       sum(l1.avaluo) avaluo_simulacion,
       sum(case when l0.avaluo <> l1.avaluo then 1 else 0 end) dif_avaluo
  from v_ultima_simulacion u
  join linea l1
        on l1.id_proceso = u.id
  left join linea l0
        on l0.id_proceso = u.id_catastro
       and l0.rol = l1.rol
       and l0.tipo = l1.tipo
       and l0.num_linea = l1.num_linea
 group by l1.tipo
 order by 1;

# predios
select count(*),
       sum(case when l0.avaluo_terreno <> l1.avaluo_terreno + coalesce(l1.avaluo_terreno_partes, 0) then 1 else 0 end) dif_avaluo_terreno,
       sum(case when l0.avaluo_construccion <> l1.avaluo_construccion + coalesce(l1.avaluo_construccion_partes, 0) then 1 else 0 end) dif_avaluo_construccion,
       sum(case when l0.avaluo_bienes_comunes <> l1.avaluo_bienes_comunes then 1 else 0 end) dif_avaluo_bienes_comunes,
       sum(case when l0.avaluo_total <> l1.avaluo_total then 1 else 0 end) dif_avaluo
  from v_ultima_simulacion u
  join predio l1
        on l1.id_proceso = u.id
  left join predio l0
        on l0.id_proceso = u.id_catastro
       and l0.rol = l1.rol
 order by 1;

select l0.rol,
       l0.num_linea,
       l0.factor_excepcion,
       l1.factor_excepcion
  from v_ultima_simulacion u
  join linea l1
        on l1.id_proceso = u.id
       and l1.tipo_terreno = 1
  join linea l0
        on l0.id_proceso = u.id_catastro
       and l0.rol = l1.rol
       and l0.tipo = l1.tipo
       and l0.num_linea = l1.num_linea
       and l0.factor_excepcion <> l1.factor_excepcion;

select l0.rol,
       l0.factor_superficie, -- 55 diferencias
       l1.factor_superficie,
       l0.factor_frente_fondo, -- 18 diferencias
       l1.factor_frente_fondo, 
       l0.cod_excepcion,
       l1.cod_excepcion,
       l0.factor_excepcion,
       l1.factor_excepcion,
       l0.factor_corrector_terreno,
       l1.factor_corrector_terreno
  from v_ultima_simulacion u
  join linea l1
        on l1.id_proceso = u.id
       and l1.tipo_terreno = 1
  join linea l0
        on l0.id_proceso = u.id_catastro
       and l0.rol = l1.rol
       and l0.tipo = l1.tipo
       and l0.num_linea = l1.num_linea
       -- and l0.avaluo = l1.avaluo
       and l0.factor_superficie <> l1.factor_superficie
       -- and l0.factor_frente_fondo <> l1.factor_frente_fondo
       ;

insert into qa.dif(situacion, rol, tipo)
select distinct
       'dif coef superficie',
       p.rol,
       p.tipo
  from v_ultima_simulacion u
  join linea l1
        on l1.id_proceso = u.id
       and l1.tipo_terreno = 1
  join predio p
        on p.id_proceso = l1.id_proceso
       and p.rol = l1.rol
  join linea l0
        on l0.id_proceso = u.id_catastro
       and l0.rol = l1.rol
       and l0.tipo = l1.tipo
       and l0.num_linea = l1.num_linea
       -- and l0.avaluo = l1.avaluo
       and l0.factor_superficie <> l1.factor_superficie
       -- and l0.factor_frente_fondo <> l1.factor_frente_fondo
       ;

insert into qa.dif(situacion, rol, tipo)
select distinct
       'dif coef frente fondo',
       p.rol,
       p.tipo
  from v_ultima_simulacion u
  join linea l1
        on l1.id_proceso = u.id
       and l1.tipo_terreno = 1
  join predio p
        on p.id_proceso = l1.id_proceso
       and p.rol = l1.rol
  join linea l0
        on l0.id_proceso = u.id_catastro
       and l0.rol = l1.rol
       and l0.tipo = l1.tipo
       and l0.num_linea = l1.num_linea
       -- and l0.avaluo = l1.avaluo
       -- and l0.factor_superficie <> l1.factor_superficie
       and l0.factor_frente_fondo <> l1.factor_frente_fondo
       ;

select p2.tipo, count(*)
  from v_ultima_simulacion s
  join predio p2
        on p2.id_proceso = s.id
  join predio p1
        on p1.id_proceso = s.id_catastro
       and p1.rol = p2.rol
       and coalesce(p1.avaluo_total, 0) <> coalesce(p2.avaluo_total, 0)
       -- and coalesce(p1.avaluo_exento, 0) <> coalesce(p2.avaluo_exento, 0)
  left join (select p2.rol
               from v_ultima_simulacion s
               join linea l2
                     on l2.id_proceso = s.id
                    and l2.tipo_terreno = 1
               join predio p2
                     on p2.id_proceso = l2.id_proceso
                    and p2.rol = l2.rol
               join linea l1
                     on l1.id_proceso = s.id_catastro
                    and l1.rol = l2.rol
                    and l1.tipo = l2.tipo
                    and l1.num_linea = l2.num_linea
                    and coalesce(l1.avaluo, 0) <> coalesce(l2.avaluo, 0)
              union
             select bc.rol_predio 
               from v_ultima_simulacion s
               join linea l2
                     on l2.id_proceso = s.id
                    and l2.tipo_terreno = 1
               join linea l1
                     on l1.id_proceso = s.id_catastro
                    and l1.rol = l2.rol
                    and l1.tipo = l2.tipo
                    and l1.num_linea = l2.num_linea
                    and coalesce(l1.avaluo, 0) <> coalesce(l2.avaluo, 0)
			   join bien_comun bc
                     on bc.id_proceso = l2.id_proceso
                    and bc.rol_bien_comun = l2.rol
              union
             select p.rol_padre
               from v_ultima_simulacion s
               join linea l2
                     on l2.id_proceso = s.id
                    and l2.tipo_terreno = 1
               join linea l1
                     on l1.id_proceso = s.id
                    and l1.rol = l2.rol
                    and l1.tipo = l2.tipo
                    and l1.num_linea = l2.num_linea
                    and coalesce(l1.avaluo, 0) <> coalesce(l2.avaluo, 0)
			   join predio p
                     on p.id_proceso = l2.id_proceso
                    and p.rol = l2.rol
                    and p.tipo = 'PA'
				) dif
        on dif.rol = p2.rol
 where dif.rol is null
 group by p2.tipo;

select tipo,
       count(*)
  from qa.dif
 group by tipo;
  
insert into qa.dif(situacion, rol, tipo)
select distinct
       'padre con hijos con diferencia en avaluo lineas', 
       p.rol_padre,
       'RP'
  from avaluo20.v_ultima_simulacion s
  join qa.dif pa
        on pa.tipo = 'PA'
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.rol = pa.rol;

-- falta insertar a dif copropiedades con diferencias en bbcc,
-- por ahora no tenemos bbcc con diferencias

select p2.tipo, count(*)
  from v_ultima_simulacion s
  join predio p2
        on p2.id_proceso = s.id
  join predio p1
        on p1.id_proceso = s.id_catastro
       and p1.rol = p2.rol
       and coalesce(p1.avaluo_total, 0) <> coalesce(p2.avaluo_total, 0)
  left join qa.dif d
        on d.rol = p2.rol
 where d.rol is null
 group by p2.tipo;

select p2.tipo, count(*)
  from v_ultima_simulacion s
  join predio p2
        on p2.id_proceso = s.id
  join predio p1
        on p1.id_proceso = s.id_catastro
       and p1.rol = p2.rol
       and coalesce(p1.avaluo_terreno, 0) <> coalesce(p2.avaluo_terreno, 0) + coalesce(p2.avaluo_terreno_partes, 0)
  left join qa.dif d
        on d.rol = p2.rol
 where d.rol is null
 group by p2.tipo;

select c.nombre_comuna,
       p2.manzana,
       p2.num_predio,
       p2.rol,
       case
           when p2.tipo = 'BC' then 'bien comun' 
           when p2.tiene_bien_comun = 1 then 'copropiedad' 
           when p2.tipo = 'PA' then 'hijo' 
           when p2.tipo = 'RI' then 'individual' 
           when p2.tipo = 'RP' then 'padre' 
           else p2.tipo
       end tipo,
       -- p2.rol_padre,
       p1.avaluo_terreno,
       p2.avaluo_terreno + coalesce(p2.avaluo_terreno_partes, 0) av_terreno_sim,
       p1.avaluo_construccion,
       p2.avaluo_construccion + coalesce(p2.avaluo_construccion_partes, 0) av_construccion_sim,
       p1.avaluo_bienes_comunes,
       p2.avaluo_bienes_comunes,
       p1.avaluo_global,
       p2.avaluo_global,
       p1.avaluo_total,
       p2.avaluo_total
  from v_ultima_simulacion s
  join predio p2
        on p2.id_proceso = s.id
  join comuna c
        on c.cod_comuna = p2.cod_comuna
  join predio p1
        on p1.id_proceso = s.id_catastro
       and p1.rol = p2.rol
       and coalesce(p1.avaluo_total, 0) <> coalesce(p2.avaluo_total, 0)
  left join qa.dif d
        on d.rol = p2.rol
 where d.rol is null
 order by 1, 2;

select *
  from calidad
 where id_proceso = 445
   and cod_clase = 'P';
   
select cod_clase,
       count(*)
  from linea
 where id_proceso = 445
   and tipo_construccion = 1
   and calidad = 0
 group by cod_clase
 order by 1;

select * 
  from linea
 where id_proceso = 445
   and tipo_construccion = 1
   and calidad is null;
   
select * from qa.v_param where id in (-1, 443);
select * from qa.v_param;

select * from v_proceso_param where id in (-1, 443);

update proceso
   set uf = 29766.28,
       semestre_uf = 20212,
       usa_datos_catastro = 1, 
       usa_parametros_terreno = 0,
       calcula_factor_frente_fondo = 1,
       ano_depreciacion = 2022
 where id = -1;
 
select id_proceso,
       count(*),
       sum(avaluo_total)
  from predio
 where id_proceso in (440, 452)
 group by id_proceso
 order by 1;
 
-- 452: # predios: 133.823
select count(*),
       sum(p0.avaluo_total),
       sum(p1.avaluo_total)
  from predio p0
  join predio p1
        on p1.id_proceso = 452
       and p1.rol = p0.rol
 where p0.id_proceso = 440;
 
select count(*),
       sum(case when p0.avaluo_terreno = coalesce(p1.avaluo_terreno_partes, p1.avaluo_terreno) then 1 else 0 end) eq_av_terreno,
       sum(case when p0.avaluo_construccion = coalesce(p1.avaluo_construccion_partes, p1.avaluo_construccion) then 1 else 0 end) eq_av_construccion,
       sum(case when p0.avaluo_total = p1.avaluo_total then 1 else 0 end) eq_av_total
  from predio p0
  join predio p1
        on p1.id_proceso = 452
       and p1.rol = p0.rol
 where p0.id_proceso = 438;

select count(*),
       sum(case when p0.avaluo_terreno > 0 then 1 else 0 end) con_av_terreno,
       sum(case when p0.avaluo_terreno = coalesce(p1.avaluo_terreno_partes, p1.avaluo_terreno) then 1 else 0 end) eq_av_terreno,
       sum(case when p0.avaluo_construccion > 0 then 1 else 0 end) con_av_,
       sum(case when p0.avaluo_construccion = coalesce(p1.avaluo_construccion_partes, p1.avaluo_construccion) then 1 else 0 end) eq_av_construccion,
       sum(case when p0.avaluo_total = p1.avaluo_total then 1 else 0 end) eq_av_total
  from predio p0
  join predio p1
        on p1.id_proceso = 455
       and p1.rol = p0.rol
 where p0.id_proceso = 438
   and p0.tipo in ('RI', 'BC', 'PA')
   and coalesce(p0.tiene_bien_comun, 0) = 0
   ;

select count(*),
       sum(case when p0.avaluo_terreno = p1.avaluo_terreno then 0 else 1 end) dif_av_terreno,
       sum(case when p0.avaluo_construccion = p1.avaluo_construccion then 0 else 1 end) dif_av_construccion,
       sum(case when p0.avaluo_total = p1.avaluo_total then 0 else 1 end) dif_av_total
  from predio p0
  join predio p1
        on p1.id_proceso = 452
       and p1.rol = p0.rol
 where p0.id_proceso = 440;
 
select count(*),
       sum(case when p0.tipo_terreno = 1 then 1 else 0 end) lineas_terreno,
       sum(case when p0.tipo_terreno = 1 and p0.avaluo = p1.avaluo then 1 else 0 end) eq_av_terreno,
       sum(case when p0.tipo_construccion = 1 then 1 else 0 end) lineas_construccion,
       sum(case when p0.tipo_construccion = 1 and p0.avaluo = p1.avaluo then 1 else 0 end) eq_av_construccion
  from linea p0
  join linea p1
        on p1.id_proceso = 455
       and p1.rol = p0.rol
       and p1.tipo = p0.tipo
       and p1.num_predio = p0.num_predio
 where p0.id_proceso = 440;

select p0.rol,
       p0.avaluo,
       p1.avaluo
  from linea p0
  join linea p1
        on p1.id_proceso = 455
       and p1.rol = p0.rol
       and p1.tipo = p0.tipo
       and p1.num_predio = p0.num_predio
       and p1.num_linea = p0.num_linea
 where p0.id_proceso = 438
   and p0.tipo_construccion = 1;

select *
  from calidad_pesos
 where id_proceso = 453;
 
     update linea lin
      join proceso sim
            on sim.id = lin.id_proceso
      join eac
            on eac.eac = sim.eac        
      left join calidad cal
            on cal.id_proceso = lin.id_proceso
           and cal.cod_clase = lin.cod_clase
           and cal.calidad = lin.calidad
      left join calidad_pesos calp
            on calp.id_proceso = lin.id_proceso
           and calp.eac = sim.eac 
           and calp.semestre = eac.moneda
           and calp.cod_clase = lin.cod_clase
           and calp.calidad = lin.calidad
      -- actualizacion valor UF a moneda EAC
      left join cambio_moneda cam
            on cam.moneda1 = sim.semestre_uf
           and cam.moneda2 = eac.moneda
      left join cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = eac.moneda
           and camd.moneda2 = sim.semestre_uf
       set lin.valor_unitario = 
           case when sim.moneda_construccion = '$' then
                    round(calp.valor_pesos * sim.factor_linea_construccion)
                when camd.factor_actualizacion is not null then
                    -- ajuste hacia atras
                    round(round(cal.valor_uf * sim.factor_linea_construccion * sim.uf) 
                          / camd.factor_actualizacion)
                else 
                    -- ajuste hacia adelante
                    round(round(cal.valor_uf * sim.factor_linea_construccion * sim.uf) 
                          * coalesce(cam.factor_actualizacion, 1)) 
           end
     where lin.id_proceso = 453
       and lin.rol = '011010062900001'
       and lin.tipo_construccion = 1;

select rol,
       num_linea,
       valor_unitario,
       avaluo
  from linea
 where id_proceso = 455
   and rol = '011010062900001'
   and tipo_construccion = 1
   -- and avaluo > 0
   ;

select max(id) from proceso;

select l1.rol,
       l1.num_linea,
       l0.valor_unitario,
       l1.valor_unitario,
       -- round(round(c0.valor_uf * 29766.28) * 1.051) v0,
       round(round(c0.valor_uf * 33504.3) / 1.071) v0,
       c1.valor_pesos v1,
       abs(l1.valor_unitario - l0.valor_unitario) * 100 / l0.valor_unitario as variacion
  from linea l1
  join linea l0
        -- on l0.id_proceso = 443
        on l0.id_proceso = 445
       and l0.rol = l1.rol
       and l0.tipo = l1.tipo
       and l0.num_linea = l1.num_linea
  join calidad c0
		on c0.id_proceso = l0.id_proceso
       and c0.cod_clase = l0.cod_clase
       and c0.calidad = l0.calidad
  join calidad_pesos c1
		on c1.id_proceso = l1.id_proceso
       and c1.eac = '15'
       and c1.semestre = 20221
       and c1.cod_clase = l1.cod_clase
       and c1.calidad = l1.calidad
 -- where l1.id_proceso = 455
 where l1.id_proceso = 457
   and l1.tipo_construccion = 1
   -- and l0.valor_unitario <> round(round(c0.valor_uf * 33504.3) / 1.071)
   -- and l1.valor_unitario = c1.valor_pesos
   -- and l1.valor_unitario = l0.valor_unitario
   ;

select max(abs(l1.valor_unitario - l0.valor_unitario) * 100 / l0.valor_unitario) as variacion
  from linea l1
  join linea l0
        -- on l0.id_proceso = 443
        on l0.id_proceso = 445
       and l0.rol = l1.rol
       and l0.tipo = l1.tipo
       and l0.num_linea = l1.num_linea
  join calidad c0
		on c0.id_proceso = l0.id_proceso
       and c0.cod_clase = l0.cod_clase
       and c0.calidad = l0.calidad
  join calidad_pesos c1
		on c1.id_proceso = l1.id_proceso
       and c1.eac = '15'
       and c1.semestre = 20221
       and c1.cod_clase = l1.cod_clase
       and c1.calidad = l1.calidad
 -- where l1.id_proceso = 455
 where l1.id_proceso = 457
   and l1.tipo_construccion = 1
   -- and l0.valor_unitario <> round(round(c0.valor_uf * 33504.3) / 1.071)
   -- and l1.valor_unitario = c1.valor_pesos
   -- and l1.valor_unitario = l0.valor_unitario
   ;

select *
  from cambio_moneda;
select *
  from qa.v_param;
  
select *
  from v_proceso_param
 where id in (-1, 451)
 ;
 
-- 1068
select l0.rol,
       l0.num_linea,
       l0.valor_unitario,
       l1.valor_unitario
  from linea l0
  join linea l1
        on l1.id_proceso = 457
       and l1.rol = l0.rol
       and l1.tipo = l0.tipo
       and l1.num_linea = l0.num_linea
       and l1.valor_unitario <> l0.valor_unitario
 where l0.id_proceso = 445
   and l0.tipo_construccion = 1;
   
select *
  from qa.v_param;
  
select id_proceso,
       count(*),
       sum(cuota_comparacion)
  from contribucion
 where id_proceso in (451, 458)
 group by id_proceso
 order by 1;

select *
  from caso_excepcional
 order by cod_excepcion;
 
select l.cod_excepcion,
       count(*)
  from linea l
  left join caso_excepcional e
        on e.cod_excepcion = l.cod_excepcion
 where l.id_proceso = 458
   and l.tipo_terreno = 1
   and coalesce(l.factor_excepcion, 0) <> coalesce(e.factor, 0)
 group by l.cod_excepcion
 order by 1;

select l.rol,
       l.num_linea,
       l.cod_excepcion,
       l.factor_excepcion,
       e.factor
  from linea l
  left join caso_excepcional e
        on e.cod_excepcion = l.cod_excepcion
 where l.id_proceso = 458
   and l.tipo_terreno = 1
   and coalesce(l.factor_excepcion, 0) <> coalesce(e.factor, 0)
 order by 1, 2;

select c.nombre_comuna,
       c.cod_comuna
  from linea
 where id_proceso = 458
   and tipo_terreno = 1;
   
-- 26.497
select -- p.tipo,
       -- count(*)
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional,
       c.cod_comuna,
       c.nombre_comuna,
       p.manzana,
       p.num_predio,
       l.num_linea,
       d.cod_destino,
       d.descripcion,
       p.superficie,
       l0.factor_frente_fondo coef_frente_fondo,
       l0.factor_superficie,
       l0.cod_ah,
       l0.cod_excepcion,
       l0.factor_excepcion coef_caso_excepcional_vigente,
       l.factor_excepcion coef_caso_excepcional_simulado,
       case when cnt.cuota1 > 0 then 'afecto' else 'exento' end as afecto_exento,
       cnt.avaluo_total,
       cnt.avaluo_exento,
       cnt.cuota1
  from proceso s
  join eac
        on eac.eac = s.eac
  join predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < eac.ano
  join linea l
        on l.id_proceso = p.id_proceso
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join linea l0
        on l0.id_proceso = s.id_catastro
       and l0.rol = l.rol
       and l0.tipo = l.tipo
       and l0.num_linea = l.num_linea
       and l0.factor_frente_fondo < 1
       and l0.usa_factor_frente_fondo = 1 -- salen 290
       and coalesce(l0.cod_ah, '_') = coalesce(l.cod_ah, '_') -- salen 159
  join contribucion cnt
        on cnt.id_proceso = s.id
       and cnt.rol = p.rol
  join comuna c
        on c.cod_comuna = l.cod_comuna
  join direccion_regional dr
        on dr.cod_direccion_regional = c.cod_direccion_regional 
  join destino d
        on d.cod_destino = p.cod_destino
 where s.id = 458
 order by 
       c.cod_direccion_regional,
       c.cod_comuna
  into outfile 'export/lineas_ff.csv' 
fields terminated by ';' 
 lines terminated by '\n';

select count(*)
  from proceso s
  join eac
        on eac.eac = s.eac
  join predio p
        on p.id_proceso = s.id
       and p.ano_vigencia_desde < eac.ano
  join linea l
        on l.id_proceso = p.id_proceso
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join linea l0
        on l0.id_proceso = s.id_catastro
       and l0.rol = l.rol
       and l0.tipo = l.tipo
       and l0.num_linea = l.num_linea
       and l0.factor_frente_fondo < 1
       and l0.usa_factor_frente_fondo = 1 -- salen 290
       and coalesce(l0.cod_ah, '_') = coalesce(l.cod_ah, '_') -- salen 159
  join contribucion cnt
        on cnt.id_proceso = s.id
       and cnt.rol = p.rol
  join comuna c
        on c.cod_comuna = l.cod_comuna
  join direccion_regional dr
        on dr.cod_direccion_regional = c.cod_direccion_regional 
  join destino d
        on d.cod_destino = p.cod_destino
 where s.id = 458
;