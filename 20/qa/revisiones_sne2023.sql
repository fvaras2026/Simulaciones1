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
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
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

select c.nombre_comuna,
       l1.manzana,
       l1.num_predio,
       l1.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       l1.num_linea,
       l1.cod_ah,
       l2.cod_ah
  from proceso s2
  join proceso s1
        on s1.id = 500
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
 where s2.id = 501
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

select count(*)
  from proceso s2
  join proceso s1
        on s1.id = 500
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
       and l2.cod_ah is not null
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and l1.cod_ah is null
 where s2.id = 501;

-- detalle se asigna area homogenea
select c.nombre_comuna,
       l1.manzana,
       l1.num_predio,
       l1.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       l1.num_linea,
       l1.cod_ah,
       l2.cod_ah
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
       -- and l2.cod_ah is not null
       and l2.cod_ah is null
  join comuna c
        on c.cod_comuna = l2.cod_comuna
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       -- and l1.cod_ah is null
       and l1.cod_ah is not null
  join predio p
        on p.id_proceso = l2.id_proceso
       and p.rol = l2.rol
 order by 1, 2, 3;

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

select count(*)
  from proceso s2
  join proceso s1
        on s1.id = 500
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
       and l2.cod_ah is null
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and l1.cod_ah is not null
 where s2.id = 501;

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
       end tipo,
       l2.num_linea,
       l1.cod_excepcion,
       l1.factor_excepcion,
       l2.cod_excepcion,
       l2.factor_excepcion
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
       end tipo,
       l2.num_linea,
       l1.cod_excepcion,
       l1.factor_excepcion,
       l2.cod_excepcion,
       l2.factor_excepcion
  from proceso s2
  join proceso s1
        on s1.id = 500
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
 where s2.id = 501
   and c.nombre_comuna >= 'VILLA'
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

-- detalle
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
       end tipo,
       l2.num_linea,
       l2.cod_ah,
       l1.factor_altura,
       l2.factor_altura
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
       and coalesce(l1.factor_altura, 1) <> coalesce(l2.factor_altura, 1)
  join predio p
        on p.id_proceso = l2.id_proceso
       and p.rol = l2.rol
  join comuna c
        on c.cod_comuna = l2.cod_comuna;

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

-- detalle
select c.nombre_comuna,
       l2.manzana,
       l2.num_predio,
       l2.rol,
       case 
           when p2.tipo = 'BC' then 'bien comun' 
           when p2.tiene_bien_comun = 1 then 'copropiedad' 
           when p2.tipo = 'PA' then 'hijo' 
           when p2.tipo = 'RI' then 'individual' 
           when p2.tipo = 'RP' then 'padre' 
           else p2.tipo
       end tipo,
       l2.num_linea,
       l2.cod_ah,
       l1.superficie,
       l2.superficie,
       l1.factor_superficie,
       l2.factor_superficie
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 2
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and l1.cod_ah = l2.cod_ah
       and coalesce(l1.factor_superficie, 1) <> coalesce(l2.factor_superficie, 1)
  join predio p2
        on p2.id_proceso = l2.id_proceso
       and p2.rol = l2.rol
  join predio p1
        on p1.id_proceso = l1.id_proceso
       and p1.rol = l1.rol
  join comuna c
        on c.cod_comuna = l2.cod_comuna
 order by c.nombre_comuna,
       p2.rol;

-- diferencias en coef frente fondo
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
       and coalesce(l1.factor_frente_fondo, 1) <> coalesce(l2.factor_frente_fondo, 1);

-- detalle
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
       end tipo,
       l2.num_linea,
       l1.factor_frente_fondo,
       l2.factor_frente_fondo
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = 5 -- s2.simulacion - 1
  join linea l2
        on l2.id_proceso = s2.id
       and l2.tipo_terreno = 1
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and l1.cod_ah = l2.cod_ah
       and coalesce(l1.factor_frente_fondo, 1) <> coalesce(l2.factor_frente_fondo, 1)
  join predio p
        on p.id_proceso = l2.id_proceso
       and p.rol = l2.rol
  join comuna c
        on c.cod_comuna = l2.cod_comuna
 order by c.nombre_comuna,
       p.rol
 limit 200;

