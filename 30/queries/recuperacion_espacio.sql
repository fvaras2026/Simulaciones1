SELECT
  table_schema,
  table_name,
  ENGINE,
  TABLE_ROWS,
  ROUND((DATA_LENGTH + INDEX_LENGTH) / 1024 / 1024, 2) AS total_mb,
  ROUND(DATA_LENGTH / 1024 / 1024, 2) AS data_mb,
  ROUND(INDEX_LENGTH / 1024 / 1024, 2) AS index_mb
FROM information_schema.TABLES
WHERE table_schema NOT IN ('mysql','information_schema','performance_schema','sys')
ORDER BY (DATA_LENGTH + INDEX_LENGTH) DESC
LIMIT 50;

-- av30_param_terreno.datos_terreno_predio
 
rename table av30_param_terreno.datos_terreno_predio to av30_param_terreno.datos_terreno_predio_bak;

create table av30_param_terreno.datos_terreno_predio (
    id_param mediumint not null,
    rol varchar(15) not null,
    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),
    foreign key fk_dtpr_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

insert into av30_param_terreno.datos_terreno_predio(
       id_param,
       rol,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno
)
select d.id_param,
       d.rol,
       d.cod_ah,
       d.cod_excepcion,
       d.factor_excepcion,
       d.factor_guia_terreno
  from (
select distinct s.id_param_datos_terreno_predio
  from av30_proceso.proceso s
 where s.es_final = 1
   and s.id_avaluo = s.id) p
  join av30_param_terreno.datos_terreno_predio_bak d
        on d.id_param = p.id_param_datos_terreno_predio;

select s.eac,
       s.simulacion,
       count(*)
  from av30_param_terreno.datos_terreno_predio d
  join av30_proceso.proceso s
        on s.id_param_datos_terreno_predio = d.id_param
 group by 1, 2
 order by 1, 2;

drop table av30_param_terreno.datos_terreno_predio_bak;

-- av30_simulacion.linea
 
rename table av30_simulacion.linea to av30_simulacion.linea_bak;

create table av30_simulacion.linea (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)',
    num_linea decimal(4,0) not null,
    frente decimal(8,2),
    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(5,2),
    factor_altura decimal(5,2),
    factor_guia_comercial decimal(6,2),
    factor_corrector_comercial decimal(6,2),
    factor_comuna decimal(5,2),
    factor_condicion decimal(5,2),
    primary key (id_proceso, rol, tipo, num_linea)
);

alter table av30_simulacion.linea
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end),
    add tipo_suelo decimal(1,0) as (tipo_terreno);

insert into av30_simulacion.linea(
       id_proceso,
       rol,
       tipo,
       num_linea,
       frente,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno,
       factor_altura,
       factor_guia_comercial,
       factor_corrector_comercial,
       factor_comuna,
       factor_condicion
)
select l.id_proceso,
       l.rol,
       l.tipo,
       l.num_linea,
       l.frente,
       l.cod_ah,
       l.cod_excepcion,
       l.factor_excepcion,
       l.factor_guia_terreno,
       l.factor_altura,
       l.factor_guia_comercial,
       l.factor_corrector_comercial,
       l.factor_comuna,
       l.factor_condicion
  from av30_proceso.proceso s
  join av30_simulacion.linea_bak l
        on l.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

select s.eac,
       s.simulacion,
       count(*)
  from av30_simulacion.linea a
  join av30_proceso.proceso s
        on s.id = a.id_proceso
 group by 1, 2
 order by 1, 2;

drop table av30_simulacion.linea_bak;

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

select s.eac,
       s.simulacion,
       count(*)
  from av30_simulacion.linea_avaluo a
  join av30_proceso.proceso s
        on s.id = a.id_proceso
 group by 1, 2
 order by 1, 2;

drop table av30_simulacion.linea_avaluo_bak;

-- av30_simulacion.linea_construccion

rename table av30_simulacion.linea_construccion to av30_simulacion.linea_construccion_bak;

create table av30_simulacion.linea_construccion (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    -- factores construccion
    factor_grupo_comunal decimal(5,2),
    factor_condicion decimal(5,2),
    factor_corrector_comercial decimal(6,2),
    factor_depreciacion decimal(6,3),
    factor_guia_comercial decimal(6,2),
    factor_otros decimal(6,2),
    factor_construccion_altura decimal(6,2),
    valor_unitario decimal(20,4) not null,
    primary key (id_proceso, rol, num_linea)
);

