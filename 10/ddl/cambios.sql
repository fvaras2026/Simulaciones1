-- 08/nov/2021

alter table sim_linea add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end);
alter table sim_linea add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end);
alter table sim_predio add manzana_actual varchar(5);
alter table sim_predio add num_predio_actual varchar(5);

create table datos_linea_terreno
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5),
    manzana varchar(5),
    rol varchar(15),
    num_linea decimal(4,0),

    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _manzana varchar(5) as (coalesce(manzana, '_')),
    _rol varchar(15) as (coalesce(rol, '_')),
    _num_linea decimal(4,0) as (coalesce(num_linea, -1)),
    
    unique (id_simulacion, _cod_comuna, _manzana, _rol, _num_linea)
);

alter table datos_linea_terreno add index idx_dalite_rol(id_simulacion, rol);

alter table sim_linea modify 
    avaluo_calculado decimal(20,0) as (case when tipo = 'CO' then valor_unitario
                                                                * superficie
                                                                * coalesce(factor_depreciacion, 1)
                                                                * coalesce(factor_guia_comercial, 1)
                                                                * coalesce(factor_corrector_comercial, 1)
                                                                * coalesce(factor_comunal, 1)
                                                                * coalesce(factor_condicion, 1)
                                                                * coalesce(factor_otros, 1)
                                                             else valor_unitario 
                                                                * superficie 
                                                                * coalesce(factor_guia_terreno, 1)
                                                                * coalesce(factor_terreno, 1)
                                      end);

-- 17/nov/2021

create table caso_excepcional
(
    cod_excepcion varchar(5) not null,
    descripcion varchar(500) not null,
    factor decimal(4,2) not null,
    primary key (cod_excepcion)
);

drop view if exists v_predio;

create view v_predio as
select p.id_simulacion,
       concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
       p.rol_actual as rol,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       c.cod_comuna,
       c.nombre_comuna as comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       p.cod_ah,
       p.factor_altura,
       p.cod_excepcion,
       concat(p.cod_excepcion, ' - ', coalesce(ce.descripcion, ' ')) as excepcion,
       p.factor_excepcion,
       p.manzana,
       p.num_predio,
       p.cod_destino,
       d.descripcion destino,
       p.superficie,
       p.ano_vigencia_desde,
       p.ano_vigencia_hasta,
       p.piso_maximo,
       p.factor_exencion,
       p.cod_exencion,
       p.tasa_menor_anterior,
       p.tasa_mayor_anterior,
       p.tasa_menor,
       p.tasa_mayor,
       p.avaluo_total_anterior,
       p.avaluo_exento_anterior,
       p.avaluo_total_anterior - p.avaluo_exento_anterior_ajustado as avaluo_afecto_anterior,
       case when p.avaluo_total_anterior > p.avaluo_exento_anterior_ajustado then 1 else 0 end as afecto_anterior,
       p.avaluo_exento_comuna_anterior,
       p.avaluo_exento_factor_anterior,
       p.avaluo_exento_partes_anterior,
       p.avaluo_exento_habita_anterior,
       p.avaluo_exento_anterior_ajustado,
       p.avaluo_lineas_terreno,
       p.avaluo_lineas_construccion,
       p.avaluo_global,
       p.factor_avaluo_global,
       p.avaluo_partes,
       p.avaluo_bienes_comunes,
       p.avaluo_total,
       p.avaluo_exento_comuna,
       p.avaluo_exento_factor,
       p.avaluo_exento_partes,
       p.avaluo_exento_habitacional,
       p.avaluo_exento,
       p.avaluo_afecto,
       p.afecto,
       p.hay_reavaluo,
       p.hay_sobretasa,
       p.cuota_comparacion,
       p.cuota_base,
       p.cuota_sin_benef_alza_gradual
  from sim_predio p
  join simulacion s on s.id = p.id_simulacion
  left join comuna c on c.cod_comuna = p.cod_comuna_actual
  left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d on d.cod_destino = p.cod_destino
  left join caso_excepcional ce on ce.cod_excepcion = p.cod_excepcion
  ;

insert into condicion_linea_construccion(cod_condicion, descripcion, factor) values('PC', 'ANULA CONDICION PZ', 1.0);
insert into condicion_linea_construccion(cod_condicion, descripcion, factor) values('SC', 'ANULA CONDICION SB', 1.0);
insert into condicion_linea_construccion(cod_condicion, descripcion, factor) values('TM', 'CATASTROFE', 0.0);

alter table direccion_regional add orden decimal(2);

update direccion_regional set orden = 1 where nombre_direccion_regional = 'ARICA';
update direccion_regional set orden = 2 where nombre_direccion_regional = 'IQUIQUE';
update direccion_regional set orden = 3 where nombre_direccion_regional = 'ANTOFAGASTA';
update direccion_regional set orden = 4 where nombre_direccion_regional = 'COPIAPO';
update direccion_regional set orden = 5 where nombre_direccion_regional = 'LA SERENA';
update direccion_regional set orden = 6 where nombre_direccion_regional = 'VALPARAISO';
update direccion_regional set orden = 7 where nombre_direccion_regional = 'STGO CENTRO';
update direccion_regional set orden = 8 where nombre_direccion_regional = 'STGO PONIENTE';
update direccion_regional set orden = 9 where nombre_direccion_regional = 'STGO ORIENTE';
update direccion_regional set orden = 10 where nombre_direccion_regional = 'STGO SUR';
update direccion_regional set orden = 11 where nombre_direccion_regional = 'STGO NORTE';
update direccion_regional set orden = 12 where nombre_direccion_regional = 'RANCAGUA';
update direccion_regional set orden = 13 where nombre_direccion_regional = 'TALCA';
update direccion_regional set orden = 14 where nombre_direccion_regional = 'CHILLAN';
update direccion_regional set orden = 15 where nombre_direccion_regional = 'CONCEPCION';
update direccion_regional set orden = 16 where nombre_direccion_regional = 'TEMUCO';
update direccion_regional set orden = 17 where nombre_direccion_regional = 'VALDIVIA';
update direccion_regional set orden = 18 where nombre_direccion_regional = 'PUERTO MONTT';
update direccion_regional set orden = 19 where nombre_direccion_regional = 'COYHAIQUE';
update direccion_regional set orden = 20 where nombre_direccion_regional = 'PUNTA ARENAS';

-- 19/nov/2021

alter table sim_predio add avaluo_terreno_anterior decimal(20,0);
alter table sim_predio add avaluo_construccion_anterior decimal(20,0);

drop view v_predio;

