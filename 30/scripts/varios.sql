select 'peac_eacs_codigo',
       'pnb_comuna_cnp',
       'pnb_manzana_cnp',
       'pnb_predio_cnp',
       'peac_tian_codigo',
       'peac_causal_anu_stasa',
       'peac_cas_anu_ano',
       'peac_cas_anu_sem',
       'peac_causal_apli_stasa',
       'peac_cas_ini_ano',
       'peac_cas_ini_sem',
       'peac_cas_ter_ano',
       'peac_cas_ter_sem',
       'peac_marca_munic_1',
       'peac_marca_munic_2',
       'peac_marca_munic_3',
       'peac_marca_munic_4'
 union all
select distinct * from (
select peac_eacs_codigo,
       pnb_comuna_cnp,
       pnb_manzana_cnp,
       pnb_predio_cnp,
       peac_tian_codigo,
       peac_causal_anu_stasa,
       peac_cas_anu_ano,
       peac_cas_anu_sem,
       peac_causal_apli_stasa,
       peac_cas_ini_ano,
       peac_cas_ini_sem,
       peac_cas_ter_ano,
       peac_cas_ter_sem,
       peac_marca_munic_1,
       peac_marca_munic_2,
       peac_marca_munic_3,
       peac_marca_munic_4
  from av30_stage.predio p 
 where trim(peac_causal_anu_stasa) <> ''
   and peac_cas_anu_ano > 0
 union all 
select * from (
select peac_eacs_codigo,
       pnb_comuna_cnp,
       pnb_manzana_cnp,
       pnb_predio_cnp,
       peac_tian_codigo,
       peac_causal_anu_stasa,
       peac_cas_anu_ano,
       peac_cas_anu_sem,
       peac_causal_apli_stasa,
       peac_cas_ini_ano,
       peac_cas_ini_sem,
       peac_cas_ter_ano,
       peac_cas_ter_sem,
       peac_marca_munic_1,
       peac_marca_munic_2,
       peac_marca_munic_3,
       peac_marca_munic_4
  from av30_stage.predio p 
 where trim(peac_causal_apli_stasa) <> trim(peac_tian_codigo)
 limit 10) t
 union all 
select * from (
select peac_eacs_codigo,
       pnb_comuna_cnp,
       pnb_manzana_cnp,
       pnb_predio_cnp,
       peac_tian_codigo,
       peac_causal_anu_stasa,
       peac_cas_anu_ano,
       peac_cas_anu_sem,
       peac_causal_apli_stasa,
       peac_cas_ini_ano,
       peac_cas_ini_sem,
       peac_cas_ter_ano,
       peac_cas_ter_sem,
       peac_marca_munic_1,
       peac_marca_munic_2,
       peac_marca_munic_3,
       peac_marca_munic_4
  from av30_stage.predio p 
 where p.peac_marca_munic_1 is not null
 limit 5) t2
 union all 
select * from (
select peac_eacs_codigo,
       pnb_comuna_cnp,
       pnb_manzana_cnp,
       pnb_predio_cnp,
       peac_tian_codigo,
       peac_causal_anu_stasa,
       peac_cas_anu_ano,
       peac_cas_anu_sem,
       peac_causal_apli_stasa,
       peac_cas_ini_ano,
       peac_cas_ini_sem,
       peac_cas_ter_ano,
       peac_cas_ter_sem,
       peac_marca_munic_1,
       peac_marca_munic_2,
       peac_marca_munic_3,
       peac_marca_munic_4
  from av30_stage.predio p 
 where p.peac_marca_munic_3 is not null
 limit 5) t3
 union all 
select * from (
select peac_eacs_codigo,
       pnb_comuna_cnp,
       pnb_manzana_cnp,
       pnb_predio_cnp,
       peac_tian_codigo,
       peac_causal_anu_stasa,
       peac_cas_anu_ano,
       peac_cas_anu_sem,
       peac_causal_apli_stasa,
       peac_cas_ini_ano,
       peac_cas_ini_sem,
       peac_cas_ter_ano,
       peac_cas_ter_sem,
       peac_marca_munic_1,
       peac_marca_munic_2,
       peac_marca_munic_3,
       peac_marca_munic_4
  from av30_stage.predio p 
 where p.peac_marca_munic_4 is not null
 limit 5) t4
 order by 1, 2, 3, 4
 ) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/bbrr_predio_eac.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 07/11/2024:

-- carga SNE:

update av30_proceso.param_compuesto
   set activo = 0
 where eac = '18'
   and nombre = 'sne'
   and activo = 1;

insert into av30_proceso.param_compuesto(nombre, fecha_creacion, eac, activo, descripcion)
values ('sne', current_date(), '18', 1, 'sne para EAC 18, simulacion 10');

load data infile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/param/sne.csv'
into table av30_stage.sne
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @tipo,
    @periodo,
    @comuna,
    @manzana,
    @predio,
    @estado,
    @observacion
)
set rol = concat(lpad(@comuna,  5, '0'),
                 lpad(@manzana, 5, '0'),
                 lpad(@predio,  5, '0'));

insert into av30_param_predio.sne(id_param, rol)
select distinct 218, coalesce(rcc.rol_cnp, s.rol)
  from av30_stage.sne s
  left join av30_general.rol_cambio_comuna rcc on rcc.rol_actual = s.rol;

-- 13/11/2024:

-- carga de catastro (asumo por ahora que moneda de giro es 2024/2, por revisar)
call cat_insert('15.24', date'2024-11-13', 20242, 20242, 'catastro SNE 13-nov-2024');

insert into av30_proceso.param_compuesto(nombre, fecha_creacion, eac, activo, descripcion)
values ('sne', current_date(), '18', 0, 'sne para EAC 18, simulacion 11');

insert into av30_param_predio.sne(id_param, rol)
select distinct 222, coalesce(rcc.rol_cnp, s.rol)
  from av30_stage.sne s
  left join av30_general.rol_cambio_comuna rcc on rcc.rol_actual = s.rol;

-- 10/12/2024:

update av30_proceso.tasa
   set tasa = 1.23
 where eac = '17'
   and tasa = 1.137;

update av30_proceso.tasas
   set tasa1 = 1.23
 where eac = '17'
   and tasa1 = 1.137;

update av30_proceso.tasas
   set tasa2 = 1.23
 where eac = '17'
   and tasa2 = 1.137;

update av30_catastro.cuota_sag cs
  join av30_catastro.predio p on p.id_catastro = 21 and p.rol = cs.rol and p.eac_base = '15'
   set cs.cuota_sin_alza_gradual = (cs.avaluo - coalesce(cs.avaluo_exento, 0)) * 1.23 / 200
 where cs.id_catastro_cuota_sag = 14;

-- 12/12/2024:
update av30_catastro.predio p 
   set tipo = 'BC',
       tiene_bien_comun = 0
 where id_catastro = 21
   and rol = '052010046390001';

-- 16/12/2024:
load data infile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/revision_20241216.csv'
into table avaluo30.revision
character set latin1
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    comuna,
    manzana,
    predio,
    @eac,
    @cod_destino,
    @inicio_vigencia,
    @fin_vigencia,
    @ubicacion,
    @avaluo_total,
    @avaluo_exento,
    @tipo_exencion,
    @avaluo_terreno,
    @avaluo_construccion,
    @exencion_1,
    @exencion_2,
    @fin_exencion_1,
    @fin_exencion_2,
    @grupo_comunal,
    @ind_otro,
    @es_bien_comun,
    @tiene_bien_comun,
    @es_padre,
    @eac_padre,
    @comuna_cnp_padre,
    @manzana_cnp_padre,
    @predio_cnp_padre,
    @num_hijos,
    @unidades_bien_comun_1,
    @unidades_bien_comun_2,
    @tipo_anulacion_sobretasa,
    @avaluo_global,
    @avaluo_global_anterior,
    @area_homogenea,
    @ind_abandono,
    @periodo_inicio_sobretasa,
    @periodo_fin_sobretasa,
    @porcentaje_exencion_1,
    @porcentaje_exencion_2,
    @piso_maximo,
    @marca_declaracion_municipal,
    @CNP,
    @ROLACT,
    @Avtot,
    @Avex,
    @Exvigente2025,
    @exencion_1,
    @exencion_2,
    @ubicacion,
    @vigencia,
    @tiene_bien_comun,
    @es_padre,
    @CNP,
    @CNPBC1,
    @CNPBC2,
    @EACORIGEN,
    @EACBC1,
    @EACBC2,
    @AVUNIDAD,
    @AVBC1,
    @coefprorrateo1,
    @AVBC2,
    @coefprorrateo2,
    @cnpeac,
    @coefprorrat,
    @PRORARTEO,
    @cuadratura2,
    descripcion,
    @COMACT,
    @COMUNA);