-- diferencias en coef guia terreno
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
       -- and l1.cod_ah = l2.cod_ah
       and coalesce(l1.factor_guia_terreno, 1) <> coalesce(l2.factor_guia_terreno, 1);

-- detalle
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
       end tipo,
       l2.num_linea,
       l2.cod_ah,
       l1.factor_guia_terreno,
       l2.factor_guia_terreno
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
       and coalesce(l1.factor_guia_terreno, 1) <> coalesce(l2.factor_guia_terreno, 1)
  join predio p
        on p.id_proceso = l2.id_proceso
       and p.rol = l2.rol
  join comuna c
        on c.cod_comuna = l2.cod_comuna
 order by c.nombre_comuna,
       p.rol;

-- diferencias en avaluo (manteniendo AH y factor excepcion)
select l1.tipo, count(*)
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = s2.simulacion - 1
  join linea l2
        on l2.id_proceso = s2.id
       -- and l2.tipo_terreno = 1
  join linea l1
        on l1.id_proceso = s1.id
       and l1.rol = l2.rol
       and l1.tipo = l2.tipo
       and l1.num_linea = l2.num_linea
       and l1.cod_ah = l2.cod_ah
       and l1.superficie = l2.superficie
       and coalesce(l1.factor_altura, 1) = coalesce(l2.factor_altura, 1)
       and coalesce(l1.factor_excepcion, 1) = coalesce(l2.factor_excepcion, 1)
       -- and coalesce(l1.factor_frente_fondo, 1) = coalesce(l2.factor_frente_fondo, 1)
       and coalesce(l1.factor_guia_terreno, 1) = coalesce(l2.factor_guia_terreno, 1)
       and coalesce(l1.factor_superficie, 1) = coalesce(l2.factor_superficie, 1)
       and coalesce(l1.avaluo, 0) <> coalesce(l2.avaluo, 0)
       -- and l1.valor_unitario = l2.valor_unitario
       -- and abs(l2.avaluo - l1.avaluo) / l1.avaluo > 0.001
  join area_homogenea ah1
        on ah1.id_proceso = l1.id_proceso
       and ah1.cod_comuna = l1.cod_comuna
       and ah1.cod_ah = l1.cod_ah
  join area_homogenea ah2
        on ah2.id_proceso = l2.id_proceso
       and ah2.cod_comuna = l2.cod_comuna
       and ah2.cod_ah = l2.cod_ah
       and ah2.valor_uf = ah1.valor_uf
 group by l1.tipo
 order by 1;

-- diferencias en avaluo
select l1.rol,
       l1.num_linea,
       l1.valor_unitario,
       l2.valor_unitario,
       l1.avaluo,
       l2.avaluo,
       (l2.avaluo - l1.avaluo) / l1.avaluo variacion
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
       and l1.superficie = l2.superficie
       and coalesce(l1.factor_altura, 1) = coalesce(l2.factor_altura, 1)
       and coalesce(l1.factor_excepcion, 1) = coalesce(l2.factor_excepcion, 1)
       and coalesce(l1.factor_frente_fondo, 1) = coalesce(l2.factor_frente_fondo, 1)
       and coalesce(l1.factor_guia_terreno, 1) = coalesce(l2.factor_guia_terreno, 1)
       and coalesce(l1.factor_superficie, 1) = coalesce(l2.factor_superficie, 1)
       and coalesce(l1.avaluo, 0) <> coalesce(l2.avaluo, 0)
       -- and abs(l2.valor_unitario - l2.valor_unitario) > 1
       -- and abs(l2.avaluo - l1.avaluo) / l1.avaluo > 0.001
  join area_homogenea ah1
        on ah1.id_proceso = l1.id_proceso
       and ah1.cod_comuna = l1.cod_comuna
       and ah1.cod_ah = l1.cod_ah
  join area_homogenea ah2
        on ah2.id_proceso = l2.id_proceso
       and ah2.cod_comuna = l2.cod_comuna
       and ah2.cod_ah = l2.cod_ah
       and ah2.valor_uf = ah1.valor_uf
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

