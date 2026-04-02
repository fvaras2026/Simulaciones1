-- 28/01/2026:

insert into av30_proceso.param_compuesto(nombre, fecha_creacion, eac, activo)
values ('exencion', now(), '14', 1);

insert into av30_param_predio.exencion (
       id_param,
       tipo,
       codigo,
       nombre,
       factor,
       exencion_dfl2
)
select 584 id_param,
       'P' tipo,
       codigo,
       nombre,
       coalesce(factor_bak, factor),
       exencion_dfl2
  from av30_general.exencion;

insert into av30_param_predio.exencion (
       id_param,
       tipo,
       codigo,
       nombre,
       factor,
       exencion_dfl2
)
select 584 id_param,
       'L' tipo,
       codigo,
       nombre,
       factor,
       0 exencion_dfl2
  from av30_general.exencion_lineas;

insert into av30_param_predio.exencion (
       id_param,
       tipo,
       codigo,
       nombre,
       factor,
       exencion_dfl2
)
select 589 id_param,
       'P' tipo,
       codigo,
       nombre,
       factor,
       exencion_dfl2
  from av30_general.exencion;

insert into av30_param_predio.exencion (
       id_param,
       tipo,
       codigo,
       nombre,
       factor,
       exencion_dfl2
)
select 589 id_param,
       'L' tipo,
       codigo,
       nombre,
       factor,
       0 exencion_dfl2
  from av30_general.exencion_lineas;

-- 30/01/2026

select p.rol,
       case p.tipo
           when 'RI' then 'individual'
           when 'RP' then 'padre'
           when 'PA' then 'hijo'
           when 'BC' then 'bien comun'
           else p.tipo
       end as tipo,
       p.piso_maximo,
       pm.piso_maximo
  from av30_catastro.catastro c
  join av30_catastro.predio p
        on p.id_catastro = c.id
  left join av30_catastro_ext.piso_maximo pm 
        on pm.id_catastro = c.id 
       and pm.rol = p.rol
 where c.id = 26
   and coalesce(p.piso_maximo, 0) <> coalesce(pm.piso_maximo, 0)
 order by 1
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/dif_piso_maximo.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 14/02/2026

-- TODO: completar con otros coeficientes, integrar en proceso
insert into av30_simulacion.uso_coeficientes (
       id_proceso,
       frente_fondo,
       superficie
) values (
       27644,
       avaluo30.coeficiente_a_evaluar(27644, 'FREFO', '1'),
       coalesce(
           avaluo30.coeficiente_a_evaluar(27644, 'SUPER', 'tramos'),
           avaluo30.coeficiente_a_evaluar(27644, 'SUPER', 'funcion'))
);

-- 17/02/2026

select p.rol_actual,
       p.cod_ubicacion,
       p.cod_destino,
       p.propietario,
       p.direccion,
       p.superficie,
       p.superficie_construccion,
       p.avaluo_terreno,
       p.avaluo_construccion,
       round((p.avaluo - p.avaluo_terreno - p.avaluo_construccion) / pbc.avaluo * pbc.avaluo_terreno) as avaluo_bc_terreno,
       p.avaluo - p.avaluo_terreno - p.avaluo_construccion - round((p.avaluo - p.avaluo_terreno - p.avaluo_construccion) / pbc.avaluo * pbc.avaluo_terreno) as avaluo_bc_construccion,
       p.avaluo - p.avaluo_terreno - p.avaluo_construccion as avaluo_bc,
       p.avaluo,
       p.avaluo_exento_dw
  from av30_catastro.catastro c
  join av30_catastro.predio p 
        on p.id_catastro = c.id
  join avaluo30.predio pr
        on pr.rol = p.rol_actual
  left join av30_catastro.bien_comun bc
        on bc.id_catastro = c.id
       and bc.rol_predio = p.rol
  left join av30_catastro.predio pbc
        on pbc.id_catastro = c.id
       and pbc.rol = bc.rol_bien_comun
 where c.eac = '19'
   and c.activo = 1
 order by 1
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/predios_afectados.csv' 
fields terminated by ';' 
lines terminated by '\n';

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/MULTIPROPIETARIO/MULTIPROPIETARIO.csv'
into table s7b_catastro.multipropietario
character set latin1
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @comuna_a,
    @manzana_a,
    @predio_a,
    @comuna,
    @manzana,
    @predio,
    @rut,
    @dv,
    @derechos
)
set mprop_rut = trim(leading '0' from @rut),
    mprop_dv = nullif(@dv, ''),
    mprop_derechos = nullif(@derechos, '') / 100,
    mprop_comuna_cnp = lpad(@comuna, 5, '0'),
    mprop_manzana_cnp = lpad(@manzana, 5, '0'),
    mprop_predio_cnp = lpad(@predio, 5, '0');

