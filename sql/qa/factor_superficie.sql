-- diferencias
select l.rol,
       l.rol_actual,
       l.num_linea,
       l.factor_superficie_1,
       l.factor_superficie_2
  from sim_linea_comp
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

-- caso particular
select p.rol,
       p.cod_comuna_actual,
       case p.tipo 
           when 'BC' then 'bien comun' 
           when 'CO' then 'copropiedad' 
           when 'PA' then 'parte' 
           when 'RI' then 'individual' 
           when 'RP' then 'compuesto' 
           else p.tipo
       end tipo,
       l.num_linea,
       p.superficie_agregada,
       l.cod_ah,
       a.superficie_maxima,
       fs.superficie_desde,
       fs.superficie_hasta,
       fs.factor,
       0 valor_en_rango,
       0 acumulado,
       0 final,
       l.factor_superficie,
       li.factor_superficie factor_superficie_i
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
  join factor_superficie fs
        on fs.id_simulacion = l.id_simulacion
       and fs.cod_comuna = p.cod_comuna_actual
       and fs.cod_ah = l.cod_ah
 where _fs.situacion is null
 order by abs(l.factor_superficie - li.factor_superficie) desc,
       l.rol,
       l.num_linea,
       fs.superficie_desde
/*  into outfile 'export/qa/coef_superficie.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n'
*/
       ;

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
  join sim_linea l
        on l.id_simulacion = 38
       and l.rol = c.rol
       and l.tipo_terreno = 1
       and l.num_linea = c.num_linea
  join sim_predio p
        on p.id_simulacion = 38
       and p.rol = c.rol
  join area_homogenea ah
        on ah.id_simulacion = 38
       and ah.cod_ah = l.cod_ah
       and ah.cod_comuna = l.cod_comuna
 where c.factor_superficie_1 != c.factor_superficie_2;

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
       case p.tipo 
           when 'BC' then 'bien comun' 
           when 'CO' then 'copropiedad' 
           when 'PA' then 'parte' 
           when 'RI' then 'individual' 
           when 'RP' then 'compuesto' 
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
        on l.id_simulacion = 38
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
        on l.id_simulacion = 38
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
       case p.tipo 
           when 'BC' then 'bien comun' 
           when 'CO' then 'copropiedad' 
           else p.tipo
       end tipo,
       l.num_linea,
       f.factor_superficie_1,
       f.factor_superficie_2
  from _factor_superficie f
  join sim_linea l
        on l.id_simulacion = 38
       and l.rol = f.rol
       and l.num_linea = f.num_linea
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol
 where f.factor_superficie_1 = 1
   and f.factor_superficie_2 < 1
   and f.situacion is null
   and l.factor_superficie_particular is null
   and p.tipo in ('BC', 'CO')
 order by l.rol,
       l.num_linea;

update _factor_superficie f
  join sim_linea l
        on l.id_simulacion = 38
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
   and p.tipo in ('BC', 'CO');