-- count, avaluo y avaluo exento predio
select p.id_proceso,
       count(*) cnt,
       sum(p.avaluo_total) avaluo
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion in (s2.simulacion - 1, s2.simulacion)
  join contribucion p
        on p.id_proceso = s1.id
       and p.es_futuro = 0 
 group by p.id_proceso
 order by 1;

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
        on s1.simulacion = 5 -- s2.simulacion - 1
  join predio p2
        on p2.id_proceso = s2.id
  join predio p1
        on p1.id_proceso = s1.id
       and p1.rol = p2.rol
       and coalesce(p1.avaluo_total, 0) <> coalesce(p2.avaluo_total, 0)
       -- and coalesce(p1.avaluo_exento, 0) <> coalesce(p2.avaluo_exento, 0)
 group by p2.tipo
;

-- diferencias en avaluo total, descartando predios con diferencias en lineas
select p2.tipo, count(*)
  from v_ultima_simulacion s2
  join proceso s1
        on s1.simulacion = 5 -- s2.simulacion - 1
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
                     on s1.simulacion = 5 -- s2.simulacion - 1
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
                     on s1.simulacion = 5 -- s2.simulacion - 1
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
                     on s1.simulacion = 5 -- s2.simulacion - 1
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

select max(id) from proceso;

select pre.cod_comuna,
       pre.manzana,
       pre.num_predio,
       coalesce(cct.cuota2_concepto, ' ') concepto_ant,
       coalesce(cnt.cuota1_concepto, cnt.cuota1_concepto_calc, ' ') concepto1,
       coalesce(cnt.cuota2_concepto, cnt.cuota2_concepto_calc, ' ') concepto2       
  from proceso s
  join predio pre
        on pre.id_proceso = s.id
  join avaluo20.contribucion cnt -- contribuciones simulacion
        on cnt.id_proceso = s.id
       and cnt.rol = pre.rol
  left join avaluo20.contribucion cct -- contribuciones catastro (vigente)
        on cct.id_proceso = s.id_catastro
       and cct.rol = pre.rol
 where s.id = 437
   and cct.cuota2_concepto is null;

select *
  from qa.v_param;
  
select prc.id_proceso,
       pre.id_proceso,
       prc.rol,
       prc.cod_ah,
       pre.cod_ah
  from avaluo20.proceso_export exp
  join avaluo20.proceso sco -- proceso contribuciones
        on sco.id = exp.id_proceso
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       and pre.ano_vigencia_desde < eac.ano
       and pre.cod_comuna = '05406'
       and pre.manzana = '00005'
       and pre.num_predio = '00015'
  join avaluo20.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.rol = pre.rol
 where sco.id = 437
   -- and prc.cod_ah is not null
   ;
   
