-- 18/07/2022:

alter table contribucion drop column es_afecto;
alter table contribucion drop column cuota8;
alter table contribucion drop column cuota8_ext;
alter table contribucion drop column cuota8_calc;
alter table contribucion drop column cuota_neta8;
alter table contribucion drop column cuota_neta8_ext;
alter table contribucion drop column cuota_neta8_calc;
alter table contribucion drop column cuota2;
alter table contribucion drop column cuota2_calc;
alter table contribucion drop column cuota_neta2;
alter table contribucion drop column cuota_neta2_calc;
alter table contribucion drop column cuota1;
alter table contribucion drop column cuota1_calc;
alter table contribucion drop column cuota_neta1_sin_bam;
alter table contribucion drop column cuota_neta1;
alter table contribucion drop column bam_aplica;
alter table contribucion drop column cuota_neta1_calc;
alter table contribucion drop column cuota_sobretasa;

alter table contribucion change column cuota_adicional cuota_adicional_calc decimal(20,0) not null;

alter table contribucion add cuota_neta1_calc decimal(20,0) as (    
        least(coalesce(cuota_sin_benef_alza_gradual, 0), coalesce(cuota_base, 0) * 1.25));
alter table contribucion add bam_aplica decimal(1,0) as (
        case 
            when cuota_neta_bam is null and cuota_adicional_bam is null and cuota_sobretasa_bam is null then
                 0
            when cuota_neta1_calc + cuota_adicional_calc + cuota_sobretasa_calc <=
                 coalesce(cuota_neta_bam, 0) + coalesce(cuota_adicional_bam, 0) + coalesce(cuota_sobretasa_bam, 0) then
                 0
            else 1 
        end);
alter table contribucion add cuota_neta1 decimal(20,0) as (
        coalesce(cuota_neta1_ext, 
                 case when bam_aplica = 1 then cuota_neta_bam else cuota_neta1_calc end));
alter table contribucion add cuota_adicional decimal(20,0) as (
                 case when bam_aplica = 1 then cuota_adicional_bam else cuota_adicional_calc end);
alter table contribucion add cuota_sobretasa decimal(20,0) as (
        coalesce(cuota_sobretasa_ext, 
                 case when bam_aplica = 1 then cuota_sobretasa_bam else cuota_sobretasa_calc end));
alter table contribucion add cuota1_calc decimal(20,0) as (cuota_neta1 + cuota_adicional + cuota_sobretasa);
alter table contribucion add cuota1 decimal(20,0) as (coalesce(cuota1_ext, cuota1_calc));
alter table contribucion add cuota_neta2_calc decimal(20,0) as (
           least(cuota_sin_benef_alza_gradual, coalesce(cuota_neta1_ext, cuota_neta1_calc) * 1.1));
alter table contribucion add cuota_neta2 decimal(20,0) as (coalesce(cuota_neta2_ext, cuota_neta2_calc));
alter table contribucion add cuota2_calc decimal(20,0) as (cuota_neta2 + coalesce(cuota_sobretasa_ext, cuota_sobretasa_calc));
alter table contribucion add cuota2 decimal(20,0) as (coalesce(cuota2_ext, cuota2_calc));
alter table contribucion add es_afecto decimal(1,0) as (case when cuota1 > 0 then 1 else 0 end);

-- 19/07/2022:

alter table predio add
    tipo_avaluo_exento_anterior varchar(5) as (
        case when avaluo_exento_anterior_calc = avaluo_exento_comuna_anterior then 'CMUNA'
             when avaluo_exento_anterior_calc = avaluo_exento_factor_anterior then 'FCTOR'
             when avaluo_exento_anterior_calc = avaluo_exento_partes_anterior then 'PARTE'
             when avaluo_exento_anterior_calc = avaluo_exento_habita_anterior then 'HBTCN'
             else 'OTRO' end);

alter table predio add
    tipo_avaluo_exento varchar(5) as (
        case when avaluo_exento_calc = avaluo_exento_comuna then 'CMUNA'
             when avaluo_exento_calc = avaluo_exento_factor then 'FCTOR'
             when avaluo_exento_calc = avaluo_exento_partes then 'PARTE'
             when avaluo_exento_calc = avaluo_exento_habitacional then 'HBTCN'
             when avaluo_exento_calc = avaluo_exento_total then 'TOTAL'
             else 'OTRO' end);

create table eac_tasa
(
    eac varchar(10) not null,
    cod_comuna varchar(5),
    cod_destino varchar(5),
    desde_avaluo decimal(20,0) not null,
    hasta_avaluo decimal(20,0),
    tasa decimal(5,3) not null,
    unique (eac, cod_comuna, cod_destino, desde_avaluo)
);

create table proceso_tasa
(
    id_proceso mediumint not null,
    cod_comuna varchar(5),
    cod_destino varchar(5),
    desde_avaluo decimal(20,0) not null,
    hasta_avaluo decimal(20,0),
    es_final mediumint not null default 0,
    tasa decimal(5,3) not null,
    unique (id_proceso, cod_comuna, cod_destino, desde_avaluo)
);

alter table eac_tasa
 add constraint fk_etaeac
    foreign key (eac) 
    references eac (eac) 
    on delete no action on update no action;

alter table proceso_tasa
 add constraint fk_ptapro
    foreign key (id_proceso) 
    references proceso (id) 
    on delete no action on update no action;

insert into eac_tasa(eac, cod_destino, desde_avaluo, hasta_avaluo, tasa) values(11, 'H', 0,         36845717, 0);
insert into eac_tasa(eac, cod_destino, desde_avaluo, hasta_avaluo, tasa) values(11, 'H', 36845717, 131591830, 0.933);
insert into eac_tasa(eac, cod_destino, desde_avaluo,               tasa) values(11, 'H', 131591830,           1.088);
insert into eac_tasa(eac,              desde_avaluo,               tasa) values(11,      0,                   1.088);
insert into eac_tasa(eac,              desde_avaluo,               tasa) values(12,      0,                   1.131);

insert into proceso_tasa(id_proceso, cod_destino, desde_avaluo, hasta_avaluo, tasa) values(-1, 'H', 0,         47360490, 0);
insert into proceso_tasa(id_proceso, cod_destino, desde_avaluo, hasta_avaluo, tasa) values(-1, 'H', 47360490, 169144585, 0.933);
insert into proceso_tasa(id_proceso, cod_destino, desde_avaluo,               tasa) values(-1, 'H', 169144585,           1.088);
insert into proceso_tasa(id_proceso,              desde_avaluo,               tasa) values(-1,      0,                   1.088);

alter table predio add
    avaluo_total_anterior_ajustado decimal(20,0);
alter table predio add
    avaluo_exento_anterior_ajustado decimal(20,0);

-- 20/10/2022:
alter table predio drop column tipo_avaluo_exento;
alter table predio add
    tipo_avaluo_exento varchar(5) as (
        case when coalesce(avaluo_exento_calc, 0) = 0 then ''
             when avaluo_exento_calc = avaluo_exento_comuna then 'CMUNA'
             when avaluo_exento_calc = avaluo_exento_factor and factor_exencion = factor_exencion1 then 'FCTR1'
             when avaluo_exento_calc = avaluo_exento_factor and factor_exencion = factor_exencion2 then 'FCTR2'
             when avaluo_exento_calc = avaluo_exento_habitacional then 'HBTCN'
             when avaluo_exento_calc = avaluo_exento_partes then 'PARTE'
             when avaluo_exento_calc = avaluo_exento_total then 'TOTAL'
             else 'OTRO' end);

-- 25/10/2022:
alter table proceso add
    procesa_solo_sne decimal(1,0) not null default 0;

-- 26/10/2022:
alter table predio
    add num_partes int;

-- 27/10/2022:

alter table avaluo20.predio
    change column rol_bc rol_bc_1 varchar(15) null default null,
    change column factor_prorrateo_bc factor_prorrateo_bc_1 decimal(8,6) null default null,
    change column avaluo_bc avaluo_bc_1 decimal(20,0) null default null,
    change column avaluo_bc_prorrateado avaluo_bc_prorrateado_1 decimal(20,0) null default null;

alter table avaluo20.predio
    add rol_bc_2 varchar(15),
    add factor_prorrateo_bc_2 decimal(8,6),
    add avaluo_bc_2 decimal(20,0),
    add avaluo_bc_prorrateado_2 decimal(20,0),
    add unidades_bc_1 int,
    add unidades_bc_2 int;

-- 02/11/2022:

alter table avaluo20.ubicacion_ah change column cod_ubicacion cod_ubicacion varchar(5) null;

alter table avaluo20.datos_linea_terreno drop index id_simulacion;

alter table avaluo20.datos_linea_terreno add index idx_dalite_man(id_proceso, _cod_comuna, _manzana);

-- 03/11/2022:
alter table avaluo20.proceso drop column nombre;
alter table avaluo20.proceso
    add nombre varchar(110) as (concat(lpad(cast(cast(simulacion as decimal) as char(10)), 2, '0'), ' - ', descripcion));

-- 04/11/2022:
alter table proceso
    add procesa_solo_setup decimal(1,0) not null default 0;

