use qa;

/* drop views */

drop view if exists v_dif_lineas_construccion cascade;
drop view if exists v_dif_lineas_terreno cascade;
drop view if exists v_dif_predios cascade;
drop view if exists v_dif_predios_avaluo cascade;
drop view if exists v_dif_predios_avaluo_exento cascade;
drop view if exists v_dif_predios_contribuciones cascade;
drop view if exists v_dif_simulacion cascade;
drop view if exists v_simulacion cascade;
drop view if exists v_tablas cascade;

/* create views */

create view v_simulacion as
select id,
       eac,
       origen,
       simulacion,
       tipo,
       es_final,
       descripcion,
       simulacion_catastro,
       id_simulacion_avaluo
  from avaluo20.simulacion
 order by id;

create view v_dif_lineas_terreno as
select p.cod_comuna_actual cod_comuna,
       count(*) lineas,
       sum(case when coalesce(l.cod_ah,               '-') != coalesce(l20.cod_ah,               '-') then 1 else 0 end) dif_ah,
       sum(case when coalesce(l.cod_excepcion,        '-') != coalesce(l20.cod_excepcion,        '-') then 1 else 0 end) dif_excepcion,
       sum(case when coalesce(l.factor_altura,         -2) != coalesce(l20.factor_altura,         -2) then 1 else 0 end) dif_f_altura,
       sum(case when coalesce(l.factor_comuna_ah,      -2) != coalesce(l20.factor_comuna_ah,      -2) then 1 else 0 end) dif_f_comuna_ah,
       sum(case when coalesce(l.factor_excepcion,      -2) != coalesce(l20.factor_excepcion,      -2) then 1 else 0 end) dif_f_excepcion,
       sum(case when coalesce(l.factor_frente_fondo,   -2) != coalesce(l20.factor_frente_fondo,   -2) then 1 else 0 end) dif_f_frente_fondo,
       sum(case when coalesce(l.factor_guia_terreno,   -2) != coalesce(l20.factor_guia_terreno,   -2) then 1 else 0 end) dif_f_guia_terreno,
       sum(case when coalesce(l.factor_superficie,     -2) != coalesce(l20.factor_superficie,     -2) then 1 else 0 end) dif_f_superficie,
       sum(case when coalesce(round(l.valor_unitario), -2) != coalesce(round(l20.valor_unitario), -2) then 1 else 0 end) dif_valor_unitario,
       sum(case when coalesce(round(l.avaluo),         -2) != coalesce(round(l20.avaluo),         -2) then 1 else 0 end) dif_avaluo
  from qa.simulaciones_comparacion sc
  join avaluo.sim_predio p
        on p.id_simulacion = sc.id_simulacion_10
       and p.cod_comuna_actual in ('01201',   -- Iquique
                                   '01211',   -- Alto Hospicio
                                   '03201',   -- Copiapo
                                   '05301',   -- Valparaiso
                                   '14505')   -- Padre Hurtado)
  join avaluo.sim_linea l
        on l.id_simulacion = p.id_simulacion
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  left join avaluo20.linea l20
        on l20.id_simulacion = sc.id_simulacion_20
       and l20.rol = l.rol
       and l20.tipo = l.tipo
       and l20.num_linea = l.num_linea
 group by p.cod_comuna_actual
 order by 1;