-- 18/02/2026

create table avaluo30.propietario(
    rut varchar(15) not null,
    dv varchar(1) not null,
    apellido_paterno varchar(50),
    apellido_materno varchar(50),
    nombres varchar(100),
    razon_social varchar(100),
    primary key (rut)
);

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/NOMBRE_PROPIETARIOS.csv'
into table avaluo30.propietario
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\r\n'
ignore 1 rows 
(
    rut,
    dv,
    @apellido_paterno,
    @apellido_materno,
    @nombres,
    @razon_social
)
set apellido_paterno = nullif(trim(@apellido_paterno), ''),
    apellido_materno = nullif(trim(@apellido_materno), ''),
    nombres = nullif(trim(@nombres), ''),
    razon_social = nullif(trim(@razon_social), '');

select p.rol,
       m.mprop_rut,
       m.mprop_dv,
       coalesce(prop.apellido_paterno, ''),
       coalesce(prop.apellido_materno, ''),
       coalesce(prop.nombres, ''),
       coalesce(prop.razon_social, ''),
       m.mprop_derechos
  from av30_catastro.catastro c
  join av30_catastro.predio p 
        on p.id_catastro = c.id
  join avaluo30.predio pr
        on pr.rol = p.rol_actual
  join s7b_catastro.multipropietario m 
        on m.rol_cnp = p.rol
  left join av30_catastro.bien_comun bc
        on bc.id_catastro = c.id
       and bc.rol_predio = p.rol
  left join av30_catastro.predio pbc
        on pbc.id_catastro = c.id
       and pbc.rol = bc.rol_bien_comun
  left join avaluo30.propietario prop
        on prop.rut = m.mprop_rut
       and prop.dv = m.mprop_dv
 where c.eac = '19'
   and c.activo = 1
 order by 1, 2, 3
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/propietarios_predios_afectados_2.csv' 
fields terminated by ';' 
lines terminated by '\n';

-- 20/02/2026

insert into av30_catastro_ext.unidades_bc (
       id_catastro,
       rol,
       tipo,
       num_unidades
)
select p.id_catastro,
       p.rol,
       p.tipo,
       count(*)
  from av30_catastro.predio p
  join av30_catastro.bien_comun bc
        on bc.id_catastro = p.id_catastro
       and bc.rol_bien_comun = p.rol
  join av30_catastro.predio u 
        on u.id_catastro = p.id_catastro
       and u.rol = bc.rol_predio
       and u.tiene_bien_comun = 1
 where p.id_catastro = 26
   and p.tipo = 'BC'
 group by 1, 2, 3;

insert into av30_catastro_ext.unidades_bc (
       id_catastro,
       rol,
       tipo,
       num_unidades
)
select p.id_catastro,
       p.rol,
       p.tipo,
       sum(ubc.num_unidades)
  from av30_catastro.predio p
  join av30_catastro.bien_comun bc
        on bc.id_catastro = p.id_catastro
       and bc.rol_predio = p.rol
  join av30_catastro_ext.unidades_bc ubc 
        on ubc.id_catastro = p.id_catastro
       and ubc.rol = bc.rol_bien_comun 
 where p.id_catastro = 26
   and p.tiene_bien_comun = 1
 group by 1, 2, 3;

