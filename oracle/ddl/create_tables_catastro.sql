drop table avl_catastro.historia_bien_comun;
drop table avl_catastro.historia_linea;
drop table avl_catastro.historia_exencion_predio;
drop table avl_catastro.historia_predio;
drop table avl_catastro.cuota_base;
drop table avl_catastro.cuota_semestral;
drop table avl_catastro.bien_comun;
drop table avl_catastro.exencion_predio;
drop table avl_catastro.linea;
drop table avl_catastro.predio;

-- catastro fisico

create table avl_catastro.predio (
    rol_cnp varchar2(15) not null,
    fecha_insert date default sysdate not null,
    fecha_update date,
    cod_comuna_actual varchar2(5) not null,
    manzana_actual varchar2(5) not null,
    predio_actual varchar2(5) not null,
    rol_cnp_padre varchar2(15),
    tipo varchar2(5) not null, -- tipo in ('BC','HI','PA','IN')) comment 'BC (bien comun), IN (rol individual, sin subdivision), PA (rol padre: rol con subdivision logica), HI (hijo, parte de una subdivision logica)',
    tipo_sne varchar2(5),
    tipo_camino varchar2(5),
    distancia_a_camino number(10,2),
    tiene_bien_comun number(1) default 0 check(tiene_bien_comun in (0,1)),
    cod_destino varchar2(5) not null,
    cod_ubicacion varchar2(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')),
    superficie number(12,2) not null,
    superficie_terreno number(12,2), -- suma de superficie de lineas de terreno, deberia coincidir con superficie
    superficie_construccion number(12,2), -- suma de superficie de lineas de construccion
    superficie_hijos number(12,2), -- suma de superficie de partes (en predios compuestos)
    volumen_construccion number(12,2), -- suma de volumen de lineas de construccion
    piso_maximo number(3),
    otro varchar2(4),
    tipo_abandono varchar2(5),
    anulacion_sobretasa varchar2(5),
    inicio_periodo_sobretasa number(5),
    fin_periodo_sobretasa number(5),
    fecha_inicio_vigencia date,
    fecha_fin_vigencia date,
    fecha_inicio_estado date,
    constraint pred_pk primary key (rol_cnp),
    constraint pred_pred_fk foreign key (rol_cnp_padre) references avl_catastro.predio(rol_cnp)
);

alter table avl_catastro.predio add cod_comuna_cnp as (substr(rol_cnp, 1, 5));
alter table avl_catastro.predio add manzana_cnp as (substr(rol_cnp, 6, 5));
alter table avl_catastro.predio add predio_cnp as (substr(rol_cnp, 11, 5));
alter table avl_catastro.predio add rol_actual as (cod_comuna_actual || manzana_actual || predio_actual);
alter table avl_catastro.predio add superficie_agregada as (coalesce(superficie_hijos, superficie_terreno, superficie));
alter table avl_catastro.predio add es_predio_individual as (case when tipo = 'IN' then 1 else 0 end);
alter table avl_catastro.predio add es_predio_padre as (case when tipo = 'PA' then 1 else 0 end);
alter table avl_catastro.predio add es_predio_hijo as (case when tipo = 'HI' then 1 else 0 end);
alter table avl_catastro.predio add es_bien_comun as (case when tipo = 'BC' then 1 else 0 end);
alter table avl_catastro.predio add es_sne as (case when tipo_sne in ('PA', 'PL', 'SNE') then 1 else 0 end);
alter table avl_catastro.predio add tipo_sne_carta as (
        case coalesce(tipo_sne, '_')
             when 'SNE' then 1
             when 'PA'  then 2
             when 'PL'  then 3
             else            0
        end);

create index avl_catastro.idx_pred_cmna on avl_catastro.predio(cod_comuna_actual);
create index avl_catastro.idx_pred_mnza on avl_catastro.predio(cod_comuna_actual, manzana_actual);
create index avl_catastro.idx_pred_pdre on avl_catastro.predio(rol_cnp_padre);
create index avl_catastro.idx_pred_ract on avl_catastro.predio(rol_actual);
create index avl_catastro.idx_pred_cmnc on avl_catastro.predio(cod_comuna_cnp);
create index avl_catastro.idx_pred_mnzc on avl_catastro.predio(cod_comuna_cnp, manzana_cnp);
create index avl_catastro.idx_pred_tipc on avl_catastro.predio(tipo, cod_comuna_cnp);
-- tal vez se pueda eliminar idx_prd_cmncnp, no me queda claro que se este usando

