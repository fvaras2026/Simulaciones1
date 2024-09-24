delete 
  from avl_catastro.predio
 where cod_comuna_cnp = '01101'
   and manzana_cnp = '55555';

-- un predio que ya expiro (vigencia: 1990/1 - 2010/1)
insert into avl_catastro.predio (
    rol_cnp,
    fecha_creacion,
    eac,
    eac_base,
    cod_comuna_actual,
    manzana_actual,
    predio_actual,
    tipo,
    cod_destino,
    cod_ubicacion,
    superficie,
    semestre_vigencia_desde,
    semestre_vigencia_hasta,
    avaluo_terreno,
    avaluo_construccion,
    avaluo_total,
    avaluo_exento
)
values(
    '011015555511111',
    date '1990-01-01',
    16,
    14,
    '01101',
    '55555',
    '11111',
    'IN',
    'H',
    'U',
    500,
    19901,
    20101,
    300000000,
    100000000,
    400000000,
    100000000
);

-- un predio activo (vigencia: 2000 - ...)
insert into avl_catastro.predio (
    rol_cnp,
    fecha_creacion,
    eac,
    eac_base,
    cod_comuna_actual,
    manzana_actual,
    predio_actual,
    tipo,
    cod_destino,
    cod_ubicacion,
    superficie,
    semestre_vigencia_desde,
    avaluo_terreno,
    avaluo_construccion,
    avaluo_total,
    avaluo_exento
)
values(
    '011015555555555',
    date '2000-01-01',
    16,
    14,
    '01101',
    '55555',
    '55555',
    'IN',
    'H',
    'U',
    500,
    20001,
    300000000,
    100000000,
    400000000,
    100000000
);

-- un predio activo (vigencia: 2000 - ...), con una modificacion en 2006
insert into avl_catastro.predio (
    rol_cnp,
    fecha_creacion,
    fecha_modificacion,
    eac,
    eac_base,
    cod_comuna_actual,
    manzana_actual,
    predio_actual,
    tipo,
    cod_destino,
    cod_ubicacion,
    superficie,
    semestre_vigencia_desde,
    avaluo_terreno,
    avaluo_construccion,
    avaluo_total,
    avaluo_exento
)
values(
    '011015555555556',
    date '2000-01-01',
    date '2006-01-01',
    16,
    14,
    '01101',
    '55555',
    '55556',
    'IN',
    'H',
    'U',
    500,
    20001,
    300000000,
    100000000,
    400000000,
    100000000
);

insert into avl_catastro.predio_historia (
    rol_cnp,
    fecha_historia,
    cod_comuna_cnp,
    manzana_cnp,
    predio_cnp,
    eac,
    eac_base,
    rol_actual,
    cod_comuna_actual,
    manzana_actual,
    predio_actual,
    tipo,
    cod_destino,
    cod_ubicacion,
    superficie,
    semestre_vigencia_desde,
    avaluo_terreno,
    avaluo_construccion,
    avaluo_total,
    avaluo_exento
)
values(
    '011015555555556',
    date '2003-01-01',
    '01101',
    '55555',
    '55556',
    16,
    14,
    '011015555555556',
    '01101',
    '55555',
    '55556',
    'IN',
    'H',
    'U',
    300,
    20001,
    100000000,
    100000000,
    200000000,
    100000000
);

insert into avl_catastro.predio_historia (
    rol_cnp,
    fecha_historia,
    cod_comuna_cnp,
    manzana_cnp,
    predio_cnp,
    eac,
    eac_base,
    rol_actual,
    cod_comuna_actual,
    manzana_actual,
    predio_actual,
    tipo,
    cod_destino,
    cod_ubicacion,
    superficie,
    semestre_vigencia_desde,
    avaluo_terreno,
    avaluo_construccion,
    avaluo_total,
    avaluo_exento
)
values(
    '011015555555556',
    date '2006-01-01',
    '01101',
    '55555',
    '55556',
    16,
    14,
    '011015555555556',
    '01101',
    '55555',
    '55556',
    'IN',
    'H',
    'U',
    400,
    20001,
    200000000,
    100000000,
    300000000,
    100000000
);

-- todos los datos de la manzana 01101/55555
select rol_cnp,
       fecha_creacion,
       fecha_modificacion,
       semestre_vigencia_desde,
       semestre_vigencia_hasta,
       superficie,
       avaluo_terreno,
       avaluo_construccion,
       avaluo_total
  from avl_catastro.predio
 where cod_comuna_cnp = '01101'
   and manzana_cnp = '55555';

-- datos de la manzana 01101/55555, vigentes hoy
select rol_cnp,
       fecha_creacion,
       fecha_modificacion,
       semestre_vigencia_desde,
       semestre_vigencia_hasta,
       superficie,
       avaluo_terreno,
       avaluo_construccion,
       avaluo_total
  from avl_catastro.predio
 where cod_comuna_cnp = '01101'
   and manzana_cnp = '55555'
   and (semestre_vigencia_desde is null or trunc(semestre_vigencia_desde / 10) <= extract(year from sysdate))
   and (semestre_vigencia_hasta is null or extract(year from sysdate) < trunc(semestre_vigencia_hasta / 10));

-- datos de la manzana 01101/55555, vigentes al 2002
select rol_cnp,
       fecha_creacion,
       fecha_modificacion,
       fecha_historia,
       semestre_vigencia_desde,
       semestre_vigencia_hasta,
       coalesce(superficie_h, superficie) as superficie,
       coalesce(avaluo_terreno_h, avaluo_terreno) as avaluo_terreno,
       coalesce(avaluo_construccion_h, avaluo_construccion) as avaluo_construccion,
       coalesce(avaluo_total_h, avaluo_total) as avaluo_total
  from (
select row_number() over (
           partition by p.rol_cnp
           order by h.fecha_historia
       ) rn,
       p.rol_cnp,
       p.fecha_creacion,
       p.fecha_modificacion,
       p.semestre_vigencia_desde,
       p.semestre_vigencia_hasta,
       h.fecha_historia,
       h.superficie superficie_h,
       p.superficie,
       h.avaluo_terreno avaluo_terreno_h,
       p.avaluo_terreno,
       h.avaluo_construccion avaluo_construccion_h,
       p.avaluo_construccion,
       h.avaluo_total avaluo_total_h,
       p.avaluo_total
  from avl_catastro.predio p
  left join avl_catastro.predio_historia h
        on h.rol_cnp = p.rol_cnp
       and h.fecha_historia > date '2002-01-01' 
 where p.cod_comuna_cnp = '01101'
   and p.manzana_cnp = '55555'
   and (p.semestre_vigencia_desde is null or trunc(p.semestre_vigencia_desde / 10) <= 2002)
   and (p.semestre_vigencia_hasta is null or 2002 < trunc(p.semestre_vigencia_hasta / 10))
) t
 where rn = 1
 order by rol_cnp;