-- 22/02/2026

-- antes 17
update av30_proceso.eac
   set eac = '15.24'
 where eac_negocio = '15'
   and ano = 2024
   and eac <> eac_negocio;

-- antes 18
update av30_proceso.eac
   set eac = '15.25'
 where eac_negocio = '15'
   and ano = 2025
   and eac <> eac_negocio;

-- antes 19
update av30_proceso.eac
   set eac = '17'
 where eac_negocio = '17'
   and eac <> eac_negocio;

update av30_catastro.catastro set eac = '15.24' where eac = '17';
update av30_catastro.catastro set eac = '15.25' where eac = '18';
update av30_catastro.catastro set eac = '17' where eac = '19';
update av30_catastro.predio set eac_base = '11' where eac_base = '-';
update av30_catastro.predio set eac_base = '15.24' where eac_base = '17';
update av30_catastro.predio set eac_base = '15.25' where eac_base = '18';
update av30_catastro.predio set eac_base = '17' where eac_base = '19';
update av30_proceso.tasas_eac set eac = '15.24' where eac = '17';
update av30_proceso.tasas_eac set eac = '15.25' where eac = '18';
update av30_proceso.param_proceso set eac = '15.24' where eac = '17';
update av30_proceso.param_proceso set eac = '15.25' where eac = '18';
update av30_proceso.param_proceso set eac = '17' where eac = '19';
drop trigger if exists av30_proceso.before_param_compuesto_update;
update av30_proceso.param_compuesto set eac = '15.24' where eac = '17';
update av30_proceso.param_compuesto set eac = '15.25' where eac = '18';
update av30_proceso.param_compuesto set eac = '17' where eac = '19';
drop trigger if exists av30_proceso.before_proceso_update;
update av30_proceso.proceso set eac = '15.24' where eac = '17';
update av30_proceso.proceso set eac = '15.25' where eac = '18';
update av30_proceso.proceso set eac = '17' where eac = '19';
drop trigger if exists av30_proceso.before_factor_avaluo_global_update;
update av30_proceso.factor_avaluo_global set eac_base = '15.24' where eac_base = '17';
update av30_proceso.factor_avaluo_global set eac_base = '15.25' where eac_base = '18';
update av30_proceso.factor_avaluo_global set eac_base = '17' where eac_base = '19';
update av30_simulacion.tasas set eac = '17' where eac = '19';

-- 24/02/2026

ALTER TABLE `av30_proceso`.`tipo_serie` 
RENAME TO  `av30_proceso`.`serie` ;

ALTER TABLE `av30_proceso`.`proceso` 
DROP COLUMN `id_param_area_homogenea`,
DROP COLUMN `z_ipc_eac_base`,
DROP COLUMN `z_monto_tasa_baja_ext`,
DROP COLUMN `z_monto_tasa_baja_base`,
DROP COLUMN `z_monto_exencion_ext`,
DROP COLUMN `z_monto_exencion_base`,
DROP COLUMN `z_avaluo_simulado`,
DROP COLUMN `z_avaluo_vigente`,
DROP COLUMN `z_moneda_terreno`,
DROP COLUMN `z_moneda_construccion`;

ALTER TABLE `av30_proceso`.`proceso` 
CHANGE COLUMN `rol` `rol` VARCHAR(15) NULL DEFAULT NULL AFTER `id_param_proceso`,
CHANGE COLUMN `cod_comuna` `cod_comuna` VARCHAR(5) NULL DEFAULT NULL AFTER `rol`,
CHANGE COLUMN `id_conjunto_predios` `id_conjunto_predios` MEDIUMINT NULL DEFAULT NULL AFTER `cod_comuna`;

ALTER TABLE `av30_proceso`.`proceso` 
CHANGE COLUMN `id_catastro` `id_catastro` MEDIUMINT NOT NULL AFTER `simulacion`,
CHANGE COLUMN `id_avaluo` `id_avaluo` MEDIUMINT NOT NULL AFTER `id_catastro`,
CHANGE COLUMN `tasa_baja` `tasa_baja` DECIMAL(5,3) NULL DEFAULT NULL AFTER `id_conjunto_predios`;

