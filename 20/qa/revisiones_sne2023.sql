use avaluo20;

-- count y avaluo linea por tipo, penultima simulacion
select l.id_proceso,
       l.tipo,
       count(*) cnt,
       sum(l.avaluo) avaluo
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join linea l
        on l.id_proceso = s1.id
 group by l.id_proceso,
       l.tipo
 order by 1, 2;

-- count y avaluo linea por tipo, ultima simulacion
select l.id_proceso,
       l.tipo,
       count(*) cnt,
       sum(l.avaluo) avaluo
  from v_ultima_simulacion s2
  join linea l
        on l.id_proceso = s2.id
 group by l.id_proceso,
       l.tipo
 order by 1, 2;

-- cambios en area homogenea
select count(*)
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and l1.cod_ah <> l2.cod_ah;

-- detalle cambios en area homogenea
select c.nombre_comuna,
       l1.manzana,
       l1.num_predio,
       l1.rol,
       p.tipo,
       l1.num_linea,
       l1.cod_ah,
       l2.cod_ah
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
  join comuna c
        on c.cod_comuna = l2.cod_comuna
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and l1.cod_ah <> l2.cod_ah
  join predio p
        on p.id_proceso = l2.id_proceso
       and p.rol = l2.rol
 order by 1, 2, 3;

-- se asigna area homogenea (no tenian)
select count(*)
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
       and l2.cod_ah is not null
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and l1.cod_ah is null;

-- se desasigna area homogenea (tenian)
select count(*)
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
       and l2.cod_ah is null
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and l1.cod_ah is not null;

-- diferencias en coef excepcional
select count(*)
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and coalesce(l1.factor_excepcion, 1) <> coalesce(l2.factor_excepcion, 1);

-- detalle diferencias en coef excepcional
select c.nombre_comuna,
       l2.manzana,
       l2.num_predio,
       l2.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
  join comuna c
        on c.cod_comuna = l2.cod_comuna
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and coalesce(l1.factor_excepcion, 1) <> coalesce(l2.factor_excepcion, 1)
  join predio p
        on p.id_proceso = l2.id_proceso
       and p.rol = l2.rol
 order by 1, 2, 3;

-- diferencias en coef altura
select count(*)
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and coalesce(l1.factor_altura, 1) <> coalesce(l2.factor_altura, 1);

-- diferencias en coef superficie (manteniendo AH)
select count(*)
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and l1.cod_ah = l2.cod_ah
       and coalesce(l1.factor_superficie, 1) <> coalesce(l2.factor_superficie, 1);

-- diferencias en avaluo (manteniendo AH y factor excepcion)
select l1.tipo, count(*)
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and l1.cod_ah = l2.cod_ah
       and coalesce(l1.factor_excepcion, 1) = coalesce(l2.factor_excepcion)
       and coalesce(l1.avaluo, 1) <> coalesce(l2.avaluo, 1)
 group by l1.tipo
 order by 1;

-- detalle diferencias en avaluo (manteniendo AH y factor excepcion)
select c.nombre_comuna,
       l1.manzana,
       l1.num_predio,
       l1.rol,
       l1.tipo,
       l1.num_linea,
       l1.cod_ah,
       ah1.valor_uf,
       l1.avaluo,
       l2.cod_ah,
       ah2.valor_uf,
       l2.avaluo
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
  join comuna c
        on c.cod_comuna = l2.cod_comuna
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and l1.cod_ah = l2.cod_ah
       and coalesce(l1.factor_excepcion, 1) = coalesce(l2.factor_excepcion)
       and coalesce(l1.avaluo, 1) <> coalesce(l2.avaluo, 1)
  left join area_homogenea ah1
        on ah1.id_proceso = l1.id_proceso
       and ah1.cod_comuna = l1.cod_comuna
       and ah1.cod_ah = l1.cod_ah
  left join area_homogenea ah2
        on ah2.id_proceso = l2.id_proceso
       and ah2.cod_comuna = l2.cod_comuna
       and ah2.cod_ah = l2.cod_ah
 order by 1, 2, 3;

