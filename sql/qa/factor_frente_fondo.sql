-- diferencias
select l.rol,
       l.rol_actual,
       l.num_linea,
       l.factor_frente_fondo_1,
       l.factor_frente_fondo_2
  from sim_linea_comp l
 where l.factor_frente_fondo_1 != l.factor_frente_fondo_2
   and l.tipo_terreno = 1
 order by abs(l.factor_frente_fondo_1 - l.factor_frente_fondo_2) desc
 limit 100;

-- casos particulares
select p.rol_actual,
       p.cod_comuna_actual,
       l.num_linea,
       /* p.tipo,
       case when pbc.rol_predio is null then 0 else 1 end tiene_bien_comun,
       l.cod_ah,
       l.superficie,
       a.superficie_maxima,
       s.factor_pc, */
       l.frente,
       l.fondo,
       l.factor_frente_fondo,
       li.factor_frente_fondo factor_frente_fondo_i
  from sim_linea l
  join sim_linea li
        on li.id_simulacion = 34
       and li.rol = l.rol
       and li.tipo_terreno = 1
       and li.num_linea = l.num_linea 
  join sim_predio p
        on p.id_simulacion = l.id_simulacion
       and p.rol = l.rol 
  /* join simulacion s 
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
       and fs.cod_ah = l.cod_ah */
 where l.id_simulacion = 37
   and l.tipo_terreno = 1
   and l.rol in (
           '022010671900037',
           '011010010200083',
           '022014500400010',
           '011010016000008',
           '011010038700004',
           '012110681000014',
           '011010049100015',
           '022010519300002',
           '021010008700048',
           '011010051400023')
 order by l.rol;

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
