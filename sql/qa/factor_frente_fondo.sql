-- diferencias
select l.rol,
       l.rol_actual,
       l.num_linea,
       l.factor_frente_fondo_1,
       l.factor_frente_fondo_2
  from sim_linea_comp l
 where l.factor_frente_fondo_1 != l.factor_frente_fondo_2
   and l.tipo_terreno = 1
   and l.factor_frente_fondo_2 != 1
 order by abs(l.factor_frente_fondo_1 - l.factor_frente_fondo_2) desc
 limit 100;

select l.rol,
       l.rol_actual,
       l.num_linea,
       l.factor_frente_fondo_1,
       l.factor_frente_fondo_2
  from sim_linea_comp l
 where l.factor_frente_fondo_1 != l.factor_frente_fondo_2
   and l.tipo_terreno = 1
   and l.factor_frente_fondo_2 != 1;

-- casos particulares
select -- lin.id_simulacion,
       pre.rol,
       coalesce(pre.rol_actual, '-') rol_actual,
       coalesce(pre.cod_comuna_actual, '-') cod_comuna_actual,
       coalesce(pre.tipo, '-') tipo,
       lin.num_linea,
       coalesce(lin2.num_linea, 0) otras_lineas,
       coalesce(lin.cod_ah, '-') cod_ah,
       coalesce(aho.superficie_maxima, 0) superficie_maxima,
       lin.superficie,
       lin.frente,
       lin.fondo,
       lin.factor_frente_fondo,
       lin_i.factor_frente_fondo
  from sim_linea lin
  join sim_linea lin_i
        on lin_i.id_simulacion = 34
       and lin_i.rol = lin.rol
       and lin_i.tipo_terreno = 1
       and lin_i.num_linea = lin.num_linea
  left join sim_predio pre
        on pre.id_simulacion = lin.id_simulacion
       and pre.rol = lin.rol
       and pre.tipo not in ('BC', 'CO', 'PA')
  left join area_homogenea aho
        on aho.id_simulacion = lin.id_simulacion
       and aho.cod_comuna = pre.cod_comuna_actual
       and aho.cod_ah = lin.cod_ah
  left join sim_linea lin2
        on lin2.id_simulacion = lin.id_simulacion
       and lin2.rol = lin.rol
       and lin2.tipo_terreno = 1
       and lin2.num_linea != lin.num_linea
 where lin.id_simulacion in (/* 34, */ 37)
   and lin.factor_frente_fondo != lin_i.factor_frente_fondo
   and lin.tipo_terreno = 1
 order by lin.rol,
       lin.num_linea
  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/out_frente_fondo.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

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

-- ----
create table _factor_frente_fondo as
select pre.rol,
       coalesce(pre.rol_actual, '-') rol_actual,
       coalesce(pre.cod_comuna_actual, '-') cod_comuna_actual,
       coalesce(pre.tipo, '-') tipo,
       lin.num_linea,
       coalesce(lin2.num_linea, 0) otras_lineas,
       coalesce(lin.cod_ah, '-') cod_ah,
       coalesce(aho.superficie_maxima, 0) superficie_maxima,
       lin.superficie,
       lin.frente,
       lin.fondo,
       c.factor_frente_fondo_1,
       c.factor_frente_fondo_2
  from sim_linea_comp c
  join sim_linea lin
        on lin.id_simulacion = 38
       and lin.rol = c.rol
       and lin.tipo_terreno = 1
       and lin.num_linea = c.num_linea
  join sim_predio pre
        on pre.id_simulacion = lin.id_simulacion
       and pre.rol = c.rol
  left join area_homogenea aho
        on aho.id_simulacion = lin.id_simulacion
       and aho.cod_comuna = pre.cod_comuna_actual
       and aho.cod_ah = lin.cod_ah
  left join sim_linea lin2
        on lin2.id_simulacion = lin.id_simulacion
       and lin2.rol = lin.rol
       and lin2.tipo_terreno = 1
       and lin2.num_linea != lin.num_linea
 where c.factor_frente_fondo_1 != c.factor_frente_fondo_2;

alter table _factor_frente_fondo
  add situacion varchar(100);

select rol,
       rol_actual,
       cod_comuna_actual,
       case tipo 
           when 'BC' then 'bien comun' 
           when 'CO' then 'copropiedad' 
           when 'PA' then 'parte' 
           when 'RI' then 'individual' 
           when 'RP' then 'compuesto' 
           else tipo
       end tipo,
       num_linea,
       otras_lineas,
       superficie,
       frente,
       0 as fondo,
       cod_ah,
       superficie_maxima,
       0 as cuociente,
       0 as ffinal,
       factor_frente_fondo_1,
       factor_frente_fondo_2
  from _factor_frente_fondo
 where situacion is null
 order by rol, num_linea
/*  into outfile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/out_frente_fondo.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n' */
       ;
