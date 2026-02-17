-- drop tables

-- drop table if exists av30_simulacion_ext.predio_terreno cascade;

-- create tables

-- tabla auxiliar que reune datos de lineas de predios asociados (BC o hijos) al predio,
-- facilita la obtencion de la linea representativa, con su AH y sus factores
create table av30_simulacion_ext.predio_linea_terreno (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    rol_asociado varchar(15) not null,
    num_linea decimal(4,0) not null,
    superficie decimal(11,2) not null,
    primary key (id_proceso, rol, rol_asociado, num_linea)
);

-- TODO: revisar si esta tabla se esta usando...
create table av30_simulacion_ext.predio_terreno (
    id_proceso mediumint not null,
    rol varchar(15) not null, -- rol cnp
    -- datos para SAS
    rol_asociado varchar(15),
    num_linea int,
    cod_ah varchar(6), -- ah de linea de terreno, de parte, o de bien comun
    cod_excepcion varchar(5),
    factor_altura decimal(5,2),
    factor_corrector_terreno decimal(5,2),
    factor_excepcion decimal(4,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_rebaja_camino decimal(5,2),
    factor_superficie decimal(5,2),
    factor_construccion_altura decimal(6,2),

    valor_unitario decimal(10,0),
    primary key (id_proceso, rol)
);

/*
create table av30_simulacion_ext.simulacion_resumen (
    id_proceso mediumint not null,
    simulacion decimal(5,1) not null,
    descripcion varchar(100) not null,
    moneda_eac decimal(5,0) not null,
    moneda_simulacion decimal(5,0) not null,
    factor_terreno decimal(5,2) not null,
    factor_construccion decimal(5,2) not null,
    tasa decimal(5,3) not null,
    num_predios mediumint not null,
    num_predios_afectos_vig mediumint not null,
    num_predios_afectos_sim mediumint not null,
    avaluo_terreno_vig decimal(20,0) not null,
    avaluo_construccion_vig decimal(20,0) not null,
    avaluo_total_vig decimal(20,0) not null,
    avaluo_exento_vig decimal(20,0) not null,
    avaluo_terreno_sim decimal(20,0) not null,
    avaluo_construccion_sim decimal(20,0) not null,
    avaluo_bc_sim decimal(20,0) not null,
    avaluo_total_sim decimal(20,0) not null,
    avaluo_exento_sim decimal(20,0) not null,
    cuota_comparacion decimal(20,0) not null,
    cuota_neta_1 decimal(20,0) not null,
    num_predios_alza_gradual mediumint not null,
    primary key (id_proceso)
);
*/

-- predios principales: se omiten BCs, hijos, y futuros
create table av30_simulacion_ext.sim_resumen_predios_ppales (
       id_proceso int not null,
       simulacion decimal(5,1) not null,
       descripcion varchar(100) not null,
       moneda_eac decimal(5,0) not null,
       moneda_simulacion decimal(5,0) not null,
       factor_terreno decimal(5,2) not null,
       factor_construccion decimal(5,2) not null,
       monto_exencion decimal(20,0),
       monto_cambio_tasa decimal(20,0),
       tasa1 decimal(5,3) not null,
       tasa2 decimal(5,3),
       num_predios int not null,
       avaluo_terreno_vig decimal(20,0) not null,
       avaluo_construccion_vig decimal(20,0) not null,
       avaluo_total_vig decimal(20,0) not null,
       avaluo_exento_vig decimal(20,0) not null,
       cuota_neta_calc_vig decimal(20,0) not null,
       cuota_neta_con_benef_vig decimal(20,0) not null,
       cuota_total_con_benef_vig decimal(20,0) not null,
       num_predios_afectos_vig int not null,
       avaluo_terreno_sim decimal(20,0) not null,
       avaluo_construccion_sim decimal(20,0) not null,
       avaluo_bc_terreno_sim decimal(20,0) not null,
       avaluo_bc_construccion_sim decimal(20,0) not null,
       avaluo_bc_sim decimal(20,0) not null,
       avaluo_global_sim decimal(20,0) not null,
       avaluo_total_sim decimal(20,0) not null,
       avaluo_exento_sim decimal(20,0) not null,
       cuota_neta_calc_sim decimal(20,0) not null,
       cuota_neta_con_benef_sim decimal(20,0) not null,
       cuota_total_con_benef_sim decimal(20,0) not null,
       num_predios_afectos_sim int not null,
       num_predios_alza_gradual_sim int not null,
       num_predios_afectos_vig_sim int not null,
       num_predios_exentos_vig_sim int not null,
       primary key (id_proceso)
);

insert into av30_simulacion_ext.sim_resumen_predios_ppales (
       id_proceso,
       simulacion,
       descripcion,
       moneda_eac,
       moneda_simulacion,
       factor_terreno,
       factor_construccion,
       monto_exencion,
       monto_cambio_tasa,
       tasa1,
       tasa2,
       num_predios,
       avaluo_terreno_vig,
       avaluo_construccion_vig,
       avaluo_total_vig,
       avaluo_exento_vig,
       cuota_neta_calc_vig,
       cuota_neta_con_benef_vig,
       cuota_total_con_benef_vig,
       num_predios_afectos_vig,
       avaluo_terreno_sim,
       avaluo_construccion_sim,
       avaluo_bc_terreno_sim,
       avaluo_bc_construccion_sim,
       avaluo_bc_sim,
       avaluo_global_sim,
       avaluo_total_sim,
       avaluo_exento_sim,
       cuota_neta_calc_sim,
       cuota_neta_con_benef_sim,
       cuota_total_con_benef_sim,
       num_predios_afectos_sim,
       num_predios_alza_gradual_sim,
       num_predios_afectos_vig_sim,
       num_predios_exentos_vig_sim
)
select s.id,
       s.simulacion,
       s.descripcion,
       eac.moneda,
       pp.moneda_simulacion,
       pp.factor_terreno,
       pp.factor_construccion,
       t1.avaluo_desde monto_exencion,
       t2.avaluo_desde monto_cambio_tasa,
       t1.tasa tasa1,
       t2.tasa tasa2,
       count(*),
       -- vigente
       sum(round(p.avaluo_terreno * coalesce(ipc.factor_actualizacion, 1.0))) avaluo_terreno_vig,
       sum(round(p.avaluo_construccion * coalesce(ipc.factor_actualizacion, 1.0))) avaluo_construccion_vig,
       sum(round(p.avaluo * coalesce(ipc.factor_actualizacion, 1.0))) avaluo_vig,
       sum(case when pae.rol is not null 
                then round(pae.avaluo_exento * coalesce(ipc.factor_actualizacion, 1.0))
                else round(p.avaluo_exento_dw * coalesce(ipc_ex.factor_actualizacion, 1.0))
           end) avaluo_exento_vig,
       sum(cs.cuota_sin_alza_gradual) cuota_calc_vig,
       sum(c.neta) cuota_neta_con_benef_vig,
       sum(c.total) cuota_total_con_benef_vig,
       sum(case when coalesce(c.total, 0) > 0 then 1 else 0 end) num_predios_afectos_vig,
       -- simulacion
       sum(a.avaluo_terreno) avaluo_terreno_sim,
       sum(a.avaluo_construccion) avaluo_construccion_sim,
       sum(a.avaluo_bienes_comunes_terreno) avaluo_bc_terreno_sim,
       sum(a.avaluo_bienes_comunes_construccion) avaluo_bc_construccion_sim,
       sum(a.avaluo_bienes_comunes) avaluo_bc_sim,
       sum(a.avaluo_global) avaluo_global_sim, 
       sum(a.avaluo) avaluo_sim,
       sum(e.avaluo_exento) avaluo_exento_sim,
       sum(cs2.cuota_semestral) cuota_neta_calc_sim,
       sum(c2.neta) cuota_neta_con_benef_sim,
       sum(c2.total) cuota_total_con_benef_sim,
       sum(case when coalesce(c2.total, 0) > 0 then 1 else 0 end) num_predios_afectos_sim,
       sum(case when c2.concepto = 2 then 1 else 0 end) num_predios_alza_gradual_sim,
       sum(case when coalesce(c.total, 0) > 0 and coalesce(c2.total, 0) > 0 then 1 else 0 end) afectos_vig_sim,
       sum(case when coalesce(c.total, 0) = 0 and coalesce(c2.total, 0) = 0 then 1 else 0 end) exentos_vig_sim
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
  join av30_proceso.eac eac
        on eac.eac = s.eac
  -- TODO: generalizar, esto funciona para habitacional!
  join av30_simulacion.tasas t1 
        on t1.id_proceso = s.id
       and t1.cod_destino = 'H'
       and t1.avaluo_hasta is not null
  join av30_simulacion.tasas t2
        on t2.id_proceso = s.id
       and t2.cod_destino = 'H'
       and t2.avaluo_hasta is null
  join av30_catastro.catastro_cuota_sag ccs 
        on ccs.id_catastro = s.id_catastro
       and ccs.activo = 1
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
       and cc.activo = 1
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo in ('RI', 'RP')
       and p.ano_vigencia_desde < eac.ano
       -- and p.cod_comuna = '01101'
       -- and p.manzana = '00001'
  left join av30_proceso.eac eab
        on eab.eac = p.eac_base
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  left join av30_catastro_ext.predio_avaluo_exento pae
        on pae.id_catastro = s.id_catastro
       and pae.rol = p.rol
  left join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo 
       and e.rol = p.rol
  left join av30_catastro.cuota_sag cs 
        on cs.id_catastro_cuota_sag = ccs.id
       and cs.rol = p.rol
  left join av30_catastro.cuota c
        on c.id_catastro_cuota = cc.id
       and c.rol = p.rol
       and c.num_cuota = 1
  left join av30_simulacion.cuota_sag cs2
        on cs2.id_proceso = s.id
       and cs2.rol = p.rol
  left join av30_simulacion.cuota_semestral c2
        on c2.id_proceso = s.id
       and c2.rol = p.rol
       and c2.cuota = 1
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac destino
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_ex 
        on ipc_ex.moneda1 = coalesce(p.moneda_avaluo_exento_dw, eab.moneda)
       and ipc_ex.moneda2 = eac.moneda
 where s.eac = '19'
   and s.simulacion between 68 and 76
 group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
 order by 1;

-- resumen
select r.simulacion,
       r.descripcion,
       r.monto_exencion,
       r.monto_cambio_tasa,
       r.tasa1,
       r.tasa2,
       r.num_predios,
       r.avaluo_total_vig,
       r.avaluo_exento_vig,
       r.cuota_neta_calc_vig,
       r.num_predios_afectos_vig,
       r.num_predios - r.num_predios_afectos_vig num_predios_exentos_vig,
       r.avaluo_total_sim,
       r.avaluo_exento_sim,
       r.cuota_neta_calc_sim,
       r.num_predios_afectos_sim,
       r.num_predios - r.num_predios_afectos_sim num_predios_exentos_sim,
       r.num_predios_afectos_vig_sim,
       r.num_predios_exentos_vig_sim
  from av30_simulacion_ext.sim_resumen_predios_ppales r
 where r.simulacion >= 77
 order by r.simulacion;