create view v_predio as
select p.id_simulacion,
       concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
       p.rol_actual as rol,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       c.cod_comuna,
       c.nombre_comuna as comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       dr.orden as orden_direccion_regional,
       p.cod_ah,
       p.factor_altura,
       p.cod_excepcion,
       concat(p.cod_excepcion, ' - ', coalesce(ce.descripcion, ' ')) as excepcion,
       p.factor_excepcion,
       p.manzana,
       p.num_predio,
       p.cod_destino,
       d.descripcion destino,
       p.superficie,
       p.ano_vigencia_desde,
       p.ano_vigencia_hasta,
       p.piso_maximo,
       p.factor_exencion,
       p.cod_exencion,
       p.tasa_menor_anterior,
       p.tasa_mayor_anterior,
       p.tasa_menor,
       p.tasa_mayor,
       p.avaluo_terreno_anterior,
       p.avaluo_construccion_anterior,
       p.avaluo_total_anterior,
       p.avaluo_exento_anterior,
       p.avaluo_total_anterior - p.avaluo_exento_anterior_ajustado as avaluo_afecto_anterior,
       case when p.avaluo_total_anterior > p.avaluo_exento_anterior_ajustado then 1 else 0 end as afecto_anterior,
       p.avaluo_exento_comuna_anterior,
       p.avaluo_exento_factor_anterior,
       p.avaluo_exento_partes_anterior,
       p.avaluo_exento_habita_anterior,
       p.avaluo_exento_anterior_ajustado,
       p.avaluo_lineas_terreno,
       p.avaluo_lineas_construccion,
       p.avaluo_global,
       p.factor_avaluo_global,
       p.avaluo_partes,
       p.avaluo_bienes_comunes,
       p.avaluo_total,
       p.avaluo_exento_comuna,
       p.avaluo_exento_factor,
       p.avaluo_exento_partes,
       p.avaluo_exento_habitacional,
       p.avaluo_exento,
       p.avaluo_afecto,
       p.afecto,
       p.hay_reavaluo,
       p.hay_sobretasa,
       p.cuota_comparacion,
       p.cuota_base,
       p.cuota_sin_benef_alza_gradual
  from sim_predio p
  join simulacion s on s.id = p.id_simulacion
  left join comuna c on c.cod_comuna = p.cod_comuna_actual
  left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d on d.cod_destino = p.cod_destino
  left join caso_excepcional ce on ce.cod_excepcion = p.cod_excepcion
  ;

alter table simulacion add factor_r decimal(3,1) not null default 1;

-- 20/nov/2021

alter table predio_eac add avaluo_terreno decimal(20,0);
alter table predio_eac add avaluo_construccion decimal(20,0);

drop view if exists v_predio;

create view v_predio as
select p.id_simulacion,
       concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
       'simulado' as tiempo,
       p.rol_actual as rol,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       c.cod_comuna,
       c.nombre_comuna as comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       dr.orden as orden_direccion_regional,
       p.cod_ah,
       p.factor_altura,
       p.cod_excepcion,
       concat(p.cod_excepcion, ' - ', coalesce(ce.descripcion, ' ')) as excepcion,
       p.factor_excepcion,
       p.manzana,
       p.num_predio,
       p.cod_destino,
       d.descripcion destino,
       p.superficie,
       p.ano_vigencia_desde,
       p.ano_vigencia_hasta,
       p.piso_maximo,
       -- p.cod_exencion1,
       -- e1.descripcion exencion1,
       -- p.ano_exencion1,
       -- p.factor_exencion1,
       -- p.cod_exencion2,
       -- e2.descripcion exencion2,
       -- p.ano_exencion2,
       -- p.factor_exencion2,
       -- p.cod_exencion_particular,
       -- p.factor_exencion_particular,
       p.factor_exencion,
       p.cod_exencion,
       p.tasa_menor_anterior,
       p.tasa_mayor_anterior,
       p.tasa_menor,
       p.tasa_mayor,
       pe.avaluo_terreno as avaluo_terreno_anterior,
       pe.avaluo_construccion as avaluo_construccion_anterior,
       pe.avaluo_total_anterior,
       pe.avaluo_exento_anterior,
       -- p.avaluo_total_anterior - p.avaluo_exento_anterior_ajustado as avaluo_afecto_anterior,
       pe.avaluo_total_anterior - pe.avaluo_exento_anterior as avaluo_afecto_anterior,
       case when pe.avaluo_total_anterior > pe.avaluo_exento_anterior then 1 else 0 end as afecto_anterior,
       -- p.avaluo_exento_comuna_anterior,
       0 as avaluo_exento_comuna_anterior,
       -- p.avaluo_exento_factor_anterior,
       0 as avaluo_exento_factor_anterior,
       -- p.avaluo_exento_partes_anterior,
       0 as avaluo_exento_partes_anterior,
       -- p.avaluo_exento_habita_anterior,
       0 as avaluo_exento_habita_anterior,
       -- p.avaluo_exento_anterior_ajustado,
       0 as avaluo_exento_anterior_ajustado,
       p.avaluo_lineas_terreno as avaluo_terreno,
       p.avaluo_lineas_construccion as avaluo_construccion,
       p.avaluo_global,
       p.factor_avaluo_global,
       p.avaluo_partes,
       p.avaluo_bienes_comunes,
       p.avaluo_total,
       p.avaluo_exento_comuna,
       p.avaluo_exento_factor,
       p.avaluo_exento_partes,
       p.avaluo_exento_habitacional,
       p.avaluo_exento,
       p.avaluo_afecto,
       p.afecto,
       p.hay_reavaluo,
       p.hay_sobretasa,
       p.cuota_comparacion,
       p.cuota_base,
       p.cuota_sin_benef_alza_gradual
  from sim_predio p
  join simulacion s on s.id = p.id_simulacion
  join predio_eac pe on pe.rol = p.rol 
  left join comuna c on c.cod_comuna = p.cod_comuna_actual
  left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d on d.cod_destino = p.cod_destino
  left join caso_excepcional ce on ce.cod_excepcion = p.cod_excepcion
  -- left join exencion e1 on e1.cod_exencion = p.cod_exencion1
  -- left join exencion e2 on e2.cod_exencion = p.cod_exencion2
 where p.id_simulacion = 30
 
 union all