-- 08/11/2022:
alter table linea drop column cod_excepcion;
alter table linea drop column avaluo;
alter table linea drop column avaluo_calc;
alter table linea drop column factor_corrector_terreno;
alter table linea drop column factor_corrector_terreno_calc;
alter table linea drop column factor_terreno_utilizado;
alter table linea drop column usa_factor_superficie;
alter table linea drop column usa_factor_frente_fondo;
alter table linea drop column usa_factor_excepcion;
alter table linea drop column factor_excepcion;
alter table linea
    add cod_excepcion varchar(5) as (coalesce(cod_excepcion_ext, cod_excepcion_catastro)),
    add factor_excepcion decimal(4,2) as (coalesce(factor_excepcion_ext, factor_excepcion_catastro, 1)),
    add usa_factor_excepcion decimal(1,0) as 
        (case when tipo_terreno = 0 then 0
              when factor_excepcion > 1 then 1
              when factor_excepcion = 1 then 0
              when factor_excepcion < factor_frente_fondo_sup then 1
              else 0
         end),
    add usa_factor_frente_fondo decimal(1,0) as 
        (case when tipo_terreno = 0 then 0
              when factor_excepcion > 1 then 0
              when factor_excepcion < factor_frente_fondo_sup then 0
              when factor_frente_fondo = 1 then 0
              else 1
         end),
    add usa_factor_superficie decimal(1,0) as 
        (case when tipo_terreno = 0 then 0
              when factor_excepcion > 1 then 0
              when factor_excepcion < factor_frente_fondo_sup then 0
              when factor_superficie = 1 then 0
              else 1
         end),
    add factor_terreno_utilizado varchar(3) as
        (case when tipo_terreno = 0 then null
              when coalesce(factor_excepcion, 1) = 1 
                   and coalesce(factor_frente_fondo, 1) = 1
                   and coalesce(factor_superficie, 1) = 1
                   then null
              when factor_excepcion = factor_frente_fondo_sup then 'dos'
              when factor_excepcion > 1 then 'exc'
              when factor_excepcion = 1 then 'ffs'
              when factor_excepcion < factor_frente_fondo_sup then 'exc'
              else 'ffs'
         end),
    add factor_corrector_terreno_calc decimal(5,2) as (case when factor_excepcion > 1 
                                                        then factor_excepcion * factor_altura 
                                                        else least(factor_excepcion, factor_frente_fondo_sup) * factor_altura end),
    add factor_corrector_terreno decimal(5,2) as (coalesce(factor_corrector_terreno_ext, factor_corrector_terreno_calc)),
    add avaluo_calc decimal(20,0) as (case when tipo = 'CO' then truncate(
                                                                 valor_unitario
                                                               * superficie
                                                               * coalesce(factor_depreciacion, 1)
                                                               * coalesce(factor_guia_comercial, 1)
                                                               * coalesce(factor_corrector_comercial, 1)
                                                               * coalesce(factor_comunal, 1)
                                                               * coalesce(factor_condicion, 1)
                                                               * coalesce(factor_otros, 1),
                                                             0)
                                                        else valor_unitario 
                                                           * superficie 
                                                           * coalesce(factor_guia_terreno, 1)
                                                           * coalesce(factor_corrector_terreno, 1)
                                 end),
    add avaluo decimal(20,0) as (coalesce(avaluo_ext, avaluo_calc));

-- 09/11/2022:
alter table proceso add ano_depreciacion decimal(4,0);

-- 14/11/2022:
alter table proceso add usa_datos_catastro decimal(1,0) not null default 0;

-- 15/11/2022:
create table avaluo20.proceso_tasa_2
(
    id_proceso mediumint not null,
    cod_comuna varchar(5),
    cod_destino varchar(5),
    es_final mediumint not null default 0,
    avaluo1 decimal(20,0) not null,
    tasa1 decimal(5,3) not null,
    avaluo2 decimal(20,0),
    tasa2 decimal(5,3),
    descripcion varchar(100),
    unique (id_proceso, cod_comuna, cod_destino, es_final)
);

insert into avaluo20.proceso_tasa_2(
       id_proceso,
       cod_comuna,
       cod_destino,
       es_final,
       avaluo1,
       tasa1,
       avaluo2,
       tasa2,
       descripcion)
select p1.id_proceso,
       p1.cod_comuna,
       p1.cod_destino,
       p1.es_final,
       p1.desde_avaluo avaluo1,
       p1.tasa tasa1,
       p1.hasta_avaluo avaluo2,
       p2.tasa tasa2,
       p1.descripcion
  from avaluo20.proceso_tasa p1
  left join avaluo20.proceso_tasa p2
        on p2.id_proceso = p1.id_proceso
       and p2.es_final = 1
       and coalesce(p2.cod_comuna, '_') = coalesce(p1.cod_comuna, '_')
       and coalesce(p2.cod_destino, '_') = coalesce(p1.cod_destino, '_')
       and p2.desde_avaluo = p1.hasta_avaluo
 where p1.es_final = 1 
   and (p1.hasta_avaluo is null or p1.tasa > 0)                 -- descarta tramo habitacional con tasa 0
   and (p1.cod_destino is null or p1.hasta_avaluo is not null); -- descarta tramo habitacional max

-- 16/11/2022:
create table eac_tasa_2
(
    eac varchar(10) not null,
    cod_comuna varchar(5),
    cod_destino varchar(5),
    avaluo1 decimal(20,0) not null,
    tasa1 decimal(5,3) not null,
    avaluo2 decimal(20,0),
    tasa2 decimal(5,3),
    unique (eac, cod_comuna, cod_destino)
);

insert into avaluo20.eac_tasa_2(
       eac,
       cod_comuna,
       cod_destino,
       avaluo1,
       tasa1,
       avaluo2,
       tasa2)
select p1.eac,
       p1.cod_comuna,
       p1.cod_destino,
       p1.desde_avaluo avaluo1,
       p1.tasa tasa1,
       p1.hasta_avaluo avaluo2,
       p2.tasa tasa2
  from avaluo20.eac_tasa p1
  left join avaluo20.eac_tasa p2
        on p2.eac = p1.eac
       and coalesce(p2.cod_comuna, '_') = coalesce(p1.cod_comuna, '_')
       and coalesce(p2.cod_destino, '_') = coalesce(p1.cod_destino, '_')
       and p2.desde_avaluo = p1.hasta_avaluo
 where (p1.hasta_avaluo is null or p1.tasa > 0)                 -- descarta tramo habitacional con tasa 0
   and (p1.cod_destino is null or p1.hasta_avaluo is not null); -- descarta tramo habitacional max

-- 21/11/2022:

alter table predio add exencion_habitacional decimal(20,0);

alter table predio drop column tipo_avaluo_exento_anterior;
alter table predio drop column avaluo_exento_anterior;
alter table predio drop column avaluo_exento_anterior_calc;
alter table predio drop column avaluo_exento_habita_anterior;

alter table predio add 
    avaluo_exento_habita_anterior decimal(20,0) as (
        case when tipo not in ('BC', 'PA') and cod_destino = 'H'
            then coalesce(least(exencion_habitacional, avaluo_total_anterior), 0)
            else 0
        end);
alter table predio add 
    avaluo_exento_anterior_calc decimal(20,0) as (
        greatest(avaluo_exento_comuna_anterior,
                 avaluo_exento_factor_anterior,
                 avaluo_exento_partes_anterior,
                 avaluo_exento_habita_anterior));
alter table predio add 
    avaluo_exento_anterior decimal(20,0) as (coalesce(avaluo_exento_anterior_ext, 
                                                      avaluo_exento_anterior_calc,
                                                      avaluo_exento_anterior_hist));
alter table predio add
    tipo_avaluo_exento_anterior varchar(5) as (
        case when coalesce(avaluo_exento_anterior_calc, 0) = 0 then ''
             when avaluo_exento_anterior_calc = avaluo_exento_comuna_anterior then 'CMUNA'
             when avaluo_exento_anterior_calc = avaluo_exento_factor_anterior then 'FCTOR'
             when avaluo_exento_anterior_calc = avaluo_exento_habita_anterior then 'HBTCN'
             when avaluo_exento_anterior_calc = avaluo_exento_partes_anterior then 'PARTE'
             else 'OTRO' end);

alter table predio drop column afecto;
alter table predio drop column avaluo_afecto;
alter table predio drop column tipo_avaluo_exento;
alter table predio drop column avaluo_exento;
alter table predio drop column avaluo_exento_calc;
alter table predio drop column avaluo_exento_habitacional;

alter table predio add
    avaluo_exento_habitacional decimal(20,0) as (
        case when tipo not in ('BC', 'PA')
              and (cod_destino = 'H' or
                   (otro like '%H%' and avaluo_total <= exencion_habitacional))
            then coalesce(least(exencion_habitacional, avaluo_total), 0)
            else 0
        end);
alter table predio add
    avaluo_exento_calc decimal(20,0) as (
        greatest(avaluo_exento_comuna,
                 avaluo_exento_factor,
                 avaluo_exento_partes,
                 avaluo_exento_habitacional,
                 avaluo_exento_total));
alter table predio add
    avaluo_exento decimal(20,0) as (coalesce(avaluo_exento_ext, avaluo_exento_calc));
alter table predio add
    tipo_avaluo_exento varchar(5) as (
        case when coalesce(avaluo_exento_calc, 0) = 0 then ''
             when avaluo_exento_calc = avaluo_exento_comuna then 'CMUNA'
             when avaluo_exento_calc = avaluo_exento_factor and factor_exencion = factor_exencion1 then 'FCTR1'
             when avaluo_exento_calc = avaluo_exento_factor and factor_exencion = factor_exencion2 then 'FCTR2'
             when avaluo_exento_calc = avaluo_exento_habitacional then 'HBTCN'
             when avaluo_exento_calc = avaluo_exento_partes then 'PARTE'
             when avaluo_exento_calc = avaluo_exento_total then 'TOTAL'
             else 'OTRO' end);