update avaluo30.revision r
  join av30_proceso.proceso s
        on s.eac = '18'
       and s.simulacion = 17
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.rol = r.rol
       and p.tiene_bien_comun is null
   set r.situacion = 'predio.tiene_bien_comun is null'
 where r.descripcion = 'FALTA BC'
   and r.situacion is null;

update avaluo30.revision r
  join av30_proceso.proceso s
        on s.eac = '18'
       and s.simulacion = 17
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.rol = r.rol
  left join av30_catastro.bien_comun c
        on c.id_catastro = s.id_catastro
       and c.rol_predio = p.rol 
   set r.situacion = 'sin asociacion a bienes comunes'
 where r.descripcion = 'FALTA BC'
   and r.situacion is null
   and c.id_catastro is null;

update avaluo30.revision r
  join av30_proceso.proceso s
        on s.eac = '18'
       and s.simulacion = 17
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.rol = r.rol
  join av30_catastro.bien_comun c
        on c.id_catastro = s.id_catastro
       and c.rol_predio = p.rol 
  left join av30_catastro.predio bc
        on bc.id_catastro = s.id_catastro 
       and bc.rol = c.rol_bien_comun 
   set r.situacion = 'bc asociado no esta en conjunto extraido',
       r.rol_bc = c.rol_bien_comun
 where r.descripcion = 'FALTA BC'
   and r.situacion is null
   and bc.rol is null;

select 'comuna',
       'manzana',
       'predio',
       'rol_bc',
       'motivo'
 union all
select *
  from (
select comuna,
       manzana,
       predio,
       coalesce(rol_bc, ''),
       situacion
  from avaluo30.revision r
 where r.descripcion = 'FALTA BC'
 order by situacion, rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/errores_bc.csv' 
fields terminated by ';' 
 lines terminated by '\n';

create table avaluo30.predio_aumenta_avaluo
(
    rol varchar(15) not null,
    recode varchar(100),
    es_sne varchar(10),
    comuna int,
    manzana int,
    predio int,
    mue_existe varchar(10),
    eac int,
    monto_muestra decimal(20),
    valor decimal(20),
    avaluo_total decimal(20),
    dif_porcentual decimal(20,10),
    observaciones varchar(100),
    rel_porcentual decimal(20,10),
    serie varchar(5),
    ubicacion varchar(5),
    destino varchar(5)
);

load data infile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/detalle_sne_muestras2.csv'
into table avaluo30.predio_aumenta_avaluo
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows (
    rol,
    recode,
    es_sne,
    comuna,
    manzana,
    predio,
    mue_existe,
    eac,
    monto_muestra,
    valor,
    avaluo_total,
    @dif_porcentual,
    observaciones,
    rel_porcentual,
    serie,
    ubicacion,
    destino
) set
   dif_porcentual = case when @dif_porcentual = '' then null else @dif_porcentual end;

create table avaluo30.aumento_avaluo
select distinct *
  from avaluo30.predio_aumenta_avaluo;

delete from avaluo30.aumento_avaluo
 where avaluo_total < valor;

-- 15/01/2025:

update av30_simulacion.linea
   set cod_excepcion = lpad(replace(cod_excepcion, '\r', ''), 2, '0')
 where id_proceso = 503
   and locate('\r', cod_excepcion) > 0;

update av30_param_terreno.datos_terreno_predio
   set cod_excepcion = lpad(replace(cod_excepcion, '\r', ''), 2, '0')
 where id_param = 304
   and locate('\r', cod_excepcion) > 0;

update av30_param_terreno.datos_terreno_linea
   set cod_excepcion = lpad(replace(cod_excepcion, '\r', ''), 2, '0')
 where id_param = 310
   and locate('\r', cod_excepcion) > 0;