insert into av30_simulacion.linea_construccion(
       id_proceso,
       rol,
       num_linea,
       factor_grupo_comunal,
       factor_condicion,
       factor_corrector_comercial,
       factor_depreciacion,
       factor_guia_comercial,
       factor_otros,
       factor_construccion_altura,
       valor_unitario
)
select l.id_proceso,
       l.rol,
       l.num_linea,
       l.factor_grupo_comunal,
       l.factor_condicion,
       l.factor_corrector_comercial,
       l.factor_depreciacion,
       l.factor_guia_comercial,
       l.factor_otros,
       l.factor_construccion_altura,
       l.valor_unitario
  from av30_proceso.proceso s
  join av30_simulacion.linea_construccion_bak l
        on l.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

select s.eac,
       s.simulacion,
       count(*)
  from av30_simulacion.linea_construccion a
  join av30_proceso.proceso s
        on s.id = a.id_proceso
 group by 1, 2
 order by 1, 2;

drop table av30_simulacion.linea_construccion_bak;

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

select s.eac,
       s.simulacion,
       count(*)
  from av30_simulacion.linea_factor a
  join av30_proceso.proceso s
        on s.id_avaluo = a.id_proceso
 group by 1, 2
 order by 1, 2;

drop table av30_simulacion.linea_factor_bak;

-- av30_simulacion.linea_terreno

rename table av30_simulacion.linea_terreno to av30_simulacion.linea_terreno_bak;