ALTER TABLE `av30_proceso`.`proceso` 
CHANGE COLUMN `id_catastro` `id_catastro` MEDIUMINT NOT NULL AFTER `simulacion`,
CHANGE COLUMN `id_avaluo` `id_avaluo` MEDIUMINT NOT NULL AFTER `id_catastro`,
CHANGE COLUMN `tipo` `tipo` VARCHAR(50) NOT NULL AFTER `id_conjunto_predios`,
CHANGE COLUMN `es_final` `es_final` DECIMAL(1,0) NOT NULL AFTER `tipo`,
CHANGE COLUMN `descripcion` `descripcion` VARCHAR(100) NOT NULL AFTER `es_final`,
CHANGE COLUMN `fecha_proceso` `fecha_proceso` DATETIME NOT NULL AFTER `fecha_insert`,
CHANGE COLUMN `finalizado` `finalizado` DECIMAL(1,0) NULL DEFAULT NULL AFTER `fecha_proceso`,
CHANGE COLUMN `eliminado` `eliminado` DECIMAL(1,0) NULL DEFAULT NULL AFTER `finalizado`,
CHANGE COLUMN `tasa_baja` `tasa_baja` DECIMAL(5,3) NULL DEFAULT NULL AFTER `eliminado`;

ALTER TABLE `av30_proceso`.`eac` 
CHANGE COLUMN `eac_base` `eac_base` VARCHAR(10) NULL DEFAULT NULL AFTER `eac_negocio`,
CHANGE COLUMN `procesa_solo_sne` `procesa_solo_sne` DECIMAL(1,0) NOT NULL DEFAULT '0' AFTER `max_incremento_cuota_n`;

-- 28/02/2026

ALTER TABLE `av30_proceso`.`proceso` 
CHANGE COLUMN `tasa` `tasa2` DECIMAL(5,3) NULL DEFAULT NULL ,
CHANGE COLUMN `tasa_baja` `tasa1` DECIMAL(5,3) NULL DEFAULT NULL ;

ALTER TABLE `av30_proceso`.`proceso` 
CHANGE COLUMN `tasa1` `tasa1` DECIMAL(5,3) NULL DEFAULT NULL AFTER `descripcion`;

ALTER TABLE `av30_proceso`.`param_proceso` 
DROP COLUMN `moneda_cuota_base_minima`,
DROP COLUMN `moneda_cuota_vigente_minima`,
DROP COLUMN `moneda_exencion_plenos_derechos`,
DROP COLUMN `moneda_monto_cambio_tasa`,
DROP COLUMN `moneda_monto_exencion`,
DROP COLUMN `moneda_beneficio_casa_patronal`;

-- 05/03/2026

insert into av30_general.cambio_moneda(moneda1, moneda2, factor_actualizacion) values(20222, 20261, 1.183498);
insert into av30_general.cambio_moneda(moneda1, moneda2, factor_actualizacion) values(20231, 20261, 1.123931);
insert into av30_general.cambio_moneda(moneda1, moneda2, factor_actualizacion) values(20232, 20261, 1.100813);
insert into av30_general.cambio_moneda(moneda1, moneda2, factor_actualizacion) values(20241, 20261, 1.08135);
insert into av30_general.cambio_moneda(moneda1, moneda2, factor_actualizacion) values(20242, 20261, 1.056005);
insert into av30_general.cambio_moneda(moneda1, moneda2, factor_actualizacion) values(20251, 20261, 1.034285);

insert into av30_proceso.valor_construccion_eac(eac, cod_clase, calidad, valor)
select '14',
       cod_clase,
       calidad,
       valor
  from av30_param_construccion.valor_construccion
 where id_param = 398;

delete from av30_proceso.tasas_eac
 where eac in ('06', '10', '13', '16')
   and cod_destino = 'H';

-- 10/03/2026

