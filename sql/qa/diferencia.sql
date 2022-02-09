-- diferencias en factor de superficie correspondientes a partes,
-- para predios padre existentes
insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       tipo_linea,
       num_linea,
       situacion)
select c.id_simulacion_1,
       c.id_simulacion_2,
       pa.rol,
       c.tipo,
       c.num_linea,
       'diferencia en factor_superficie, parte valida'
  from sim_linea_comp c
 cross join (select s.id id_simulacion,
                    s.simulacion
               from simulacion s
              where s.origen = 'A'
              order by s.id desc
              limit 1) s
  join sim_predio pa
        on pa.id_simulacion = s.id_simulacion
       and pa.rol = c.rol
       and pa.tipo = 'PA'
  join sim_predio_compuesto pc
        on pc.id_simulacion = s.id_simulacion
       and pc.rol_parte = c.rol
  join sim_predio p
        on p.id_simulacion = s.id_simulacion
       and p.rol = pc.rol_predio
       and p.tipo = 'RP'
 where c.factor_superficie_1 <> c.factor_superficie_2;

insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       tipo_linea,
       num_linea,
       situacion)
select c.id_simulacion_1,
       c.id_simulacion_2,
       pa.rol,
       c.tipo,
       c.num_linea,
       'diferencia en factor_superficie, parte con padre no compuesto'
  from sim_linea_comp c
 cross join (select s.id id_simulacion,
                    s.simulacion
               from simulacion s
              where s.origen = 'A'
              order by s.id desc
              limit 1) s
  join sim_predio pa
        on pa.id_simulacion = s.id_simulacion
       and pa.rol = c.rol
       and pa.tipo = 'PA'
  join sim_predio_compuesto pc
        on pc.id_simulacion = s.id_simulacion
       and pc.rol_parte = c.rol
  join sim_predio p
        on p.id_simulacion = s.id_simulacion
       and p.rol = pc.rol_predio
       and p.tipo <> 'RP'
 where c.factor_superficie_1 <> c.factor_superficie_2;

insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       tipo_linea,
       num_linea,
       situacion)
select c.id_simulacion_1,
       c.id_simulacion_2,
       pa.rol,
       c.tipo,
       c.num_linea,
       'diferencia en factor_superficie, parte con padre inexistente'
  from sim_linea_comp c
 cross join (select s.id id_simulacion,
                    s.simulacion
               from simulacion s
              where s.origen = 'A'
              order by s.id desc
              limit 1) s
  join sim_predio pa
        on pa.id_simulacion = s.id_simulacion
       and pa.rol = c.rol
       and pa.tipo = 'PA'
  left join sim_predio_compuesto pc
        on pc.id_simulacion = s.id_simulacion
       and pc.rol_parte = c.rol
  left join sim_predio p
        on p.id_simulacion = s.id_simulacion
       and p.rol = pc.rol_predio
 where c.factor_superficie_1 <> c.factor_superficie_2
   and p.rol is null;
 
-- diferencias en factor de superficie correspondientes a partes,
-- para predios padre existentes, marcados como padres
insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       tipo_linea,
       situacion)
select distinct 
       c.id_simulacion_1,
       c.id_simulacion_2,
       p.rol,
       c.tipo,
       'diferencia en factor_superficie partes'
  from sim_linea_comp c
 cross join (select s.id id_simulacion,
                    s.simulacion
               from simulacion s
              where s.origen = 'A'
              order by s.id desc
              limit 1) s
  join sim_predio pa
        on pa.id_simulacion = s.id_simulacion
       and pa.rol = c.rol
       and pa.tipo = 'PA'
  join sim_predio_compuesto pc
        on pc.id_simulacion = s.id_simulacion
       and pc.rol_parte = c.rol
  join sim_predio p
        on p.id_simulacion = s.id_simulacion
       and p.rol = pc.rol_predio
       and p.tipo = 'RP'
 where c.factor_superficie_1 <> c.factor_superficie_2;

-- diferencias en factor de depreciacion, con calidad definida
insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo_linea,
       num_linea,
       situacion,
       dif_factores_construccion,
       dif_construccion