select prc.id_proceso,
       pre.id_proceso,
       prc.rol,
       prc.cod_ah,
       pre.cod_ah
  from avaluo20.proceso_export exp
  join avaluo20.proceso pro
        on pro.id = exp.id_proceso
  join avaluo20.predio pre
        on pre.id_proceso = pro.id
       -- and pre.ano_vigencia_desde < eac.ano
  join avaluo20.predio prc -- predio catastro
        on prc.id_proceso = pro.id_catastro
       and prc.rol = pre.rol
  join avaluo20.eac eaa -- eac anterior
        on eaa.eac = prc.eac_base
  left join avaluo20.comuna cmn
        on cmn.cod_comuna = pre.cod_comuna
  left join avaluo20.direccion_regional dre
        on dre.cod_direccion_regional = cmn.cod_direccion_regional
  left join avaluo20.destino dep 
        on dep.cod_destino = pre.cod_destino
  left join avaluo20.caso_excepcional cex
        on cex.cod_excepcion = pre.cod_excepcion
  left join avaluo20.contribucion cnt
        on cnt.id_proceso = pro.id 
       and cnt.rol = pre.rol 
  left join avaluo20.cambio_moneda cma -- cambio moneda anterior
        on cma.moneda1 = eaa.moneda
       and cma.moneda2 = pro.moneda
  left join avaluo20.cambio_moneda cms -- cambio moneda simulado
        on cms.moneda1 = eac.moneda
       and cms.moneda2 = pro.moneda

  left join avaluo20.bien_comun bc1
        on bc1.id_proceso = pro.id
       and bc1.rol_predio = pre.rol
  left join avaluo20.predio b1
        on b1.id_proceso = pro.id
       and b1.rol = bc1.rol_bien_comun
       and b1.tipo = 'BC'
  left join avaluo20.bien_comun bc1p
        on bc1p.id_proceso = pro.id
       and bc1p.rol_predio = pre.rol
       and bc1p.rol_bien_comun < bc1.rol_bien_comun

  left join avaluo20.bien_comun bc2
        on bc2.id_proceso = pro.id
       and bc2.rol_predio = pre.rol
       and bc2.rol_bien_comun > bc1.rol_bien_comun
  left join avaluo20.predio b2
        on b2.id_proceso = pro.id
       and b2.rol = bc2.rol_bien_comun
       and b2.tipo = 'BC'
  left join avaluo20.bien_comun bc2p
        on bc2p.id_proceso = pro.id
       and bc2p.rol_predio = pre.rol
       and bc2p.rol_bien_comun <> bc1.rol_bien_comun
       and bc2p.rol_bien_comun < bc2.rol_bien_comun

 where bc1p.rol_bien_comun is null
   and bc2p.rol_bien_comun is null;

-- variacion contribucion neta
select -- s.id,
       round(s.simulacion) simulacion,
       t.tasa1 tasa,
       0.6 factor_ajuste_terreno,
       count(*) num_predios,
       sum(case when c0.cuota_sobretasa > 0 then 1 else 0 end) predios_sobretasa_vigente,
       sum(case when c.cuota_sobretasa > 0 then 1 else 0 end) predios_sobretasa,
       -- sum(round(p0.avaluo_total * 1.071)) avaluo_vigente_orig,
       sum(c0.avaluo_total) avaluo_vigente,
       -- sum(round(p.avaluo_total * 1.071)) avaluo_orig,
       sum(c.avaluo_total) avaluo,
       sum(c.cuota_comparacion) sum_cuota_comparacion,
       sum(c.cuota_neta1) sum_cuota_neta,
       -- round(100 * (sum(c.cuota_neta1) / sum(c.cuota_comparacion) - 1), 2) as porcentaje_variacion
       0 as dif1,
       0 as var1,
       sum(c0.cuota_neta2) sum_cuota_neta_vigente,
       sum(c0.cuota_adicional) sum_cuota_adicional_vigente,
       sum(c.cuota_adicional) sum_cuota_adicional,
       sum(c0.cuota_sobretasa) sum_cuota_sobretasa_vigente,
       sum(c.cuota_sobretasa) sum_cuota_sobretasa,
       sum(case when c0.cuota_neta2 < c0.cuota_sin_alza_gradual then 1 else 0 end) predios_con_ag_vigente,
       sum(case when c.cuota_neta1 < c.cuota_sin_alza_gradual then 1 else 0 end) predios_con_ag
  from proceso s
  join avaluo20.eac
        on eac.eac = s.eac
  left join proceso_tasa_2 t
        on t.id_proceso = s.id
       and t.cod_destino is null
       and t.cod_comuna is null
       and t.es_final = 1
  join contribucion c
        on c.id_proceso = s.id
  join predio p
        on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
       and p.rol = c.rol
       and p.ano_vigencia_desde < eac.ano
  left join contribucion c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = c.rol
  -- left join predio p0
  --       on p0.id_proceso = s.id_catastro
  --      and p0.rol = p.rol
 where s.id in (445, 447, 448, 449, 450, 451)
 group by s.id,
       s.simulacion,
       t.tasa1
 order by s.simulacion;