create view v_dif_lineas_construccion as
select p.cod_comuna_actual cod_comuna,
       count(*) lineas,
       sum(case when coalesce(l.superficie,                 -2) != coalesce(l20.superficie,                 -2) then 1 else 0 end) dif_superficie,
       sum(case when coalesce(l.factor_comunal,             -2) != coalesce(l20.factor_comunal,             -2) then 1 else 0 end) dif_f_cormunal,
       sum(case when coalesce(l.factor_condicion,           -2) != coalesce(l20.factor_condicion,           -2) then 1 else 0 end) dif_f_condicion,
       sum(case when coalesce(l.factor_corrector_comercial, -2) != coalesce(l20.factor_corrector_comercial, -2) then 1 else 0 end) dif_f_corr_comercial,
       sum(case when coalesce(l.factor_depreciacion,        -2) != coalesce(l20.factor_depreciacion,        -2) then 1 else 0 end) dif_f_depreciacion,
       sum(case when coalesce(l.factor_guia_comercial,      -2) != coalesce(l20.factor_guia_comercial,      -2) then 1 else 0 end) dif_f_guia_comercial,
       sum(case when coalesce(l.factor_otros,               -2) != coalesce(l20.factor_otros,               -2) then 1 else 0 end) dif_f_otros,
       sum(case when coalesce(round(l.valor_unitario),      -2) != coalesce(round(l20.valor_unitario),      -2) then 1 else 0 end) dif_valor_unitario,
       sum(case when coalesce(round(l.avaluo),              -2) != coalesce(round(l20.avaluo),              -2) then 1 else 0 end) dif_avaluo
  from qa.simulaciones_comparacion sc
  join avaluo.sim_predio p
        on p.id_simulacion = sc.id_simulacion_10
       and p.cod_comuna_actual in ('01201',   -- Iquique
                                   '01211',   -- Alto Hospicio
                                   '03201',   -- Copiapo
                                   '05301',   -- Valparaiso
                                   '14505')   -- Padre Hurtado)
  join avaluo.sim_linea l
        on l.id_simulacion = p.id_simulacion
       and l.rol = p.rol 
       and l.tipo_construccion = 1
  left join avaluo20.linea l20
        on l20.id_simulacion = sc.id_simulacion_20
       and l20.rol = l.rol
       and l20.tipo = l.tipo
       and l20.num_linea = l.num_linea
 group by p.cod_comuna_actual
 order by 1;

create view v_dif_predios as
select p.cod_comuna_actual cod_comuna,
       count(*) predios,
       sum(case when coalesce(p.avaluo_lineas_terreno,         -2) != coalesce(p20.avaluo_terreno,                -2) then 1 else 0 end) terreno,
       sum(case when coalesce(p.avaluo_lineas_construccion,    -2) != coalesce(p20.avaluo_construccion,           -2) then 1 else 0 end) construccion,
       sum(case when coalesce(p.factor_avaluo_global,          -2) != coalesce(p20.factor_avaluo_global,          -2) then 1 else 0 end) f_global,
       sum(case when coalesce(p.avaluo_global,                 -2) != coalesce(p20.avaluo_global,                 -2) then 1 else 0 end) global,
       sum(case when coalesce(p.avaluo_bienes_comunes,         -2) != coalesce(p20.avaluo_bienes_comunes,         -2) then 1 else 0 end) bbcc,
       sum(case when coalesce(p.avaluo_partes,                 -2) != coalesce(p20.avaluo_partes,                 -2) then 1 else 0 end) partes,
       sum(case when coalesce(p.avaluo_total,                  -2) != coalesce(p20.avaluo_total,                  -2) then 1 else 0 end) total,
       sum(case when coalesce(p.avaluo_total_anterior,         -2) != coalesce(p20.avaluo_total_anterior,         -2) then 1 else 0 end) total_anterior,
       sum(case when coalesce(p.avaluo_exento_comuna_anterior, -2) != coalesce(p20.avaluo_exento_comuna_anterior, -2) then 1 else 0 end) exen_comuna_ant,
       sum(case when coalesce(p.avaluo_exento_factor_anterior, -2) != coalesce(p20.avaluo_exento_factor_anterior, -2) then 1 else 0 end) exen_factor_ant,
       sum(case when coalesce(p.avaluo_exento_partes_anterior, -2) != coalesce(p20.avaluo_exento_partes_anterior, -2) then 1 else 0 end) exen_partes_ant,
       sum(case when coalesce(p.avaluo_exento_habita_anterior, -2) != coalesce(p20.avaluo_exento_habita_anterior, -2) then 1 else 0 end) exen_habita_ant,
       sum(case when coalesce(p.avaluo_exento_anterior,        -2) != coalesce(p20.avaluo_exento_anterior,        -2) then 1 else 0 end) exen_ant,
       sum(case when coalesce(p.avaluo_exento_comuna,          -2) != coalesce(p20.avaluo_exento_comuna,          -2) then 1 else 0 end) exen_comuna,
       sum(case when coalesce(p.avaluo_exento_factor,          -2) != coalesce(p20.avaluo_exento_factor,          -2) then 1 else 0 end) exen_factor,
       sum(case when coalesce(p.avaluo_exento_partes,          -2) != coalesce(p20.avaluo_exento_partes,          -2) then 1 else 0 end) exen_partes,
       sum(case when coalesce(p.avaluo_exento_habitacional,    -2) != coalesce(p20.avaluo_exento_habitacional,    -2) then 1 else 0 end) exen_habitacional,
       sum(case when coalesce(p.avaluo_exento_total,           -2) != coalesce(p20.avaluo_exento_total,           -2) then 1 else 0 end) exen_total,
       sum(case when coalesce(p.avaluo_exento,                 -2) != coalesce(p20.avaluo_exento,                 -2) then 1 else 0 end) exen,
       sum(case when coalesce(p.cuota_comparacion,             -2) != coalesce(p20.cuota_comparacion,             -2) then 1 else 0 end) cuota_comparacion,
       sum(case when coalesce(p.cuota_base,                    -2) != coalesce(p20.cuota_base,                    -2) then 1 else 0 end) cuota_base
  from qa.simulaciones_comparacion sc
  join avaluo.sim_predio p
        on p.id_simulacion = sc.id_simulacion_10
       and p.cod_comuna_actual in ('01201',   -- Iquique
                                   '01211',   -- Alto Hospicio
                                   '03201',   -- Copiapo
                                   '05301',   -- Valparaiso
                                   '14505')   -- Padre Hurtado)
  left join avaluo20.predio p20
        on p20.id_simulacion = sc.id_simulacion_20
       and p20.rol = p.rol
 group by p.cod_comuna_actual
 order by 1;