select c.id_simulacion_1,
       c.id_simulacion_2,
       c.rol,
       c.rol_actual,
       c.tipo,
       c.cod_comuna,
       c.cod_comuna_actual,
       c.tipo,
       c.num_linea,
       'diferencia en factor depreciacion',
       1,
       1
  from sim_linea_comp c
 cross join (select s.id id_simulacion,
                    s.simulacion
               from simulacion s
              where s.origen = 'A'
              order by s.id desc
              limit 1) s
  join sim_linea lin
        on lin.id_simulacion = s.id_simulacion
       and lin.rol = c.rol
       and lin.tipo_construccion = 1
       and lin.num_linea = c.num_linea
  join sim_predio pre
        on pre.id_simulacion = s.id_simulacion
       and pre.rol = c.rol
  join clase cl
        on cl.id_simulacion = s.id_simulacion
       and cl.cod_clase = lin.cod_clase
  join calidad ca
        on ca.id_simulacion = s.id_simulacion
       and ca.cod_clase = lin.cod_clase
       and ca.calidad = lin.calidad
 where c.tipo_construccion = 1
   and c.factor_depreciacion_1 <> c.factor_depreciacion_2;

insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo_linea,
       num_linea,
       situacion,
       dif_factores_construccion)
select c.id_simulacion_1,
       c.id_simulacion_2,
       c.rol,
       c.rol_actual,
       c.tipo,
       c.cod_comuna,
       c.cod_comuna_actual,
       c.tipo,
       c.num_linea,
       'diferencia en factor depreciacion, calidad no definida',
       1
  from sim_linea_comp c
 cross join (select s.id id_simulacion,
                    s.simulacion
               from simulacion s
              where s.origen = 'A'
              order by s.id desc
              limit 1) s
  join sim_linea lin
        on lin.id_simulacion = s.id_simulacion
       and lin.rol = c.rol
       and lin.tipo_construccion = 1
       and lin.num_linea = c.num_linea
  join sim_predio pre
        on pre.id_simulacion = s.id_simulacion
       and pre.rol = c.rol
  join clase cl
        on cl.id_simulacion = s.id_simulacion
       and cl.cod_clase = lin.cod_clase
  left join calidad ca
        on ca.id_simulacion = s.id_simulacion
       and ca.cod_clase = lin.cod_clase
       and ca.calidad = lin.calidad
 where c.tipo_construccion = 1
   and c.factor_depreciacion_1 <> c.factor_depreciacion_2
   and ca.id_simulacion is null;

-- diferencias en avaluo, descontando casos ya manejados
-- de diferencias en coeficientes de superficie y depreciacion
insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo_linea,
       num_linea,
       situacion)
select c.id_simulacion_1,
       c.id_simulacion_2,
       c.rol,
       c.rol_actual,
       c.tipo,
       c.cod_comuna,
       c.cod_comuna_actual,
       c.tipo,
       c.num_linea,
       'diferencia en avaluo'
  from sim_linea_comp c
 where c.factor_superficie_1 = c.factor_superficie_2
   and c.factor_depreciacion_1 = c.factor_depreciacion_2
   and abs(coalesce(c.avaluo_1, 0) - coalesce(c.avaluo_2, 0)) > 1000;

select tipo, situacion, count(*)
  from diferencia
 group by tipo, situacion
 order by 1;
 
select p.rol,
       p.tipo,
       d.situacion
  from diferencia d
 cross join (select s.id id_simulacion,
                    s.simulacion
               from simulacion s
              where s.origen = 'A'
              order by s.id desc
              limit 1) s
  join sim_predio p
        on p.id_simulacion = s.id_simulacion
       and p.rol = d.rol;
  
-- lo que sigue es antiguo

insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       situacion)
select distinct 
       c.id_simulacion_1,
       c.id_simulacion_2,
       pc.rol_predio,
       'diferencia en factor_superficie partes'
  from sim_linea_comp c
  join _factor_superficie fs 
        on fs.rol = c.rol
       and fs.situacion is null
  join sim_predio_compuesto pc
        on pc.id_simulacion = 44
       and pc.rol_parte = fs.rol 
 where c.tipo_terreno = 1;

update sim_linea_comp c
  join _factor_superficie fs 
        on fs.rol = c.rol
       and fs.situacion is null
  join sim_predio_compuesto pc
        on pc.id_simulacion = 44
       and pc.rol_parte = fs.rol 
   set c.situacion = 'diferencia en factor_superficie partes'
 where c.tipo_terreno = 1;

update sim_linea_comp c
   set c.situacion = 'error en catastro (padre no existe o no es padre)'
 where c.tipo_terreno = 1
   and c.situacion is null;

insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo_linea,
       num_linea,
       situacion)
select c.id_simulacion_1,
       c.id_simulacion_2,
       c.rol,
       c.rol_actual,
       c.tipo,
       c.cod_comuna,
       c.cod_comuna_actual,
       c.tipo,
       c.num_linea,
       'diferencia en factor depreciacion'
  from sim_linea_comp c
  join sim_linea lin
        on lin.id_simulacion = 44
       and lin.rol = c.rol
       and lin.tipo_construccion = 1
       and lin.num_linea = c.num_linea
  join sim_predio pre
        on pre.id_simulacion = lin.id_simulacion
       and pre.rol = c.rol
  join clase cl
        on cl.id_simulacion = lin.id_simulacion
       and cl.cod_clase = lin.cod_clase
  join calidad ca
        on ca.id_simulacion = lin.id_simulacion
       and ca.cod_clase = lin.cod_clase
       and ca.calidad = lin.calidad
 where c.tipo_construccion = 1
   and c.factor_depreciacion_1 != c.factor_depreciacion_2;

update sim_linea_comp c
   set c.situacion = 'diferencia en factor depreciacion'
 where c.tipo_construccion = 1
   and c.situacion is null
   and c.factor_depreciacion_1 != c.factor_depreciacion_2;

update sim_linea_comp c
   set c.situacion = 'diferencia en avaluo'
 where c.situacion is null
   and abs(coalesce(c.avaluo_1, 0) - coalesce(c.avaluo_2, 0)) > 1000;

select c.id_simulacion_1,
       c.id_simulacion_2,
       c.rol,
       c.rol_actual,
       c.tipo,
       c.cod_comuna,
       c.cod_comuna_actual,
       c.tipo,
       c.num_linea,
       'diferencia en factor depreciacion'
  from sim_linea_comp c;

insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo_linea,
       num_linea,
       situacion)
select c.id_simulacion_1,
       c.id_simulacion_2,
       c.rol,
       c.rol_actual,
       c.tipo,
       c.cod_comuna,
       c.cod_comuna_actual,
       c.tipo,
       c.num_linea,
       c.situacion
  from sim_linea_comp c
 where c.situacion = 'diferencia en avaluo';

select tipo, count(*)
  from sim_linea_comp c
 group by tipo;

select *
  from sim_linea_comp
 where tipo_construccion = 1
   and factor_depreciacion_1 = factor_depreciacion_2;
 
insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo_linea,
       num_linea,
       situacion)
select id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo,
       num_linea,
       'factores terreno diferentes'
  from sim_linea_comp
 where tipo_terreno = 1
   and factores_terreno_iguales = 0;

insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo_linea,
       num_linea,
       situacion)
select id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo,
       num_linea,
       'factores construccion diferentes'
  from sim_linea_comp
 where tipo_construccion = 1
   and factores_construccion_iguales = 0;

insert into diferencia(
       id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo_linea,
       num_linea,
       monto_diferencia,
       situacion)
select id_simulacion_1,
       id_simulacion_2,
       rol,
       rol_actual,
       tipo,
       cod_comuna,
       cod_comuna_actual,
       tipo,
       num_linea,
       abs(coalesce(avaluo_1, 0) - coalesce(avaluo_2, 0)),
       'avaluo construccion diferente'
  from sim_linea_comp
 where tipo_construccion = 1
   and factores_construccion_iguales = 1
   and abs(coalesce(avaluo_1, 0) - coalesce(avaluo_2, 0)) > 1;