select sp.id_simulacion,
       concat(s.origen, lpad(s.simulacion, 3, '0')) as simulacion,
       'actual' as tiempo,
       sp.rol_actual as rol,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       c.cod_comuna,
       c.nombre_comuna as comuna,
       dr.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       dr.orden as orden_direccion_regional,
       sp.cod_ah,
       sp.factor_altura,
       sp.cod_excepcion,
       concat(sp.cod_excepcion, ' - ', coalesce(ce.descripcion, ' ')) as excepcion,
       sp.factor_excepcion,
       sp.manzana,
       sp.num_predio,
       sp.cod_destino,
       d.descripcion destino,
       p.superficie,
       p.ano_vigencia_desde,
       p.ano_vigencia_hasta,
       p.piso_maximo,
       -- p.cod_exencion1,
       -- e1.descripcion exencion1,
       -- p.ano_exencion1,
       -- p.factor_exencion1,
       -- p.cod_exencion2,
       -- e2.descripcion exencion2,
       -- p.ano_exencion2,
       -- p.factor_exencion2,
       -- p.cod_exencion_particular,
       -- p.factor_exencion_particular,
       sp.factor_exencion,
       sp.cod_exencion,
       sp.tasa_menor_anterior,
       sp.tasa_mayor_anterior,
       sp.tasa_menor,
       sp.tasa_mayor,
       0 as avaluo_terreno_anterior,
       0 as avaluo_construccion_anterior,
       0 as avaluo_total_anterior,
       0 as avaluo_exento_anterior,
       0 as avaluo_afecto_anterior,
       0 as afecto_anterior,
       0 as avaluo_exento_comuna_anterior,
       0 as avaluo_exento_factor_anterior,
       0 as avaluo_exento_partes_anterior,
       0 as avaluo_exento_habita_anterior,
       0 as avaluo_exento_anterior_ajustado,
       p.avaluo_terreno,
       p.avaluo_construccion,
       p.avaluo_global,
       sp.factor_avaluo_global,
       sp.avaluo_partes,
       sp.avaluo_bienes_comunes,
       p.avaluo_total_anterior as avaluo_total,
       sp.avaluo_exento_comuna,
       sp.avaluo_exento_factor,
       sp.avaluo_exento_partes,
       sp.avaluo_exento_habitacional,
       p.avaluo_exento_anterior as avaluo_exento,
       p.avaluo_total_anterior - p.avaluo_exento_anterior as avaluo_afecto,
       case when p.avaluo_total_anterior > p.avaluo_exento_anterior then 1 else 0 end as afecto,
       0 as hay_reavaluo,
       0 as hay_sobretasa,
       0 as cuota_comparacion,
       0 as cuota_base,
       0 as cuota_sin_benef_alza_gradual
  from sim_predio sp
  join simulacion s on s.id = sp.id_simulacion
  join predio_eac p on p.rol = sp.rol 
  left join comuna c on c.cod_comuna = sp.cod_comuna_actual
  left join direccion_regional dr on dr.cod_direccion_regional = c.cod_direccion_regional
  left join destino d on d.cod_destino = sp.cod_destino
  left join caso_excepcional ce on ce.cod_excepcion = sp.cod_excepcion
  -- left join exencion e1 on e1.cod_exencion = p.cod_exencion1
  -- left join exencion e2 on e2.cod_exencion = p.cod_exencion2
 where sp.id_simulacion = 30;

-- 22/nov/2021

create table sal_predio(
    id_simulacion mediumint not null,
    simulacion varchar(4) not null,
    tiempo varchar(10) not null,
    rol varchar(15) not null,
    rol_cnp varchar(15) not null,
    eac_base varchar(10),
    tipo varchar(5),
    cod_comuna varchar(5),
    comuna varchar(100),
    cod_direccion_regional varchar(5),
    direccion_regional varchar(100),
    orden_direccion_regional decimal(2),
    cod_ah varchar(6),
    factor_altura decimal(5,2),
    cod_excepcion varchar(5),
    excepcion varchar(600),
    factor_excepcion decimal(4,2),
    manzana varchar(5),
    num_predio varchar(5),
    cod_destino varchar(5),
    destino varchar(100),
    superficie decimal(10),
    ano_vigencia_desde decimal(4),
    ano_vigencia_hasta decimal(4),
    piso_maximo decimal(3),
    -- cod_exencion1,
    -- exencion1,
    -- ano_exencion1,
    -- factor_exencion1,
    -- cod_exencion2,
    -- exencion2,
    -- ano_exencion2,
    -- factor_exencion2,
    -- cod_exencion_particular,
    -- factor_exencion_particular,
    factor_exencion decimal(4,2),
    cod_exencion varchar(5),
    tasa_menor_anterior decimal(5,3),
    tasa_mayor_anterior decimal(5,3),
    tasa_menor decimal(5,3),
    tasa_mayor decimal(5,3),
    avaluo_terreno_anterior decimal(20),
    avaluo_construccion_anterior decimal(20),
    avaluo_total_anterior decimal(20),
    avaluo_exento_anterior decimal(20),
    -- avaluo_afecto_anterior,
    avaluo_afecto_anterior decimal(20),
    afecto_anterior decimal(20),
    -- avaluo_exento_comuna_anterior,
    avaluo_exento_comuna_anterior decimal(20),
    -- avaluo_exento_factor_anterior,
    avaluo_exento_factor_anterior decimal(20),
    -- avaluo_exento_partes_anterior,
    avaluo_exento_partes_anterior decimal(20),
    -- avaluo_exento_habita_anterior,
    avaluo_exento_habita_anterior decimal(20),
    -- avaluo_exento_anterior_ajustado,
    avaluo_exento_anterior_ajustado decimal(20),
    avaluo_terreno decimal(20),
    avaluo_construccion decimal(20),
    avaluo_global decimal(20),
    factor_avaluo_global decimal(5,2),
    avaluo_partes decimal(20),
    avaluo_bienes_comunes decimal(20),
    avaluo_total decimal(20),
    avaluo_exento_comuna decimal(20),
    avaluo_exento_factor decimal(20),
    avaluo_exento_partes decimal(20),
    avaluo_exento_habitacional decimal(20),
    avaluo_exento decimal(20),
    avaluo_afecto decimal(20),
    afecto decimal(1),
    hay_reavaluo decimal(1),
    hay_sobretasa decimal(1),
    cuota_comparacion decimal(20),
    cuota_base decimal(20),
    cuota_sin_benef_alza_gradual decimal(20)
);

alter table sal_predio add primary key (id_simulacion, tiempo, rol);

-- 23/nov/2021:

insert into clase(cod_clase, tipo, depreciacion, max_depreciacion, descripcion)
values('OP', 'C', 0.5, 1, 'FALTA');

alter table factor_altura drop constraint fk_falaho;
alter table factor_superficie drop constraint fk_fsuaho;

alter table factor_superficie
change column superficie_desde superficie_desde decimal(9) not null,
change column superficie_hasta superficie_hasta decimal(9);

create table ubicacion_ah
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    cod_ubicacion varchar(5) not null,
    primary key (id_simulacion, cod_comuna, cod_ah)
);

--  24/nov/2021:

create table factor_ah
(
    id_simulacion mediumint not null default -1,
    cod_ah varchar(6) not null,
    factor decimal(5,2) not null,
    primary key (id_simulacion, cod_ah)
);

update simulacion
   set tasa_menor = 0.933,
       tasa_mayor = 1.088,
       factor_pc = 0.4,
       factor_linea_terreno = 0.6,
       factor_linea_construccion = 1
 where id = -1;

alter table eac_base add factor_actualizacion decimal(7,6);

update eac_base
   set factor_actualizacion = 1.109812
 where eac_base = '11';

update eac_base
   set factor_actualizacion = 1.082581
 where eac_base = '12';

-- 25/nov/2021:

alter table stg_bien_comun add index idx_stgbcm_bcm(comuna, manzana, predio);

-- 29/nov/2021:

alter table sim_linea_comp
drop column factores_iguales,
drop column factores_construccion_iguales,
drop column factores_terreno_iguales;