alter table predio add
    avaluo_afecto decimal(20,0) as (avaluo_total - avaluo_exento);
alter table predio add
    afecto decimal(1,0) as (case when avaluo_afecto > 0 then 1 else 0 end);

-- 23/11/2022:
alter table proceso
    add calcula_contribuciones decimal(1,0) not null default 1;

-- 25/11/2022:
create view v_proceso_param as
select id,
       tipo,
       simulacion,
       cuota_base_minima,
       factor_linea_terreno,
       factor_linea_construccion,
       avaluo_no_agricola_exencion_total,
       uf,
       semestre_uf,
       moneda,
       procesa_solo_setup,
       procesa_solo_sne,
       usa_datos_catastro,
       usa_parametros_terreno,
       calcula_avaluo_exento_habitacional,
       calcula_factor_frente_fondo,
       calcula_contribuciones,
       calcula_cuota_comparacion,
       ano_depreciacion
  from proceso;

-- 12/12/2022:
alter table contribucion add
    cuota_anterior decimal(20,0) as (
        actualizacion_destino_contrib * round(actualizacion_anterior_destino * cuota_anterior_mbase));

-- 13/12/2022:

alter table proceso
drop column _avaluo_cambio_tasa_ext,
drop column _avaluo_exento_hab_ext,
drop column _avaluo_cambio_tasa_anterior,
drop column _avaluo_exento_hab_anterior,
change column factor_r _factor_r decimal(3,1) null;

alter table proceso
change column ipc_desde_creacion _ipc_desde_creacion decimal(10,6) null;

-- 14/12/2022:
alter table contribucion add
    cuota_sin_alza_gradual_anual decimal(20,0) as (
        0.001 -- 0.01 porque las tasas son porcentuales
        * (coalesce(tasa1 * cuota_sin_alza_gradual_parte1, 0) + 
           coalesce(tasa2 * cuota_sin_alza_gradual_parte2, 0)));
alter table contribucion add
    cuota_adicional_anual decimal(20,0) as (
          0.00025            -- factor contribucion adicional
        * greatest(0, avaluo_total - greatest(avaluo_exento, coalesce(piso_avaluo_tasa2, 0))));

-- 16/12/2022:
alter table contribucion
    drop column es_afecto,
    drop column cuota2,
    drop column cuota2_calc,
    drop column cuota2_concepto,
    drop column cuota2_concepto_calc,
    drop column cuota_neta2,
    drop column cuota_neta2_calc,
    drop column alza_gradual2_aplica,
    drop column cuota1,
    drop column cuota1_calc,
    drop column cuota1_concepto,
    drop column cuota1_concepto_calc,
    drop column cuota_sobretasa,
    drop column cuota_adicional,
    drop column cuota_neta1,
    drop column bam_aplica,
    drop column cuota_neta1_calc,
    drop column alza_gradual1_aplica,
    drop column cuota_sobretasa_calc,
    drop column cuota_adicional_calc,
    drop column cuota_adicional_anual,
    drop column cuota_sin_alza_gradual,
    drop column cuota_sin_alza_gradual_calc,
    drop column cuota_sin_alza_gradual_anual;

alter table contribucion
    add cuota_sin_alza_gradual_anual_base decimal(20,0) as (
        0.01 -- 0.01 porque las tasas son porcentuales
        * (coalesce(tasa1 * cuota_sin_alza_gradual_parte1, 0) + 
           coalesce(tasa2 * cuota_sin_alza_gradual_parte2, 0))),
    add cuota_sin_alza_gradual_anual decimal(20,0) as (
        cuota_sin_alza_gradual_anual_base + mod(cuota_sin_alza_gradual_anual_base, 2)),
    add cuota_sin_alza_gradual_calc decimal(20,0) as (
        0.5 * cuota_sin_alza_gradual_anual), -- 0.5 para llevar el dato a semestre
    add cuota_sin_alza_gradual decimal(20,0) as (
        coalesce(cuota_sin_alza_gradual_ext, cuota_sin_alza_gradual_calc)),
    add cuota_adicional_anual_base decimal(20,0) as (
          0.00025            -- factor contribucion adicional
        * greatest(0, avaluo_total - greatest(avaluo_exento, coalesce(piso_avaluo_tasa2, 0)))),
    add cuota_adicional_anual decimal(20,0) as (
        cuota_adicional_anual_base + mod(cuota_adicional_anual_base, 2)),
    add cuota_adicional_calc decimal(20,0) as (
        0.5 * cuota_adicional_anual), -- 0.5 para llevar el dato a semestre
    add cuota_sobretasa_calc decimal(20,0) as (
        case when tiene_sobretasa = 1 then cuota_sin_alza_gradual else 0 end),
    add alza_gradual1_aplica decimal(1,0) as (
        case
            when coalesce(cuota_sin_alza_gradual, 0) <= coalesce(cuota_base, 0) * 1.25 then 0 else 1
        end),
    add cuota_neta1_calc decimal(20,0) as (    
        least(coalesce(cuota_sin_alza_gradual, 0), coalesce(cuota_base, 0) * 1.25)),
    add bam_aplica decimal(1,0) as (
        case 
            when cuota_neta_bam is null and cuota_adicional_bam is null and cuota_sobretasa_bam is null 
                then 0
            when cuota_neta1_calc + cuota_adicional_calc + cuota_sobretasa_calc <=
                 coalesce(cuota_neta_bam, 0) + coalesce(cuota_adicional_bam, 0) + coalesce(cuota_sobretasa_bam, 0) 
                then 0
                else 1 
        end),
    add cuota_neta1 decimal(20,0) as (
        coalesce(cuota_neta1_ext, 
                 case when bam_aplica = 1 then cuota_neta_bam else cuota_neta1_calc end)),
    add cuota_adicional decimal(20,0) as (
        coalesce(cuota_adicional_ext, 
                 case when bam_aplica = 1 then cuota_adicional_bam else cuota_adicional_calc end)),
    add cuota_sobretasa decimal(20,0) as (
        coalesce(cuota_sobretasa_ext, 
                 case when bam_aplica = 1 then cuota_sobretasa_bam else cuota_sobretasa_calc end)),
    add cuota1_concepto_calc varchar(1) as (
        case when bam_aplica = 1 then '3'
             when alza_gradual1_aplica = 1 then '2'
             else '1'
        end),
    add cuota1_concepto varchar(1) as (
        coalesce(cuota1_concepto_ext, cuota1_concepto_calc)),
    add cuota1_calc decimal(20,0) as (
        coalesce(cuota_neta1, 0) + coalesce(cuota_adicional, 0) + coalesce(cuota_sobretasa, 0)),
    add cuota1 decimal(20,0) as (
        coalesce(cuota1_ext, cuota1_calc)),
    add alza_gradual2_aplica decimal(1,0) as (
        case
            when coalesce(cuota_sin_alza_gradual, 0) <= coalesce(cuota_neta1_ext, cuota_neta1_calc) * 1.1 
                then 0 
                else 1
        end),
    add cuota_neta2_calc decimal(20,0) as (
           least(cuota_sin_alza_gradual, coalesce(cuota_neta1_ext, cuota_neta1_calc) * 1.1)), 
    add cuota_neta2 decimal(20,0) as (
        coalesce(cuota_neta2_ext, cuota_neta2_calc)),
    add cuota2_concepto_calc varchar(1) as (
        case when bam_aplica = 1 then '3'
             when alza_gradual2_aplica = 1 then '2'
             else '1'
        end),
    add cuota2_concepto varchar(1) as (
        coalesce(cuota2_concepto_ext, cuota2_concepto_calc)),
    add cuota2_calc decimal(20,0) as (
        cuota_neta2 + coalesce(cuota_sobretasa_ext, cuota_sobretasa_calc)),
    add cuota2 decimal(20,0) as (
        coalesce(cuota2_ext, cuota2_calc)),
    add es_afecto decimal(1,0) as (
        case when cuota1 > 0 then 1 else 0 end);

-- 22/12:
-- 16/12/2022:

alter table contribucion drop column es_afecto;
alter table contribucion drop column cuota2;
alter table contribucion drop column cuota2_calc;
alter table contribucion drop column cuota2_concepto;
alter table contribucion drop column cuota2_concepto_calc;
alter table contribucion drop column cuota_neta2;
alter table contribucion drop column cuota_neta2_calc;
alter table contribucion drop column alza_gradual2_aplica;
alter table contribucion drop column cuota1;
alter table contribucion drop column cuota1_calc;
alter table contribucion drop column cuota1_concepto;
alter table contribucion drop column cuota1_concepto_calc;
alter table contribucion drop column cuota_sobretasa;
alter table contribucion drop column cuota_adicional;
alter table contribucion drop column cuota_neta1;
alter table contribucion drop column bam_aplica;
alter table contribucion drop column cuota_neta1_calc;
alter table contribucion drop column alza_gradual1_aplica;
alter table contribucion drop column cuota_sobretasa_calc;
alter table contribucion drop column cuota_adicional_calc;
alter table contribucion drop column cuota_adicional_anual;
alter table contribucion drop column cuota_sin_alza_gradual;
alter table contribucion drop column cuota_sin_alza_gradual_calc;
alter table contribucion drop column cuota_sin_alza_gradual_anual;