select *
  from brtmpnosne
 where id_proceso in (-1, 415, 442)
   and rol = '092010302100071';

select id,
       cnt,
       contrib_neta2_vigente_ajust
  from v_impacto_nac;
  
select count(*),
       sum(c0.cuota_neta1),
       sum(c0.cuota_neta2),
       sum(round(c0.cuota_neta1 * 1.071)),
       sum(round(c0.cuota_neta2 * 1.071))
  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
  join avaluo20.predio p
        on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
       and p.ano_vigencia_desde < eac.ano
       and p.tipo not in ('PA', 'BC') 
       -- and p.num_predio < '70000' -- esto hace Informatica, en lugar de lo anterior
  join avaluo20.contribucion c
        on c.id_proceso = s.id
       and c.rol = p.rol
  left join avaluo20.contribucion c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = p.rol
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda;

select id_proceso,
       count(*),
       sum(cuota_comparacion)
  from contribucion
 where id_proceso between 440 and 449
 group by id_proceso;

select id_proceso,
       rol,
       avaluo_total_anterior,
       avaluo_total,
       avaluo_exento_anterior,
       avaluo_exento
  from predio
 where id_proceso in (438, 445, 448)
   and rol = '011010005700039';
 
select id_proceso,
       rol,
       avaluo_total_anterior,
       avaluo_total,
       avaluo_exento,
       cuota_sin_alza_gradual_anterior_mbase,
       cuota_sin_alza_gradual_anterior,
       cuota_sin_alza_gradual,
       cuota_neta1_calc,
       cuota_neta1_ext,
       cuota_neta2_ext,
       cuota_neta1,
       cuota_neta2,
       cuota_comparacion
  from contribucion
 where id_proceso in (438, 445, 448)
   and rol = '011010005700039'
   -- and rol = '011010002200028'
   ;
   
select *
  from qa.v_param;
  
select id_proceso,
       rol,
       avaluo_total,
       avaluo_exento
  from predio
 where id_proceso = 438;

select id_proceso,
       rol,
       avaluo_total,
       avaluo_exento,
       cuota_sin_alza_gradual_anual,
       cuota_sin_alza_gradual
  from contribucion
 where id_proceso = 438
   and avaluo_exento > 0
   and avaluo_total > avaluo_exento;
 
select piso_avaluo_tasa1_mbase,
       piso_avaluo_tasa1,
	   piso_avaluo_tasa2_mbase,
	   piso_avaluo_tasa2,
       cuota_base_minima_mbase,
       cuota_base_minima
  from contribucion
 where id_proceso = 450;

select *
  from qa.v_casos_contribuciones;
  
select id_proceso,
       rol,
       avaluo_total_anterior,
       avaluo_exento_anterior,
       avaluo_total,
       avaluo_exento,
       cuota_neta1,
       cuota_neta2,
       cuota_sobretasa,
       cuota_sin_alza_gradual,
       cuota_comparacion
  from contribucion
 where id_proceso in (438, 448)
   and rol = '011010005700039'
 order by id_proceso;

select id_proceso,
       simulacion,
       cuota_comparacion,
       cuota_sin_alza_gradual,
       100 * (cuota_sin_alza_gradual / cuota_comparacion - 1) variacion
  from (
select c.id_proceso,
       round(s.simulacion) simulacion,
       sum(c.cuota_comparacion) cuota_comparacion,
       sum(c.cuota_sin_alza_gradual) cuota_sin_alza_gradual,
       count(*) cnt
  from contribucion c
  join proceso s
        on s.id = c.id_proceso
 where c.id_proceso in (512, 513, 514, 515, 516, 517, 519, 520, 521, 522, 523)
   and c.es_futuro = 0
 group by c.id_proceso) t
 order by 1;

