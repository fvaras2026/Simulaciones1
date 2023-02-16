-- diferencias
select l.rol,
       l.rol_actual,
       l.num_linea,
       l.factor_superficie_1,
       l.factor_superficie_2
  from sim_linea_comp l
 where l.factor_superficie_1 != l.factor_superficie_2
   and l.tipo_terreno = 1;

select count(*)
  from sim_linea_comp l
 where l.factor_superficie_1 != l.factor_superficie_2
   and l.tipo_terreno = 1;

-- caso general
select p.rol_actual,
       p.cod_comuna_actual,
       p.tipo,
       case when pbc.rol_predio is null then 0 else 1 end tiene_bien_comun,
       l.cod_ah,
       l.superficie,
       a.superficie_maxima,
       s.factor_pc,
       l.factor_superficie,
       li.factor_superficie factor_superficie_i
  from sim_linea l
  join sim_linea li
        on li.id_simulacion = 34
       and li.rol = l.rol
       and li.tipo_terreno = 1
       and li.num_linea = l.num_linea 
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol 
  join simulacion s 
        on s.id = l.id_simulacion
  left join area_homogenea a
        on a.id_simulacion = l.id_simulacion
       and a.cod_comuna = p.cod_comuna_actual
       and a.cod_ah = l.cod_ah
  left join sim_participacion_bien_comun pbc
        on pbc.id_simulacion = l.id_simulacion
       and pbc.rol_predio = p.rol
  left join factor_superficie fs
        on fs.id_simulacion = l.id_simulacion
       and fs.cod_comuna = p.cod_comuna_actual
       and fs.cod_ah = l.cod_ah
 where l.id_simulacion = 37
   and l.tipo_terreno = 1
   and l.factor_superficie != li.factor_superficie
   and fs.id_simulacion is null
   /* and l.rol in (
           '023010095300032',
           '041010265600001',
           '055020019000001',
           '061090052800150',
           '084010200000047',
           '151520963200002') */
 order by l.rol
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/analisis/coef_superficie_general.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';
 ;

-- # lineas con calculo general (sin factor de superficie para AH): 34
select count(*)
  from sim_linea l
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol 
  left join factor_superficie fs
        on fs.id_simulacion = l.id_simulacion
       and fs.cod_comuna = p.cod_comuna_actual
       and fs.cod_ah = l.cod_ah
 where l.id_simulacion = 44
   and l.tipo_terreno = 1
   and fs.id_simulacion is null;

-- # lineas con calculo general (sin factor de superficie para AH), y diferencias en calculo: 0
select count(*)
  from sim_linea l
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol 
  join sim_linea li
        on li.id_simulacion = 43
       and li.rol = l.rol
       and li.tipo_terreno = 1
       and li.num_linea = l.num_linea 
  left join factor_superficie fs
        on fs.id_simulacion = l.id_simulacion
       and fs.cod_comuna = p.cod_comuna_actual
       and fs.cod_ah = l.cod_ah
 where l.id_simulacion = 44
   and l.tipo_terreno = 1
   and fs.id_simulacion is null
   and l.factor_superficie != li.factor_superficie;

select p.rol_actual,
       p.cod_comuna_actual,
       p.tipo,
       case when pbc.rol_predio is null then 0 else 1 end tiene_bien_comun,
       l.cod_ah,
       l.superficie,
       a.superficie_maxima,
       s.factor_pc,
       l.factor_superficie,
       li.factor_superficie factor_superficie_i,
       abs(l.factor_superficie - li.factor_superficie) dif
  from _factor_superficie _fs
  join sim_linea l
        on l.id_simulacion = 38
       and l.rol = _fs.rol
       and l.tipo_terreno = 1
       and l.num_linea = _fs.num_linea 
  join sim_linea li
        on li.id_simulacion = 39
       and li.rol = l.rol
       and li.tipo_terreno = 1
       and li.num_linea = l.num_linea 
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol 
  join simulacion s 
        on s.id = l.id_simulacion
  left join area_homogenea a
        on a.id_simulacion = l.id_simulacion
       and a.cod_comuna = p.cod_comuna_actual
       and a.cod_ah = l.cod_ah
  left join sim_participacion_bien_comun pbc
        on pbc.id_simulacion = l.id_simulacion
       and pbc.rol_predio = p.rol
  left join factor_superficie fs
        on fs.id_simulacion = l.id_simulacion
       and fs.cod_comuna = p.cod_comuna_actual
       and fs.cod_ah = l.cod_ah
 where _fs.marca = '1'
   and fs.id_simulacion is null
 order by abs(l.factor_superficie - li.factor_superficie) desc,
       l.rol,
       l.num_linea
