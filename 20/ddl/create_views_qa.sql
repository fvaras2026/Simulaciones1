use qa;

/* drop views */

drop view if exists v_dif_contribuciones cascade;
drop view if exists v_dif_lineas_construccion cascade;
drop view if exists v_dif_lineas_terreno cascade;
drop view if exists v_dif_predios cascade;
drop view if exists v_dif_predios_avaluo cascade;
drop view if exists v_dif_predios_avaluo_exento cascade;
drop view if exists v_dif_predios_contribuciones cascade;
drop view if exists v_dif_predios_sas cascade;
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
select sc.id_simulacion_10 sim10,
       sc.id_simulacion_20 sim20,
       l20.cod_comuna,
       count(*) lineas,
       sum(case when coalesce(l.cod_ah,               '-') != coalesce(l20.cod_ah,               '-') then 1 else 0 end) ah,
       sum(case when coalesce(l.cod_excepcion,        '-') != coalesce(l20.cod_excepcion,        '-') then 1 else 0 end) excepcion,
       sum(case when coalesce(l.factor_altura,         -2) != coalesce(l20.factor_altura,         -2) then 1 else 0 end) f_altura,
       sum(case when coalesce(l.factor_comuna_ah,      -2) != coalesce(l20.factor_comuna_ah,      -2) then 1 else 0 end) f_comuna_ah,
       sum(case when coalesce(l.factor_excepcion,      -2) != coalesce(l20.factor_excepcion,      -2) then 1 else 0 end) f_excepcion,
       sum(case when coalesce(l.factor_frente_fondo,   -2) != coalesce(l20.factor_frente_fondo,   -2) then 1 else 0 end) f_frente_fondo,
       sum(case when coalesce(l.factor_guia_terreno,   -2) != coalesce(l20.factor_guia_terreno,   -2) then 1 else 0 end) f_guia_terreno,
       sum(case when coalesce(l.factor_superficie,     -2) != coalesce(l20.factor_superficie,     -2) then 1 else 0 end) f_superficie,
       sum(case when coalesce(round(l.valor_unitario), -2) != coalesce(round(l20.valor_unitario), -2) then 1 else 0 end) valor_unitario,
       sum(case when coalesce(round(l.avaluo),         -2) != coalesce(round(l20.avaluo),         -2) then 1 else 0 end) avaluo
  from qa.simulaciones_comparacion sc
  join avaluo20.linea l20
        on l20.id_simulacion = sc.id_simulacion_20
       and l20.tipo_terreno = 1
  join avaluo.sim_linea l
        on l.id_simulacion = sc.id_simulacion_10
       and l.rol = l20.rol
       and l.tipo = l20.tipo
       and l.num_linea = l20.num_linea
 group by sc.id_simulacion_10,
       sc.id_simulacion_20,
       l20.cod_comuna
 order by 1, 2, 3;

create view v_dif_lineas_construccion as
select sc.id_simulacion_10 sim10,
       sc.id_simulacion_20 sim20,
       l20.cod_comuna,
       count(*) lineas,
       sum(case when coalesce(l.cod_destino_predio,        '-') != coalesce(l20.cod_destino_predio,        '-') then 1 else 0 end) cod_destino_predio,
       sum(case when coalesce(l.superficie,                 -2) != coalesce(l20.superficie,                 -2) then 1 else 0 end) superficie,
       sum(case when coalesce(l.factor_comunal,             -2) != coalesce(l20.factor_comunal,             -2) then 1 else 0 end) f_cormunal,
       sum(case when coalesce(l.factor_condicion,           -2) != coalesce(l20.factor_condicion,           -2) then 1 else 0 end) f_condicion,
       sum(case when coalesce(l.factor_corrector_comercial, -2) != coalesce(l20.factor_corrector_comercial, -2) then 1 else 0 end) f_corr_comercial,
       sum(case when coalesce(l.factor_depreciacion,        -2) != coalesce(l20.factor_depreciacion,        -2) then 1 else 0 end) f_depreciacion,
       sum(case when coalesce(l.factor_guia_comercial,      -2) != coalesce(l20.factor_guia_comercial,      -2) then 1 else 0 end) f_guia_comercial,
       sum(case when coalesce(l.factor_otros,               -2) != coalesce(l20.factor_otros,               -2) then 1 else 0 end) f_otros,
       sum(case when coalesce(round(l.valor_unitario),      -2) != coalesce(round(l20.valor_unitario),      -2) then 1 else 0 end) valor_unitario,
       sum(case when coalesce(round(l.avaluo),              -2) != coalesce(round(l20.avaluo),              -2) then 1 else 0 end) avaluo
  from qa.simulaciones_comparacion sc
  join avaluo20.linea l20
        on l20.id_simulacion = sc.id_simulacion_20
       and l20.tipo_construccion = 1
  join avaluo.sim_linea l
        on l.id_simulacion = sc.id_simulacion_10
       and l.rol = l20.rol
       and l.tipo = l20.tipo
       and l.num_linea = l20.num_linea
 group by sc.id_simulacion_10,
       sc.id_simulacion_20,
       l20.cod_comuna
 order by 1, 2, 3;