alter table contribucion drop column cuota_anterior;
alter table contribucion drop column cuota_adicional_anual_base;
alter table contribucion drop column cuota_sin_alza_gradual_anual_base;
alter table contribucion drop column cuota_sin_alza_gradual_parte2;
alter table contribucion drop column cuota_sin_alza_gradual_parte1;
alter table contribucion drop column cuota_base;
alter table contribucion drop column cuota_comparacion;
alter table contribucion drop column cuota_comparacion_calc;
alter table contribucion drop column cuota_sin_alza_gradual_anterior;
alter table contribucion drop column avaluo_total;
alter table contribucion drop column avaluo_exento;
alter table contribucion drop column avaluo_total_anterior;
alter table contribucion drop column avaluo_exento_anterior;

alter table contribucion
    add avaluo_total_anterior decimal(20,0) as (avaluo_total_anterior_mbase),
    add avaluo_exento_anterior decimal(20,0) as (avaluo_exento_anterior_mbase),
    add avaluo_total decimal(20,0) as (avaluo_total_mbase),
    add avaluo_exento decimal(20,0) as (avaluo_exento_mbase),

    add cuota_anterior decimal(20,0) as (cuota_anterior_mbase),

    add cuota_sin_alza_gradual_anterior decimal(20,0) as (cuota_sin_alza_gradual_anterior_mbase),
    
    add cuota_comparacion_calc decimal(20,0) as (
        cuota_sin_alza_gradual_anterior),

    add cuota_comparacion decimal(20,0) as (
        coalesce(cuota_comparacion_ext, cuota_comparacion_calc)),
    
    add cuota_base decimal(20,0) as (
        greatest(cuota_comparacion, cuota_base_minima)),

    add cuota_sin_alza_gradual_parte1 decimal(20,0) as (
        -- si piso_avaluo_tasa2 is null -> parte1 = max(0, avaluo_total - max(avaluo_exento, piso_avaluo_tasa1))
        greatest(0,
                 least(avaluo_total, coalesce(piso_avaluo_tasa2, avaluo_total))
                 - greatest(avaluo_exento, coalesce(piso_avaluo_tasa1, 0)))),

    add cuota_sin_alza_gradual_parte2 decimal(20,0) as (
        -- si piso_avaluo_tasa2 is null -> parte2 = max(0, avaluo_total - avaluo_total) = 0
        greatest(0,
                 avaluo_total
                 - greatest(avaluo_exento, coalesce(piso_avaluo_tasa2, avaluo_total)))),

    add cuota_sin_alza_gradual_anual_base decimal(20,0) as (
        0.01 -- 0.01 porque las tasas son porcentuales
        * (coalesce(tasa1 * cuota_sin_alza_gradual_parte1, 0) + 
           coalesce(tasa2 * cuota_sin_alza_gradual_parte2, 0))),

    add cuota_sin_alza_gradual_anual decimal(20,0) as (
        cuota_sin_alza_gradual_anual_base + mod(cuota_sin_alza_gradual_anual_base, 2)),

    add cuota_sin_alza_gradual_calc decimal(20,0) as (
        0.5 * cuota_sin_alza_gradual_anual), -- 0.5 para llevar el dato a semestre

    add cuota_sin_alza_gradual decimal(20,0) as (
        coalesce(cuota_sin_alza_gradual_ext, cuota_sin_alza_gradual_calc)),

    add cuota_adicional_anual_base decimal(20,0) as (
          0.00025            -- factor contribucion adicional
        * greatest(0, avaluo_total - greatest(avaluo_exento, coalesce(piso_avaluo_tasa2, 0)))),

    add cuota_adicional_anual decimal(20,0) as (
        cuota_adicional_anual_base + mod(cuota_adicional_anual_base, 2)),

    add cuota_adicional_calc decimal(20,0) as (
        0.5 * cuota_adicional_anual), -- 0.5 para llevar el dato a semestre

    add cuota_sobretasa_calc decimal(20,0) as (
        case when tiene_sobretasa = 1 then cuota_sin_alza_gradual else 0 end),

    add alza_gradual1_aplica decimal(1,0) as (
        case
            when coalesce(cuota_sin_alza_gradual, 0) <= coalesce(cuota_base, 0) * 1.25 then 0 else 1
        end),
    
    add cuota_neta1_calc decimal(20,0) as (    
        least(coalesce(cuota_sin_alza_gradual, 0), coalesce(cuota_base, 0) * 1.25)),

    add bam_aplica decimal(1,0) as (
        case 
            when cuota_neta_bam is null and cuota_adicional_bam is null and cuota_sobretasa_bam is null 
                then 0
            when cuota_neta1_calc + cuota_adicional_calc + cuota_sobretasa_calc <=
                 coalesce(cuota_neta_bam, 0) + coalesce(cuota_adicional_bam, 0) + coalesce(cuota_sobretasa_bam, 0) 
                then 0
                else 1 
        end),

    add cuota_neta1 decimal(20,0) as (
        coalesce(cuota_neta1_ext, 
                 case when bam_aplica = 1 then cuota_neta_bam else cuota_neta1_calc end)),

    add cuota_adicional decimal(20,0) as (
        coalesce(cuota_adicional_ext, 
                 case when bam_aplica = 1 then cuota_adicional_bam else cuota_adicional_calc end)),

    add cuota_sobretasa decimal(20,0) as (
        coalesce(cuota_sobretasa_ext, 
                 case when bam_aplica = 1 then cuota_sobretasa_bam else cuota_sobretasa_calc end)),
    
    add cuota1_concepto_calc varchar(1) as (
        case when bam_aplica = 1 then '3'
             when alza_gradual1_aplica = 1 then '2'
             else '1'
        end),

    add cuota1_concepto varchar(1) as (
        coalesce(cuota1_concepto_ext, cuota1_concepto_calc)),
        
    add cuota1_calc decimal(20,0) as (
        coalesce(cuota_neta1, 0) + coalesce(cuota_adicional, 0) + coalesce(cuota_sobretasa, 0)),

    add cuota1 decimal(20,0) as (
        coalesce(cuota1_ext, cuota1_calc)),

    add alza_gradual2_aplica decimal(1,0) as (
        case
            when coalesce(cuota_sin_alza_gradual, 0) <= coalesce(cuota_neta1_ext, cuota_neta1_calc) * 1.1 
                then 0 
                else 1
        end),
    
    add cuota_neta2_calc decimal(20,0) as (
           least(cuota_sin_alza_gradual, coalesce(cuota_neta1_ext, cuota_neta1_calc) * 1.1)), 

    add cuota_neta2 decimal(20,0) as (
        coalesce(cuota_neta2_ext, cuota_neta2_calc)),

    add cuota2_concepto_calc varchar(1) as (
        case when bam_aplica = 1 then '3'
             when alza_gradual2_aplica = 1 then '2'
             else '1'
        end),

    add cuota2_concepto varchar(1) as (
        coalesce(cuota2_concepto_ext, cuota2_concepto_calc)),

    add cuota2_calc decimal(20,0) as (
        cuota_neta2 + coalesce(cuota_sobretasa_ext, cuota_sobretasa_calc)),

    add cuota2 decimal(20,0) as (
        coalesce(cuota2_ext, cuota2_calc)),

    add es_afecto decimal(1,0) as (
        case when cuota1 > 0 then 1 else 0 end);

-- actualizacion avaluo, avaluo_exento en contribucion (catastro)
update contribucion
   set avaluo_total_mbase = avaluo_total_mbase * 1.071,
       avaluo_exento_mbase = avaluo_exento_mbase * 1.071
 where id_proceso = 459;

-- 26/12/2022: 
create table calidad_pesos
(
    id_proceso mediumint not null default -1,
    eac varchar(5),
    semestre decimal(5,0), -- ano-semestre
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    valor_pesos decimal(20,0) not null,
    descripcion varchar(100) not null,
    primary key (id_proceso, eac, semestre, cod_clase, calidad)
);

alter table proceso add moneda_construccion varchar(2);

update proceso set moneda_construccion = 'UF';

alter table proceso change column moneda_construccion moneda_construccion varchar(2) not null;

-- simulacion 0:
update proceso
   set moneda_construccion = '$',
       uf = 29766.28,
       semestre_uf = 20212,
       usa_datos_catastro = 1, 
       usa_parametros_terreno = 0,
       calcula_factor_frente_fondo = 1,
       ano_depreciacion = 2022
 where id = -1;

-- simulacion en curso
update proceso
   set moneda_construccion = '$',
       uf = 33504.3,
       semestre_uf = 20222,
       usa_datos_catastro = 0, 
       usa_parametros_terreno = 1,
       calcula_factor_frente_fondo = 0,
       ano_depreciacion = null
 where id = -1;

-- 29/12/2022:
alter table contribucion
    add ano_vigencia_hasta decimal(4,0),
    add ano_eac decimal(4,0);

-- correccion a mano de catastros

update predio
   set avaluo_total_ext = 0,
       avaluo_exento_ext = 0
 where id_proceso in (438, 459)
   and ano_vigencia_desde >= 2023;

update contribucion 
   set ano_eac = 2023 
 where id_proceso in (438, 459);

update contribucion c
  join predio p
        on p.id_proceso = c.id_proceso
       and p.rol = c.rol
       and p.ano_vigencia_desde is not null
   set c.ano_vigencia_desde = p.ano_vigencia_desde
 where c.id_proceso = 438; 

