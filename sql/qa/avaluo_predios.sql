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

select c.rol,
       c.rol_actual,
       c.tipo,
       c.cod_comuna,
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
  from sim_predio_comp c 
  join sim_predio a
        on a.id_simulacion = 42
       and a.rol = c.rol
  join sim_predio i
        on i.id_simulacion = 40
       and i.rol = c.rol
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
  left join diferencia d on d.rol = c.rol 
 where c.situacion_avaluo = '-' 
   and c.avaluo_1 != c.avaluo_2 
   and d.rol is null
 order by abs(a.avaluo_total - i.avaluo_total) desc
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