-- necesario para queries que van a eac_base, para obtener el IPC (por ej, calcula_cuota_base)
create index avl_catastro.idx_pred_eacb on avl_catastro.predio(eac_base);

grant references, select on avl_catastro.predio to avl_calculo;
grant select on avl_catastro.predio to avl_param;
grant references, select on avl_catastro.predio to avl_proceso;

create table avl_catastro.linea (
    rol_cnp varchar2(15) not null,
    tipo_linea varchar2(1) not null,
    linea number(4) not null,
    superficie number(11,2),
    cantidad_pisos number(3),
    cod_destino varchar2(2),
    -- datos linea construccion    
    ano_construccion number(4),
    clase_construccion varchar2(2),
    calidad_construccion number(2),
    cod_condicion_especial varchar2(5),
    -- datos linea suelo
    sector varchar2(3),
    clase_suelo varchar2(2),
    -- datos linea terreno
    area_homogenea varchar2(6),
    frente number(8,2),
    fondo_ext number(9),
    cod_coef_caso_excepcional varchar2(5),
    -- otros
    cod_exencion varchar2(5),
    -- coeficientes construccion
    coef_comuna number(5,2),
    coef_condicion number(5,2),
    coef_corrector_comercial number(6,2),
    coef_depreciacion number(6,3),
    coef_guia_comercial number(6,2),
    coef_otros number(6,2),
    -- coeficientes suelo
    coef_rebaja_camino number(5,2),
    -- coeficientes terreno
    coef_altura number(5,2),
    coef_area_homogenea number(5,2),
    coef_corrector_terreno number(5,2),
    coef_caso_excepcional number(5,2),
    coef_frente_fondo number(5,2),
    coef_guia_terreno number(5,2),
    coef_superficie number(5,2),
    -- calculo
    fecha_inicio_vigencia date,
    fecha_fin_vigencia date,
    fecha_inicio_estado date,
    fecha_insert date default sysdate not null,
    fecha_update date,
    constraint line_pk primary key (rol_cnp, tipo_linea, linea),
    constraint line_pred_fk foreign key (rol_cnp) references avl_catastro.predio(rol_cnp)
);

alter table avl_catastro.linea add cod_comuna_cnp as (substr(rol_cnp, 1, 5));
alter table avl_catastro.linea add manzana_cnp as (substr(rol_cnp, 6, 5));
alter table avl_catastro.linea add predio_cnp as (substr(rol_cnp, 11, 5));
alter table avl_catastro.linea add tipo_construccion as (case when tipo_linea = 'C' then 1 else 0 end);
alter table avl_catastro.linea add tipo_terreno as (case when tipo_linea = 'T' then 1 else 0 end);
alter table avl_catastro.linea add fondo_calc as 
                (case when frente is null then null
                      when tipo_linea = 'T' and frente > 0 then greatest(superficie / frente, 1) 
                      else 0 
                 end);
alter table avl_catastro.linea add fondo as 
                (coalesce(fondo_ext, 
                          case when frente is null then null
                               when tipo_linea = 'T' and frente > 0 then greatest(superficie / frente, 1) 
                               else 0 
                          end));
alter table avl_catastro.linea add cuoc_frente_fondo as 
                (case when tipo_linea = 'T' and coalesce(fondo_ext, frente) > 0 
                           then frente / coalesce(fondo_ext, greatest(superficie / frente, 1))
                      else 0 
                 end);

create index avl_catastro.idx_line_cmna on avl_catastro.linea(substr(rol_cnp, 1, 5));

grant references, select on avl_catastro.linea to avl_calculo;
grant references, select on avl_catastro.linea to avl_proceso;