update contribucion c
  join predio p
        on p.id_proceso = c.id_proceso
       and p.rol = c.rol
       and p.ano_vigencia_desde is not null
   set c.ano_vigencia_desde = p.ano_vigencia_desde
 where c.id_proceso = 459; 

update contribucion
   set avaluo_total_mbase = 0,
       avaluo_exento_mbase = 0,
       avaluo_afecto_mbase = 0
 where id_proceso in (438, 459)
   and ano_vigencia_desde >= 2023;

update contribucion
   set cuota1_concepto_ext = null,
       cuota2_concepto_ext = null
 where id_proceso in (438, 459)
   and es_futuro = 1;

-- 03/01/2023:

-- recalculo contribuciones con exencion vencida
update contribucion
   set avaluo_exento_mbase = 0
 where id_proceso = 459
   and rol in ('056010031600015', '082061306100100');

delete from contribucion
 where id_proceso = 462
   and rol in ('056010031600015', '082061306100100');

    insert into contribucion(
           id_proceso,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           ano_eac,
           cod_destino,
           piso_avaluo_tasa1_mbase,
           tasa1,
           piso_avaluo_tasa2_mbase,
           tasa2,
           actualizacion_anterior_destino,
           actualizacion_destino_contrib,
           avaluo_total_anterior_mbase,
           avaluo_exento_anterior_mbase,
           cuota_sin_alza_gradual_anterior_mbase,
           cuota_base_minima_mbase,
           avaluo_total_mbase,
           avaluo_exento_mbase,
           tiene_sobretasa,
           cuota_neta_bam_mbase,
           cuota_adicional_bam_mbase,
           cuota_sobretasa_bam_mbase
           )
    select s.id,
           p.rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           p.ano_vigencia_desde,
           p.ano_vigencia_hasta,
           e.ano,
           p.cod_destino,
           case when tc.id_proceso is not null then tc.avaluo1
                when td.id_proceso is not null then td.avaluo1
                else                                t.avaluo1
           end,
           case when tc.id_proceso is not null then tc.tasa1
                when td.id_proceso is not null then td.tasa1
                else                                t.tasa1
           end,
           case when tc.id_proceso is not null then tc.avaluo2
                when td.id_proceso is not null then td.avaluo2
                else                                t.avaluo2
           end,
           case when tc.id_proceso is not null then tc.tasa2
                when td.id_proceso is not null then td.tasa2
                else                                t.tasa2
           end,
           coalesce(cab.factor_actualizacion, 1), -- actualizacion_anterior_destino
           coalesce(cam.factor_actualizacion, 1), -- actualizacion_destino_contrib
           p.avaluo_total_anterior  * coalesce(cam.factor_actualizacion, 1),
           p.avaluo_exento_anterior * coalesce(cam.factor_actualizacion, 1),
           c.cuota_sin_alza_gradual,
           s.cuota_base_minima,
           p.avaluo_total  * coalesce(cam.factor_actualizacion, 1),
           p.avaluo_exento * coalesce(cam.factor_actualizacion, 1),
           case when sne.id_proceso is not null
                 and n.id_proceso is null
                 and p.cod_ubicacion = 'U'
                 and not ((coalesce(p.anulacion_sobretasa, '_') like '%T%' or
                           coalesce(p.anulacion_sobretasa, '_') like '%U%'
                          ) 
                          and (p.tipo = 'BC' or coalesce(p.tiene_bien_comun, 0) = 1)
                         ) 
                 and not ((coalesce(p.tipo_abandono, '_') like '%F%' or
                           coalesce(p.tipo_abandono, '_') like '%S%'
                          ) 
                          and (coalesce(p.fin_periodo, 0) = 0 or p.fin_periodo >= e.ano * 10 + 1) -- TODO: confirmar, flexibilizar el semestre!!
                         )
               then 1 
               else 0
           end,
           bam.contribucion_neta,
           bam.contribucion_adicional,
           bam.contribucion_sobretasa
      from proceso s
      join predio p
            on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
           and p.rol in ('056010031600015', '082061306100100')
           and p.tipo not in ('BC', 'PA')
      join eac e
            on e.eac = s.eac
      join eac eb
            on eb.eac = p.eac_base
      left join contribucion c
            on c.id_proceso = s.id_catastro
           and c.rol = p.rol
      left join cambio_moneda cab -- cambio moneda desde eac vigente a eac destino
            on cab.moneda1 = eb.moneda
           and cab.moneda2 = e.moneda
      left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
            on cam.moneda1 = e.moneda
           and cam.moneda2 = s.moneda
      left join proceso_tasa_2 tc
            on tc.id_proceso = s.id
           and tc.es_final = 1
           and tc.cod_comuna = p.cod_comuna
           and tc.cod_destino is null
      left join proceso_tasa_2 td
            on td.id_proceso = s.id
           and td.es_final = 1
           and td.cod_comuna is null
           and td.cod_destino = p.cod_destino
      left join proceso_tasa_2 t
            on t.id_proceso = s.id
           and t.es_final = 1
           and t.cod_comuna is null
           and t.cod_destino is null
      left join beneficio_adulto_mayor bam
            on bam.id_proceso = p.id_proceso
           and bam.rol = p.rol_actual
      left join brtmpnosne sne
            on sne.id_proceso = p.id_proceso
           and sne.rol = p.rol 
      left join brsimsobretasa n
            on n.id_proceso = p.id_proceso
           and n.rol = p.rol_actual
     where s.id = 462;

-- resultados
select p.rol,
       p.cod_exencion1,
       p.ano_exencion1,
       c0.avaluo_total,
       c0.avaluo_exento,
       c0.cuota_sin_alza_gradual,
       c.cuota_comparacion,
       c.cuota_base,
       c.cuota_sin_alza_gradual,
       c.cuota_neta1,
       c.cuota1_concepto
  from proceso s
  join predio p0
        on p0.id_proceso = s.id_catastro
  join predio p
        on p.id_proceso = coalesce(s.id_proceso_avaluo, s.id)
       and p.rol = p0.rol
  join contribucion c0
        on c0.id_proceso = p0.id_proceso
       and c0.rol = p0.rol
  join contribucion c
        on c.id_proceso = s.id
       and c.rol = p.rol
 where s.id = 462
   and (p.ano_exencion1 in (2022, 2023) or p.ano_exencion2 in (2022, 2023));

-- correccion contribuciones catastro (con ultimos datos)
-- 133.738 predios
--   1.161 con dif en contribucion neta
update avaluo20.contribucion c0
  join avaluo20_stage.stg_contribucion cs
        on cs.rol_actual = c0.rol_actual
       and coalesce(cs.cnt_reav1_neta, 0) <> coalesce(c0.cuota_neta1_ext, 0)
   set c0.cuota_neta1_ext = cs.cnt_reav1_neta,
       c0.cuota_neta2_ext = cs.cnt_reav1_neta
 where c0.id_proceso = 459;

update avaluo20.contribucion c0
  join avaluo20_stage.stg_contribucion cs
        on cs.rol_actual = c0.rol_actual
       and coalesce(cs.cnt_reav1_neta, 0) <> coalesce(c0.cuota_neta1_ext, 0)
   set c0.cuota_neta1_ext = cs.cnt_reav1_neta,
       c0.cuota_neta2_ext = cs.cnt_reav1_neta
 where c0.id_proceso = 459;

-- revision
select count(*) -- c0.cuota_neta1_ext, cs.cnt_reav1_neta
  from avaluo20.contribucion c0
  join avaluo20_stage.stg_contribucion cs
        on cs.rol_actual = c0.rol_actual
       and coalesce(cs.cnt_reav1_neta, 0) <> coalesce(c0.cuota_neta1_ext, 0)
 where c0.id_proceso = 459;
 
select p.tipo, count(*)
  from avaluo20.contribucion c
  join avaluo20.predio p
        on p.id_proceso = c.id_proceso
       and p.rol = c.rol
 where c.id_proceso = 459
   and c.avaluo_total > c.avaluo_exento
   and c.cuota_neta1 = 0
   and c.cuota_neta2 = 0
 group by p.tipo;

-- 04/01/2023:

update predio
   set avaluo_total_ext = 0,
       avaluo_exento_ext = 0
 where id_proceso = 470
   and ano_vigencia_desde >= 2023;

select count(*) from predio where id_proceso = 470 and ano_vigencia_desde >= 2023 and avaluo_total > 0;

update contribucion 
   set ano_eac = 2023 
 where id_proceso = 470
   and ano_eac is null;

select ano_eac, count(*) from contribucion where id_proceso = 470 group by ano_eac;

update contribucion c
  join predio p
        on p.id_proceso = c.id_proceso
       and p.rol = c.rol
       and p.ano_vigencia_desde is not null
   set c.ano_vigencia_desde = p.ano_vigencia_desde
 where c.id_proceso = 470
   and c.ano_vigencia_desde is null; 

select ano_vigencia_desde, count(*) from contribucion where id_proceso = 470 group by ano_vigencia_desde;

update contribucion
   set avaluo_total_mbase = 0,
       avaluo_exento_mbase = 0,
       avaluo_afecto_mbase = 0
 where id_proceso = 470
   and ano_vigencia_desde >= 2023;

select count(*)
  from contribucion
 where id_proceso = 470
   and ano_vigencia_desde >= 2023
   and avaluo_total_mbase > 0;
  
update contribucion
   set cuota1_concepto_ext = null,
       cuota2_concepto_ext = null
 where id_proceso = 470
   and es_futuro = 1;

