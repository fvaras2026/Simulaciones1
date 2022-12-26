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