create view v_dif_predios as
select sc.id_simulacion_10 sim10,
       sc.id_simulacion_20 sim20,
       p20.cod_comuna,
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
       sum(case when coalesce(p.avaluo_exento_anterior,        -2) != coalesce(p20.avaluo_exento_anterior_hist,   -2) then 1 else 0 end) exen_ant,
       sum(case when coalesce(p.avaluo_exento_comuna,          -2) != coalesce(p20.avaluo_exento_comuna,          -2) then 1 else 0 end) exen_comuna,
       sum(case when coalesce(p.avaluo_exento_factor,          -2) != coalesce(p20.avaluo_exento_factor,          -2) then 1 else 0 end) exen_factor,
       sum(case when coalesce(p.avaluo_exento_partes,          -2) != coalesce(p20.avaluo_exento_partes,          -2) then 1 else 0 end) exen_partes,
       sum(case when coalesce(p.avaluo_exento_habitacional,    -2) != coalesce(p20.avaluo_exento_habitacional,    -2) then 1 else 0 end) exen_habitacional,
       sum(case when coalesce(p.avaluo_exento_total,           -2) != coalesce(p20.avaluo_exento_total,           -2) then 1 else 0 end) exen_total,
       sum(case when coalesce(p.avaluo_exento,                 -2) != coalesce(p20.avaluo_exento,                 -2) then 1 else 0 end) exen,
       sum(case when coalesce(p.cuota_comparacion,             -2) != coalesce(p20.cuota_comparacion,             -2) then 1 else 0 end) cuota_comparacion,
       sum(case when coalesce(p.cuota_base,                    -2) != coalesce(p20.cuota_base,                    -2) then 1 else 0 end) cuota_base,
       sum(case when coalesce(p.hay_sobretasa,                 -2) != coalesce(p20.hay_sobretasa,                 -2) then 1 else 0 end) hay_sobretasa,
       sum(case when coalesce(p.cod_ah,                        -2) != coalesce(p20.cod_ah,                        -2) then 1 else 0 end) cod_ah,
       sum(case when coalesce(p.factor_altura,                 -2) != coalesce(p20.factor_altura,                 -2) then 1 else 0 end) factor_altura,
       sum(case when coalesce(p.cod_excepcion,                 -2) != coalesce(p20.cod_excepcion,                 -2) then 1 else 0 end) cod_excepcion,
       sum(case when coalesce(p.factor_excepcion,              -2) != coalesce(p20.factor_excepcion,              -2) then 1 else 0 end) factor_excepcion,
       sum(case when coalesce(p.rol_bc,                        -2) != coalesce(p20.rol_bc,                        -2) then 1 else 0 end) rol_bc,
       sum(case when coalesce(p.factor_prorrateo_bc,           -2) != coalesce(p20.factor_prorrateo_bc,           -2) then 1 else 0 end) factor_prorrateo_bc,
       sum(case when coalesce(p.avaluo_bc,                     -2) != coalesce(p20.avaluo_bc,                     -2) then 1 else 0 end) avaluo_bc,
       sum(case when coalesce(p.avaluo_bc_prorrateado,         -2) != coalesce(p20.avaluo_bc_prorrateado,         -2) then 1 else 0 end) avaluo_bc_prorrateado
  from qa.simulaciones_comparacion sc
  join avaluo20.predio p20
        on p20.id_simulacion = sc.id_simulacion_20
  join avaluo.sim_predio p
        on p.id_simulacion = sc.id_simulacion_10
       and p.rol = p20.rol
 group by sc.id_simulacion_10,
       sc.id_simulacion_20,
       p20.cod_comuna
 order by 1, 2, 3;

