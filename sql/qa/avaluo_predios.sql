-- verificacion de montos

-- avaluo total por simulacion
select id_simulacion,
       count(*),
       sum(p.avaluo_total) avaluo
  from sim_predio p
 where p.ano_vigencia_desde < 2022
   and p.tipo not in ('BC', 'PA')
 group by id_simulacion
 order by 1;

/* 
select id_simulacion,
       sum(p.avaluo_total) avaluo
  from sim_predio p
 where p.ano_vigencia_desde < 2022
   and substr(p.rol, 11, 5) < '70000'
 group by id_simulacion
 order by 1;
*/

-- avaluo total por simulacion, excluyendo diferencias en avaluo lineas
select id_simulacion,
       count(*),
       sum(p.avaluo_total) avaluo
  from sim_predio p
  left join diferencia d
        on d.rol = p.rol
       and d.dif_terreno + d.dif_construccion > 0
 where p.ano_vigencia_desde < 2022
   and p.tipo not in ('BC', 'PA')
   and d.rol is null
 group by id_simulacion
 order by 1;

-- avaluo total vigente (actualizado) Antofagasta y otros,
-- para comparar con resultados entregados por Informatica
-- (por eso la comparacion con 7000 en lugar de por tipo)
select c.nombre_comuna,
       sum(round(e.factor_actualizacion * pe.avaluo_total_anterior)) avaluo_vigente,
       sum(p.avaluo_total) avaluo_simulado
  from sim_predio p
  join comuna c
        on c.cod_comuna = p.cod_comuna_actual
       and c.nombre_comuna in ('ANTOFAGASTA', 'ARICA', 'CONCEPCION', 'IQUIQUE', 'SANTIAGO CENTRO', 'VALPARAISO')
  join predio_eac pe 
        on pe.eac = '14' 
       and pe.rol = p.rol 
  join eac_base e 
        on e.eac_base = pe.eac_base
 where p.id_simulacion = 53
   and p.ano_vigencia_desde < 2022
   and substr(p.rol, 11, 5) < '70000'
 group by c.nombre_comuna
 order by c.nombre_comuna;

-- avaluo total Arica
select sum(p.avaluo_total) avaluo
  from sim_predio p
 where p.id_simulacion = 46
   and p.cod_comuna = '01101' -- Arica
   and p.ano_vigencia_desde < 2022
   and substr(p.rol, 11, 5) < '70000';

-- avaluo total por simulacion, factores iguales
select id_simulacion,
       sum(p.avaluo_total) avaluo
  from sim_predio p
  left join sim_linea_comp l
        on l.rol = p.rol
 where p.ano_vigencia_desde < 2022
   and substr(p.rol, 11, 5) < '70000'
   and l.rol is null
 group by id_simulacion
 order by 1;

select sum(round(e.factor_actualizacion * pe.avaluo_total_anterior)) avaluo
  from predio p
  join predio_eac pe on pe.eac = '14' and pe.rol = p.rol and pe.ano_vigencia_desde < 2022
  join eac_base e on e.eac_base = pe.eac_base
 where p.cod_comuna = '01101' -- Arica
   and substr(p.rol, 11, 5) < '70000';

select *
  from v_dif_predios_200
  into outfile 'export/resumen/dif_predios_200.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n';

alter table sim_linea_comp
  add situacion varchar(100);

select tipo, situacion, count(*) from sim_linea_comp group by tipo, situacion order by 1, 2;

select situacion, count(*) from diferencia group by situacion;

-- diferencias en avaluo de construccion
select c.nombre_comuna,
       substr(p.rol_actual, 6, 5) manzana,
       substr(p.rol_actual, 11, 5) predio,
       l.num_linea,
       l.cod_clase,
       l.calidad,
       l.avaluo
  from diferencia d
  join sim_predio p
        on p.id_simulacion = 48
       and p.rol = d.rol 
  join comuna c
        on c.cod_comuna = p.cod_comuna_actual
  join sim_linea l
        on l.id_simulacion = p.id_simulacion
       and l.rol = p.rol
       and l.tipo_construccion = 1
       and l.num_linea = d.num_linea
 where d.dif_construccion = 1
   and d.situacion = 'diferencia en avaluo'
 order by 1, 2, 3
  /* into outfile 'export/dif_construccion.csv' 
       fields optionally enclosed by '"' terminated by ';' 
       lines terminated by '\n' */
       ;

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
  from sim_linea_comp c
;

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
 
select *
  from log
 order by id desc;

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

-- valores globales predios
select p.id_simulacion,
       sum(p.avaluo_total)
  from sim_predio p
 where p.id_simulacion in (43, 44)
   and p.tipo not in ('BC', 'PA')
   and p.ano_vigencia_desde < 2022 -- eac.ano
 group by p.id_simulacion
 order by 1;

-- valores globales predios, sin considerar predios con diferencias
select p.id_simulacion,
       sum(p.avaluo_total)
  from sim_predio p
  left join diferencia d
        on d.rol = p.rol
 where p.id_simulacion in (43, 44)
   and p.tipo not in ('BC', 'PA')
   and p.ano_vigencia_desde < 2022 -- eac.ano
   and d.rol is null
 group by p.id_simulacion
 order by 1;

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
        on i.id_simulacion in (select max(s.id)
                                 from simulacion s
                                where s.origen = 'I')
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
 where a.id_simulacion in (select max(s.id)
                             from simulacion s
                            where s.origen = 'A')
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
 
