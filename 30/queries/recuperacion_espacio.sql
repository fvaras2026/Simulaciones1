-- av30_simulacion.linea_avaluo
 
rename table av30_simulacion.linea_avaluo to av30_simulacion.linea_avaluo_bak;

create table av30_simulacion.linea_avaluo (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    superficie decimal(11,2) not null,
    -- avaluo
    valor_unitario decimal(10,0) not null,
    factor_actualizacion decimal(7,6),
    avaluo decimal(20,0) not null,
    primary key (id_proceso, rol, tipo, num_linea)
);

alter table av30_simulacion.linea_avaluo
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end),
    add tipo_suelo decimal(1,0) as (tipo_terreno);

insert into av30_simulacion.linea_avaluo(
       id_proceso,
       rol,
       tipo,
       num_linea,
       superficie,
       valor_unitario,
       factor_actualizacion,
       avaluo
)
select l.id_proceso,
       l.rol,
       l.tipo,
       l.num_linea,
       l.superficie,
       l.valor_unitario,
       l.factor_actualizacion,
       l.avaluo
  from av30_proceso.proceso s
  join av30_simulacion.linea_avaluo_bak l
        on l.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

drop table av30_simulacion.linea_avaluo_bak;

-- av30_simulacion.linea_factor

rename table av30_simulacion.linea_factor to av30_simulacion.linea_factor_bak;

create table av30_simulacion.linea_factor (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    cod_factor varchar(5) not null,
    factor_calc decimal(6,3),
    factor_ext decimal(6,3),
    factor decimal(6,3) as (coalesce(factor_ext, factor_calc)),
    primary key (id_proceso, rol, tipo, num_linea, cod_factor)
);

insert into av30_simulacion.linea_factor(
       id_proceso,
       rol,
       tipo,
       num_linea,
       cod_factor,
       factor_calc,
       factor_ext
)
select l.id_proceso,
       l.rol,
       l.tipo,
       l.num_linea,
       l.cod_factor,
       l.factor_calc,
       l.factor_ext
  from av30_proceso.proceso s
  join av30_simulacion.linea_factor_bak l
        on l.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

drop table av30_simulacion.linea_avaluo_bak;

-- av30_simulacion.predio_avaluo

rename table av30_simulacion.predio_avaluo to av30_simulacion.predio_avaluo_bak;

create table av30_simulacion.predio_avaluo (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null,
    avaluo_lineas_terreno decimal(20,0) not null,
    avaluo_lineas_construccion decimal(20,0) not null,
    avaluo_partes_terreno decimal(20,0),
    avaluo_partes_construccion decimal(20,0),
    avaluo_bienes_comunes_terreno decimal(20,0),
    avaluo_bienes_comunes_construccion decimal(20,0),
    avaluo_bienes_comunes decimal(20,0),
    avaluo_global decimal(20,0),
    factor_avaluo_global decimal(9,6),
    avaluo_calc decimal(20,0) not null,
    avaluo_ext decimal(20,0),
    avaluo_partes decimal(20,0) as (case when avaluo_partes_terreno is null and avaluo_partes_construccion is null
                                         then null
                                         else coalesce(avaluo_partes_terreno, 0) + coalesce(avaluo_partes_construccion, 0)
                                    end),
    avaluo_terreno decimal(20,0) as (avaluo_lineas_terreno + coalesce(avaluo_partes_terreno, 0)),
    avaluo_construccion decimal(20,0) as (avaluo_lineas_construccion + coalesce(avaluo_partes_construccion, 0)),
    avaluo decimal(20,0) as (coalesce(avaluo_ext, avaluo_calc)),
    primary key (id_proceso, rol)
);

insert into av30_simulacion.predio_avaluo(
       id_proceso,
       rol,
       tipo,
       avaluo_lineas_terreno,
       avaluo_lineas_construccion,
       avaluo_partes_terreno,
       avaluo_partes_construccion,
       avaluo_bienes_comunes_terreno,
       avaluo_bienes_comunes_construccion,
       avaluo_bienes_comunes,
       avaluo_global,
       factor_avaluo_global,
       avaluo_calc,
       avaluo_ext
)
select b.id_proceso,
       b.rol,
       b.tipo,
       b.avaluo_lineas_terreno,
       b.avaluo_lineas_construccion,
       b.avaluo_partes_terreno,
       b.avaluo_partes_construccion,
       b.avaluo_bienes_comunes_terreno,
       b.avaluo_bienes_comunes_construccion,
       b.avaluo_bienes_comunes,
       b.avaluo_global,
       b.factor_avaluo_global,
       b.avaluo_calc,
       b.avaluo_ext
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo_bak b
        on b.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;