alter table sim_linea_comp add
    factores_terreno_iguales decimal(1,0) as (
        case when coalesce(cod_ah_1,             '-') != coalesce(cod_ah_2,             '-') then 0
             when coalesce(factor_altura_1,       -1) != coalesce(factor_altura_2,       -1) then 0
             when coalesce(factor_excepcion_1,    -1) != coalesce(factor_excepcion_2,    -1) then 0
             when coalesce(factor_frente_fondo_1, -1) != coalesce(factor_frente_fondo_2, -1) then 0
             when coalesce(factor_guia_terreno_1, -1) != coalesce(factor_guia_terreno_2, -1) then 0
             when coalesce(factor_superficie_1,   -1) != coalesce(factor_superficie_2,   -1) then 0
             when coalesce(factor_terreno_1,      -1) != coalesce(factor_terreno_2,      -1) then 0
             else 1
        end
    );
    
alter table sim_linea_comp add
    factores_construccion_iguales decimal(1,0) as (
        case when coalesce(factor_depreciacion_1,        -1) != coalesce(factor_depreciacion_2,        -1) then 0
             when coalesce(factor_guia_comercial_1,      -1) != coalesce(factor_guia_comercial_2,      -1) then 0
             when coalesce(factor_corrector_comercial_1, -1) != coalesce(factor_corrector_comercial_2, -1) then 0
             when coalesce(factor_otros_1,               -1) != coalesce(factor_otros_2,               -1) then 0
             when coalesce(cod_condicion_1,             '-') != coalesce(cod_condicion_1,             '-') then 0
             else 1
        end
    );

alter table sim_linea_comp add
    factores_iguales decimal(1,0) as (factores_terreno_iguales * factores_construccion_iguales);

-- 30/nov/2021:

update simulacion
   set avaluo_exento_hab_anterior  =  44288552,
       avaluo_cambio_tasa_anterior = 158173380
 where id = 37;

-- 01/12/2021

alter table sim_linea
    drop column cuoc_frente_fondo,
    drop column fondo;

alter table sim_linea
    add fondo decimal(9,0) as (case when tipo in ('TA', 'TN') and frente > 0 then greatest(superficie / frente, 1) else 0 end),
    add cuoc_frente_fondo decimal(8,3) as (case when tipo in ('TA', 'TN') and fondo > 0 then frente / fondo else 0 end);

alter table simulacion
    add avaluo_exento_hab_indicado decimal(20,0),
    add avaluo_cambio_tasa_indicado decimal(20,0);

alter table simulacion
    add avaluo_exento_hab decimal(20,0) as (coalesce(avaluo_exento_hab_indicado, avaluo_exento_hab_proyectado)),
    add avaluo_cambio_tasa decimal(20,0) as (coalesce(avaluo_cambio_tasa_indicado, avaluo_cambio_tasa_proyectado));

update simulacion
   set avaluo_exento_hab_anterior = 36845717,
       avaluo_exento_hab_indicado = 44288552,
       avaluo_cambio_tasa_anterior = 131591830,
       avaluo_cambio_tasa_indicado = 158173380
 where id in (-1, 37);

alter table sim_predio
change column hay_sobretasa hay_sobretasa decimal(1,0) null;

create table dfl2 -- BRTMPREBDFL2
(
    id_simulacion mediumint not null default -1,
    rol varchar(15),
    fraccion_dfl2 decimal(5,4),
    primary key (id_simulacion, rol)
);

create table sne
(
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,
    primary key (id_simulacion, rol)
);

-- 10/12/2021:

alter table linea add avaluo decimal(20);

create table sal_linea(
    id_simulacion mediumint not null,
    simulacion varchar(4) not null,
    tiempo varchar(10) not null,
    rol varchar(15) not null,
    rol_cnp varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    ano_construccion decimal(4,0),
    cod_comuna varchar(5),
    comuna varchar(100),
    cod_direccion_regional varchar(5),
    direccion_regional varchar(100),
    cod_ah varchar(6),
    superficie_maxima_ah decimal(12,2),
    cod_destino_predio varchar(5),
    destino_predio varchar(100),
    cod_destino varchar(5),
    destino varchar(100),
    cod_clase varchar(5),
    clase varchar(100),
    calidad decimal(2,0),
    superficie decimal(11,2),
    numero_piso decimal(3,0),
    frente decimal(8,2),
    fondo decimal(9,0),

    -- factores lineas terreno
    factor_frente_fondo decimal(5,2),
    factor_superficie decimal(5,2),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_altura decimal(5,2),
    factor_comuna_ah decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_terreno decimal(5,2),

    -- factores lineas construccion
    factor_depreciacion decimal(6,3),
    factor_guia_comercial decimal(6,2),
    factor_corrector_comercial decimal(6,2),
    factor_comunal decimal(5,2),
    factor_otros decimal(6,2),
    cod_condicion varchar(5),
    factor_condicion decimal(5,2),

    valor_unitario decimal(10,2),

    avaluo_anterior decimal(20,0),
    avaluo decimal(20,0),

    primary key (id_simulacion, tiempo, rol, tipo, num_linea)
);

-- 13/12/2021:

alter table sal_predio
    add cuota1 decimal(20,0),
    add cuota2 decimal(20,0);

-- 27/12/2021:

alter table predio_eac
    drop column esta_abandonado,
    drop column anulacion_sobretasa;

alter table predio_eac
    add anulacion_sobretasa varchar(5),
    add tipo_abandono varchar(5),
    add inicio_sobretasa decimal(5,0),
    add fin_sobretasa decimal(5,0);

alter table sim_predio
    add anulacion_sobretasa varchar(5),
    add tipo_abandono varchar(5),
    add inicio_sobretasa decimal(5,0),
    add fin_sobretasa decimal(5,0);

-- esto luego de haber realizado la carga del catastro, 
-- con sql/catastro/reinicio_catastro.sql y sql/catastro/load_catastro.sql
update sim_predio s
  join predio_eac p
        on p.eac = '14'
       and p.rol = s.rol
   set s.anulacion_sobretasa = p.anulacion_sobretasa,
       s.tipo_abandono = p.tipo_abandono,
       s.inicio_sobretasa = p.inicio_sobretasa,
       s.fin_sobretasa = p.fin_sobretasa
 where s.id_simulacion = 37;

-- 29/12/2021:
alter table sim_predio
    add rol_bc varchar(15),
    add factor_prorrateo_bc decimal(8,6),
    add avaluo_bc decimal(20,0),
    add avaluo_bc_prorrateado decimal(20,0);

-- 05/01/2022:
create table stg_sobretasa
(
    rol varchar(15) not null
);

-- 07/01/2022:
alter table sim_predio
    add superficie_partes decimal(11,2),
    add superficie_agregada decimal(11,2) as (coalesce(superficie_partes, superficie));

-- 09/01/2022:

-- revisar si es necesario!
update clase
   set descripcion = substr(descripcion, 1, length(descripcion) - 1);

