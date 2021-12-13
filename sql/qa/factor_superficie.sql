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