-- count, avaluo y avaluo exento predio por tipo, penultima simulacion
select p.id_proceso,
       p.tipo,
       count(*) cnt,
       sum(p.avaluo_total) avaluo,
       sum(p.avaluo_exento) avaluo_exento
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join predio p
        on p.id_proceso = s1.id
 group by p.id_proceso,
       p.tipo
 order by 1, 2;

-- count, avaluo y avaluo exento predio por tipo, ultima simulacion
select p.id_proceso,
       p.tipo,
       count(*) cnt,
       sum(p.avaluo_total) avaluo,
       sum(p.avaluo_exento) avaluo_exento
  from v_ultima_simulacion s2
  join predio p
        on p.id_proceso = s2.id
 group by p.id_proceso,
       p.tipo
 order by 1, 2;

-- diferencias en avaluo total, descartando predios con diferencias en lineas
select p2.tipo, count(*)
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join predio p2
        on p2.id_proceso = s2.id
  join predio p1
        on p1.id_proceso = s1.id
       and p1.rol = p2.rol
       and coalesce(p1.avaluo_total, 0) <> coalesce(p2.avaluo_total, 0)
       -- and coalesce(p1.avaluo_exento, 0) <> coalesce(p2.avaluo_exento, 0)
  left join (select p2.rol
               from v_ultima_simulacion s2
               join proceso s1
                     on s1.simulacion = s2.simulacion - 1
               join linea l2
                     on l2.id_proceso = s2.id
                    and l2.tipo_terreno = 1
               join predio p2
                     on p2.id_proceso = l2.id_proceso
                    and p2.rol = l2.rol
               join linea l1
                     on l1.id_proceso = s1.id
                    and l1.rol = l2.rol
                    and l1.tipo = l2.tipo
                    and l1.num_linea = l2.num_linea
                    and coalesce(l1.avaluo, 1) <> coalesce(l2.avaluo, 1)
              union
             select bc.rol_predio 
               from v_ultima_simulacion s2
               join proceso s1
                     on s1.simulacion = s2.simulacion - 1
               join linea l2
                     on l2.id_proceso = s2.id
                    and l2.tipo_terreno = 1
               join linea l1
                     on l1.id_proceso = s1.id
                    and l1.rol = l2.rol
                    and l1.tipo = l2.tipo
                    and l1.num_linea = l2.num_linea
                    and coalesce(l1.avaluo, 1) <> coalesce(l2.avaluo, 1)
			   join bien_comun bc
                     on bc.id_proceso = l2.id_proceso
                    and bc.rol_bien_comun = l2.rol
              union
             select p.rol_padre
               from v_ultima_simulacion s2
               join proceso s1
                     on s1.simulacion = s2.simulacion - 1
               join linea l2
                     on l2.id_proceso = s2.id
                    and l2.tipo_terreno = 1
               join linea l1
                     on l1.id_proceso = s1.id
                    and l1.rol = l2.rol
                    and l1.tipo = l2.tipo
                    and l1.num_linea = l2.num_linea
                    and coalesce(l1.avaluo, 1) <> coalesce(l2.avaluo, 1)
			   join predio p
                     on p.id_proceso = l2.id_proceso
                    and p.rol = l2.rol
                    and p.tipo = 'PA'
				) dif
        on dif.rol = p2.rol
 where dif.rol is null
 group by p2.tipo;
          
-- correccion de linea (factor_excepcion 0 -> 1)
update linea
   set factor_excepcion_ext = 1
 where id_proceso = 408
   and cod_excepcion_catastro = '00' 
   and factor_excepcion_catastro = 0;

-- lineas con diferencia en avaluo
-- drop table qa.dif_lineas_avaluo;
create table qa.dif_lineas_avaluo as
select l0.id_proceso id_proceso_0,
       l.id_proceso id_proceso_1,
       l.rol,
       l.tipo,
       l.num_linea,
       l0.avaluo avaluo_0,
       l.avaluo avaluo_1
  from v_ultima_simulacion s
  join linea l
        on l.id_proceso = s.id
  join linea l0
        on l0.id_proceso = s.id_catastro
       and l0.rol = l.rol
       and l0.tipo = l.tipo
       and l0.num_linea = l.num_linea
       and coalesce(l0.avaluo, 0) <> coalesce(l.avaluo, 0);

