/*
truncate table avl_catastro.historia_predio;

delete 
  from avl_catastro.predio
 where cod_comuna_cnp = '01101'
   and manzana_cnp = '55555';
*/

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
    fecha_fin_vigencia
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
    date '2010-01-01'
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
    fecha_inicio_vigencia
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
    date '2000-01-01'
);

-- un predio activo (vigencia: 2000 - ...), con modificaciones en 2001, 2020 y 2022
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
    fecha_inicio_vigencia
)
values(
    '011015555555556',
    16,
    14,
    '01101',
    '55555',
    '55556',
    'IN',
    'A', -- agricola
    'R', -- rural
    500,
    date '2000-01-01'
);

-- predios
select p.rol_cnp,
       p.cod_ubicacion         ubicacion,
       p.cod_destino           destino,
       p.superficie            superficie,
       p.otro                  otro,
       to_char(p.fecha_inicio_vigencia, 'DD/MM/YYYY') f_inicio_vigencia,
       to_char(p.fecha_fin_vigencia,    'DD/MM/YYYY') f_fin_vigencia,
       to_char(p.fecha_inicio_estado,   'DD/MM/YYYY') f_inicio_estado,
       p.fecha_insert          f_insert,
       p.fecha_update          f_update
  from avl_catastro.predio p
 where p.cod_comuna_cnp = '01101'
   and p.manzana_cnp = '55555'
 order by p.rol_cnp;

-- historia
select rol_cnp,
       cod_ubicacion ubicacion,
       cod_destino   destino,
       superficie,
       otro,
       to_char(fecha_inicio_estado,       'DD/MM/YYYY') f_inicio_estado,
       to_char(fecha_fin_estado,          'DD/MM/YYYY') f_fin_estado,
       to_char(fecha_fin_estado_original, 'DD/MM/YYYY') f_fin_estado_original,
       fecha_insert  f_insert,
       fecha_update  f_update
  from avl_catastro.historia_predio
 where cod_comuna_cnp = '01101'
   and manzana_cnp = '55555'
 order by rol_cnp,
       fecha_inicio_estado,
       fecha_fin_estado,
       fecha_insert;

-- modificacion 2001
update avl_catastro.predio
   set cod_ubicacion = 'U',
       cod_destino = 'W',
       fecha_inicio_estado = date '2001-01-01'
 where rol_cnp = '011015555555556';

-- modificacion 2020
update avl_catastro.predio
   set superficie = 680,
       fecha_inicio_estado = date '2020-01-01'
 where rol_cnp = '011015555555556';

-- modificacion 2022
update avl_catastro.predio
   set superficie = 700,
       otro = 'abc',
       fecha_inicio_estado = date '2022-01-01'
 where rol_cnp = '011015555555556';

-- modificacion 2023
update avl_catastro.predio
   set superficie = 800,
       fecha_inicio_estado = date '2023-01-01'
 where rol_cnp = '011015555555556';

-- modificacion 2010 (antigua!!!)
update avl_catastro.predio
   set cod_destino = 'H',
       otro = 'x',
       fecha_inicio_estado = date '2010-01-01'
 where rol_cnp = '011015555555556';

-- modificacion 2010 (antigua!!!)
call avl_catastro.predio_pkg.update_predio_retroactivo(
     p_rol_cnp            => '011015555555556',
     p_fecha_modificacion => date '2010-01-01',
     p_cod_destino        => 'H',
     p_otro               => 'x'
);

select rol_cnp,
       tipo,
       tipo_sne,
       rol_actual,
       cod_destino,
       otro,
       fecha_inicio_estado,
       fecha_insert,
       fecha_update
  from avl_catastro.predio
 where rol_cnp = '011015555555556';
  
-- datos de la manzana 01101/55555, vigentes
select rol_cnp,
       cod_ubicacion,
       cod_destino,
       superficie,
       otro,
       to_char(fecha_inicio_vigencia, 'DD/MM/YYYY') f_inicio_vigencia,
       to_char(fecha_fin_vigencia, 'DD/MM/YYYY') f_fin_vigencia,
       fecha_insert,
       fecha_update
  from avl_catastro.predio
 where cod_comuna_cnp = '01101'
   and manzana_cnp = '55555'
   and fecha_inicio_vigencia <= sysdate
   and (fecha_fin_vigencia is null or sysdate < fecha_fin_vigencia)
 order by rol_cnp;

-- datos de la manzana 01101/55555, a la fecha indicada
select p.rol_cnp,
       case when h.rol_cnp is null then p.cod_ubicacion         else h.cod_ubicacion         end as ubicacion,
       case when h.rol_cnp is null then p.cod_destino           else h.cod_destino           end as destino,
       case when h.rol_cnp is null then p.superficie            else h.superficie            end as superficie,
       case when h.rol_cnp is null then p.otro                  else h.otro                  end as otro,
       case when h.rol_cnp is null then p.fecha_inicio_vigencia else h.fecha_inicio_vigencia end as f_inicio_vigencia,
       case when h.rol_cnp is null then p.fecha_fin_vigencia    else h.fecha_fin_vigencia    end as f_fin_vigencia,
       case when h.rol_cnp is null then p.fecha_inicio_estado   else h.fecha_inicio_estado   end as f_inicio_estado,
       h.fecha_fin_estado f_fin_estado,
       p.fecha_insert,
       p.fecha_update
  from avl_catastro.predio p
  left join avl_catastro.historia_predio h
        on h.rol_cnp = p.rol_cnp
       and date '2000-01-01' between h.fecha_inicio_estado and h.fecha_fin_estado - 1/24/60/60
 where p.cod_comuna_cnp = '01101'
   and p.manzana_cnp = '55555'
   and date '2000-01-01' between p.fecha_inicio_vigencia and coalesce(p.fecha_fin_vigencia - 1/24/60/60, date '3000-01-01')
 order by p.rol_cnp;

-- ejemplo anterior (predio) ************
/*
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
  left join avl_catastro.historia_predio h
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
  left join avl_catastro.historia_predio h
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
  from avl_catastro.historia_predio
 order by 1, 2;
*/