-- 10/01/2022:
create table stg_sim_predio
(
    de_cmn_cnp varchar(5),
    de_mnz_cnp varchar(5),
    de_prd_cnp varchar(5),
    rol varchar(15) as (concat(de_cmn_cnp, de_mnz_cnp, de_prd_cnp)),
    de_cod_eac varchar(2),
    de_cod_dst varchar(1),
    de_cod_per_vgn_ini varchar(5),
    ano_vigencia_desde decimal(4) as (convert(substring(de_cod_per_vgn_ini, 1, 4), unsigned integer)),
    de_cod_per_vgn_fin varchar(5),
    ano_vigencia_hasta decimal(4) as (convert(substring(de_cod_per_vgn_fin, 1, 4), unsigned integer)),
    de_ubc varchar(1),
    de_mon_avl_tot decimal(20,0),
    de_mon_avl_exe decimal(20,0),
    de_tip_avl_exe varchar(1),
    de_mon_avl_ter decimal(20,0),
    de_mon_avl_con decimal(20,0),
    de_cod_exen_1 varchar(3),
    de_cod_exen_2 varchar(3),
    de_ano_ter_exen_1 decimal(4,0),
    de_ano_ter_exen_2 decimal(4,0),
    de_cod_grp_cmn_excep varchar(1),
    de_otro varchar(4),
    de_ind_es_bcm varchar(1),
    de_ind_tiene_bcm varchar(1),
    de_ind_prd_padre varchar(1),
    de_eac_padre varchar(2),
    de_rol_cnp_padre varchar(15),
    de_tot_unid_padre decimal(4,0),
    de_tot_unid_bc1 decimal(4,0),
    de_tot_unid_bc2 decimal(4,0),
    de_tip_anul_sobret varchar(1),
    de_mon_avl_glo decimal(20,0),
    de_mon_avl_glo_ant decimal(20,0),
    de_area_homogenea varchar(6),
    de_ind_abandono varchar(1),
    de_per_ini_stasa varchar(5),
    de_ia_per_term varchar(5),
    porc_exe_1 decimal(9,3),
    porc_exe_2 decimal(9,3),
    de_piso_max decimal(3,0),
    de_marca_mun varchar(3),
    de_sup_terreno decimal(12,2)
);

-- 11/01/2022:

alter table participacion_bien_comun 
    add index idx_parbco_bc(eac, rol_bien_comun);

alter table sal_predio
    add rol_bc varchar(15),
    add factor_prorrateo_bc decimal(8,6),
    add avaluo_bc decimal(20,0),
    add avaluo_bc_prorrateado decimal(20,0);

alter table simulacion
    change column ipc_desde_creacion decimal(9,6) not null;
 
-- 13/01/2022:

create table stg_sim_bien_comun -- SIMPARBCM
(
    eac varchar(10),
    comuna varchar(5),
    manzana varchar(5),
    predio varchar(5),
    eac_bc varchar(10),
    comuna_bc varchar(5),
    manzana_bc varchar(5),
    predio_bc varchar(5),
    cnp varchar(15),
    pos varchar(1),
    factor_prorrateo decimal(8,6)
);

create table stg_sim_linea -- SIMLINPRE
(
    dec_cmn_cnp varchar(5),
    dec_mnz_cnp varchar(5),
    dec_prd_cnp varchar(5),
    dec_cod_eac varchar(2),
    dec_tipo_lin varchar(1),
    dec_nro decimal(4,0),
    dec_avaluo decimal(20,0),
    dec_cod_cls_cons varchar(2),
    dec_cod_cld_cons varchar(1),
    dec_ano_cons decimal(4),
    dec_sup_vol varchar(7),
    dec_nro_piso varchar(3),
    dec_cfc_gui_cmr decimal(6,2),
    dec_cfc_crr_cmr decimal(6,2),
    dec_cfc_otro decimal(6,2),
    dec_cfc_dep decimal(6,3),
    dec_cod_dst varchar(1),
    dec_cod_cnd_esp varchar(2),
    dec_cod_est_cons_agr varchar(1),
    des_sup decimal(11,2),
    des_tipo_lna_trr varchar(1),
    des_cod_sec_cmn_agr varchar(2),
    des_cod_tip_exn varchar(3),
    des_cod_suelo varchar(3),
    det_cfc_gui decimal(5,2),
    det_cfc_crr decimal(5,2),
    det_frn decimal(6,2),
    det_fondo varchar(9),
    det_ind_geo varchar(1),
    det_cfc_uso_exclu decimal(5,2),
    det_cod_ah varchar(6),
    det_aj_sup decimal(4,2),
    det_aj_ff decimal(4,2),
    det_aj_alt decimal(4,2),
    det_aj_fac_excep decimal(4,2),
    det_aj_cod_excep varchar(2)
);

alter table stg_sim_bien_comun add index idx_stgsimbcm_bcm(comuna, manzana, predio);
alter table stg_sim_linea      add index idx_stgsimpre_cmn(dec_cmn_cnp);
alter table stg_sim_predio     add index idx_stgsimpre_cmn(de_cmn_cnp);
alter table stg_sim_predio     add index idx_stgsimpre_rol(rol);

-- 15/01/2022:
alter table predio_eac add tiene_bien_comun decimal(1);
alter table sal_predio add tiene_bien_comun decimal(1);
alter table sim_predio add tiene_bien_comun decimal(1);

-- 20/01/2022:
alter table linea
      add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
      add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end);

-- 03/02/2022:
alter table simulacion
 drop constraint simulacion_chk_1;

-- 04/02/2022:
alter table sim_predio 
    change column factor_exencion1 factor_exencion1 decimal(10,6) not null default '0.00',
    change column factor_exencion2 factor_exencion2 decimal(10,6) not null default '0.00',
    change column factor_exencion_particular factor_exencion_particular decimal(10,6) null default null,
    change column factor_exencion factor_exencion decimal(10,6) as (greatest(factor_exencion1, factor_exencion2, coalesce(factor_exencion_particular, 0)));

-- 07/02/2022:
alter table stg_contribucion add index idx_stgcnt_cmn(cnt_comuna_actual);
alter table rol_cambio_comuna add index idx_rocacm_rol_actual(rol_actual);
alter table sim_contribuciones2
    add cod_comuna varchar(5) as (substr(rol, 1, 5));
alter table sim_contribuciones2 add index idx_scntrb_cmn(id_simulacion, cod_comuna);
alter table sim_predio
    change column avaluo_exento_externo avaluo_exento_externo decimal(20,0) null;
alter table sim_predio
    change column avaluo_exento avaluo_exento decimal(20,0) as (
        coalesce(avaluo_exento_externo,
                 greatest(avaluo_exento_comuna,
                          avaluo_exento_factor,
                          avaluo_exento_partes,
                          avaluo_exento_habitacional)));
alter table exencion add
    exencion_dfl2 decimal(1,0) as (case when cod_exencion in ( -- '503', -- EDIF.SEDES SOC.DE ORG.COMUN.LEY 16880 DFL-2 - ART
                                                               '703', -- VIVIENDAS DFL-2, HASTA 70 MTS.2 CONST. ART 3 DI 29
                                                               '704', -- VIVIENDAS DFL-2, 70 A 100 MTS.2 CONSTRUIDOS - ART
                                                               '705', -- VIVIENDAS DFL-2, 100 A 140 MTS.2 CONSTRUIDOS -ART
                                                               '706', -- VIVIENDAS DFL-2, 140 4 168 MTS.2 CONSTRUIDOS - ART
                                                               '710', -- VIVIENDAS DFL-2 CON MAS DE 500 M2 DE TERRENO
                                                               '799'  -- VIVIENDAS DFL-2
                                                             ) then 1 else 0 end);