alter table qa.dif_lineas_avaluo add index idx_dlin(rol, tipo, num_linea);

create table qa.dif_lineas_avaluo_excepcion_00 as
select l0.id_proceso id_proceso_0,
       l.id_proceso id_proceso_1,
       l.rol,
       l.tipo,
       l.num_linea,
       l0.factor_excepcion factor_excepcion_0,
       l.factor_excepcion factor_excepcion_1,
       l0.avaluo avaluo_0,
       l.avaluo avaluo_1
  from v_ultima_simulacion s
  join linea l
        on l.id_proceso = s.id
       and l.tipo_terreno = 1 
       and l.cod_excepcion = '00' 
       and l.factor_excepcion < 1
  join linea l0
        on l0.id_proceso = s.id_catastro
       and l0.rol = l.rol
       and l0.tipo = l.tipo
       and l0.num_linea = l.num_linea
       and coalesce(l0.avaluo, 0) <> coalesce(l.avaluo, 0);

alter table qa.dif_lineas_avaluo_excepcion_00 add index idx_dlinexc(rol, tipo, num_linea);

# predios con diferencia en avaluo
-- drop table qa.dif_predios_avaluo;
create table qa.dif_predios_avaluo as
select distinct p.rol, p.tipo
  from v_ultima_simulacion s
  join predio p
        on p.id_proceso = s.id
  join qa.dif_lineas_avaluo d
        on d.rol = p.rol;

alter table qa.dif_predios_avaluo add index idx_dpredios(rol);

-- agregamos padres con diferencias en hijos
insert into qa.dif_predios_avaluo(rol, tipo)
select distinct padre.rol, padre.tipo
  from v_ultima_simulacion s
  join predio p
        on p.id_proceso = s.id
       and p.tipo = 'PA'
  join predio padre
        on padre.id_proceso = s.id
       and padre.tipo = 'RP'
       and padre.rol = p.rol_padre
  join qa.dif_predios_avaluo d
        on d.rol = p.rol;

-- agregamos propiedades con diferencias en bienes comunes
insert into qa.dif_predios_avaluo(rol, tipo)
select distinct padre.rol, padre.tipo
  from v_ultima_simulacion s
  join predio p
        on p.id_proceso = s.id
       and p.tipo = 'BC'
  join bien_comun bc
        on bc.id_proceso = s.id
       and bc.rol_bien_comun = p.rol
  join predio padre
        on padre.id_proceso = s.id
       and padre.tiene_bien_comun = 1
       and padre.rol = bc.rol_predio
  join qa.dif_predios_avaluo d
        on d.rol = p.rol;

# lineas por tipo: total y diferencias en avaluo
select l.tipo,
       count(*) total,
       sum(case when coalesce(l0.avaluo, 0) <> coalesce(l.avaluo, 0) then 1 else 0 end) diferencias
  from v_ultima_simulacion s
  join linea l
        on l.id_proceso = s.id
       -- and not (l.tipo_terreno = 1 and l.cod_excepcion = '00' and l.factor_excepcion < 1)
  join linea l0
        on l0.id_proceso = s.id_catastro
       and l0.rol = l.rol
       and l0.tipo = l.tipo
       and l0.num_linea = l.num_linea
 group by l.tipo
 order by 1;

# diferencias en lineas de terreno, descontando caso excepcional 00 con factor < 1
select count(*)
  from v_ultima_simulacion s
  join linea l
        on l.id_proceso = s.id
       and not (l.tipo_terreno = 1 and l.cod_excepcion = '00' and l.factor_excepcion < 1)
  join linea l0
        on l0.id_proceso = s.id_catastro
       and l0.rol = l.rol
       and l0.tipo = l.tipo
       and l0.num_linea = l.num_linea
       and coalesce(l0.avaluo, 0) <> coalesce(l.avaluo, 0);