create view v_dif_predios_avaluo as
select sim10,
       sim20,
       cod_comuna,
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
 order by 1, 2, 3;
 
create view v_dif_predios_avaluo_exento as
select sim10,
       sim20,
       cod_comuna,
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
 order by 1, 2, 3;
 
create view v_dif_predios_contribuciones as
select sim10,
       sim20,
       cod_comuna,
       predios,
       cuota_comparacion,
       cuota_base,
       hay_sobretasa
  from v_dif_predios
 order by 1, 2, 3;

create view v_dif_predios_sas as
select sim10,
       sim20,
       cod_comuna,
       predios,
       cod_ah,
       factor_altura,
       cod_excepcion,
       factor_excepcion,
       rol_bc,
       factor_prorrateo_bc,
       avaluo_bc,
       avaluo_bc_prorrateado
  from v_dif_predios
 order by 1, 2, 3;
 
create view v_dif_contribuciones as
select sc.id_simulacion_10 sim10,
       sc.id_simulacion_20 sim20,
       c20.cod_comuna,
       count(*) contribuciones,
       sum(case when coalesce(c.cont_sin_benef_alza_gradual, -2) != coalesce(c20.cuota_sin_benef_alza_gradual, -2) then 1 else 0 end) sin_alzagradual,
       sum(case when coalesce(c.cont_adicional,              -2) != coalesce(c20.cuota_adicional,              -2) then 1 else 0 end) adicional,
       sum(case when coalesce(c.hay_sobretasa,               -2) != coalesce(c20.hay_sobretasa,                -2) then 1 else 0 end) hay_sobretasa,
       sum(case when coalesce(c.cont_sobretasa_calc,         -2) != coalesce(c20.cuota_sobretasa_calc,         -2) then 1 else 0 end) sobretasa_c,
       sum(case when coalesce(c.cont_sobretasa,              -2) != coalesce(c20.cuota_sobretasa,              -2) then 1 else 0 end) sobretasa,
       sum(case when coalesce(c.cont_neta_bam,               -2) != coalesce(c20.cuota_neta_bam,               -2) then 1 else 0 end) neta_bam,
       sum(case when coalesce(c.cont_adicional_bam,          -2) != coalesce(c20.cuota_adicional_bam,          -2) then 1 else 0 end) adicional_bam,
       sum(case when coalesce(c.cont_sobretasa_bam,          -2) != coalesce(c20.cuota_sobretasa_bam,          -2) then 1 else 0 end) sobretasa_bam,
       sum(case when coalesce(c.cont_neta_1_final,           -2) != coalesce(c20.cuota_neta1,                  -2) then 1 else 0 end) neta1,
       sum(case when coalesce(c.cont_neta_2,                 -2) != coalesce(c20.cuota_neta2,                  -2) then 1 else 0 end) neta2
  from qa.simulaciones_comparacion sc
  join avaluo20.contribucion c20
        on c20.id_simulacion = sc.id_simulacion_20
  join avaluo.sim_contribuciones2 c
        on c.id_simulacion = sc.id_simulacion_10
       and c.rol = c20.rol
 group by sc.id_simulacion_10,
       sc.id_simulacion_20,
       c20.cod_comuna
 order by 1, 2, 3;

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