/*  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/analisis/coef_superficie_general.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n'
*/
 ;

-- update partes sin padre
update _factor_superficie _fs
  left join sim_predio_compuesto pc
        on pc.id_simulacion = 44
	   and pc.rol_parte = _fs.rol
  left join sim_predio p
        on p.id_simulacion = 44
	   and p.rol = pc.rol_predio
   set _fs.situacion = 'predio padre no existe'
 where _fs.tipo = 'PA'
   and _fs.situacion is null
   and p.rol is null;

update _factor_superficie _fs
  join sim_predio_compuesto pc
        on pc.id_simulacion = 44
	   and pc.rol_parte = _fs.rol
  join sim_predio p
        on p.id_simulacion = 44
	   and p.rol = pc.rol_predio
       and p.tipo != 'RP'
   set _fs.situacion = 'predio padre no es padre'
 where _fs.tipo = 'PA'
   and _fs.situacion is null;

-- errores, sin rango
select c.nombre_comuna,
       substr(p.rol_actual, 6, 5) manzana,
       substr(p.rol_actual, 11, 5) predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'parte' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'compuesto' 
           else p.tipo
       end tipo,
       pc.rol_predio padre,
       l.num_linea,
       l.superficie,
       l.cod_ah,
       l.factor_superficie,
       li.factor_superficie factor_superficie_i,
       abs(l.factor_superficie - li.factor_superficie) diferencia,
       _fs.situacion
  from _factor_superficie _fs
  join sim_linea l
        on l.id_simulacion = 44
       and l.rol = _fs.rol
       and l.tipo_terreno = 1
       and l.num_linea = _fs.num_linea 
  join sim_linea li
        on li.id_simulacion = 43
       and li.rol = l.rol
       and li.tipo_terreno = 1
       and li.num_linea = l.num_linea 
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol 
  left join sim_predio_compuesto pc
        on pc.id_simulacion = l.id_simulacion
       and pc.rol_parte = l.rol 
  join comuna c
        on c.cod_comuna = p.cod_comuna_actual
  join simulacion s 
        on s.id = l.id_simulacion
  left join area_homogenea a
        on a.id_simulacion = l.id_simulacion
       and a.cod_comuna = p.cod_comuna_actual
       and a.cod_ah = l.cod_ah
 where _fs.situacion is not null
 order by c.nombre_comuna,
       substr(p.rol_actual, 6, 5),
       substr(p.rol_actual, 11, 5),
       l.num_linea
/*  into outfile 'export/qa/coef_superficie.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n'
*/
       ;

-- errores, con rango
select c.nombre_comuna,
       substr(p.rol_actual, 6, 5) manzana,
       substr(p.rol_actual, 11, 5) predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'parte' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'compuesto' 
           else p.tipo
       end tipo,
       pc.rol_predio padre,
       l.num_linea,
       l.superficie,
       p.superficie_agregada,
       l.cod_ah,
       a.superficie_maxima,
       fs.superficie_desde,
       coalesce(fs.superficie_hasta, 999999999),
       fs.factor,
       0 valor_en_rango,
       0 acumulado,
       0 final,
       l.factor_superficie,
       li.factor_superficie factor_superficie_i
  from _factor_superficie _fs
  join sim_linea l
        on l.id_simulacion = 44
       and l.rol = _fs.rol
       and l.tipo_terreno = 1
       and l.num_linea = _fs.num_linea 
  join sim_linea li
        on li.id_simulacion = 43
       and li.rol = l.rol
       and li.tipo_terreno = 1
       and li.num_linea = l.num_linea 
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol 
  left join sim_predio_compuesto pc
        on pc.id_simulacion = l.id_simulacion
       and pc.rol_parte = l.rol 
  join comuna c
        on c.cod_comuna = p.cod_comuna_actual
  join simulacion s 
        on s.id = l.id_simulacion
  left join area_homogenea a
        on a.id_simulacion = l.id_simulacion
       and a.cod_comuna = p.cod_comuna_actual
       and a.cod_ah = l.cod_ah
  join factor_superficie fs
        on fs.id_simulacion = l.id_simulacion
       and fs.cod_comuna = p.cod_comuna_actual
       and fs.cod_ah = l.cod_ah
 where _fs.situacion is null
 order by c.nombre_comuna,
       substr(p.rol_actual, 6, 5),
       substr(p.rol_actual, 11, 5),
       l.num_linea,
       fs.superficie_desde