# diferencias de avaluo en lineas de terreno
select sum(case when coalesce(l0.avaluo, 0) <> coalesce(l.avaluo, 0) then 1 else 0 end) diferencias,
       sum(case when coalesce(l0.cod_ah, '-') <> coalesce(l.cod_ah, '-') then 1 else 0 end) dif_ah,
       sum(case when coalesce(l0.cod_ah, '-') = coalesce(l.cod_ah, '-') and ah.cod_ah is null then 1 else 0 end) ah_ausente,
       sum(case when coalesce(l0.cod_ah, '-') = coalesce(l.cod_ah, '-') and ah.cod_ah is not null and l0.factor_altura <> l.factor_altura then 1 else 0 end) dif_altura,
       sum(case when coalesce(l0.cod_ah, '-') = coalesce(l.cod_ah, '-') and ah.cod_ah is not null and d.rol is null and l0.factor_excepcion <> l.factor_excepcion then 1 else 0 end) dif_excepcion,
       sum(case when coalesce(l0.cod_ah, '-') = coalesce(l.cod_ah, '-') and ah.cod_ah is not null and l0.factor_frente_fondo <> l.factor_frente_fondo then 1 else 0 end) dif_frente_fondo,
       sum(case when coalesce(l0.cod_ah, '-') = coalesce(l.cod_ah, '-') and ah.cod_ah is not null and l0.factor_superficie <> l.factor_superficie then 1 else 0 end) dif_superficie,
       sum(case when coalesce(l0.cod_ah, '-') = coalesce(l.cod_ah, '-') 
                 and ah.cod_ah is not null 
                 and l0.factor_altura = l.factor_altura
                 and l0.factor_excepcion = l.factor_excepcion
                 and l0.factor_frente_fondo = l.factor_frente_fondo
                 and l0.factor_superficie = l.factor_superficie
                 and l0.factor_corrector_terreno <> l.factor_corrector_terreno 
           then 1 else 0 end) dif_corrector_terreno
  from v_ultima_simulacion s
  join linea l
        on l.id_proceso = s.id
       and l.tipo_terreno = 1
  join linea l0
        on l0.id_proceso = s.id_catastro
       and l0.rol = l.rol
       and l0.tipo = l.tipo
       and l0.num_linea = l.num_linea
  left join area_homogenea ah
        on ah.id_proceso = l.id_proceso
       and ah.cod_comuna = l.cod_comuna
       and ah.cod_ah = l.cod_ah
  left join qa.dif_lineas_avaluo_excepcion_00 d
        on d.rol = l.rol
       and d.num_linea = l.num_linea;

# diferencias de avaluo en lineas de construccion
select count(*) diferencias,
       sum(case when l0.factor_depreciacion <> l.factor_depreciacion then 1 else 0 end) dif_depreciacion
  from v_ultima_simulacion s
  join linea l
        on l.id_proceso = s.id
  join linea l0
        on l0.id_proceso = s.id_catastro
       and l0.rol = l.rol
       and l0.tipo = l.tipo
       and l0.num_linea = l.num_linea
       and l0.avaluo <> l.avaluo
 where l.tipo_construccion = 1
 order by 1;

# predios: total y diferencias en avaluo
select count(*) total,
       sum(case when p.avaluo_terreno <> p.avaluo_terreno_anterior then 1 else 0 end) dif_avaluo_terreno,
       sum(case when p.avaluo_construccion <> p.avaluo_construccion_anterior then 1 else 0 end) dif_avaluo_construccion,
       sum(case when p.avaluo_total <> p.avaluo_total_anterior then 1 else 0 end) dif_avaluo,
       sum(case when p.avaluo_exento <> p.avaluo_exento_anterior then 1 else 0 end) dif_avaluo_exento
  from v_ultima_simulacion s
  join predio p
        on p.id_proceso = s.id
 order by 1;

