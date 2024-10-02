delete 
  from avl_catastro.predio
 where cod_comuna_cnp = '01101'
   and manzana_cnp = '55555';

-- un predio que ya expiro (vigencia: 1990/1 - 2010/1)
insert into avl_catastro.predio (
    rol_cnp,
    eac,
    eac_base,
    cod_comuna_actual,
    manzana_actual,
    predio_actual,
    tipo,
    cod_destino,
    cod_ubicacion,
    superficie,
    fecha_inicio_vigencia,
    fecha_fin_vigencia,
    avaluo_terreno,
    avaluo_construccion,
    avaluo_total,
    avaluo_exento
)
values(
    '011015555511111',
    16,
    14,
    '01101',
    '55555',
    '11111',
    'IN',
    'H',
    'U',
    500,
    date '1990-01-01',
    date '2010-01-01',
    300000000,
    100000000,
    400000000,
    100000000
);

-- un predio activo (vigencia: 2000 - ...)
insert into avl_catastro.predio (
    rol_cnp,
    eac,
    eac_base,
    cod_comuna_actual,
    manzana_actual,
    predio_actual,
    tipo,
    cod_destino,
    cod_ubicacion,
    superficie,
    fecha_inicio_vigencia,
    avaluo_terreno,
    avaluo_construccion,
    avaluo_total,
    avaluo_exento
)
values(
    '011015555555555',
    16,
    14,
    '01101',
    '55555',
    '55555',
    'IN',
    'H',
    'U',
    500,
    date '2000-01-01',
    300000000,
    100000000,
    400000000,
    100000000
);

-- un predio activo (vigencia: 2000 - ...), con modificaciones en 2002 y 2006
insert into avl_catastro.predio (
    rol_cnp,
    eac,
    eac_base,
    cod_comuna_actual,
    manzana_actual,
    predio_actual,
    tipo,
    cod_destino,
    cod_ubicacion,
    superficie,
    fecha_inicio_vigencia,
    avaluo_terreno,
    avaluo_construccion,
    avaluo_total,
    avaluo_exento
)
values(
    '011015555555556',
    16,
    14,
    '01101',
    '55555',
    '55556',
    'IN',
    'H',
    'U',
    500,
    date '2000-01-01',
    300000000,
    100000000,
    400000000,
    100000000
);

-- select datos planos
select p.rol_cnp,
       p.fecha_insert          f_insert,
       p.fecha_update          f_update,
       p.superficie,
       p.avaluo_terreno        av_terreno,
       p.fecha_inicio_vigencia f_inicio_vigencia,
       p.fecha_fin_vigencia    f_fin_vigencia,
       h.fecha_insert          f_insert_h,
       h.fecha_update          f_update_h,
       h.fecha_inicio_estado   f_inicio_estado,
       h.fecha_fin_estado      f_fin_estado,
       h.superficie            superficie_h,
       h.avaluo_terreno        av_terreno_h
  from avl_catastro.predio p
  left join avl_catastro.predio_historia h
        on h.rol_cnp = p.rol_cnp
 where p.cod_comuna_cnp = '01101'
   and p.manzana_cnp = '55555'
 order by p.rol_cnp,
       h.fecha_inicio_estado,
       h.fecha_insert;

-- modificacion 2002
update avl_catastro.predio
   set superficie = superficie + 200,
       avaluo_terreno = avaluo_terreno + 100000,
       fecha_inicio_estado = date '2002-01-01'
 where rol_cnp = '011015555555556';

-- modificacion 2006
update avl_catastro.predio
   set superficie = superficie + 250,
       avaluo_terreno = avaluo_terreno + 160000,
       fecha_inicio_estado = date '2006-01-01'
 where rol_cnp = '011015555555556';

-- datos de la manzana 01101/55555, vigentes hoy
select rol_cnp,
       fecha_insert,
       fecha_update,
       fecha_inicio_vigencia,
       fecha_fin_vigencia,
       superficie,
       avaluo_terreno
  from avl_catastro.predio
 where cod_comuna_cnp = '01101'
   and manzana_cnp = '55555'
   and fecha_inicio_vigencia <= sysdate
   and (fecha_fin_vigencia is null or sysdate < fecha_fin_vigencia)
 order by rol_cnp;

-- datos de la manzana 01101/55555, vigentes al 2002
select rol_cnp,
       fecha_insert,
       fecha_update,
       fecha_inicio_vigencia,
       fecha_fin_vigencia,
       coalesce(superficie_h, superficie) as superficie,
       coalesce(avaluo_terreno_h, avaluo_terreno) as avaluo_terreno
  from (
select row_number() over (
           partition by p.rol_cnp
           order by h.fecha_fin_estado
       ) rownumber,
       p.rol_cnp,
       p.fecha_insert,
       p.fecha_update,
       p.fecha_inicio_vigencia,
       p.fecha_fin_vigencia,
       h.superficie superficie_h,
       p.superficie,
       h.avaluo_terreno avaluo_terreno_h,
       p.avaluo_terreno
  from avl_catastro.predio p
  left join avl_catastro.predio_historia h
        on h.rol_cnp = p.rol_cnp
       and h.fecha_fin_estado > date '2003-01-01' 
 where p.cod_comuna_cnp = '01101'
   and p.manzana_cnp = '55555'
   and p.fecha_inicio_vigencia <= date '2003-01-01'
   and (p.fecha_fin_vigencia is null or date '2003-01-01' < p.fecha_fin_vigencia)
) t
 where rownumber = 1
 order by rol_cnp;

-- nueva modificacion
update avl_catastro.predio
   set superficie = 700,
       avaluo_terreno = 450000000,
       avaluo_total = 550000000
 where rol_cnp = '011015555555556';
 
-- select historia 
select rol_cnp,
       fecha_historia,
       superficie,
       avaluo_terreno,
       avaluo_total
  from avl_catastro.predio_historia
 order by 1, 2;