/*  into outfile 'export/qa/coef_superficie.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n'
*/
       ;

select *
  from _factor_superficie _fs
  join sim_linea l
        on l.id_simulacion = 44
       and l.rol = _fs.rol
       and l.tipo_terreno = 1
       and l.num_linea = _fs.num_linea 
  join sim_linea li
        on li.id_simulacion = 43
       and li.rol = l.rol
       and li.tipo_terreno = 1
       and li.num_linea = l.num_linea 
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol 
  join simulacion s 
        on s.id = l.id_simulacion
 where _fs.situacion is null
   and _fs.rol = '012010720000001';

-- datos calculo
select p.id_simulacion,
       p.rol,
       p.rol_actual,
       p.cod_comuna_actual,
       l.cod_ah,
       p.superficie superficie_predio,
       l.superficie,
       l.factor_superficie_general,
       l.factor_superficie_particular,
       l.factor_superficie,
       a.superficie_maxima,
       fs.superficie_desde,
       fs.superficie_hasta,
       fs.factor
  from sim_linea l
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol 
  left join area_homogenea a
        on a.id_simulacion = l.id_simulacion
       and a.cod_comuna = p.cod_comuna_actual
       and a.cod_ah = l.cod_ah
  left join factor_superficie fs
        on fs.id_simulacion = l.id_simulacion
       and fs.cod_comuna = p.cod_comuna_actual
       and fs.cod_ah = l.cod_ah
 where l.id_simulacion in (17, 29)
   and l.rol = '012010730000031'
   and l.num_linea = 1
   and l.tipo_terreno = 1
 order by fs.superficie_desde;

select rol,
       rol_actual,
       cod_comuna,
       cod_comuna_actual,
       factor_superficie_1,
       factor_superficie_2
  from sim_linea_comp lc
 where lc.factor_superficie_1 != lc.factor_superficie_2;
 
select p.id_simulacion,
       p.rol,
       p.rol_actual,
       p.cod_comuna_actual,
       l.cod_ah,
       p.superficie superficie_predio,
       l.superficie,
       l.factor_superficie_general,
       l.factor_superficie_particular,
       l.factor_superficie,
       a.superficie_maxima,
       fs.superficie_desde,
       fs.superficie_hasta,
       fs.factor
  from sim_linea l
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol 
  left join area_homogenea a
        on a.id_simulacion = l.id_simulacion
       and a.cod_comuna = p.cod_comuna_actual
       and a.cod_ah = l.cod_ah
  left join factor_superficie fs
        on fs.id_simulacion = l.id_simulacion
       and fs.cod_comuna = p.cod_comuna_actual
       and fs.cod_ah = l.cod_ah
 where l.id_simulacion in (34, 37)
   and l.tipo_terreno = 1
   and l.rol in (
           '023010095300032',
           '041010265600001',
           '055020019000001',
           '061090052800150',
           '084010200000047',
           '151520963200002')
 order by 
       l.id_simulacion,
       l.rol,
       fs.superficie_desde;

-- -----------------
drop table _factor_superficie;
create table _factor_superficie as
select l.rol,
       p.cod_comuna_actual,
       p.tipo,
       l.num_linea,
       p.superficie,
       p.superficie_agregada,
       ah.cod_ah,
       ah.superficie_maxima,
       c.factor_superficie_1,
       c.factor_superficie_2
  from sim_linea_comp c
  left join sim_linea l
        on l.id_simulacion = 44
       and l.rol = c.rol
       and l.tipo_terreno = 1
       and l.num_linea = c.num_linea
  left join sim_predio p
        on p.id_simulacion = 44
       and p.rol = c.rol
  left join area_homogenea ah
        on ah.id_simulacion = 44
       and ah.cod_ah = l.cod_ah
       and ah.cod_comuna = l.cod_comuna
 where c.factor_superficie_1 != c.factor_superficie_2;

select count(*) from _factor_superficie;