select id id_proceso,
       simulacion,
       avaluo_vigente,
       avaluo_simulado,
       100 * (avaluo_simulado / avaluo_vigente - 1) variacion_avaluo,
       cuota_comparacion,
       cuota_sin_alza_gradual,
       100 * (cuota_sin_alza_gradual / cuota_comparacion - 1) variacion_alza_gradual,
       cuota_neta,
       100 * (cuota_neta / cuota_comparacion - 1) variacion_contr_neta
  from (
select s.id,
       round(s.simulacion) simulacion,
       sum(p.avaluo_total_anterior) avaluo_vigente,
       sum(p.avaluo_total) avaluo_simulado,
       sum(c.cuota_comparacion) cuota_comparacion,
       sum(c.cuota_sin_alza_gradual) cuota_sin_alza_gradual,
       sum(c.cuota_neta1) cuota_neta,
       count(*) cnt
  from v_ultima_simulacion s
  join contribucion c
        on c.id_proceso = s.id
       and c.es_futuro = 0
  join predio p
        on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
       and p.rol = c.rol
 group by s.id) t
 order by 1;

select rol,
       id_proceso,
       avaluo_total,
       avaluo_exento
  from predio
 where id_proceso in (473, 476)
 order by 1, 2;

select p1.rol,
       p1.avaluo_total,
       p2.avaluo_total,
       p1.avaluo_exento,
       p2.avaluo_exento
  from predio p1
  join predio p2
        on p2.id_proceso = 477
       and p2.rol = p1.rol 
 where p1.id_proceso = 473
   and p1.avaluo_total <> p2.avaluo_total
 order by 1, 2;

 select p1.rol,
       p1.avaluo_total,
       p2.avaluo_total,
       p1.avaluo_exento,
       p2.avaluo_exento
  from contribucion p1
  join contribucion p2
        on p2.id_proceso = 477
       and p2.rol = p1.rol 
 where p1.id_proceso = 474
   and p1.cuota_neta1 <> p2.cuota_neta1
 order by 1, 2;

select rol,
       trim(propietario),
       -- direccion,
       direccion_postal
  from predio
 where id_proceso = 500
   and propietario like 'MONTANER MONTANER HECTOR ALFREDO%';
   
update predio
   set direccion_postal = 'BADEN POWER 3897 P/ANCHA, VALLE/V'
 where id_proceso = 500
   and rol = '053010216500031';
   
select p.rol,
       -- p.tipo,
       -- p.ano_vigencia_desde,
       round(s.simulacion) simulacion,
       p.avaluo_terreno,
       p.avaluo_construccion,
       p.avaluo_bienes_comunes,
       p.avaluo_global,
       p.avaluo_total
  from proceso s
  join predio p on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
 where s.id in (496, 500, 520, 521)
   and p.rol in ('055070029200065',
                 '055070029200067',
                 '055070029200069')
 order by p.rol, p.id_proceso;

select p.rol,
       p.tipo,
       p.num_linea,
       round(s.simulacion) simulacion,
       p.superficie,
       p.avaluo
  from proceso s
  join linea p on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
 where s.id in (496, 500, 520, 521)
   and p.rol in ('055070029200065');
   
select rol,
       avaluo_total_ext
  from predio
 where id_proceso = 500;
   
select c.rol,
       round(s.simulacion) simulacion,
       c.avaluo_total,
       c.avaluo_exento,
       c.tasa1,
       c.cuota_sin_alza_gradual,
       c.cuota_comparacion,
       c.cuota_neta1
  from proceso s
  join contribucion c on c.id_proceso = s.id
 where s.id in (496, 520)
   and c.rol in ('042030005600176',
                 '042030005600181',
                 '082050063200004')
 order by c.rol, c.id_proceso;

select rol,
       id_proceso,
       tasa1,
       cuota_sin_alza_gradual,
       cuota_neta1
  from contribucion c
 where id_proceso in (520, 521)
   and c.rol in ('042030005600176',
                 '042030005600181',
                 '082050063200004')
 order by 1, 2;

select rol,
       id_proceso,
       cuota_comparacion
  from contribucion
 where id_proceso in (521, 522)
   and rol = '041010266400005';
   
select rol,
       id_proceso,
       cuota_comparacion
  from contribucion
 where id_proceso in (521, 522)
   and rol = '041010266400005';