alter table av30_param_construccion.factor_construccion_altura change column factor factor decimal(6,3) not null; 

-- 16/03/2026

alter table av30_simulacion.linea
   add cuoc_frente_fondo decimal(8,3);

-- 27/03/2026

ALTER TABLE `av30_proceso`.`param_proceso` 
DROP COLUMN `usa_valores_indicados`;

-- 30/03/2026

ALTER TABLE av30_simulacion.linea_construccion CHANGE factor_comuna factor_grupo_comunal decimal(5,2) NULL;

-- 01/04/2026

ALTER TABLE av30_proceso.coeficiente MODIFY COLUMN vers varchar(30) NOT NULL;

insert into av30_proceso.coeficiente(
       coeficiente,
       serie,
       detalle,
       tipo,
       vers,
       nombre_coeficiente,
       ano_inicio
) values (
       'SUPER',
       'N',
       '*',
       'T',
       'funcion_progresiva',
       'superficie',
       2028
);

insert into av30_proceso.coeficiente(
       coeficiente,
       serie,
       detalle,
       tipo,
       vers,
       nombre_coeficiente,
       ano_inicio
) values (
       'SUPER',
       'N',
       '*',
       'T',
       'tramos_generica',
       'superficie',
       2028
);

insert into av30_proceso.param_compuesto(
       nombre,
       fecha_creacion,
       eac,
       activo,
       descripcion
) values (
       'factor_superficie_generico',
       now(),
       '17',
       1,
       'factor superficie por tramos, generico'       
);

insert into av30_param_terreno.factor_superficie_generico (id_param, desde, hasta, factor) values(602,  0,  1, 1.0);
insert into av30_param_terreno.factor_superficie_generico (id_param, desde, hasta, factor) values(602,  1, 10, 0.8);
insert into av30_param_terreno.factor_superficie_generico (id_param, desde, hasta, factor) values(602, 10, 20, 0.7);
insert into av30_param_terreno.factor_superficie_generico (id_param, desde, hasta, factor) values(602, 20, 30, 0.6);
insert into av30_param_terreno.factor_superficie_generico (id_param, desde, hasta, factor) values(602, 30, 40, 0.5);
insert into av30_param_terreno.factor_superficie_generico (id_param, desde, hasta, factor) values(602, 40, 50, 0.4);

ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN altura varchar(30);
ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN corrector_terreno varchar(30);
ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN caso_excepcional varchar(30);
ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN frente_fondo varchar(30);
ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN guia_terreno varchar(30);
ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN superficie varchar(30);
ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN distancia_camino varchar(30);
ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN condicion_especial_construccion varchar(30);
ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN construccion_altura varchar(30);
ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN corrector_comercial varchar(30);
ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN depreciacion varchar(30);
ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN grupo_comunal varchar(30);
ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN guia_comercial varchar(30);
ALTER TABLE av30_simulacion.uso_coeficientes MODIFY COLUMN otros varchar(30);

-- 02/04/2026

select p.rol_actual,
       case p.tipo
            when 'RI' then 'individual'
            when 'RP' then 'padre'
            when 'PA' then 'hijo'
            when 'BC' then 'bien comun'
       end tipo,
       p.superficie,
       p.cod_destino,
       round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo) as avaluo,
       round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_terreno) as avaluo_terreno,
       round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_construccion) as avaluo_construccion,
       round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_global) as avaluo_global
  from avaluo30.predio pr
  join av30_catastro.predio p
        on p.id_catastro = 26
       and p.rol_actual = pr.rol
  join av30_proceso.eac eac 
        on eac.eac = p.eac_base
  left join av30_general.cambio_moneda ipc
        on ipc.moneda1 = eac.moneda 
       and ipc.moneda2 = 20261
 order by 1
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/predios_20260402.csv' 
fields terminated by ';' 
 lines terminated by '\n'

alter table av30_catastro.predio 
   add _rol_superficie_maxima varchar(15),
   add _num_linea_superficie_maxima int,
   add _superficie_maxima decimal(11,2),
   add _piso_maximo_calculado decimal(3,0);