drop table _factor_superficie;
create table _factor_superficie as
select a.rol,
       p.cod_comuna_actual,
       p.tipo,
       a.num_linea,
       p.superficie,
       p.superficie_agregada,
       ah.cod_ah,
       ah.superficie_maxima,
       a.factor_superficie factor_superficie_1,
       i.factor_superficie factor_superficie_2
  from sim_linea a
  join sim_linea i
        on i.id_simulacion = 44
       and i.rol = a.rol
       and i.tipo_terreno = 1
       and i.num_linea = a.num_linea
       and i.factor_superficie != a.factor_superficie
  left join sim_predio p
        on p.id_simulacion = a.id_simulacion
       and p.rol = a.rol
  left join area_homogenea ah
        on ah.id_simulacion = a.id_simulacion
       and ah.cod_ah = a.cod_ah
       and ah.cod_comuna = a.cod_comuna
 where a.id_simulacion = 43
   and a.tipo_terreno = 1;

select a.rol,
       p.cod_comuna_actual,
       p.tipo,
       a.num_linea,
       p.superficie,
       p.superficie_agregada,
       ah.cod_ah,
       ah.superficie_maxima,
       a.factor_superficie factor_superficie_1,
       i.factor_superficie factor_superficie_2
  from sim_linea a
  join sim_linea i
        on i.id_simulacion = 44
       and i.rol = a.rol
       and i.tipo_terreno = 1
       and i.num_linea = a.num_linea
       and i.factor_superficie != a.factor_superficie
  left join sim_predio p
        on p.id_simulacion = a.id_simulacion
       and p.rol = a.rol
  left join area_homogenea ah
        on ah.id_simulacion = a.id_simulacion
       and ah.cod_ah = a.cod_ah
       and ah.cod_comuna = a.cod_comuna
 where a.id_simulacion = 43
   and a.rol = '022010640100014'
   and a.tipo_terreno = 1;

alter table _factor_superficie
  add situacion varchar(100);

select count(*)
  from _factor_superficie;

select tipo,
       count(*)
  from _factor_superficie
 group by tipo
 order by 1;

select situacion,
       count(*)
  from _factor_superficie
 group by situacion
 order by 1;

select situacion,
       count(*)
  from _factor_superficie
 where situacion is null or not situacion like '%, corregido'
 group by situacion
 order by 1;

select f.*
  from _factor_superficie f
 where f.tipo = 'PA'
   and exists (
       select 1
         from sim_linea l
        where l.id_simulacion = 38
          and l.rol = f.rol
          and l.tipo_terreno = 1
          and coalesce(l.cod_ah, '-') != f.cod_ah);
 
-- casos con predio.superficie <= ah.superficie => factor = 1
select p.rol,
       p.cod_comuna_actual,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun is not null then 'copropiedad' 
           when p.tipo = 'PA' then 'parte' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'compuesto' 
           else p.tipo
       end tipo,
       l.num_linea,
       l.superficie superficie_lin,
       p.superficie superficie_pre,
       l.cod_ah,
       ah.superficie_maxima,
       f.factor_superficie_1,
       f.factor_superficie_2
  from _factor_superficie f
  join sim_linea l
        on l.id_simulacion = 44
       and l.rol = f.rol
       and l.num_linea = f.num_linea
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol
  join area_homogenea ah
        on ah.id_simulacion = l.id_simulacion
       and ah.cod_ah = l.cod_ah
       and ah.cod_comuna = p.cod_comuna_actual
 where f.factor_superficie_1 = 1
   and f.factor_superficie_2 < 1
   and l.factor_superficie_particular is null
   and p.superficie_agregada <= ah.superficie_maxima
 order by l.rol,
       l.num_linea;

update _factor_superficie f
  join sim_linea l
        on l.id_simulacion = 44
       and l.rol = f.rol
       and l.num_linea = f.num_linea
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol
  join area_homogenea ah
        on ah.id_simulacion = l.id_simulacion
       and ah.cod_ah = l.cod_ah
       and ah.cod_comuna = p.cod_comuna_actual
   set f.situacion = 'predio.superficie <= ah.superficie_maxima'
 where f.factor_superficie_1 = 1
   and f.factor_superficie_2 < 1
   and l.factor_superficie_particular is null
   and p.superficie_agregada <= ah.superficie_maxima;