create table avl_catastro.bien_comun (
    rol_cnp_predio varchar2(15) not null,
    rol_cnp_bien_comun varchar2(15) not null,
    fecha_insert date default sysdate not null,
    fecha_update date,
    coef_prorrateo number(8,6) not null,
    fecha_inicio_vigencia date,
    fecha_fin_vigencia date,
    fecha_inicio_estado date,
    constraint bcmn_pk primary key (rol_cnp_predio, rol_cnp_bien_comun)
    -- constraint bcmn_pred_pr_fk foreign key (rol_cnp_predio) references avl_catastro.predio(rol_cnp),
    -- constraint bcmn_pred_bc_fk foreign key (rol_cnp_bien_comun) references avl_catastro.predio(rol_cnp)
);

create index avl_catastro.idx_bcmn_pred on avl_catastro.bien_comun(rol_cnp_predio);

grant select on avl_catastro.bien_comun to avl_param;
grant references, select on avl_catastro.bien_comun to avl_proceso;

-- catastro valorizado

create table avl_catastro.exencion_predio (
    rol_cnp varchar2(15) not null, 
    cod_exencion varchar2(5) not null,
    ano_inicio number(4) not null, -- inclusive
    ano_fin number(4),             -- exclusive
    fecha_insert date default sysdate not null,
    fecha_update date,
    constraint prex_pk primary key (rol_cnp, cod_exencion, ano_exencion),
    constraint prex_pred_fk foreign key (rol_cnp) references avl_catastro.predio(rol_cnp)
);

create index avl_catastro.idx_prex_pred on avl_catastro.exencion_predio(rol_cnp);

grant select on avl_catastro.exencion_predio to avl_proceso;

create table avl_catastro.predio_eac (
    rol_cnp varchar2(15) not null, 
    eac number(4) not null,
    eac_base number(4),
    fecha_inicio date not null, -- inclusive
    fecha_insert date default sysdate not null,
    fecha_update date,
    constraint peac_pk primary key (rol_cnp, eac),
    constraint peac_pred_fk foreign key (rol_cnp) references avl_catastro.predio(rol_cnp)
);

grant select on avl_catastro.predio_eac to avl_proceso;

create table avl_catastro.avaluo_predio (
    rol_cnp varchar2(15) not null,
    fecha_inicio_vigencia date not null,
    fecha_fin_vigencia date,
    eac number(4) not null,
    eac_base number(4),
    id_calculo number,
    cod_comuna_actual varchar2(5) not null,
    manzana_actual varchar2(5) not null,
    predio_actual varchar2(5) not null,
    rol_cnp_padre varchar2(15),
    tipo varchar2(5) not null, -- tipo in ('BC','HI','PA','IN')) comment 'BC (bien comun), IN (rol individual, sin subdivision), PA (rol padre: rol con subdivision logica), HI (hijo, parte de una subdivision logica)',
    tipo_sne varchar2(5),
    tipo_camino varchar2(5),
    distancia_a_camino number(10,2),
    tiene_bien_comun number(1) default 0 check(tiene_bien_comun in (0,1)),
    cod_destino varchar2(5) not null,
    cod_ubicacion varchar2(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')),
    superficie number(12,2) not null,
    superficie_terreno number(12,2), -- suma de superficie de lineas de terreno, deberia coincidir con superficie
    superficie_construccion number(12,2), -- suma de superficie de lineas de construccion
    superficie_hijos number(12,2), -- suma de superficie de partes (en predios compuestos)
    volumen_construccion number(12,2), -- suma de volumen de lineas de construccion
    piso_maximo number(3),
    otro varchar2(4),
    tipo_abandono varchar2(5),
    anulacion_sobretasa varchar2(5),
    inicio_periodo_sobretasa number(5),
    avaluo_terreno number(20),
    avaluo_construccion number(20),
    avaluo_global number(20),
    avaluo_agroindustrial number(20),
    avaluo_casa_patronal number(20),
    avaluo_obras_complementarias number(20),
    avaluo_total number(20),
    avaluo_exento number(20),
    moneda_avaluo_exento number(5),
    fin_periodo_sobretasa number(5),
    fecha_insert date default sysdate not null,
    constraint avpr_pk primary key (rol_cnp, fecha_inicio_vigencia),
    constraint avpr_pred_fk foreign key (rol_cnp) 
        references avl_catastro.predio(rol_cnp),
    constraint avto_calc_fk foreign key (id_calculo) 
        references avl_calculo.calculo(id) on delete cascade
);