-- 08/02/2022:
alter table predio_eac add otro varchar(4);
alter table sim_predio add otro varchar(4);
alter table diferencia
    add dif_factores_terreno decimal(1,0) not null default 0,
    add dif_factores_construccion decimal(1,0) not null default 0,
    add dif_terreno decimal(1,0) not null default 0,
    add dif_construccion decimal(1,0) not null default 0,
    add dif_predio decimal(1,0) not null default 0;

-- 09/02/2022:
alter table simulacion
    add avaluo_no_agricola_exencion_total decimal(20,0);
alter table sim_predio
    add avaluo_exento_total decimal(20,0) not null default 0;
alter table sim_predio
    change avaluo_exento avaluo_exento decimal(20,0) as (
        coalesce(avaluo_exento_externo,
                 greatest(avaluo_exento_comuna,
                          avaluo_exento_factor,
                          avaluo_exento_partes,
                          avaluo_exento_habitacional,
                          avaluo_exento_total)));

-- 10/02/2022:
alter table stg_contribucion
    add rol varchar(15) as (concat(cnt_comuna_cnp, cnt_manzana_cnp, cnt_predio_cnp));
alter table stg_contribucion add index idx_stgcnt_rol(rol);

-- 11/02/2022:
alter table diferencia
    add dif_exencion decimal(1,0) not null default 0;

-- 16/02/2022:
alter table sim_predio
    add avaluo_exento_anterior_externo decimal(20,0);

-- 18/02/2022:
alter table sim_contribuciones2
    change cont_total_2 cont_total_2 decimal(20,0) as (cont_neta_2 + cont_adicional + cont_sobretasa);

-- 03/03/2022:
alter table sim_linea drop foreign key fk_slispr;

-- 08/03/2022:
alter table sim_contribuciones2
    change cont_total_1 cont_total_1 decimal(20,0) as (
        case when cont_neta_bam is null and cont_adicional_bam is null and cont_sobretasa_bam is null then
            cont_neta_1 + cont_adicional + cont_sobretasa
        else
            least(cont_neta_1 + cont_adicional + cont_sobretasa,
                  coalesce(cont_neta_bam, 0) + coalesce(cont_adicional_bam, 0) + coalesce(cont_sobretasa_bam, 0))
        end),
    change cont_total_2 cont_total_2 decimal(20,0) as (cont_neta_2 + cont_sobretasa)
    ;

-- 14/03/2022:
alter table sim_predio add index idx_sprdio_cmn2(id_simulacion, cod_comuna, tiene_bien_comun);

-- 16/03/2022:
alter table simulacion
    add id_simulacion_avaluo mediumint;

create table sal_contribucion(
    id_simulacion_avaluo mediumint not null,
    id_simulacion_contrib mediumint not null,
    simulacion_avaluo varchar(4) not null,
    simulacion_contrib varchar(4) not null,
    tiempo varchar(10) not null,
    rol varchar(15) not null,
    rol_cnp varchar(15) not null,
    eac_base varchar(10),
    tipo varchar(5),
    cod_comuna varchar(5),
    comuna varchar(100),
    cod_direccion_regional varchar(5),
    direccion_regional varchar(100),
    cod_ah varchar(6),
    manzana varchar(5),
    num_predio varchar(5),
    cod_destino varchar(5),
    destino varchar(100),
    ano_vigencia_desde decimal(4),
    ano_vigencia_hasta decimal(4),
    factor_exencion decimal(4,2),
    cod_exencion varchar(5),
    tasa_menor_anterior decimal(5,3),
    tasa_mayor_anterior decimal(5,3),
    tasa_menor decimal(5,3),
    tasa_mayor decimal(5,3),
    avaluo_total_anterior decimal(20),
    avaluo_exento_anterior decimal(20),
    avaluo_exento_anterior_ajustado decimal(20),
    avaluo_total decimal(20),
    avaluo_exento decimal(20),
    hay_sobretasa decimal(1),
    cuota_comparacion decimal(20),
    cuota_base decimal(20),
    cuota_sin_benef_alza_gradual decimal(20),
    cont_adicional decimal(20,0),
    cont_sobretasa decimal(20,0),
    cont_neta_1 decimal(20,0), -- incluye benef alza gradual
    cont_neta_2 decimal(20,0),
    cuota1 decimal(20),        -- incluye bam
    cuota2 decimal(20),
    primary key (id_simulacion_avaluo, id_simulacion_contrib, tiempo, rol)
);

-- 21/03/2022:
alter table sim_contribuciones2
    add bam_aplica decimal(1,0) as (
        case 
            when cont_neta_bam is null and cont_adicional_bam is null and cont_sobretasa_bam is null then
                 0
            when cont_neta_1 + cont_adicional + cont_sobretasa <
                 coalesce(cont_neta_bam, 0) + coalesce(cont_adicional_bam, 0) + coalesce(cont_sobretasa_bam, 0) then
                 0
            else 1 
        end);

alter table sim_contribuciones2
    add cont_neta_1_final decimal(20,0) as (
        coalesce(cont_neta_1_ext, 
                 case when bam_aplica = 1 then cont_neta_bam else cont_neta_1 end));

alter table sim_contribuciones2
    change cont_neta_1_final cont_neta_1_final decimal(20,0) as (
        coalesce(cont_neta_1_ext, 
                 case when bam_aplica = 1 then cont_neta_bam else cont_neta_1 end));

-- 01/04/2022:
alter table sim_contribuciones2
    add cont_neta_8_calc decimal(20,0) as (least(cont_sin_benef_alza_gradual, cont_neta_1 * power(1.1, 7))), 
    add cont_neta_8_ext decimal(20,0),
    add cont_neta_8 decimal(20,0) as (coalesce(cont_neta_8_ext, cont_neta_8_calc)),
    add cuota8_calc decimal(20,0) as (cont_neta_8 + cont_sobretasa),
    add cuota8_ext decimal(20,0),
    add cuota8 decimal(20,0) as (coalesce(cuota8_ext, cuota8_calc));

-- 04/04/2022:
alter table sal_contribucion add index idx_salcnt_comuna(comuna);

-- 11/04/2022:
alter table sim_contribuciones2
change column bam_aplica bam_aplica decimal(1,0) as 
      (case when cont_neta_bam is null and cont_adicional_bam is null and cont_sobretasa_bam is null then 0
            when cont_neta_1 + cont_adicional + cont_sobretasa <= 
                 coalesce(cont_neta_bam, 0) + coalesce(cont_adicional_bam, 0) + coalesce(cont_sobretasa_bam, 0) then 0 
            else 1 
       end);

-- 12/04/2022:
alter table sim_predio
    add avaluo_total_anterior_brmaecontot decimal(20,0),
    add avaluo_exento_anterior_brmaecontot decimal(20,0),
    add avaluo_total_brmaecontot decimal(20,0),
    add avaluo_exento_brmaecontot decimal(20,0);

-- 14/04/2022:
alter table sim_predio add index idx_sprdio_cmn3(id_simulacion, cod_comuna_actual);