select p.rol,
       p.cod_comuna_actual,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun is not null then 'copropiedad' 
           else p.tipo
       end tipo,
       l.num_linea,
       f.factor_superficie_1,
       f.factor_superficie_2
  from _factor_superficie f
  join sim_linea l
        on l.id_simulacion = 44
       and l.rol = f.rol
       and l.num_linea = f.num_linea
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol
 where f.factor_superficie_1 = 1
   and f.factor_superficie_2 < 1
   and f.situacion is null
   and l.factor_superficie_particular is null
   and (p.tipo = 'BC' or p.tiene_bien_comun is not null)
 order by l.rol,
       l.num_linea;

update _factor_superficie f
  join sim_linea l
        on l.id_simulacion = 44
       and l.rol = f.rol
       and l.num_linea = f.num_linea
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol
   set f.situacion = 'predio.tipo in (''BC'', ''CO'')'
 where f.factor_superficie_1 = 1
   and f.factor_superficie_2 < 1
   and f.situacion is null
   and l.factor_superficie_particular is null
   and (p.tipo = 'BC' or p.tiene_bien_comun is not null);

select f.rol,
       f.tipo,
       f.factor_superficie_1,
       f.factor_superficie_2,
       factor_superficie(f.rol, 42) factor_sup_calc
  from _factor_superficie f
 where f.rol in ('084010072190001');

    select pre.rol
      from sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = 42
           and pre.rol = lin.rol
           and pre.tipo not in ('BC', 'CO')
      join area_homogenea aho
            on aho.id_simulacion = 42
           and aho.cod_comuna = pre.cod_comuna_actual
           and aho.cod_ah = lin.cod_ah
      left join sim_participacion_bien_comun bc
            on bc.id_simulacion = 42
           and bc.rol_predio = lin.rol 
      /* join (select l.rol,
                   l.num_linea,
                   sum(f.factor * (least(coalesce(f.superficie_hasta, p.superficie_agregada), p.superficie_agregada) - f.superficie_desde + 1)) suma
              from sim_linea l
              join sim_predio p
                    on p.id_simulacion = 42
                   and p.rol = l.rol
              join factor_superficie f
                    on f.id_simulacion = 42
                   and f.cod_comuna = p.cod_comuna_actual
                   and f.cod_ah = l.cod_ah
                   and f.superficie_desde <= p.superficie_agregada
             where l.id_simulacion = 42
               and l.rol in ('023010095300032', '084010200000047')
               and l.tipo_terreno = 1
             group by l.rol, l.num_linea) fsu
            on fsu.rol = lin.rol 
           and fsu.num_linea = lin.num_linea */
     where lin.id_simulacion = 42
       and lin.rol in ('023010095300032', '084010200000047')
       and lin.tipo_terreno = 1
       and pre.superficie_agregada > aho.superficie_maxima
       -- and bc.id_simulacion is null
       ;
 
 
select rol,
       id_simulacion,
       factor_superficie
  from sim_linea
 where id_simulacion in (40, 42)
   and rol in ('023010095300032', '041010265600001', '084010200000047')
   and tipo_terreno = 1
 order by 1, 2, 3;
 
update sim_linea l
   set factor_superficie_particular = factor_superficie(l.rol, 42) 
 where l.id_simulacion = 42
   and l.rol in ('023010095300032', '084010200000047')
   and l.tipo_terreno = 1;
 
select f.rol,
       f.tipo,
       l.factor_superficie,
       lc.factor_superficie_1,
       l.factor_terreno,
       lc.factor_terreno_1,
       lc.factores_terreno_iguales,
       f.factor_superficie_1,
       f.factor_superficie_2,
       factor_superficie(f.rol, 42) factor_sup_calc
  from _factor_superficie f
  join sim_predio p
        on p.id_simulacion = 42
       and p.rol = f.rol 
       and p.tiene_bien_comun = 1
  join sim_linea l
        on l.id_simulacion = 42
       and l.rol = f.rol 
       and l.tipo_terreno = 1
       and l.num_linea = f.num_linea
  join sim_linea_comp lc
        on lc.rol = f.rol
       and lc.tipo_terreno = 1
       and lc.num_linea = f.num_linea
 where f.situacion = 'copropiedad, corregido';
  
update _factor_superficie f
  join sim_predio p
        on p.id_simulacion = 42
       and p.rol = f.rol 
       and p.tiene_bien_comun = 1
  join sim_linea l
        on l.id_simulacion = 42
       and l.rol = f.rol 
       and l.tipo_terreno = 1
       and l.num_linea = f.num_linea
  join sim_linea_comp lc
        on lc.rol = f.rol
       and lc.tipo_terreno = 1
       and lc.num_linea = f.num_linea
   set f.situacion = 'copropiedad, corregido'
 where f.situacion is null;