select c.nombre_comuna,
       substr(a.rol_actual, 6, 5) manzana,
       substr(a.rol_actual, 11, 5) predio,
       a.rol,
       case 
           when a.tipo = 'BC' then 'bien comun' 
           when a.tiene_bien_comun = 1 then 'copropiedad' 
           when a.tipo = 'PA' then 'parte' 
           when a.tipo = 'RI' then 'individual' 
           when a.tipo = 'RP' then 'compuesto' 
           else a.tipo
       end tipo,
       a.avaluo_lineas_terreno av_terreno_a,
       i.avaluo_lineas_terreno av_terreno_i,
       a.avaluo_lineas_construccion av_construccion_a,
       i.avaluo_lineas_construccion av_construccion_i,
       a.avaluo_global av_global_a,
       i.avaluo_global av_global_i,
       a.factor_avaluo_global factor_av_global_a,
       i.factor_avaluo_global factor_av_global_i,
       a.avaluo_partes av_partes_a,
       i.avaluo_partes av_partes_i,
       coalesce(abc.rol, '') rol_bien_comun,
       coalesce(pbc.factor_prorrateo, '') factor_prorrateo,
       coalesce(abc.avaluo_total, 0) avaluo_bien_comun_a,
       coalesce(ibc.avaluo_total, 0) avaluo_bien_comun_i,
       0 as bc_prorrateado,
       0 as bc_acumulado,
       a.avaluo_bienes_comunes av_bienes_comunes_a,
       i.avaluo_bienes_comunes av_bienes_comunes_i,
       coalesce(a.avaluo_total_externo, '') av_externo_a,
       coalesce(i.avaluo_total_externo, '') av_externo_i,
       0 as av_total_calc,
       a.avaluo_total av_total_a,
       i.avaluo_total av_total_i,
       coalesce(a.avaluo_total, 0) - coalesce(i.avaluo_total, 0) dif_av_total       
  from sim_predio a
  join sim_predio i
        on i.id_simulacion = 43
       and i.rol = a.rol
  left join comuna c
        on c.cod_comuna = a.cod_comuna
  left join sim_participacion_bien_comun pbc
        on pbc.id_simulacion = a.id_simulacion
       and pbc.rol_predio = a.rol
       and a.tiene_bien_comun = 1
  left join sim_predio abc
        on abc.id_simulacion = a.id_simulacion
       and abc.rol = pbc.rol_bien_comun
       and abc.tipo = 'BC'
  left join sim_predio ibc
        on ibc.id_simulacion = i.id_simulacion
       and ibc.rol = abc.rol
  left join diferencia d on d.rol = a.rol 
 where a.id_simulacion = 44
   and a.ano_vigencia_desde < 2022 -- eac.ano
   and a.tipo not in ('BC', 'PA')
   and coalesce(a.avaluo_total, 0) != coalesce(i.avaluo_total, 0)
   and d.rol is null
 order by abs(coalesce(a.avaluo_total, 0) - coalesce(i.avaluo_total, 0)) desc
 limit 200
  into outfile 'export/resumen/dif_predios_200.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

select a.rol,
       a.rol_actual,
       a.tipo,
       a.cod_comuna,
       a.avaluo_lineas_terreno av_terreno_a,
       i.avaluo_lineas_terreno av_terreno_i,
       a.avaluo_lineas_construccion av_construccion_a,
       i.avaluo_lineas_construccion av_construccion_i,
       a.avaluo_global av_global_a,
       i.avaluo_global av_global_i,
       a.factor_avaluo_global factor_av_global_a,
       i.factor_avaluo_global factor_av_global_i,
       a.avaluo_partes av_partes_a,
       i.avaluo_partes av_partes_i,
       abc.rol rol_bien_comun,
       pbc.factor_prorrateo,
       abc.avaluo_total avaluo_bien_comun_a,
       ibc.avaluo_total avaluo_bien_comun_i,
       0 as bc_prorrateado,
       0 as bc_acumulado,
       a.avaluo_bienes_comunes av_bienes_comunes_a,
       i.avaluo_bienes_comunes av_bienes_comunes_i,
       a.avaluo_total_externo av_externo_a,
       i.avaluo_total_externo av_externo_i,
       0 as av_total_calc,
       a.avaluo_total av_total_a,
       i.avaluo_total av_total_i,
       a.avaluo_total - i.avaluo_total dif_av_total       
  from sim_predio a
  join sim_predio i
        on i.id_simulacion = 40
       and i.rol = a.rol
  left join sim_participacion_bien_comun pbc
        on pbc.id_simulacion = a.id_simulacion
       and pbc.rol_predio = a.rol
       and a.tiene_bien_comun = 1
  left join sim_predio abc
        on abc.id_simulacion = a.id_simulacion
       and abc.rol = pbc.rol_bien_comun
       and abc.tipo = 'BC'
  left join sim_predio ibc
        on ibc.id_simulacion = i.id_simulacion
       and ibc.rol = abc.rol
  left join diferencia d on d.rol = a.rol 
 where a.id_simulacion = 42
   and d.rol is null
 order by abs(a.avaluo_total - i.avaluo_total) desc
 limit 200
  into outfile 'export/resumen/dif_predios_200.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';
 