create table av30_simulacion.linea_terreno (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    -- factores terreno
    factor_altura decimal(5,2),
    factor_corrector_terreno decimal(5,2),
    factor_excepcion decimal(5,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_superficie decimal(5,2),
    factor_rebaja_camino decimal(5,2),
    valor_unitario decimal(20,4) not null,
    primary key (id_proceso, rol, num_linea)
);

insert into av30_simulacion.linea_terreno(
       id_proceso,
       rol,
       num_linea,
       factor_altura,
       factor_corrector_terreno,
       factor_excepcion,
       factor_frente_fondo,
       factor_guia_terreno,
       factor_superficie,
       factor_rebaja_camino,
       valor_unitario
)
select l.id_proceso,
       l.rol,
       l.num_linea,
       l.factor_altura,
       l.factor_corrector_terreno,
       l.factor_excepcion,
       l.factor_frente_fondo,
       l.factor_guia_terreno,
       l.factor_superficie,
       l.factor_rebaja_camino,
       l.valor_unitario
  from av30_proceso.proceso s
  join av30_simulacion.linea_terreno_bak l
        on l.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

select s.eac,
       s.simulacion,
       count(*)
  from av30_simulacion.linea_terreno a
  join av30_proceso.proceso s
        on s.id_avaluo = a.id_proceso
 group by 1, 2
 order by 1, 2;

drop table av30_simulacion.linea_terreno_bak;

-- av30_simulacion.predio

rename table av30_simulacion.predio to av30_simulacion.predio_bak;

create table av30_simulacion.predio (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null,
    cod_comuna varchar(5) not null,  -- comuna actual
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')) comment 'R (rural), U (urbana), E (extension urbana)',
    es_futuro decimal(1,0) not null,
    primary key (id_proceso, rol)
);

alter table av30_simulacion.predio add index idx_prd_cmn(id_proceso, cod_comuna);

insert into av30_simulacion.predio(
       id_proceso,
       rol,
       tipo,
       cod_comuna,
       cod_ubicacion,
       es_futuro
)
select b.id_proceso,
       b.rol,
       b.tipo,
       b.cod_comuna,
       b.cod_ubicacion,
       b.es_futuro
  from av30_proceso.proceso s
  join av30_simulacion.predio_bak b
        on b.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

select s.eac,
       s.simulacion,
       count(*)
  from av30_simulacion.predio a
  join av30_proceso.proceso s
        on s.id_avaluo = a.id_proceso
 group by 1, 2
 order by 1, 2;

drop table av30_simulacion.predio_bak;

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

select s.eac,
       s.simulacion,
       count(*)
  from av30_simulacion.predio_avaluo a
  join av30_proceso.proceso s
        on s.id_avaluo = a.id_proceso
 group by 1, 2
 order by 1, 2;

drop table av30_simulacion.predio_avaluo_bak;

-- av30_simulacion.predio_avaluo_exento

rename table av30_simulacion.predio_avaluo_exento to av30_simulacion.predio_avaluo_exento_bak;

create table av30_simulacion.predio_avaluo_exento (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo_exento decimal(20,0) not null,
    avaluo_exento_linea decimal(20,0),
    avaluo_exento_comuna decimal(20,0),
    avaluo_exento_destino decimal(20,0),
    avaluo_exento_factor decimal(20,0),
    avaluo_exento_partes decimal(20,0),
    avaluo_exento_plenos_derechos decimal(20,0),
    tipo_avaluo_exento varchar(5) as (
        case avaluo_exento
             when avaluo_exento_linea           then 'LINEA'
             when avaluo_exento_comuna          then 'COMNA'
             when avaluo_exento_destino         then 'DESTN'
             when avaluo_exento_factor          then 'FACTR'
             when avaluo_exento_partes          then 'PARTE'
             when avaluo_exento_plenos_derechos then 'PLEDE'
             else ''
        end),
    primary key (id_proceso, rol)
);

insert into av30_simulacion.predio_avaluo_exento(
       id_proceso,
       rol,
       avaluo_exento,
       avaluo_exento_linea,
       avaluo_exento_comuna,
       avaluo_exento_destino,
       avaluo_exento_factor,
       avaluo_exento_partes,
       avaluo_exento_plenos_derechos
)
select b.id_proceso,
       b.rol,
       b.avaluo_exento,
       b.avaluo_exento_linea,
       b.avaluo_exento_comuna,
       b.avaluo_exento_destino,
       b.avaluo_exento_factor,
       b.avaluo_exento_partes,
       b.avaluo_exento_plenos_derechos
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo_exento_bak b
        on b.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

select s.eac,
       s.simulacion,
       count(*)
  from av30_simulacion.predio_avaluo_exento a
  join av30_proceso.proceso s
        on s.id_avaluo = a.id_proceso
 group by 1, 2
 order by 1, 2;

drop table av30_simulacion.predio_avaluo_exento_bak;

-- av30_simulacion.predio_avaluo_lineas

rename table av30_simulacion.predio_avaluo_lineas to av30_simulacion.predio_avaluo_lineas_bak;

create table av30_simulacion.predio_avaluo_lineas (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null,
    avaluo_terreno decimal(20,0) not null,
    avaluo_construccion_patronal decimal(20,0) not null,
    avaluo_construccion_no_patronal decimal(20,0) not null,
    primary key (id_proceso, rol)
);

insert into av30_simulacion.predio_avaluo_lineas(
       id_proceso,
       rol,
       tipo,
       avaluo_terreno,
       avaluo_construccion_patronal,
       avaluo_construccion_no_patronal
)
select b.id_proceso,
       b.rol,
       b.tipo,
       b.avaluo_terreno,
       b.avaluo_construccion_patronal,
       b.avaluo_construccion_no_patronal
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo_lineas_bak b
        on b.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

select s.eac,
       s.simulacion,
       count(*)
  from av30_simulacion.predio_avaluo_lineas a
  join av30_proceso.proceso s
        on s.id_avaluo = a.id_proceso
 group by 1, 2
 order by 1, 2;

drop table av30_simulacion.predio_avaluo_lineas_bak;

-- av30_simulacion.predio_exencion_destino

rename table av30_simulacion.predio_exencion_destino to av30_simulacion.predio_exencion_destino_bak;

create table av30_simulacion.predio_exencion_destino (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    cod_destino varchar(5) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol, cod_destino)
);

insert into av30_simulacion.predio_exencion_destino(
       id_proceso,
       rol,
       avaluo,
       cod_destino,
       avaluo_exento
)
select b.id_proceso,
       b.rol,
       b.avaluo,
       b.cod_destino,
       b.avaluo_exento
  from av30_proceso.proceso s
  join av30_simulacion.predio_exencion_destino_bak b
        on b.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

select s.eac,
       s.simulacion,
       count(*)
  from av30_simulacion.predio_exencion_destino a
  join av30_proceso.proceso s
        on s.id_avaluo = a.id_proceso
 group by 1, 2
 order by 1, 2;

drop table av30_simulacion.predio_exencion_destino_bak;


rename table av30_simulacion.cuota_semestral to av30_simulacion.cuota_semestral_bak;