insert into _factor_superficie(rol, num_linea, superficie, situacion)
select rol,
       num_linea,
       superficie,
       'copropiedad, corregido'
  from sim_linea_comp
 where rol in ('023010095300032', '084010200000047');

insert into _factor_superficie( 
       rol,
       cod_comuna_actual,
       tipo,
       num_linea,
       superficie,
       superficie_agregada,
       cod_ah,
       superficie_maxima,
       factor_superficie_1,
       factor_superficie_2,
       situacion)
select l.rol,
       p.cod_comuna_actual,
       p.tipo,
       l.num_linea,
       p.superficie,
       p.superficie_agregada,
       ah.cod_ah,
       ah.superficie_maxima,
       c.factor_superficie_1,
       c.factor_superficie_2,
       'copropiedad, corregido'
  from sim_linea_comp c
  join sim_linea l
        on l.id_simulacion = 42
       and l.rol = c.rol
       and l.tipo_terreno = 1
       and l.num_linea = c.num_linea
  join sim_predio p
        on p.id_simulacion = 42
       and p.rol = c.rol
  join area_homogenea ah
        on ah.id_simulacion = 42
       and ah.cod_ah = l.cod_ah
       and ah.cod_comuna = l.cod_comuna
 where c.rol in ('023010095300032', '084010200000047')
   and c.tipo_terreno = 1
   and c.num_linea = 1;

select c.rol,
       c.num_linea,
       c.avaluo_1,
       l1.avaluo,
       c.avaluo_2,
       l2.avaluo
  from _factor_superficie f
  join sim_linea_comp c
        on c.rol = f.rol
       and c.tipo_terreno = 1
       and c.num_linea = f.num_linea
  join sim_linea l1
        on l1.id_simulacion = 42
       and l1.rol = f.rol
       and l1.tipo_terreno = 1
       and l1.num_linea = f.num_linea
  join sim_linea l2
        on l2.id_simulacion = 40
       and l2.rol = f.rol
       and l2.tipo_terreno = 1
       and l2.num_linea = f.num_linea
 where f.situacion like '%, corregido'
   and c.avaluo_1 = c.avaluo_2;
   
update _factor_superficie f
  join sim_linea_comp c
        on c.rol = f.rol
       and c.tipo_terreno = 1
       and c.num_linea = f.num_linea
  join sim_linea l1
        on l1.id_simulacion = 42
       and l1.rol = f.rol
       and l1.tipo_terreno = 1
       and l1.num_linea = f.num_linea
   set c.avaluo_1 = l1.avaluo
 where f.situacion like '%, corregido'
   and c.avaluo_1 != c.avaluo_2;

select *
  from comuna
 where nombre_comuna = 'TOCOPILLA';
 
select *
  from _factor_superficie
 where rol = '021010039100001';
 
select id_simulacion,
       factor_superficie
  from sim_linea
 where id_simulacion in (43, 44)
   and rol = '054060012370007'
   and tipo_terreno = 1;
   
select p.rol,
       p.tipo,
       p.superficie_partes,
       l.rol rol_parte,
       l.num_linea,
       l.superficie
  from sim_predio p
  left join sim_predio_compuesto pc
        on pc.id_simulacion = p.id_simulacion
       and pc.rol_predio = p.rol
  left join sim_predio pa
        on pa.id_simulacion = pc.id_simulacion
       and pa.rol = pc.rol_parte
  left join sim_linea l
        on l.id_simulacion = pa.id_simulacion
       and l.rol = pa.rol
       and l.tipo_terreno = 1
 where p.id_simulacion = 44
   and p.rol = '082110311100003';

select *
  from sim_predio_compuesto
 where id_simulacion = 44
   and rol_parte = '082110311170001';
   
select *
  from sim_predio
 where id_simulacion = 44
   and superficie_partes > 0;
   
select *
  from log
 order by id desc;
 
select situacion, count(*) from _factor_superficie group by situacion;

-- 18
select count(*) from _factor_superficie where situacion is null;

-- 6
select count(*) from (
    select distinct pc.rol_predio
      from _factor_superficie fs 
      join sim_predio_compuesto pc
            on pc.id_simulacion = 44
           and pc.rol_parte = fs.rol
     where fs.situacion is null) t;