alter table avl_catastro.avaluo_predio add cod_comuna_cnp as (substr(rol_cnp, 1, 5));
alter table avl_catastro.avaluo_predio add manzana_cnp as (substr(rol_cnp, 6, 5));
alter table avl_catastro.avaluo_predio add predio_cnp as (substr(rol_cnp, 11, 5));
alter table avl_catastro.avaluo_predio add rol_actual as (cod_comuna_actual || manzana_actual || predio_actual);
alter table avl_catastro.avaluo_predio add superficie_agregada as (coalesce(superficie_hijos, superficie_terreno, superficie));
alter table avl_catastro.avaluo_predio add es_predio_individual as (case when tipo = 'IN' then 1 else 0 end);
alter table avl_catastro.avaluo_predio add es_predio_padre as (case when tipo = 'PA' then 1 else 0 end);
alter table avl_catastro.avaluo_predio add es_predio_hijo as (case when tipo = 'HI' then 1 else 0 end);
alter table avl_catastro.avaluo_predio add es_bien_comun as (case when tipo = 'BC' then 1 else 0 end);
alter table avl_catastro.avaluo_predio add es_sne as (case when tipo_sne in ('PA', 'PL', 'SNE') then 1 else 0 end);
alter table avl_catastro.avaluo_predio add tipo_sne_carta as (
        case coalesce(tipo_sne, '_')
             when 'SNE' then 1
             when 'PA'  then 2
             when 'PL'  then 3
             else            0
        end);

grant select on avl_catastro.avaluo_predio to avl_proceso;

create table avl_catastro.avaluo_linea (
    rol_cnp varchar2(15) not null,
    tipo_linea varchar2(1) not null,
    linea number(4) not null,
    fecha_inicio_vigencia date not null,
    superficie number(11,2),
    cantidad_pisos number(3),
    cod_destino varchar2(2),
    -- datos linea construccion    
    ano_construccion number(4),
    clase_construccion varchar2(2),
    calidad_construccion number(2),
    cod_condicion_especial varchar2(5),
    -- datos linea suelo
    sector varchar2(3),
    clase_suelo varchar2(2),
    -- datos linea terreno
    area_homogenea varchar2(6),
    frente number(8,2),
    fondo_ext number(9),
    cod_coef_caso_excepcional varchar2(5),
    -- otros
    cod_exencion varchar2(5),
    -- coeficientes construccion
    coef_comuna number(5,2),
    coef_condicion number(5,2),
    coef_corrector_comercial number(6,2),
    coef_depreciacion number(6,3),
    coef_guia_comercial number(6,2),
    coef_otros number(6,2),
    -- coeficientes suelo
    coef_rebaja_camino number(5,2),
    -- coeficientes terreno
    coef_altura number(5,2),
    coef_area_homogenea number(5,2),
    coef_corrector_terreno number(5,2),
    coef_caso_excepcional number(5,2),
    coef_frente_fondo number(5,2),
    coef_guia_terreno number(5,2),
    coef_superficie number(5,2),
    -- calculo
    avaluo number(20),
    constraint avln_pk primary key (rol_cnp, tipo_linea, linea, fecha_inicio_vigencia),
    constraint avln_pred_fk foreign key (rol_cnp) references avl_catastro.predio(rol_cnp)
);

alter table avl_catastro.avaluo_linea add cod_comuna_cnp as (substr(rol_cnp, 1, 5));
alter table avl_catastro.avaluo_linea add manzana_cnp as (substr(rol_cnp, 6, 5));
alter table avl_catastro.avaluo_linea add predio_cnp as (substr(rol_cnp, 11, 5));
alter table avl_catastro.avaluo_linea add tipo_construccion as (case when tipo_linea = 'C' then 1 else 0 end);
alter table avl_catastro.avaluo_linea add tipo_terreno as (case when tipo_linea = 'T' then 1 else 0 end);
alter table avl_catastro.avaluo_linea add fondo_calc as 
                (case when frente is null then null
                      when tipo_linea = 'T' and frente > 0 then greatest(superficie / frente, 1) 
                      else 0 
                 end);