create table av30_simulacion.cuota_semestral (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    es_futuro decimal(1,0) not null,
    ano_eac decimal(4,0) not null,
    cuota decimal(3,0) not null,
    sin_alza_gradual decimal(20,0) not null,
    neta_calc decimal(20,0) not null,
    adicional_calc decimal(20,0) not null,
    sobretasa_calc decimal(20,0) not null,
    neta_bam decimal(20,0),
    adicional_bam decimal(20,0),
    sobretasa_bam decimal(20,0),
    concepto_ext varchar(1),
    ano decimal(4,0) as (
        ano_eac + truncate((cuota - 1) / 2, 0)),
    semestre decimal(1,0) as (
        mod(cuota - 1, 2) + 1),
    bam_aplica decimal(1,0) as (
        case
            when cuota > 1
                then 0
            when neta_bam is null and adicional_bam is null and sobretasa_bam is null 
                then 0
            when neta_calc + adicional_calc + sobretasa_calc <=
                 coalesce(neta_bam, 0) + coalesce(adicional_bam, 0) + coalesce(sobretasa_bam, 0) 
                then 0
                else 1 
        end),
    neta decimal(20,0) as (
        case when bam_aplica = 1 then coalesce(neta_bam, 0) else neta_calc end),
    adicional decimal(20,0) as (
        case when bam_aplica = 1 then coalesce(adicional_bam, 0) else adicional_calc end),
    sobretasa decimal(20,0) as (
        case when bam_aplica = 1 then coalesce(sobretasa_bam, 0) else sobretasa_calc end),
    total_sin_beneficios decimal(20,0) as (
        sin_alza_gradual + adicional_calc + sobretasa_calc),
    total decimal(20,0) as (
        neta + adicional + sobretasa),
    concepto_calc varchar(1) as (
        case when bam_aplica = 1          then '4' -- adulto mayor
             when total = 0               then '0' -- cuota = 0
             when es_futuro = 1           then '1' -- sin beneficio
             when neta < sin_alza_gradual then '2' -- alza gradual
             else                              '1' -- sin beneficio
        end),
    concepto varchar(1) as (
        coalesce(concepto_ext, concepto_calc)),
    alza_gradual_aplica decimal(1,0) as (
        case when concepto = '2' then 1 else 0 end),
    primary key (id_proceso, rol, cuota)
);

alter table av30_simulacion.cuota_semestral add index idx_cuo_tot(id_proceso, total);

insert into av30_simulacion.cuota_semestral(
       id_proceso,
       rol,
       es_futuro,
       ano_eac,
       cuota,
       sin_alza_gradual,
       neta_calc,
       adicional_calc,
       sobretasa_calc,
       neta_bam,
       adicional_bam,
       sobretasa_bam,
       concepto_ext
)
select b.id_proceso,
       b.rol,
       b.es_futuro,
       b.ano_eac,
       b.cuota,
       b.sin_alza_gradual,
       b.neta_calc,
       b.adicional_calc,
       b.sobretasa_calc,
       b.neta_bam,
       b.adicional_bam,
       b.sobretasa_bam,
       b.concepto_ext
  from av30_proceso.proceso s
  join av30_simulacion.cuota_semestral_bak b
        on b.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

drop table av30_simulacion.cuota_semestral_bak;


rename table av30_simulacion.cuota_base to av30_simulacion.cuota_base_bak;

create table av30_simulacion.cuota_base (
    -- valores ajustados a la moneda de giro
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    es_futuro decimal(1,0) not null,
    avaluo_anterior decimal(20,0),
    avaluo_exento_anterior decimal(20,0),
    cuota_comparacion decimal(20,0),
    cuota_base_calc decimal(20,0) not null,    
    cuota_base decimal(20,0) as (case when es_futuro = 0 then cuota_base_calc else 0 end),
    primary key (id_proceso, rol)
);

insert into av30_simulacion.cuota_base(
       id_proceso,
       rol,
       es_futuro,
       avaluo_anterior,
       avaluo_exento_anterior,
       cuota_comparacion,
       cuota_base_calc
)
select b.id_proceso,
       b.rol,
       b.es_futuro,
       b.avaluo_anterior,
       b.avaluo_exento_anterior,
       b.cuota_comparacion,
       b.cuota_base_calc
  from av30_proceso.proceso s
  join av30_simulacion.cuota_base_bak b
        on b.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

drop table av30_simulacion.cuota_base_bak;