# predios: total y diferencias en avaluo (yendo al catastro)
select s.id,
       count(*) total,
       sum(case when d.rol is null then 1 else 0 end) total_ok,
       sum(case when coalesce(p.avaluo_terreno_partes, p.avaluo_terreno) <> p0.avaluo_terreno then 1 else 0 end) dif_avaluo_terreno,
       sum(case when coalesce(p.avaluo_terreno_partes, p.avaluo_terreno) <> p0.avaluo_terreno and d.rol is null then 1 else 0 end) dif_avaluo_terreno_ok,
       sum(case when coalesce(p.avaluo_construccion_partes, p.avaluo_construccion) <> p0.avaluo_construccion then 1 else 0 end) dif_avaluo_construccion,
       sum(case when coalesce(p.avaluo_construccion_partes, p.avaluo_construccion) <> p0.avaluo_construccion and d.rol is null then 1 else 0 end) dif_avaluo_construccion_ok,
       sum(case when p.avaluo_total <> p0.avaluo_total then 1 else 0 end) dif_avaluo,
       sum(case when p.avaluo_total <> p0.avaluo_total and d.rol is null then 1 else 0 end) dif_avaluo_ok,
       sum(case when p.avaluo_exento <> p0.avaluo_exento then 1 else 0 end) dif_avaluo_exento,
       sum(case when p.avaluo_exento <> p0.avaluo_exento and d.rol is null then 1 else 0 end) dif_avaluo_exento_ok
  from v_ultima_simulacion s
  join predio p
        on p.id_proceso = s.id
  join predio p0
        on p0.id_proceso = s.id_catastro
       and p0.rol = p.rol
  left join (select distinct rol from qa.dif_predios_avaluo) d
        on d.rol = p.rol
 group by s.id 
 order by 1;

select p.rol,
       p.avaluo_total,
       p0.avaluo_exento,
       p.avaluo_exento
  from v_ultima_simulacion s
  join predio p
        on p.id_proceso = s.id
  join predio p0
        on p0.id_proceso = s.id_catastro
       and p0.rol = p.rol
  left join (select distinct rol from qa.dif_predios_avaluo) d
        on d.rol = p.rol
 where p.avaluo_total = p0.avaluo_total
   and p.avaluo_exento <> p0.avaluo_exento
   and d.rol is null
 order by 1;

select c.nombre_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,       
       p0.avaluo_terreno,
       p.avaluo_terreno,
       p.avaluo_terreno_partes,
       p0.avaluo_construccion,
       p.avaluo_construccion,
       p.avaluo_construccion_partes,
       p0.avaluo_bienes_comunes,
       p.avaluo_bienes_comunes,
       p0.avaluo_global,
       p.avaluo_global,
       p0.avaluo_total,
       p.avaluo_total
  from avaluo20.v_ultima_simulacion s
  join avaluo20.predio p
        on p.id_proceso = s.id
       -- and p.tiene_bien_comun = 1
       and coalesce(p.tiene_bien_comun, 0) = 0
  join avaluo20.comuna c
        on c.cod_comuna = p.cod_comuna
  join avaluo20.predio p0
        on p0.id_proceso = s.id_catastro
       and p0.rol = p.rol
  left join (select distinct rol from qa.dif_predios_avaluo) d
        on d.rol = p.rol
 where d.rol is null
   and coalesce(p.avaluo_terreno_partes, p.avaluo_terreno) = p0.avaluo_terreno
   and coalesce(p.avaluo_construccion_partes, p.avaluo_construccion) = p0.avaluo_construccion
   -- and coalesce(p.avaluo_bienes_comunes, 0) <> coalesce(p0.avaluo_bienes_comunes, 0)
   and coalesce(p.avaluo_bienes_comunes, 0) = coalesce(p0.avaluo_bienes_comunes, 0)
   and coalesce(p.avaluo_total, 0) <> coalesce(p0.avaluo_total, 0)

  -- into outfile 'export/dif_avaluo_bbcc.csv' 
  -- into outfile 'export/dif_avaluo_coprop.csv' 
  into outfile 'export/dif_avaluo_otros.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