-- 18/04/2022:
create table sal_factor_avaluo_global(
    id_simulacion mediumint not null,
    simulacion varchar(4) not null,
    eac_origen varchar(10) not null,
    factor decimal(5,2) not null,
    primary key (id_simulacion, eac_origen)
);

create table sal_simulacion(
    id_simulacion mediumint not null,
    id_simulacion_avaluo mediumint not null,
    simulacion varchar(4) not null,
    simulacion_avaluo varchar(4) not null,
    activo decimal(1,0),
    tasa_menor decimal(5,3),
    tasa_mayor decimal(5,3),
    factor_ajuste_terreno decimal(5,2),
    factor_ajuste_construccion decimal(5,2),
    exencion_habitacional decimal(20,0),
    monto_cambio_tasa decimal(20,0),
    primary key (id_simulacion)
);

alter table sim_contribuciones2
    add cont_cuota1_concepto varchar(1),
    add cont_cuota2_concepto varchar(1);

-- 19/04/2022:
alter table sal_contribucion
    add cont_cuota1_concepto varchar(1),
    add cont_cuota2_concepto varchar(1);

-- 21/04/2022:
create table tasa_contribucion
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5),
    cod_destino varchar(5),
    desde_avaluo decimal(20,0),
    hasta_avaluo decimal(20,0),
    tasa decimal(5,3) not null,
    unique key (id_simulacion, cod_comuna, cod_destino, hasta_avaluo)
);

alter table sim_contribuciones2
    add cod_comuna_actual varchar(5),
    add cod_destino varchar(5),
    add ano_vigencia_desde decimal(4,0),
    add num_predio varchar(5) as (substr(rol, 11, 5));

-- 22/04/2022:
alter table sim_contribuciones2
    add es_afecto decimal(1,0) as (case when cuota1 > 0 then 1 else 0 end);

-- 27/04/2022:
alter table sal_contribucion
    add cod_ah_anterior varchar(6),
    add superficie_anterior decimal(10),
    add superficie decimal(10),
    add superficie_maxima_ah_anterior decimal(12,2),
    add superficie_maxima_ah decimal(12,2),
    add factor_frente_fondo_anterior decimal(5,2),
    add factor_superficie_anterior decimal(5,2),
    add cod_excepcion_anterior varchar(5),
    add factor_excepcion_anterior decimal(4,2),
    add factor_altura_anterior decimal(5,2),
    add factor_comuna_ah_anterior decimal(5,2),
    add factor_guia_terreno_anterior decimal(5,2),
    add factor_terreno_anterior decimal(5,2),
    add factor_frente_fondo decimal(5,2),
    add factor_superficie decimal(5,2),
    add cod_excepcion varchar(5),
    add factor_excepcion decimal(4,2),
    add factor_altura decimal(5,2),
    add factor_comuna_ah decimal(5,2),
    add factor_guia_terreno decimal(5,2),
    add factor_terreno decimal(5,2);

-- 13/05/2022:
alter table sal_contribucion
    add cont_concepto_anterior varchar(1);

-- 17/08/2022:
alter table avaluo.sal_linea
    add factor_frente_fondo_ant decimal(5,2),
    add factor_superficie_ant decimal(5,2),
    add cod_excepcion_ant varchar(5),
    add factor_excepcion_ant decimal(4,2),
    add factor_altura_ant decimal(5,2),
    add factor_comuna_ah_ant decimal(5,2),
    add factor_guia_terreno_ant decimal(5,2),
    add factor_terreno_ant decimal(5,2),
    add factor_depreciacion_ant decimal(6,3),
    add factor_guia_comercial_ant decimal(6,2),
    add factor_corrector_comercial_ant decimal(6,2),
    add factor_comunal_ant decimal(5,2),
    add factor_otros_ant decimal(6,2),
    add cod_condicion_ant varchar(5),
    add factor_condicion_ant decimal(5,2);

-- 22/04/2024:
-- analisis sensibilidad eliminacion frente fondo
create table reavaluo.ana_linea_sin_ff as
select p.rol,
       p.tipo as tipo_predio,
       l.tipo,
       l.num_linea,
       l.factor_excepcion,
       l.factor_frente_fondo,
       l.factor_superficie,
       l.superficie,
       l.avaluo 
  from reavaluo.simulacion s 
  join reavaluo.sim_linea l 
        on l.id_simulacion = s.id
       and l.tipo_terreno = 1
       and l.factor_frente_fondo != 1
       and l.factor_excepcion <= 1
       and l.factor_frente_fondo < l.factor_excepcion / l.factor_superficie
  join reavaluo.predio_eac p
        on p.eac = l.eac 
       and p.rol = l.rol
 where s.id = 53;

alter table reavaluo.ana_linea_sin_ff add primary key(rol, num_linea);

alter table reavaluo.ana_linea_sin_ff add avaluo_sin_ff decimal(20,0);

update reavaluo.ana_linea_sin_ff
   set tipo_predio = 'RI'
 where rol in ('122050605000016',
               '131350345900068',
               '151050477100026',
               '151080301800003',
               '151520906600061',
               '023010093200009')
   and tipo_predio != 'RI';

update reavaluo.ana_linea_sin_ff 
   set avaluo_sin_ff = avaluo / factor_frente_fondo
 where tipo_predio != 'RP';

23/04/2024:
create table reavaluo.ana_predio_sin_ff as
select rol,
       sum(avaluo_sin_ff - avaluo) dif_avaluo
  from reavaluo.ana_linea_sin_ff 
 where avaluo_sin_ff is not null
 group by 1;

alter table reavaluo.ana_predio_sin_ff add primary key(rol);

select 'rol',
       'cod_comuna',
       'comuna',
       'direccion_regional',
       'cod_destino',
       'destino',
       'ano_vigencia_desde',
       'ano_vigencia_hasta',
       'avaluo_total',
       'avaluo_total_sin_ff' 
 union all
select *
  from (
select p.rol,
       p.cod_comuna_actual,
       c.nombre_comuna comuna,
       dr.nombre_direccion_regional direccion_regional,
       p.cod_destino,
       d.descripcion destino,
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       p.avaluo_total,
       p.avaluo_total + coalesce(f.dif_avaluo, 0) avaluo_sin_ff 
  from reavaluo.simulacion s 
  join reavaluo.sim_predio p
        on p.id_simulacion = s.id
  join reavaluo.predio_eac pe
        on pe.eac = '14'
       and pe.rol = p.rol 
       and pe.tipo in ('CO', 'RI', 'RP')
  join reavaluo.comuna c 
        on c.cod_comuna = p.cod_comuna_actual 
  join reavaluo.direccion_regional dr 
        on dr.cod_direccion_regional = c.cod_direccion_regional  
  left join reavaluo.destino d 
        on d.cod_destino = p.cod_destino
  left join reavaluo.ana_predio_sin_ff f
        on f.rol = p.rol
       -- agregado el 09/05, para omitir los predios padres, que no tienen lineas, por lo que no deben estar en ana_predio_sin_ff
       -- (ademas hay un BC en ana_predio_sin_ff, pero solo tiene una copropiedad, con prorrateo 0, asi que no impacta)
       and f.tipo in ('CO', 'RI')
 where s.id = 53
 order by 1
       ) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim/reav2022_s97_sinff.csv' 