create view v_dif_predios_avaluo as
select cod_comuna,
       predios,
       terreno,
       construccion,
       f_global,
       global,
       bbcc,
       partes,
       total,
       total_anterior
  from v_dif_predios
 order by 1;
 
create view v_dif_predios_avaluo_exento as
select cod_comuna,
       predios,
       exen_comuna_ant,
       exen_factor_ant,
       exen_partes_ant,
       exen_habita_ant,
       exen_ant,
       exen_comuna,
       exen_factor,
       exen_partes,
       exen_habitacional,
       exen_total,
       exen
  from v_dif_predios
 order by 1;
 
create view v_dif_predios_contribuciones as
select cod_comuna,
       predios,
       cuota_comparacion,
       cuota_base
  from v_dif_predios
 order by 1;

create view v_dif_simulacion as
select s.id,
       s.avaluo_total_anterior,
       s.avaluo_total,
       s.avaluo_exento_hab_anterior,
       s.avaluo_exento_hab_proyectado avaluo_exento_hab_calc,
       s.avaluo_exento_hab,
       s.avaluo_cambio_tasa_anterior,
       s.avaluo_cambio_tasa_proyectado avaluo_cambio_tasa_calc,
       s.avaluo_cambio_tasa
  from qa.simulaciones_comparacion sc
  join avaluo.simulacion s
        on s.id = sc.id_simulacion_10
 union
select s.id,
       s.avaluo_total_anterior,
       s.avaluo_total,
       s.avaluo_exento_hab_anterior,
       s.avaluo_exento_hab_calc,
       s.avaluo_exento_hab,
       s.avaluo_cambio_tasa_anterior,
       s.avaluo_cambio_tasa_calc,
       s.avaluo_cambio_tasa
  from qa.simulaciones_comparacion sc
  join avaluo20.simulacion s
        on s.id = sc.id_simulacion_20;
 
create view v_tablas as
select 
     table_schema as base, 
     table_name as tabla, 
     round(((data_length + index_length) / 1024 / 1024), 2) `tamano (MB)` 
from information_schema.tables 
order by (data_length + index_length) desc;