select cuota1_concepto_ext,
       cuota2_concepto_ext,
       count(*)
  from contribucion
 where id_proceso = 470
   and es_futuro = 1
 group by cuota1_concepto_ext,
       cuota2_concepto_ext
 order by 1, 2;

-- actualizacion avaluo, avaluo_exento en contribucion (catastro)
update contribucion
   set avaluo_total_mbase = avaluo_total_mbase * 1.071,
       avaluo_exento_mbase = avaluo_exento_mbase * 1.071
 where id_proceso = 470;

select p.rol,
       p.avaluo_total,
       c.avaluo_total,
       c.avaluo_total / p.avaluo_total variacion1,
       p.avaluo_exento,
       c.avaluo_exento,
       c.avaluo_exento / p.avaluo_exento variacion2
  from predio p
  join contribucion c
        on c.id_proceso = p.id_proceso
       and c.rol = p.rol
 where p.id_proceso = 470; 

-- recalculo contribuciones con exencion vencida
update contribucion c
  join predio p
        on p.id_proceso = c.id_proceso
       and p.rol = c.rol 
       and p.ano_exencion1 <= 2022
       and coalesce(p.ano_exencion2, 0) <= 2022
   set c.avaluo_exento_mbase = 0
 where c.id_proceso = 470
   and c.avaluo_exento > 0;

select count(*)
  from contribucion c
  join predio p
        on p.id_proceso = c.id_proceso
       and p.rol = c.rol 
       and p.ano_exencion1 <= 2022
       and coalesce(p.ano_exencion2, 0) <= 2022
 where c.id_proceso = 470
   and c.avaluo_exento > 0;

update proceso_tasa
   set tasa = 1.088
 where id_proceso = -1
   and tasa = 1.042;

update proceso_tasa_2
   set tasa1 = 1.088
 where id_proceso = -1
   and tasa1 = 1.042;

update proceso_tasa_2
   set tasa2 = 1.088
 where id_proceso = -1
   and tasa2 = 1.042;

/*
update proceso_tasa
   set tasa = 1.042
 where id_proceso = -1
   and tasa = 1.088;

update proceso_tasa_2
   set tasa1 = 1.042
 where id_proceso = -1
   and tasa1 = 1.088;

update proceso_tasa_2
   set tasa2 = 1.042
 where id_proceso = -1
   and tasa2 = 1.088;
*/

update proceso_tasa
   set tasa = 1.142
 where id_proceso = -1
   and tasa = 1.042;

update proceso_tasa_2
   set tasa1 = 1.142
 where id_proceso = -1
   and tasa1 = 1.042;

update proceso_tasa_2
   set tasa2 = 1.142
 where id_proceso = -1
   and tasa2 = 1.042;

-- 06/01/2023:

-- correcciones en catastro:

alter table predio
    add avaluo_terreno_bak decimal(20,0),
    add avaluo_construccion_bak decimal(20,0),
    add avaluo_total_bak decimal(20,0),
    add avaluo_exento_bak decimal(20,0);

-- revision de datos
select p.rol,
       p.tipo,
       p.avaluo_terreno,
       p.avaluo_terreno_bak,
       p.avaluo_construccion,
       p.avaluo_construccion_bak,
       p.avaluo_total_ext,
       p.avaluo_total_bak,
       p.avaluo_exento_ext,
       p.avaluo_exento_bak,
       count(*) num_hijos,
       sum(h.avaluo_terreno) av_terreno,
       sum(h.avaluo_construccion) av_construccion,
       sum(h.avaluo_total) av_total,
       sum(h.avaluo_exento) av_exento
  from predio p
  join predio h
        on h.id_proceso = p.id_proceso
       and h.rol_padre = p.rol 
 where p.id_proceso = 470
   and p.rol in ('131010044200034',
                 '082101900200004',
                 '082101900300001',
                 '084011153500047',
                 '141140011000329',
                 '142030006600841',
                 '151610353800015')
 group by p.rol,
       p.tipo,
       p.avaluo_terreno,
       p.avaluo_construccion,
       p.avaluo_total_ext,
       p.avaluo_exento_ext
 order by 1;

-- respaldo
update predio p
   set p.avaluo_terreno_bak = p.avaluo_terreno,
       p.avaluo_construccion_bak = p.avaluo_construccion,
       p.avaluo_total_bak = p.avaluo_total_ext,
       p.avaluo_exento_bak = p.avaluo_exento_ext
 where p.id_proceso = 470
   and p.rol in ('131010044200034',
                 '082101900200004',
                 '082101900300001',
                 '084011153500047',
                 '141140011000329',
                 '142030006600841',
                 '151610353800015');
 
-- se eliminan predios hijos que no corresponden (0 -> O)
update predio
   set rol_padre = '131O10044200034'
 where id_proceso = 470
   and rol_padre = '131010044200034'
   and rol not in ('131010044270003', '131010044270004');

-- se corrigen predios padres
update predio p
  join (
select h.rol_padre rol,
       sum(h.avaluo_terreno) av_terreno,
       sum(h.avaluo_construccion) av_construccion,
       sum(h.avaluo_total) av_total,
       sum(h.avaluo_exento) av_exento
  from predio h
 where h.id_proceso = 470
   and h.rol_padre in ('131010044200034',
                       '041010266400005',
                       '082101900200004',
                       '082101900300001',
                       '084011153500047',
                       '141140011000329',
                       '142030006600841',
                       '151610353800015')
 group by h.rol_padre) h
        on h.rol = p.rol
   set p.avaluo_terreno = h.av_terreno,
       p.avaluo_construccion = h.av_construccion,
       p.avaluo_total_ext = h.av_total,
       p.avaluo_exento_ext = h.av_exento
 where p.id_proceso = 470
   and p.rol in (      '131010044200034',
                       '041010266400005',
                       '082101900200004',
                       '082101900300001',
                       '084011153500047',
                       '141140011000329',
                       '142030006600841',
                       '151610353800015');

select p.rol,
       p.avaluo_terreno,
       p.avaluo_construccion,
       p.avaluo_total,
       p.avaluo_exento
  from predio p
 where p.id_proceso = 470
   and p.rol in (      '131010044200034',
                       '041010266400005',
                       '082101900200004',
                       '082101900300001',
                       '084011153500047',
                       '141140011000329',
                       '142030006600841',
                       '151610353800015')
 order by p.rol;

-- se modifica factor avaluo global
update eac_base
   set factor_avaluo_global = 1.12
 where id_proceso = -1
   and eac = '15';

-- 09/01/2013:

-- factor frente fondo

create table linea_err_frente_fondo as
select l.id_proceso,
       l.rol,
       l.tipo,
       l.num_linea,
       l.factor_frente_fondo,
       l.factor_corrector_terreno,
       l.avaluo
  from linea l
  join linea l0
        on l0.id_proceso = l.id_proceso
       and l0.rol = l.rol
       and l0.tipo_terreno = 1
       and l0.num_linea <> l.num_linea
 where l.id_proceso = 470
   and l.tipo_terreno = 1
   and l.factor_frente_fondo < 1;

create table predio_err_frente_fondo as
select distinct 
       l.id_proceso, 
       p.rol,
       p.tipo,
       p.avaluo_terreno,
       p.avaluo_construccion,
       p.avaluo_total,
       p.avaluo_exento
  from linea_recalcular l
  join predio p
        on p.id_proceso = l.id_proceso
       and p.rol = l.rol;

select l.rol,
       l.tipo,
       l.num_linea,
       -- l.factor_frente_fondo,
       -- l1.factor_frente_fondo,
       l.factor_corrector_terreno_calc fct_calc,
       l.factor_corrector_terreno_ext fct_ext,
       l1.factor_corrector_terreno fct_esp,
       -- l.valor_unitario,
       -- l1.valor_unitario,
       l.avaluo_calc,
       l.avaluo,
       l1.avaluo_calc
  from linea l
  join predio_recalcular p
        on p.id_proceso = l.id_proceso
       and p.rol = l.rol
  join linea l1
        on l1.id_proceso = 472
       and l1.rol = l.rol
       and l1.tipo = l.tipo
       and l1.num_linea = l.num_linea
 where l.id_proceso = 470;

update linea l0
  join predio_recalcular p
        on p.id_proceso = l0.id_proceso
       and p.rol = l0.rol
  join linea l1
        on l1.id_proceso = 472
       and l1.rol = l0.rol
       and l1.tipo = l0.tipo
       and l1.num_linea = l0.num_linea
   set l0.factor_comuna_ah_calc = l1.factor_comuna_ah_calc,
       l0.valor_unitario = l1.valor_unitario,
       l0.factor_frente_fondo_ext = l1.factor_frente_fondo,
       l0.factor_corrector_terreno_ext = l1.factor_corrector_terreno
 where l0.id_proceso = 470;

update linea l0
  join predio_recalcular p
        on p.id_proceso = l0.id_proceso
       and p.rol = l0.rol
  join linea l1
        on l1.id_proceso = 472
       and l1.rol = l0.rol
       and l1.tipo = l0.tipo
       and l1.num_linea = l0.num_linea
   set l0.avaluo_ext = null
 where l0.id_proceso = 470
   and l0.avaluo <> l1.avaluo
   and l0.avaluo_calc = l1.avaluo;