fields terminated by '|' 
 lines terminated by '\n';

-- 09/05/2024:

alter table reavaluo.ana_predio_sin_ff
    add tipo varchar(5),
    add cod_comuna_actual varchar(5),
    add cod_destino varchar(5),
    add factor_exencion decimal(10,6),
    add avaluo decimal(20,0),
    add avaluo_exento decimal(20,0),
    add avaluo_exento_factor_sim0 decimal(20,0),
    add avaluo_exento_habitacional_sim0 decimal(20,0),
    add avaluo_exento_sim0 decimal(20,0) as (greatest(coalesce(avaluo_exento_factor_sim0, 0),
                                                      coalesce(avaluo_exento_habitacional_sim0, 0))),
    add factor_exencion_real decimal(10,6),
    add avaluo_sin_ff decimal(20,0) as (avaluo + dif_avaluo),
    add avaluo_exento_factor_sin_ff decimal(20,0),
    add avaluo_exento_habitacional_sin_ff decimal(20,0),
    add avaluo_exento_sin_ff decimal(20,0) as (greatest(coalesce(avaluo_exento_factor_sin_ff, 0),
                                                        coalesce(avaluo_exento_habitacional_sin_ff, 0))),
    add cuota_comparacion decimal(20,0),
    add cuota_sag decimal(20,0);

update reavaluo.ana_predio_sin_ff p
  join reavaluo.predio_eac pe
        on pe.eac = '14' 
       and pe.rol = p.rol 
   set p.tipo = pe.tipo,
       p.cod_destino = pe.cod_destino;

update reavaluo.ana_predio_sin_ff p
  left join reavaluo.rol_cambio_comuna rcc 
        on rcc.rol_cnp = p.rol 
   set p.cod_comuna_actual = coalesce(rcc.cod_comuna_actual, substr(p.rol, 1, 5));

update reavaluo.ana_predio_sin_ff p
  join reavaluo.sim_predio sp
        on sp.id_simulacion = 53
       and sp.rol = p.rol
   set p.avaluo = sp.avaluo_total,
       p.avaluo_exento = sp.avaluo_exento;

-- count 0, muestra que no hay predios de comunas exentas en ana_predio_sin_ff
select count(*)
  from reavaluo.ana_predio_sin_ff p
  join reavaluo.simulacion s
        on s.id = 53
  join reavaluo.tasa_comuna c
        on c.id_simulacion = coalesce(s.id_simulacion_avaluo, s.id)
       and c.cod_comuna = p.cod_comuna_actual;

update reavaluo.ana_predio_sin_ff p
  join reavaluo.sim_predio sp
        on sp.id_simulacion = 53
       and sp.rol = p.rol 
   set p.factor_exencion = sp.factor_exencion,
       p.avaluo_exento_factor_sin_ff = sp.factor_exencion * p.avaluo
 where p.tipo not in ('RP'); -- omitimos RP pq no tiene sentido en ana_predio_sin_ff

update reavaluo.ana_predio_sin_ff p
  join reavaluo.simulacion s
        on s.id = 53
   set p.avaluo_exento_habitacional_sin_ff = least(s.avaluo_exento_hab, p.avaluo)
                                          -- least para no excederse del monto del predio
 where p.tipo not in ('BC', 'PA', 'RP') -- omitimos RP pq no tiene sentido en ana_predio_sin_ff
   and p.cod_destino = 'H';

-- para ver si hay predios que fueron habitacionales, 
-- con avaluo <= exencion habitacional, habitados por su propietario (no funciona pq columna sim_predio.otro no esta definida)
select count(*)
  from reavaluo.ana_predio_sin_ff p
  join reavaluo.simulacion s
        on s.id = 53
  join reavaluo.sim_predio ps
        on ps.id_simulacion  = 53
       and ps.rol = p.rol
 where p.tipo not in ('BC', 'PA', 'RP')
   and p.cod_destino <> 'H'
   and ps.otro like '%H%'
   and p.avaluo <= s.avaluo_exento_hab;

-- para ver casos de exencion total (no funciona pq columna simulacion.avaluo_no_agricola_exencion_total no esta definida)
select count(*)
  from reavaluo.ana_predio_sin_ff p
  join reavaluo.simulacion s
        on s.id = 53
 where p.tipo not in ('BC', 'PA', 'RP')
   and p.avaluo <= s.avaluo_no_agricola_exencion_total;

-- calculamos factor_exencion_real para aquellos casos en que el calculo no calza
update reavaluo.ana_predio_sin_ff
   set factor_exencion_real = avaluo_exento / avaluo 
 where avaluo_exento != avaluo_exento_sin_ff;

-- calculamos avaluo_exento_sim0 para confirmar que reproducimos

update reavaluo.ana_predio_sin_ff
   set avaluo_exento_factor_sim0 = factor_exencion_real * avaluo
 where factor_exencion_real is not null;

update reavaluo.ana_predio_sin_ff
   set avaluo_exento_factor_sim0 = factor_exencion * avaluo
 where tipo not in ('RP') -- omitimos RP pq no tiene sentido en ana_predio_sin_ff
   and avaluo_exento_factor_sim0 is null;

update reavaluo.ana_predio_sin_ff p
  join reavaluo.simulacion s
        on s.id = 53
   set p.avaluo_exento_habitacional_sim0 = least(s.avaluo_exento_hab, p.avaluo)
                                          -- least para no excederse del monto del predio
 where p.tipo not in ('BC', 'PA', 'RP') -- omitimos RP pq no tiene sentido en ana_predio_sin_ff
   and p.cod_destino = 'H';

-- para confirmar que no hay diferencias
select rol,
       avaluo,
       avaluo_exento,
       avaluo_exento_sim0,
       round(avaluo_exento / avaluo, 6),
       round(avaluo_exento_sim0 / avaluo, 6)
  from reavaluo.ana_predio_sin_ff apsf 
 where round(coalesce(avaluo_exento / avaluo, 0), 6) <> round(coalesce(avaluo_exento_sim0 / avaluo, 0), 6)
 limit 20;

-- calculamos avaluo_exento_sin_ff

update reavaluo.ana_predio_sin_ff
   set avaluo_exento_factor_sin_ff = factor_exencion_real * avaluo_sin_ff
 where factor_exencion_real is not null;

update reavaluo.ana_predio_sin_ff
   set avaluo_exento_factor_sin_ff = factor_exencion * avaluo_sin_ff
 where tipo not in ('RP') -- omitimos RP pq no tiene sentido en ana_predio_sin_ff
   and avaluo_exento_factor_sin_ff is null;

update reavaluo.ana_predio_sin_ff p
  join reavaluo.simulacion s
        on s.id = 53
   set p.avaluo_exento_habitacional_sin_ff = least(s.avaluo_exento_hab, p.avaluo_sin_ff)
                                             -- least para no excederse del monto del predio
 where p.tipo not in ('BC', 'PA', 'RP') -- omitimos RP pq no tiene sentido en ana_predio_sin_ff
   and p.cod_destino = 'H';