alter table avl_catastro.avaluo_linea add fondo as 
                (coalesce(fondo_ext, 
                          case when frente is null then null
                               when tipo_linea = 'T' and frente > 0 then greatest(superficie / frente, 1) 
                               else 0 
                          end));
alter table avl_catastro.avaluo_linea add cuoc_frente_fondo as 
                (case when tipo_linea = 'T' and coalesce(fondo_ext, frente) > 0 
                           then frente / coalesce(fondo_ext, greatest(superficie / frente, 1))
                      else 0 
                 end);

grant select on avl_catastro.avaluo_linea to avl_proceso;

create table avl_catastro.cuota_base (
    rol_cnp varchar2(15) not null,
    fecha_insert date default sysdate not null,
    fecha_update date,
    cuota_comparacion number(20),
    cuota_base number(20),
    cuota_sin_alza_gradual number(20),
    fecha_inicio_vigencia date,
    fecha_fin_vigencia date,
    fecha_inicio_estado date,
    constraint cbas_pk primary key (rol_cnp, fecha_inicio_vigencia),
    constraint cbas_pred_fk foreign key (rol_cnp) references avl_catastro.predio(rol_cnp)
);

create table avl_catastro.cuota_semestral (
    rol_cnp varchar2(15) not null,
    numero_cuota number(2) not null,
    fecha_insert date default sysdate not null,
    fecha_update date,
    concepto_giro varchar2(1),
    monto_neto number(20),
    monto_adicional number(20),
    monto_sobretasa number(20),
    monto_total number(20),
    fecha_inicio_vigencia date,
    fecha_fin_vigencia date,
    fecha_inicio_estado date,
    constraint csem_pk primary key (rol_cnp, numero_cuota, fecha_inicio_vigencia),
    constraint csem_pred_fk foreign key (rol_cnp) references avl_catastro.predio(rol_cnp)
);

-- historia catastro fisico

create table avl_catastro.historia_predio (
    rol_cnp varchar2(15) not null,
    fecha_inicio_estado date not null,
    fecha_insert date default sysdate not null,
    fecha_fin_estado date,
    fecha_fin_estado_original date,
    fecha_update date,
    cod_comuna_cnp varchar2(5) not null,
    manzana_cnp varchar2(5) not null,
    predio_cnp varchar2(5) not null,
    rol_actual varchar2(15) not null,
    cod_comuna_actual varchar2(5) not null,
    manzana_actual varchar2(5) not null,
    predio_actual varchar2(5) not null,
    rol_cnp_padre varchar2(15),
    tipo varchar2(5) not null, -- tipo in ('BC','HI','PA','IN')) comment 'BC (bien comun), IN (rol individual, sin subdivision), PA (rol padre: rol con subdivision logica), HI (hijo, parte de una subdivision logica)',
    tipo_sne varchar2(5),
    tipo_sne_carta number(1),
    es_sne number(1),
    tipo_camino varchar2(5),
    distancia_a_camino number(10,2),
    tiene_bien_comun number(1) check(tiene_bien_comun in (0,1)),
    cod_destino varchar2(5) not null,
    cod_ubicacion varchar2(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')),
    id_calculo number,
    superficie number(12,2) not null,
    superficie_terreno number(12,2), -- suma de superficie de lineas de terreno, deberia coincidir con superficie
    superficie_construccion number(12,2), -- suma de superficie de lineas de construccion
    superficie_hijos number(12,2), -- suma de superficie de partes (en predios compuestos)
    superficie_agregada number(12,2),
    volumen_construccion number(12,2), -- suma de volumen de lineas de construccion
    semestre_vigencia_desde number(5),
    semestre_vigencia_hasta number(5),
    otro varchar2(4),
    tipo_abandono varchar2(5),
    anulacion_sobretasa varchar2(5),
    inicio_periodo_sobretasa number(5),
    fin_periodo_sobretasa number(5),
    fecha_inicio_vigencia date,
    fecha_fin_vigencia date,
    constraint prdh_pk primary key (rol_cnp, fecha_inicio_estado, fecha_insert),
    constraint prdh_pred_fk foreign key (rol_cnp) references avl_catastro.predio(rol_cnp)
);