select 1;

      select b.avaluo_total,
             c.factor_prorrateo, 
                   coalesce(b.avaluo_total, 0) * c.factor_prorrateo avaluo_bienes_comunes
              from sim_participacion_bien_comun c
              join sim_predio b
                    on b.id_simulacion = 42
                   and b.rol = c.rol_bien_comun
             where c.id_simulacion = 42
			   and c.rol_predio = '081010220900295';

select count(*) from sim_predio where id_simulacion = 42 and tiene_bien_comun = 1;

alter table sim_predio add situacion varchar(10);

update sim_predio_comp c
  join sim_predio p
        on p.id_simulacion = 42
       and p.rol = c.rol
       and p.situacion = 'reav'
   set avaluo_1 = p.avaluo_total;
   
select rol,
       eac_base,
       tipo,
       tiene_bien_comun
  from sim_predio
 where id_simulacion = 42
   and rol in ('081010220900295', 
               '081010515090001');

    insert into sim_participacion_bien_comun(
           id_simulacion,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo)
    select 42,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo
      from participacion_bien_comun
     where eac = '14';

    update sim_predio pre
      join (select c.rol_predio,
                   sum(coalesce(b.avaluo_total, 0) * c.factor_prorrateo) avaluo_bienes_comunes
              from sim_participacion_bien_comun c
              join sim_predio b
                    on b.id_simulacion = 42
                   and b.rol = c.rol_bien_comun
                   and b.tipo = 'BC'
             where c.id_simulacion = 42
             group by c.rol_predio) bco
            on pre.id_simulacion = 42 and
               pre.rol = bco.rol_predio
       set pre.avaluo_bienes_comunes = bco.avaluo_bienes_comunes
     where pre.id_simulacion = 42
       and pre.tiene_bien_comun = 1;

select avaluo_global
  from sim_predio
 where id_simulacion = 42
   and rol = '012010720000001';

select tipo,
       tiene_bien_comun,
       avaluo_global
  from predio_eac
 where eac = '14'
   and rol = '012010720000001';

select *
  from stg_predio
 where rol = '012010720000001';

select *
  from stg_predio;
  
select tipo,
       tiene_bien_comun,
       eac_base
  from sim_predio
 where id_simulacion = 42
   and rol = '012010720000001'
   -- and tiene_bien_comun = 1
   ;

-- STG_PREDIO: 7.597.115
-- BC: 34.841, PA: 6.093, RI: 7.554.551, RP: 1.630
select tipo, count(*)
  from sim_predio
 where id_simulacion = 42
 group by tipo;

select count(*)
  from sim_predio
 where id_simulacion = 42
   and tiene_bien_comun = 1;

-- 2.836.829
select count(*)
  from stg_predio
 where de_ind_tiene_bcm = 'S'
 ;
   
select *
  from log
 order by id desc;
 
select avaluo_bien_comun('012010720000001', 42);

select c.rol_predio,
                   sum(coalesce(b.avaluo_total, 0) * c.factor_prorrateo) avaluo_bienes_comunes
              from sim_participacion_bien_comun c
              join sim_predio b
                    on b.id_simulacion = p_id_simulacion
                   and b.rol = c.rol_bien_comun
                   and b.tipo = 'BC'
             where c.id_simulacion = p_id_simulacion
             group by c.rol_predio;
             
select *
  from sim_participacion_bien_comun
 where id_simulacion = 42
   and rol_predio = '012010720000001'
   ;

select *
  from participacion_bien_comun
 where eac = '14'
   and rol_predio = '012010720000001'
   ;
   
select *
  from stg_bien_comun
 where comuna = '01201'
   and manzana = '07200'
   and predio = '00001';
   
        select bc.eac,
               concat(bc.comuna, bc.manzana, bc.predio),
               bc.eac_bc,
               concat(bc.comuna_bc, bc.manzana_bc, bc.predio_bc),
               bc.factor_prorrateo
          from stg_bien_comun bc
          join predio_eac p
                 on p.eac = '14'
                and p.rol = concat(bc.comuna, bc.manzana, bc.predio)
                and p.eac_base = bc.eac
         where bc.comuna = '01201'
           and bc.manzana = '07200'
           and bc.predio = '00001';

select *
          from stg_bien_comun bc
         where bc.comuna = '01201'
           and bc.manzana = '07200'
           and bc.predio = '00001';

select *
  from predio_eac
 where rol in ('012110720090001', '012110720090021');
 
select *
  from stg_bien_comun
 where comuna = '14111'
   and manzana = '01008'
   and predio = '00028';

select *
  from predio_eac
 where rol in ('141110100890001');

select *
  from stg_bien_comun
 where comuna = '14111'
   and manzana = '01009'
   and predio = '00028';

select *
  from predio_eac
 where rol in ('141110100990001');

        select bc.eac,
               concat(bc.comuna, bc.manzana, bc.predio),
               bc.eac_bc,
               concat(bc.comuna_bc, bc.manzana_bc, bc.predio_bc),
               bc.factor_prorrateo
          from stg_bien_comun bc
          join predio_eac p
                 on p.eac = '14'
                and p.rol = concat(bc.comuna, bc.manzana, bc.predio)
                and p.eac_base = bc.eac
         where bc.comuna = '14111'
           and bc.manzana = '01008'
           and bc.predio = '00028';

select *
  from log
 order by id desc;
 
select avaluo_exento_hab_proyectado,
       avaluo_exento_hab,
       avaluo_cambio_tasa_proyectado,
       avaluo_cambio_tasa
  from simulacion
 where id = 44;
 
update simulacion
   set avaluo_exento_hab_indicado  =  47360490,
       avaluo_cambio_tasa_indicado = 169144585
 where id = 44;