select p0.rol,
       p0.tipo, 
       p0.avaluo_terreno,
       p1.avaluo_terreno,
       -- p0.avaluo_construccion,
       -- p1.avaluo_construccion,
       p0.avaluo_total_calc,
       p0.avaluo_total,
       p1.avaluo_total,
       p0.avaluo_exento,
       p1.avaluo_exento
  from predio p0
  join predio_recalcular r
        on r.id_proceso = p0.id_proceso
       and r.rol = p0.rol
  join predio p1
        on p1.id_proceso = 472
       and p1.rol = p0.rol
 where p0.id_proceso = 470;

update predio p0
  join predio_recalcular r
        on r.id_proceso = p0.id_proceso
       and r.rol = p0.rol
  join (
select l.rol,
       sum(l.avaluo) avaluo
  from linea l
  join predio_recalcular r
        on r.id_proceso = l.id_proceso
       and r.rol = l.rol
 where l.id_proceso = 470
   and l.tipo_terreno = 1
 group by l.rol, l.tipo
  ) t on t.rol = p0.rol
   set p0.avaluo_terreno = t.avaluo
 where p0.id_proceso = 470;

update predio p0
  join predio_recalcular r
        on r.id_proceso = p0.id_proceso
       and r.rol = p0.rol
   set p0.avaluo_total_ext = null,
       p0.avaluo_exento_ext = case when p0.avaluo_exento > 0 and p0.avaluo_exento = p0.avaluo_total then p0.avaluo_total_calc else 0 end
 where p0.id_proceso = 470;
 
update predio
   set avaluo_exento_ext = avaluo_total
 where id_proceso = 470
   and rol = '101010008100036'
   and avaluo_total = avaluo_exento + 1;

-- 11/01/2023:

update proceso
   set moneda = 20231
 where id = -1;

insert into cambio_moneda(moneda1, moneda2, factor_actualizacion)
values(20221, 20231, 1.127763);

update contribucion c
  join predio p
        on p.id_proceso = c.id_proceso
       and p.rol = c.rol
   set c.avaluo_total_mbase = p.avaluo_total * 1.127763,
       c.avaluo_exento_mbase = p.avaluo_exento * 1.127763
 where c.id_proceso = 482;

update contribucion
   set avaluo_afecto_mbase  = 1.053 * avaluo_afecto_mbase,
       cuota_sobretasa_ext  = 1.053 * cuota_sobretasa_ext,
       cuota_adicional_ext  = 1.053 * cuota_adicional_ext,
       cuota_neta_bam_mbase = 1.053 * cuota_neta_bam_mbase,
       cuota_neta1_ext      = 1.053 * cuota_neta1_ext,
       cuota_neta2_ext      = 1.053 * cuota_neta2_ext,
       cuota1_ext           = 1.053 * cuota1_ext,
       cuota2_ext           = 1.053 * cuota2_ext
 where id_proceso = 482;
 
-- 12/01/2023:

-- correccion a mano de catastro:

-- revision de diferencias
select count(*),
       sum(case when abs(round(c1.avaluo_total * 1.053) - c2.avaluo_total) < 2 then 0 else 1 end) dif_avaluo,
       sum(case when abs(round(c1.avaluo_exento * 1.053) - c2.avaluo_exento) < 2 then 0 else 1 end) dif_avaluo_exento
  from contribucion c1
  join contribucion c2
        on c2.id_proceso = 482
       and c2.rol = c1.rol
 where c1.id_proceso = 470;

-- correccion futuros
update predio
   set avaluo_total_ext = 0,
       avaluo_exento_ext = 0
 where id_proceso = 482
   and ano_vigencia_desde >= 2023
   and (avaluo_total_ext > 0 or avaluo_exento_ext > 0);

-- correccion futuros
update contribucion
   set avaluo_total_mbase = 0,
       avaluo_exento_mbase = 0
 where id_proceso = 482
   and ano_vigencia_desde >= 2023
   and (avaluo_total_mbase > 0 or avaluo_exento_mbase > 0);

-- recalculo contribuciones con exencion vencida
update contribucion
   set avaluo_exento_mbase = 0
 where id_proceso = 482
   and rol in ('056010031600015', '082061306100100');

-- 16/01/2023:

create table ubicacion
(
    id_proceso mediumint not null default -1,
    rol varchar(15),
    cod_ubicacion varchar(5) not null,
    primary key (id_proceso, rol)
);

-- correccion avaluo exento para exenciones vencidas:
update proceso s
  join predio p
        on p.id_proceso = s.id
       and length(p.tipo_avaluo_exento) = 0
       and p.avaluo_exento > 0
       and ((p.cod_exencion1 is not null and p.ano_exencion1 <= 2022) or
            (p.cod_exencion2 is not null and p.ano_exencion2 <= 2022)
           )
  left join proceso_tasa_2 t
        on t.id_proceso = coalesce(s.id_catastro, s.id)
       and t.cod_comuna = p.cod_comuna
       and coalesce(t.tasa1, 0) = 0
       and coalesce(t.tasa2, 0) = 0
   set p.avaluo_exento_ext = 0       
 where s.id = 482
   and t.id_proceso is null;

-- revision
select p.rol,
       p.tipo,
       p.avaluo_total,
       p.avaluo_exento,
       p.cod_exencion1,
       p.ano_exencion1,
       p.cod_exencion2,
       p.ano_exencion2,
       p.tipo_avaluo_exento
  from proceso s
  join predio p
        on p.id_proceso = s.id
       and length(p.tipo_avaluo_exento) = 0
       and p.avaluo_exento > 0
       and ((p.cod_exencion1 is not null and p.ano_exencion1 <= 2022) or
            (p.cod_exencion2 is not null and p.ano_exencion2 <= 2022)
           )
  left join proceso_tasa_2 t
        on t.id_proceso = coalesce(s.id_catastro, s.id)
       and t.cod_comuna = p.cod_comuna
       and coalesce(t.tasa1, 0) = 0
       and coalesce(t.tasa2, 0) = 0
 where s.id = 482
   and t.id_proceso is null;

-- 17/01/2023:

-- actualizacion avaluo, avaluo_exento en contribucion (catastro)
update contribucion
   set avaluo_total_mbase  = avaluo_total_mbase  / 1.053,
       avaluo_exento_mbase = avaluo_exento_mbase / 1.053,
       avaluo_afecto_mbase = (avaluo_total_mbase - avaluo_exento_mbase) / 1.053
 where id_proceso = 489;
 
update contribucion
   set cuota_sobretasa_ext  = cuota_sobretasa_ext / 1.053,
       cuota_adicional_ext  = cuota_adicional_ext / 1.053,
       cuota_neta_bam_mbase = cuota_neta_bam_mbase / 1.053,
       cuota_neta1_ext      = cuota_neta1_ext / 1.053,
       cuota_neta2_ext      = cuota_neta2_ext / 1.053,
       cuota1_ext           = cuota1_ext / 1.053,
       cuota2_ext           = cuota2_ext / 1.053
 where id_proceso = 489;

    insert into bien_comun(
           id_proceso,
           rol_predio,
           rol_bien_comun,
           factor_prorrateo)
    select 489,
           b.rol_predio,
           b.rol_bien_comun,
           b.factor_prorrateo
      from bien_comun b
      join brtmpnosne sne
            on sne.id_proceso = -1
           and sne.rol = b.rol_predio
     where b.id_proceso = 482;
 
-- 18/01/2023:

-- correccion de contribuciones en catastro:

update contribucion c1
  join predio p
        on p.id_proceso = c1.id_proceso
       and p.rol = c1.rol
  join avaluo20_stage.stg_contribucion c0
        on c0.rol_actual = p.rol_actual
   set c1.cuota_neta1_ext = round(1.053 * c0.cnt_reav1_neta) -- 157
 where c1.id_proceso = 495
   and c1.cuota_neta1 <> round(1.053 * c0.cnt_reav1_neta);

update contribucion c1
  join predio p
        on p.id_proceso = c1.id_proceso
       and p.rol = c1.rol
  join avaluo20_stage.stg_contribucion c0
        on c0.rol_actual = p.rol_actual
   set c1.cuota_neta2_ext = round(1.053 * c0.cnt_reav2_neta) -- 0
 where c1.id_proceso = 495
   and c1.cuota_neta2 <> round(1.053 * c0.cnt_reav2_neta);

update contribucion c1
  join predio p
        on p.id_proceso = c1.id_proceso
       and p.rol = c1.rol
  join avaluo20_stage.stg_contribucion c0
        on c0.rol_actual = p.rol_actual
   set c1.cuota_adicional_ext = round(1.053 * c0.cnt_reav1_adic) -- 172
 where c1.id_proceso = 495
   and c1.cuota_adicional <> round(1.053 * c0.cnt_reav1_adic);

update contribucion c1
  join predio p
        on p.id_proceso = c1.id_proceso
       and p.rol = c1.rol
  join avaluo20_stage.stg_contribucion c0
        on c0.rol_actual = p.rol_actual
   set c1.cuota_sobretasa_ext = round(1.053 * c0.cnt_reav1_sobretasa) -- 130
 where c1.id_proceso = 495
   and c1.cuota_sobretasa <> round(1.053 * c0.cnt_reav1_sobretasa);

-- 19/01/2023:

update predio
   set propietario = 'RINCON ORDONEZ YOHANNA ALEXANDRA'
 where id_proceso = 495
   and rol = '032010003600038'
   and propietario like 'RINCON ORDO% YOHANNA ALEXANDRA';
   
update predio
   set propietario = 'EMP DE SERV SANIT DEL BIO BIO - FISCO'
 where id_proceso = 495
   and rol = '082100000100001'
   and propietario like 'EMP DE SERV SANIT DEL BIO BIO%FISCO';