rename table av30_simulacion.cuota_sag to av30_simulacion.cuota_sag_bak;

create table av30_simulacion.cuota_sag (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,
    cuota_trimestral decimal(20,0) not null,
    cuota_semestral decimal(20,0) as (
        cuota_trimestral * 2
    ),
    primary key (id_proceso, rol)
);

insert into av30_simulacion.cuota_sag(
       id_proceso,
       rol,
       avaluo,
       avaluo_exento,
       cuota_trimestral
)
select b.id_proceso,
       b.rol,
       b.avaluo,
       b.avaluo_exento,
       b.cuota_trimestral
  from av30_proceso.proceso s
  join av30_simulacion.cuota_sag_bak b
        on b.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

drop table av30_simulacion.cuota_sag_bak;


rename table av30_simulacion.carta to av30_simulacion.carta_bak;

create table av30_simulacion.carta(
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo_carta varchar(2) not null,
    primary key (id_proceso, rol)
);

insert into av30_simulacion.carta(
       id_proceso,
       rol,
       tipo_carta
)
select b.id_proceso,
       b.rol,
       b.tipo_carta
  from av30_proceso.proceso s
  join av30_simulacion.carta_bak b
        on b.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

drop table av30_simulacion.carta_bak;


rename table av30_simulacion.predio_avaluo_bc to av30_simulacion.predio_avaluo_bc_bak;

create table av30_simulacion.predio_avaluo_bc (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo_terreno decimal(20,0) not null,
    avaluo decimal(20,0) not null,
    avaluo_construccion decimal(20,0) as (avaluo - avaluo_terreno),
    primary key (id_proceso, rol)
);

insert into av30_simulacion.predio_avaluo_bc(
       id_proceso,
       rol,
       avaluo_terreno,
       avaluo
)
select b.id_proceso,
       b.rol,
       coalesce(b.avaluo_terreno, 0),
       b.avaluo
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo_bc_bak b
        on b.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

drop table av30_simulacion.predio_avaluo_bc_bak;


rename table av30_simulacion.predio_exencion_factores to av30_simulacion.predio_exencion_factores_bak;

create table av30_simulacion.predio_exencion_factores (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    cod_exencion varchar(5) not null,
    ano_exencion decimal(4,0),
    factor_exencion decimal(10,6),
    fraccion_dfl2 decimal(5,4),
    factor_dfl2_500 decimal(10,8),
    avaluo_exento decimal(20,0)
);

alter table av30_simulacion.predio_exencion_factores add index idx_pef(id_proceso, rol);

insert into av30_simulacion.predio_exencion_factores(
       id_proceso,
       rol,
       cod_exencion,
       ano_exencion,
       factor_exencion,
       fraccion_dfl2,
       factor_dfl2_500,
       avaluo_exento
)
select b.id_proceso,
       b.rol,
       b.cod_exencion,
       b.ano_exencion,
       b.factor_exencion,
       b.fraccion_dfl2,
       b.factor_dfl2_500,
       b.avaluo_exento
  from av30_proceso.proceso s
  join av30_simulacion.predio_exencion_factores_bak b
        on b.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

drop table av30_simulacion.predio_exencion_factores_bak;


rename table av30_simulacion.predio_exencion_factor to av30_simulacion.predio_exencion_factor_bak;

create table av30_simulacion.predio_exencion_factor (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    cod_exencion varchar(5) not null,
    ano_exencion decimal(4,0),
    factor_exencion decimal(10,6) not null,
    fraccion_dfl2 decimal(5,4),
    factor_dfl2_500 decimal(10,8),
    avaluo_exento decimal(20,0),
    primary key (id_proceso, rol)
);

insert into av30_simulacion.predio_exencion_factor(
       id_proceso,
       rol,
       avaluo,
       cod_exencion,
       ano_exencion,
       factor_exencion,
       fraccion_dfl2,
       factor_dfl2_500,
       avaluo_exento
)
select b.id_proceso,
       b.rol,
       b.avaluo,
       b.cod_exencion,
       b.ano_exencion,
       b.factor_exencion,
       b.fraccion_dfl2,
       b.factor_dfl2_500,
       b.avaluo_exento
  from av30_proceso.proceso s
  join av30_simulacion.predio_exencion_factor_bak b
        on b.id_proceso = s.id
 where s.es_final = 1
   and s.id_avaluo = s.id;

drop table av30_simulacion.predio_exencion_factor_bak;