create table avl_catastro.historia_linea (
    rol_cnp varchar2(15) not null,
    tipo_linea varchar2(1) not null,
    linea number(4) not null,
    fecha_insert date default sysdate not null,
    fecha_update date,
    tipo_construccion as (case when tipo_linea = 'C' then 1 else 0 end),
    tipo_terreno as (case when tipo_linea = 'T' then 1 else 0 end),
    cod_comuna_cnp varchar2(5),
    manzana_cnp varchar2(5),
    predio_cnp varchar2(5),
    superficie number(11,2),
    cantidad_pisos number(3),
    destino varchar2(2),
    -- datos linea construccion    
    ano_construccion number(4),
    clase_construccion varchar2(2),
    calidad_construccion number(2),
    -- datos linea suelo
    sector varchar2(3),
    clase_suelo varchar2(2),
    -- datos linea terreno
    area_homogenea varchar2(6),
    frente number(8,2),
    fondo_calc number(9),
    fondo_ext number(9),
    fondo as (coalesce(fondo_ext, fondo_calc)),
    cuoc_frente_fondo number(9,3),
    cod_coef_caso_excepcional varchar2(5),
    -- otros
    cod_exencion varchar2(5),
    -- coeficientes construccion
    coef_comuna number(5,2),
    coef_condicion number(5,2),
    coef_corrector_comercial number(6,2),
    coef_depreciacion number(6,3),
    coef_guia_comercial number(6,2),
    coef_otros number(6,2),
    -- coeficientes suelo
    coef_rebaja_camino number(5,2),
    -- coeficientes terreno
    coef_altura number(5,2),
    coef_area_homogenea number(5,2),
    coef_corrector_terreno number(5,2),
    coef_caso_excepcional number(5,2),
    coef_frente_fondo number(5,2),
    coef_guia_terreno number(5,2),
    coef_superficie number(5,2),
    -- calculo
    avaluo number(20),
    fecha_inicio_vigencia date,
    fecha_fin_vigencia date,
    fecha_inicio_estado date,
    fecha_fin_estado date,
    constraint linh_pk primary key (rol_cnp, tipo_linea, linea, fecha_insert),
    constraint linh_linea_fk foreign key (rol_cnp, tipo_linea, linea) references avl_catastro.linea(rol_cnp, tipo_linea, linea),
    constraint linh_pred_fk foreign key (rol_cnp) references avl_catastro.predio(rol_cnp)
);

create table avl_catastro.historia_bien_comun (
    rol_cnp_predio varchar2(15) not null,
    rol_cnp_bien_comun varchar2(15) not null,
    fecha_insert date default sysdate not null,
    fecha_update date,
    coef_prorrateo number(8,6) not null,
    fecha_inicio_vigencia date,
    fecha_fin_vigencia date,
    fecha_inicio_estado date,
    fecha_fin_estado date,
    constraint bcmh_pk primary key (rol_cnp_predio, rol_cnp_bien_comun, fecha_insert),
    constraint bcmh_bcmn_fk foreign key (rol_cnp_predio, rol_cnp_bien_comun) references avl_catastro.bien_comun(rol_cnp_predio, rol_cnp_bien_comun),
    constraint bcmh_pred_pr_fk foreign key (rol_cnp_predio) references avl_catastro.predio(rol_cnp),
    constraint bcmh_pred_bc_fk foreign key (rol_cnp_bien_comun) references avl_catastro.predio(rol_cnp)
);

-- historia catastro valorizado

create table avl_catastro.historia_exencion_predio (
    rol_cnp varchar2(15) not null, 
    cod_exencion varchar2(5),
    ano_exencion number(4),
    fecha_insert date default sysdate not null,
    fecha_update date,
    fecha_inicio_vigencia date,
    fecha_fin_vigencia date,
    fecha_inicio_estado date,
    fecha_fin_estado date,
    constraint pexh_pk primary key (rol_cnp, cod_exencion, ano_exencion, fecha_insert),
    constraint pexh_pred_fk foreign key (rol_cnp) references avl_catastro.predio(rol_cnp)
);