update predio
   set propietario = 'DELYCATA SPA'
 where id_proceso = 495
   and rol = '092050007500017'
   and propietario like 'DELYCAT% SPA';

-- 23/01/2023:

alter table avaluo20.area_homogenea
change column valor_uf valor_uf decimal(15,4) not null;

-- moneda AH $ 2022/1:
update proceso
   set uf = 1,
       semestre_uf = 0,
       factor_linea_terreno = 1
 where id = -1;

-- 24/01/2023:
alter table avaluo20_stage.stg_predio_ext
    add direccion_postal varchar(100),
    add cod_comuna_postal varchar(5),
    add cod_postal varchar(5);
alter table avaluo20.predio
    add direccion_postal varchar(100),
    add cod_comuna_postal varchar(5),
    add cod_postal varchar(5);

update predio p
  join avaluo20_stage.stg_predio_ext pe
        on pe.rol = p.rol
       and (pe.direccion_postal is not null or pe.cod_comuna_postal is not null)
   set p.direccion_postal = pe.direccion_postal,
       p.cod_comuna_postal = lpad(coalesce(pe.cod_comuna_postal, '0'), 5, '0')
 where p.id_proceso = 500;

-- 25/01/2023:

update predio
   set direccion = 'EQUIPAMIENTO, PJE 6 1217'
 where id_proceso = 500
   and rol = '053030033300036'
   and direccion like 'EQUIPAMIENTO%PJE 6 1217';

update predio
   set direccion = 'AV CUARTA 462, LT 6'
 where id_proceso = 500
   and rol = '053030029900029';

update predio
   set direccion = 'PARCELA 4 L 2 AL 4, L 7 Y L 9 AL 25'
 where id_proceso = 500
   and rol = '082070350000004'
   and direccion like 'PARCELA 4 L 2 AL 4%L 7 Y L 9 AL 25';

update predio
   set direccion = 'EQUIP, LOS MAITENES 2097'
 where id_proceso = 500
   and rol = '053030096500128'
   and direccion like 'EQUIP%LOS MAITENES 2097';

update predio
   set direccion_postal = 'ANDORRA, PTA. PACIFIC3453 D53, BL3'
 where id_proceso = 500
   and rol = '011010810000006';

update predio
   set direccion_postal = 'BADEN POWER 3897 P/ANCHA, VALLE/V'
 where id_proceso = 500
   and rol = '053010216500031';

update predio
   set direccion = 'VISTA HERMOSA 2007 MZB ST 20 EL ESTUCHE'
 where id_proceso = 500
   and rol = '053060030000032'
   and direccion like 'VISTA HERMOSA 2007 MZB ST 20 EL ESTUCH%';




create table roles_eliminar as
select h.rol
  from predio h
  left join predio p
        on p.id_proceso = h.id_proceso
       and p.rol = h.rol_padre
       and p.tipo = 'RP'
 where h.id_proceso = 500
   and h.tipo = 'PA'
   and p.rol is null;

delete
  from predio
 where id_proceso in (500, 501)
   and tipo = 'PA'
   and rol in (select rol from roles_eliminar);

update contribucion c
  join predio p
        on p.id_proceso = c.id_proceso
       and p.rol = c.rol
   set c.avaluo_total_mbase = p.avaluo_total * 1.127763,
       c.avaluo_exento_mbase = p.avaluo_exento * 1.127763,
       c.avaluo_afecto_mbase = (p.avaluo_total - p.avaluo_exento) * 1.127763
 where c.id_proceso = 500;

update contribucion
   set cuota_sobretasa_ext  = 1.053 * cuota_sobretasa_ext,
       cuota_adicional_ext  = 1.053 * cuota_adicional_ext,
       cuota_neta_bam_mbase = 1.053 * cuota_neta_bam_mbase,
       cuota_neta1_ext      = 1.053 * cuota_neta1_ext,
       cuota_neta2_ext      = 1.053 * cuota_neta2_ext,
       cuota1_ext           = 1.053 * cuota1_ext,
       cuota2_ext           = 1.053 * cuota2_ext
 where id_proceso = 500;

update contribucion
   set avaluo_afecto_mbase = avaluo_total_mbase - coalesce(avaluo_exento_mbase, 0)
 where id_proceso = 500;

-- 26/01/2023:

alter table avaluo20.eac_base
change column factor_avaluo_global factor_avaluo_global decimal(9,6) not null;

alter table avaluo20.predio
change column factor_avaluo_global _factor_avaluo_global decimal(5,2) not null default '0.00';

alter table avaluo20.predio
add factor_avaluo_global decimal(9,6) not null default 1;

update predio
   set factor_avaluo_global = 1.12
 where id_proceso between 473 and 507
   and factor_avaluo_global = 1
   and avaluo_global > 0;

-- 30/01/2023:

update predio p
  join (
select h.rol_padre rol,
       sum(h.avaluo_terreno) av_terreno,
       sum(h.avaluo_construccion) av_construccion,
       sum(h.avaluo_total) av_total,
       sum(h.avaluo_exento) av_exento
  from predio h
 where h.id_proceso = 500
   and h.rol_padre = '041010266400005'
 group by h.rol_padre) h
        on h.rol = p.rol
   set p.avaluo_terreno = h.av_terreno,
       p.avaluo_construccion = h.av_construccion,
       p.avaluo_total_ext = h.av_total,
       p.avaluo_exento_ext = h.av_exento
 where p.id_proceso = 500
   and p.rol = '041010266400005';

select p.rol,
       p.avaluo_terreno,
       p.avaluo_construccion,
       p.avaluo_total,
       p.avaluo_exento
  from predio p
 where p.id_proceso = 500
   and p.rol ='041010266400005'
 order by p.rol;
 
select h.rol,
       h.avaluo_terreno,
       h.avaluo_construccion,
       h.avaluo_total,
       h.avaluo_exento
  from predio h
 where h.id_proceso = 500
   and h.rol_padre = '041010266400005'

update contribucion c
  join predio p
        on p.id_proceso = c.id_proceso
       and p.rol = c.rol
   set c.avaluo_total_mbase = p.avaluo_total * 1.127763,
       c.avaluo_exento_mbase = p.avaluo_exento * 1.127763
 where c.id_proceso = 500
   and c.rol = '041010266400005';

select c.rol,
       c.avaluo_total_mbase,
       p.avaluo_total,
       c.avaluo_total_mbase / p.avaluo_total d1,
       c.avaluo_exento_mbase,
       p.avaluo_exento,
       c.avaluo_exento_mbase / p.avaluo_exento d2
  from contribucion c
  join predio p
        on p.id_proceso = c.id_proceso
       and p.rol = c.rol
 where c.id_proceso = 500
   and c.rol = '041010266400005';

-- 31/01/2023:

-- set AH UF
update proceso set uf = 29766.28, semestre_uf = 20212, factor_linea_terreno = 0.6 where id = -1;

-- reset
update proceso set uf = 1, semestre_uf = 0, factor_linea_terreno = 1 where id = -1;

-- revision
select id, uf, semestre_uf, factor_linea_terreno from proceso where id = -1;

delete from area_homogenea where id_proceso = -1;
insert into area_homogenea(
       id_proceso,
       cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_uf)
select -1,
       cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_uf
  from area_homogenea
 where id_proceso in (select max(id) from proceso where uf > 1 and id_proceso_avaluo is null);

-- reset
insert into area_homogenea(
       id_proceso,
       cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_uf)
select -1,
       cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_uf
  from area_homogenea
 where id_proceso in (select max(id) from proceso where uf = 1 and id_proceso_avaluo is null);

-- revision
select *
  from area_homogenea
 where id_proceso in (-1, 497, 523)
   and cod_comuna = '10101'
   and cod_ah in ('CAA460', 'CMB004', 'EBB024')
 order by cod_comuna, cod_ah, id_proceso;

-- tasas:
update proceso_tasa
   set tasa = 1.137
 where id_proceso = -1
   and tasa = 1.042;

update proceso_tasa_2
   set tasa1 = 1.137
 where id_proceso = -1
   and tasa1 = 1.042;

update proceso_tasa_2
   set tasa2 = 1.137
 where id_proceso = -1
   and tasa2 = 1.042;

-- 01/02/2023:

-- correcciones en catastro:
update predio
   set avaluo_exento_ext = 0
 where id_proceso = 500
   and rol in ('056010031600015', '082061306100100');

update contribucion
   set avaluo_exento_mbase = 0,
       avaluo_afecto_mbase = avaluo_total_mbase
 where id_proceso = 500
   and rol in ('056010031600015', '082061306100100');

-- revision
select rol,
       id_proceso,
       avaluo_total,
       avaluo_exento
  from predio
 where id_proceso in (500, 530)
   and rol in ('056010031600015', '082061306100100')
 order by 1;

insert into beneficio_adulto_mayor(
       id_proceso,
       rol,
       contribucion_neta,
       contribucion_adicional,
       contribucion_sobretasa
       )
values(-1, '082101050000002', 0, 0, 0);

insert into beneficio_adulto_mayor(
       id_proceso,
       rol,
       contribucion_neta,
       contribucion_adicional,
       contribucion_sobretasa
       )
values(-1, '092160020700064', 0, 0, 0);

update eac_base
   set factor_avaluo_global = 1
 where id_proceso = -1
   and eac = '15';

-- 09/02/2023:

alter table predio add num_partes int;

