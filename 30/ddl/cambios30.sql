-- 21/jun/2025

-- procesamiento simulacion comuna 01101
call avaluo30.sim_main(
    'NAG 2026, sim 0',
    1.23, -- ojo, no se si esta tomando este valor...
    'catastro',
    'simulacion',
    null, -- p_cod_direccion_regional
    '01101',
    '2026, sim 0',
    @p_id_proceso);

create table av30_param_giro.comuna_exenta (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    foreign key fk_coex_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna)
);

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    activo
) values (
    'comuna_exenta',
    now(),
    '14',
    1
);

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    id_ref,
    activo,
    descripcion
) values (
    'comuna_exenta',
    now(),
    '19',
    391,
    1,
    'comuna exenta EAC 14, para sim 0'
);

insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '05101');
insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '12301');
insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '12302');
insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '12304');
insert into av30_param_giro.comuna_exenta(id_param, cod_comuna) values (392, '12401');

alter table av30_proceso.proceso add id_param_comuna_exenta mediumint;

-- 19 jun 2025

alter table av30_proceso.eac add eac_base varchar(10);
update av30_proceso.eac set eac_base = '13' where eac = '16';
update av30_proceso.eac set eac_base = '14' where eac in ('15', '17', '18', '19');

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    activo
) values ( 
    'area_homogenea',
    now(),
    '14',
    1
);

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    id_ref,
    activo,
    descripcion
) values ( 
    'area_homogenea',
    now(),
    '19',
    384,
    1,
    'area homogenea EAC 14, para sim 0'
);

create table av30_param_terreno.area_homogenea (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    superficie_minima decimal(12,2) not null,
    superficie_maxima decimal(12,2) not null,
    foreign key fk_arho_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna, cod_ah)
);

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/param/ah_2022.csv'
into table av30_param_terreno.area_homogenea
character set latin1
fields terminated by ',' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_comuna,
    cod_ah,
    superficie_minima,
    superficie_maxima,
    @factor
)
set id_param = 384;

alter table av30_proceso.proceso add id_param_factor_frente_fondo mediumint;
alter table av30_proceso.proceso add id_param_area_homogenea mediumint;

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    activo
) values ( 
    'tasa',
    now(),
    '14',
    1
);

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    id_ref,
    activo,
    descripcion
) values ( 
    'tasa',
    now(),
    '19',
    386,
    1,
    'tasas 14, para sim 0'
);

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/param/tasas.csv'
into table av30_param_giro.tasas
character set latin1
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_destino,
    avaluo_desde,
    @avaluo_hasta,
    tasa
)
set id_param = 386,
    avaluo_hasta = nullif(@avaluo_hasta, '');

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/param/factor_superficie_eac14.csv'
into table av30_param_terreno.factor_superficie
character set latin1
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
(
    cod_comuna,
    cod_ah,
    superficie_desde,
    @superficie_hasta,
    factor
)
set id_param = 392,
    superficie_hasta = nullif(@superficie_hasta, '');

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/param/factor_depreciacion_eac14.csv'
into table av30_param_construccion.factor_depreciacion
character set latin1
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
(
    cod_clase,
    depreciacion,
    max_depreciacion
)
set id_param = 394;

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    tipo_moneda_montos,
    moneda_montos,
    activo
) values (
    'valor_construccion',
    now(),
    '14',
    '$',
    20221,
    1
);

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    id_ref,
    activo,
    descripcion
) values (
    'valor_construccion',
    now(),
    '19',
    395,
    1,
    'valores construccion EAC 14, para sim 0'
);

update av30_proceso.param_compuesto
   set activo = 0
 where eac = '19'
   and nombre = 'valor_construccion'
   and id < 395;

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/param/valor_terreno_eac14.csv'
into table av30_param_terreno.valor_terreno
character set latin1
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
(
    cod_comuna,
    cod_ah,
    valor
)
set id_param = 396;

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/param/valor_construccion_eac14.csv'
into table av30_param_construccion.valor_construccion
character set latin1
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
(
    cod_clase,
    calidad,
    valor
)
set id_param = 398;

-- TODO: corregir carga de catastro! fondo 0 => null!
update av30_catastro.linea
   set fondo_ext = null
 where tipo_terreno = 1
   and fondo_ext = 0;

-- 27/jun/2025

alter table av30_proceso.param_proceso add ano_depreciacion decimal(4,0);

insert into av30_param_proceso(..., ano_depreciacion, ...)
select ..., 2026, ...
  from av30_proceso.param_proceso
 where id = ...;

-- 30/06

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/param/04/nuevos_valores_construcciones_al_2022_1.csv'
into table av30_param_construccion.valor_construccion
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_clase,
    calidad,
    valor
)
set id_param = 400;

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    descripcion,
    activo
) values (
    'factor_construccion',
    now(),
    '19',
    'factor 0.6 para todos',
    1
);

insert into av30_param_construccion.factor_construccion(
       id_param,
       cod_grupo_comunas,
       factor
) values (
       401,
       '01',
       0.6
);

-- todas las comunas en grupo 01
insert into av30_param_construccion.factor_construccion_grupo_comunas(
       id_param,
       cod_comuna,
       cod_grupo_comunas
)
select 401,
       codigo,
       '01'
  from av30_general.comuna;

-- 03/07/2025:

create table av30_param_construccion.factor_pisos (
    id_param mediumint not null,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    piso_desde decimal(3,0) not null,
    piso_hasta decimal(3,0),
    factor decimal(5,2) not null,
    foreign key fk_fpis_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_clase, calidad, piso_desde)
);

alter table av30_proceso.proceso add id_param_factor_pisos mediumint;

alter table av30_simulacion.linea_construccion add factor_pisos decimal(6,2);

-- 07/07/2025:

alter table av30_proceso.param_proceso
    add usa_condicion_especial_construccion decimal(1,0),
    add usa_factor_altura decimal(1,0),
    add usa_factor_guia_terreno decimal(1,0);

-- 08/07/2025:

insert into av30_proceso.param_compuesto(
    nombre,
    eac,
    fecha_creacion,
    activo,
    descripcion,
    tipo_moneda_montos,
    moneda_montos
) values (
    'valor_terreno',
    '19',
    now(),
    1,
    'valores terreno EAC 14, para sim 0, sin factor',
    '$',
    20251
);

update av30_proceso.param_compuesto
   set activo = 0
 where eac = '19'
   and nombre = 'valor_terreno'
   and id = 388;

insert into av30_param_terreno.valor_terreno (
       id_param,
       cod_comuna,
       cod_ah,
       valor
)
select 397,
       cod_comuna,
       cod_ah,
       round(valor / 0.6)
  from av30_param_terreno.valor_terreno 
 where id_param = 387;

insert into av30_proceso.param_compuesto(
    nombre,
    eac,
    fecha_creacion,
    activo,
    descripcion,
    tipo_moneda_montos,
    moneda_montos
) values (
    'valor_construccion',
    '19',
    now(),
    1,
    'valores construccion EAC 14, para sim 0, sin factor',
    '$',
    20251
);

update av30_proceso.param_compuesto
   set activo = 0
 where eac = '19'
   and nombre = 'valor_construccion'
   and id = 396;

insert into av30_param_construccion.valor_construccion (
       id_param,
       cod_clase,
       calidad,
       valor
)
select 398,
       cod_clase,
       calidad,
       round(valor * 1.2)
  from av30_param_construccion.valor_construccion
 where id_param = 395;

-- para simulaciones Jose:

insert av30_proceso.param_compuesto(
       nombre,
       fecha_creacion,
       eac,
       activo,
       descripcion,
       tipo_moneda_montos
) values (
       'valor_terreno',
       now(),
       '19',
       1,
       'valores terreno las condes',
       '$'
);

update av30_proceso.param_compuesto
   set activo = 0
 where id = 397
   and nombre = 'valor_terreno';

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/param/11/valores_homologados_las_condes.csv'
into table av30_param_terreno.valor_terreno
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_comuna,
    cod_ah,
    valor
) set id_param = 407;

insert av30_proceso.param_compuesto(
       nombre,
       fecha_creacion,
       eac,
       activo,
       descripcion
) values (
       'factor_pisos',
       now(),
       '19',
       1,
       'factores 2.5 y 3'
);

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/param/12/factor_construccion_SIM_12y13.txt'
into table av30_param_construccion.factor_pisos
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_clase,
    calidad,
    piso_desde,
    @piso_hasta,
    factor
) set
    id_param = 408,
    piso_hasta = nullif(@piso_hasta, '');

-- 09/07/2025:

insert into av30_proceso.param_compuesto (
       nombre,
       fecha_creacion,
       eac,
       activo,
       descripcion, 
       moneda_montos
) values (
       'tasa',
       now(),
       '19',
       1,
       'tasas EAC 14, para sim 0',
       20221
);

update av30_proceso.param_compuesto pc 
   set activo = 0
 where eac = '19'
   and nombre = 'tasa'
   and id = 387;

insert into av30_param_giro.tasas(
       id_param,
       cod_destino,
       avaluo_desde,
       avaluo_hasta,
       tasa
)
select 409,
       cod_destino,
       avaluo_desde,
       avaluo_hasta,
       tasa
  from av30_proceso.tasas_eac 
 where eac = '14';

-- 10/07/2025:

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    activo,
    descripcion
) values (
    'bam',
    now(),
    '19',
    1,
    'BAM para sim 0'
);

-- import de archivo bam.txt

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    activo,
    descripcion
) values (
    'dfl2',
    now(),
    '19',
    1,
    'DFL/2 para sim 0'
);

-- import de archivo dfl2.txt

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    activo,
    descripcion
) values (
    'sne',
    now(),
    '19',
    1,
    'SNE para sim 0 (predios en EAC 15)'
);

-- insertamos predios EAC 15 como SNE
insert into av30_param_predio.sne(
       id_param,
       rol)
select 401,
       p.rol
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
       and p.eac_base = '15' 
 where s.simulacion = 1;

-- 11/07/2025:

-- predios padre sin avaluo exento
select c.nombre,
       p.rol,
       /*
       case p.tipo when 'RP' then 'padre'
                   when 'PA' then 'hijo'
                   when 'BC' then 'bien común'
                   else case when p.tiene_bien_comun = 1 
                             then 'copropiedad'
                             else 'individual'
						end
       end,
       */
       p.cod_destino,
       p.avaluo as avaluo_vigente,
       p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) as avaluo_exento_vigente,
       a.avaluo,
       e.avaluo_exento /*,
       case e.tipo_avaluo_exento when 'PARTE' then 'padre-hijos'
                                 when 'DESTN' then 'exención habitacional'
                                 when 'FACTR' then 'exención particular (cod exención)'
                                 else e.tipo_avaluo_exento
       end */
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
	   and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_general.cambio_moneda ipc 
        on ipc.moneda1 = 20221 
       and ipc.moneda2 = p.moneda_avaluo_exento_dw
 where s.simulacion = 0
   and abs(p.avaluo - a.avaluo) <= 100000
   -- and abs(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) - coalesce(e.avaluo_exento, 0)) > 100000
and e.avaluo_exento - p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) > 50000
and e.tipo_avaluo_exento = 'PARTE'
 -- order by abs(p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1) - coalesce(e.avaluo_exento, 0)) desc, p.rol
order by 1, 2
 limit 1000
  into outfile '/Users/Shared/padres_sin_avaluo_exento.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 16/07/2025:

-- valores terreno y construccion EAC

insert into av30_proceso.valor_terreno_eac (
       eac,
       cod_comuna,
       cod_ah,
       valor)
select '14',
       cod_comuna,
       cod_ah,
       valor
  from av30_param_terreno.valor_terreno
 where id_param = 387;

insert into av30_proceso.valor_terreno_eac (
       eac,
       cod_comuna,
       cod_ah,
       valor)
select '15',
       cod_comuna,
       cod_ah,
       valor
  from av30_param_terreno.valor_terreno
 where id_param = 301;

insert into av30_proceso.valor_construccion_eac (
       eac,
       cod_clase,
       calidad,
       valor)
select '14',
       cod_clase,
       calidad,
       valor
  from av30_param_construccion.valor_construccion
 where id_param = 395;

-- faltan valores construccion EAC 15

-- 17/07/2025:

alter table av30_simulacion.predio_exencion_factores add fraccion_dfl2 decimal(5,4);
alter table av30_simulacion.predio_exencion_factores add factor_dfl2_500 decimal(10,8);
alter table av30_simulacion.predio_exencion_factores add avaluo_exento decimal(20,0);

alter table av30_simulacion.predio_exencion_factor add fraccion_dfl2 decimal(5,4);
alter table av30_simulacion.predio_exencion_factor add factor_dfl2_500 decimal(10,8);
alter table av30_simulacion.predio_exencion_factor drop column avaluo_exento;
alter table av30_simulacion.predio_exencion_factor add avaluo_exento decimal(20,0);

alter table av30_catastro.predio add tipo_bak varchar(5);

update av30_catastro.predio
   set tipo_bak = tipo,
       tipo = 'BC',
       tiene_bien_comun = 0
 where id_catastro = 12
   and cod_destino = 'K'
   and tipo <> 'BC'
   and tiene_bien_comun = 1
   and cast(num_predio as unsigned) > 90000;

-- 18/07/2025:

alter table av30_proceso.param_proceso add usa_valores_indicados decimal(1,0);

-- TODO: ver como aplicar esto en cada catastro que se genere
update av30_catastro.predio p
   set tipo_bak = tipo,
       tipo = 'RI' 
 where p.id_catastro = 12
   and p.rol = '053020002800240';

-- 20/07/2025:
alter table av30_proceso.param_proceso add usa_factor_comercial decimal(1,0);

-- 22/07/2025:
alter table av30_simulacion.predio_avaluo_bc 
  add avaluo_terreno decimal(20,0),
  add avaluo_construccion decimal(20,0);

update av30_simulacion.predio_avaluo_bc a
  join av30_proceso.proceso s on s.simulacion = 0
  join (select bc.rol_predio as rol, 
               sum(truncate(bc.factor_prorrateo * coalesce(b.avaluo_terreno, 0), 0)) as avaluo_terreno
          from av30_proceso.proceso s
          join av30_catastro.bien_comun bc
                on bc.id_catastro = s.id_catastro
          join av30_simulacion.predio_avaluo_lineas b
                on b.id_proceso = s.id_avaluo
               and b.rol = bc.rol_bien_comun
               and b.tipo = 'BC'
		 where s.simulacion = 0
		 group by 1
       ) t on t.rol = a.rol
   set a.avaluo_terreno = t.avaluo_terreno
 where a.id_proceso = s.id_avaluo;

update av30_simulacion.predio_avaluo_bc a
  join av30_proceso.proceso s on s.simulacion in (0, 1, 2, 3, 4)
   set a.avaluo_construccion = a.avaluo - coalesce(a.avaluo_terreno, 0)
 where a.id_proceso = s.id_avaluo
   and a.avaluo > coalesce(a.avaluo_terreno, 0);

alter table av30_simulacion.predio_avaluo
  add avaluo_bienes_comunes_terreno decimal(20,0),
  add avaluo_bienes_comunes_construccion decimal(20,0);

update av30_simulacion.predio_avaluo a
  join av30_proceso.proceso s on s.simulacion in (0, 1, 2, 3, 4)
  join av30_simulacion.predio_avaluo_bc bc 
        on bc.id_proceso = s.id_avaluo 
       and bc.rol = a.rol 
   set a.avaluo_bienes_comunes_terreno = bc.avaluo_terreno,
       a.avaluo_bienes_comunes_construccion = bc.avaluo_construccion
 where a.id_proceso = s.id_avaluo;

-- 23/07/2025:

insert into av30_param_construccion.factor_pisos(
       id_param,
       cod_clase,
       calidad,
       piso_desde,
       piso_hasta,
       factor
)
select 402,
       cod_clase,
       calidad,
       5,
       20,
       1.5
  from av30_param_construccion.valor_construccion
 where id_param = 398
   and cod_clase = 'B';

insert into av30_param_construccion.factor_pisos(
       id_param,
       cod_clase,
       calidad,
       piso_desde,
       factor
)
select 402,
       cod_clase,
       calidad,
       21,
       1.8
  from av30_param_construccion.valor_construccion
 where id_param = 398
   and cod_clase = 'B';

load data infile '/Users/Shared/ROLES_CNP.csv'
into table avaluo30.roles_nacional
character set latin1
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows 
(rol);

select s.simulacion,
       r.rol,
       a.avaluo
  from avaluo30.roles_nacional r
  join av30_proceso.proceso s 
        on s.simulacion in (0, 1, 2, 3, 4)
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id 
       and a.rol = r.rol
 order by 1, 2
  into outfile '/Users/Shared/avaluo_simulaciones.csv'
fields terminated by ';' 
 lines terminated by '\n';

select s.simulacion,
       r.rol,
       a.avaluo
  from avaluo30.roles_nacional r
  join av30_proceso.proceso s 
        on s.simulacion = 5
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id 
       and a.rol = r.rol
 order by 1, 2
  into outfile '/Users/Shared/avaluo_simulacion_5.csv'
fields terminated by ';' 
 lines terminated by '\n';

select p.tipo,
       coalesce(p.tiene_bien_comun, 0) copropiedad,
       case when coalesce(p.piso_maximo, 1) between  1 and  5 then 'chico'
            when coalesce(p.piso_maximo, 1) between  6 and 15 then 'mediano'
            when coalesce(p.piso_maximo, 1) between 16 and 30 then 'grande'
            else 'muy grande'
       end tamano,
       count(*),
       sum(case when a5.avaluo_construccion < a6.avaluo_construccion then 1 else 0 end) count5menor,
       sum(case when a6.avaluo_construccion < a5.avaluo_construccion then 1 else 0 end) count6menor,
       sum(a5.avaluo_construccion) avaluo5,
       sum(a6.avaluo_construccion) avaluo6
  from av30_proceso.proceso s5
  join av30_proceso.proceso s6 
        on s6.simulacion = 6
  join av30_catastro.predio p 
        on p.id_catastro = s5.id_catastro 
       and p.tipo <> 'PA'
  join av30_simulacion.predio_avaluo a5 
        on a5.id_proceso = s5.id 
	   and a5.rol = p.rol
  join av30_simulacion.predio_avaluo a6
        on a6.id_proceso = s6.id 
	   and a6.rol = p.rol
  left join av30_catastro_ext.filtro_predio fp 
        on fp.id_catastro = s5.id_catastro 
       and fp.rol = p.rol 
 where s5.simulacion = 5
   and a5.avaluo_construccion <> a6.avaluo_construccion
   and fp.rol is null
 group by 1, 2, 3
 order by 1, 2, 3;

-- 24/07/2025:

alter table av30_stage.linea_sim change column factor_superficie factor_superficie decimal(8,2) null;
alter table av30_catastro.linea change column factor_superficie factor_superficie decimal(8,2) null;
alter table av30_catastro_ext.predio_terreno change column factor_superficie factor_superficie decimal(8,2) null;
alter table av30_param_terreno.factor_superficie change column factor factor decimal(8,2) not null;
alter table av30_simulacion.linea_factor drop column factor;
alter table av30_simulacion.linea_factor change column factor_calc factor_calc decimal(10,4) null,
                                         change column factor_ext factor_ext decimal(10,4) null;
alter table av30_simulacion.linea_factor add factor decimal(10,4) as (coalesce(factor_ext, factor_calc));
alter table av30_simulacion.linea_terreno change column factor_corrector_terreno factor_corrector_terreno decimal(10,4) null,
                                          change column factor_superficie factor_superficie decimal(8,2) null;
alter table av30_simulacion_ext.predio_terreno change column factor_superficie factor_superficie decimal(8,2) null;

-- 30/07/2025:

insert into av30_simulacion.cp_conjunto_predios(
    descripcion
) values (
    'muestra para optimizacion en busqueda de coef pisos'
);

alter table av30_proceso.proceso add id_conjunto_predios mediumint;

-- 31/07/2025:

insert into av30_simulacion.exencion_habitacional(id_proceso)
select id
  from av30_proceso.proceso s
 where s.simulacion >= 0;

-- para simulacion 0,
-- consideramos como exencion habitacional simulacion la del EAC 14 (2022),
-- y como exencion habitacional vigente la del EAC 11 (2018),
-- como ocurrio en la simulacion real que se esta replicando

-- registramos exencion habitacional vigente = exencion habitacional EAC 11, NAG 2018, moneda 2022/1
update av30_simulacion.exencion_habitacional
   set exencion_habitacional_vigente = 38724849; 

-- exencion habitacional sim 0 = exencion habitacional EAC 14, NAG 2022, moneda 2022/1
update av30_simulacion.exencion_habitacional
   set exencion_habitacional_simulacion = 47360490
 where id_proceso = 23; 

-- avaluo habitacional sim 0 = sum(avaluo vigente)
update av30_simulacion.exencion_habitacional
   set avaluo_habitacional_simulacion = (
       select sum(p.avaluo)
         from av30_proceso.proceso s
         join av30_catastro.predio p 
               on p.id_catastro = s.id_catastro
              and p.ano_vigencia_desde <= 2022 
              and p.cod_destino = 'H'
        where s.simulacion = 0
       )
 where id_proceso = 23;

-- avaluo habitacional vigente = avaluo habitacional sim 0 / factor
update av30_simulacion.exencion_habitacional
   set avaluo_habitacional_vigente = avaluo_habitacional_simulacion 
                                   * exencion_habitacional_vigente 
                                   / exencion_habitacional_simulacion
 where id_proceso = 23;

-- replicamos avaluo habitacional vigente para otras simulaciones
update av30_simulacion.exencion_habitacional s
  join av30_simulacion.exencion_habitacional s0
        on s0.id_proceso = 23
   set s.avaluo_habitacional_vigente = s0.avaluo_habitacional_vigente
 where s.id_proceso in (26, 28, 29, 30, 34, 35, 37, 38, 39);

-- calculamos el avaluo habitacional simulacion para simulaciones >= 1; 
-- lo hacemos de a una por la gran cantidad de predios
update av30_simulacion.exencion_habitacional e
   set avaluo_habitacional_simulacion = (
       select sum(a.avaluo)
         from av30_proceso.proceso s
         join av30_catastro.predio p 
               on p.id_catastro = s.id_catastro
              and p.ano_vigencia_desde <= 2022 
              and p.cod_destino = 'H'
         join av30_simulacion.predio_avaluo a 
               on a.id_proceso = s.id 
              and a.rol = p.rol 
		where s.id = e.id_proceso
       )
 where e.id_proceso = 26;

-- calculamos exencion habitacional simulacion a partir de exencion habitacional vigente,
-- con el mismo crecimiento del avaluo habitacional
update av30_simulacion.exencion_habitacional
   set exencion_habitacional_simulacion = exencion_habitacional_vigente 
                                        * avaluo_habitacional_simulacion 
                                        / avaluo_habitacional_vigente
 where exencion_habitacional_simulacion is null;

-- analisis factor altura
insert into avaluo30.ah_valor_altura (
       cod_comuna,
       cod_ah,
       descripcion,
       piso_desde,
       piso_hasta,
       factor)
select f.cod_comuna,
       f.cod_ah,
       'AH con factor altura < 1',
       f.piso_desde,
       f.piso_hasta,
       f.factor
  from av30_proceso.proceso s
  join av30_param_terreno.factor_altura f
        on f.id_param = 19
       and f.factor < 1
 where s.simulacion = 0
 order by 1, 2;

create table avaluo30.tipo_predio_ah as
select p.tipo,
       l.cod_comuna_cnp cod_comuna,
       coalesce(l.cod_ah, '_') cod_ah,
       count(*) as cnt
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
 where s.simulacion = 0
 group by 1, 2, 3;

alter table avaluo30.tipo_predio_ah
  add primary key (cod_comuna, cod_ah, tipo);

insert into avaluo30.ah_valor_altura (
       cod_comuna,
       cod_ah,
       descripcion)
select t1.cod_comuna,
       t1.cod_ah,
       'AH con BCs y nada mas'
  from avaluo30.tipo_predio_ah t1
  left join avaluo30.ah_valor_altura ah 
        on ah.cod_comuna = t1.cod_comuna 
       and ah.cod_ah = t1.cod_ah 
 where t1.cod_ah <> '_'
   and ah.cod_ah is null
   and not exists (
select 1
  from avaluo30.tipo_predio_ah t2
 where t2.cod_comuna = t1.cod_comuna
   and t2.cod_ah = t1.cod_ah
   and t2.tipo <> 'BC')
 order by 1, 2;

update avaluo30.ah_valor_altura ah
   set num_predios_bc = (
       select count(*)
         from av30_proceso.proceso s 
         join av30_catastro.predio p 
               on p.id_catastro = s.id_catastro 
              and p.cod_comuna = ah.cod_comuna 
              and p.tipo = 'BC'
		 join av30_catastro.linea l 
               on l.id_catastro = s.id_catastro 
              and l.rol = p.rol 
              and l.tipo_terreno = 1
              and l.cod_ah = ah.cod_ah
		where s.simulacion = 0
   );

update avaluo30.ah_valor_altura ah
   set num_predios_otros = (
       select count(*)
         from av30_proceso.proceso s 
         join av30_catastro.predio p 
               on p.id_catastro = s.id_catastro 
              and p.cod_comuna = ah.cod_comuna 
              and p.tipo <> 'BC'
		 join av30_catastro.linea l 
               on l.id_catastro = s.id_catastro 
              and l.rol = p.rol 
              and l.tipo_terreno = 1
              and l.cod_ah = ah.cod_ah
		where s.simulacion = 0
   );

-- corrige error por comuna vs comuna_cnp
delete
  from avaluo30.ah_valor_altura
 where descripcion = 'AH con BCs y nada mas'
   and num_predios_otros > 0;

-- revision de factores en AH con solo BC (no deberian tener factores?)
select ah.cod_comuna,
       ah.cod_ah,
       sum(case when f.factor > 1 then 1 else 0 end) factores_altos,
       sum(case when f.factor < 1 then 1 else 0 end) factores_bajos
  from avaluo30.ah_valor_altura ah
  join av30_proceso.proceso s
        on s.simulacion = 0
  join av30_param_terreno.factor_altura f 
        on f.id_param = s.id_param_factor_altura
       and f.cod_comuna = ah.cod_comuna 
       and f.cod_ah = ah.cod_ah
 where ah.descripcion like 'AH con BC%'
 group by 1, 2
 order by 1, 2;

-- detalle
select f.cod_comuna,
       f.cod_ah,
       f.piso_desde,
       f.piso_hasta,
       f.factor,
       p.rol,
       p.tipo,
       p.piso_maximo,
       l.num_linea
  from avaluo30.ah_valor_altura ah
  join av30_proceso.proceso s
        on s.simulacion = 0
  join av30_param_terreno.factor_altura f 
        on f.id_param = s.id_param_factor_altura
       and f.cod_comuna = ah.cod_comuna 
       and f.cod_ah = ah.cod_ah
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.cod_comuna = ah.cod_comuna 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
	   and l.rol = p.rol
       and l.tipo_terreno = 1
       and l.cod_ah = ah.cod_ah
 where ah.descripcion like 'AH con BC%'
 order by f.cod_comuna,
       f.cod_ah,
       f.piso_desde,
       p.rol,
       l.num_linea;

-- las AH con factores < 1 no deberian tener factores > 1
select f.*
  from avaluo30.ah_valor_altura ah
  join av30_proceso.proceso s
        on s.simulacion = 0
  join av30_param_terreno.factor_altura f 
        on f.id_param = s.id_param_factor_altura
       and f.cod_comuna = ah.cod_comuna 
       and f.cod_ah = ah.cod_ah
 where ah.descripcion like 'AH con factor%'
   and f.factor > 1;

-- detalle
select f.cod_comuna,
       f.cod_ah,
       f.piso_desde,
       f.piso_hasta,
       f.factor
  from av30_proceso.proceso s
  join av30_param_terreno.factor_altura f 
        on f.id_param = s.id_param_factor_altura
       and ((f.cod_comuna = '03201' and f.cod_ah = 'HMB025') or
            (f.cod_comuna = '13135' and f.cod_ah = 'XBM009'))
 where s.simulacion = 0
 order by f.cod_comuna,
       f.cod_ah,
       f.piso_desde;

select f.cod_comuna,
       f.cod_ah,
       f.piso_desde,
       f.piso_hasta,
       f.factor
       p.rol,
       p.tipo,
       p.piso_maximo,
       l.num_linea
  from av30_proceso.proceso s
  join av30_param_terreno.factor_altura f 
        on f.id_param = s.id_param_factor_altura
       and ((f.cod_comuna = '03201' and f.cod_ah = 'HMB025') or
            (f.cod_comuna = '13135' and f.cod_ah = 'XBM009'))
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.cod_comuna = ah.cod_comuna 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro 
	   and l.rol = p.rol
       and l.tipo_terreno = 1
       and l.cod_ah = ah.cod_ah
 where s.simulacion = 0
 order by f.cod_comuna,
       f.cod_ah,
       f.piso_desde;

create table avaluo30.ah_con_bc_y_nobc as
select vt.cod_comuna,
       vt.cod_ah,
       0 as con_fa_grande
  from av30_proceso.proceso s
  join av30_param_terreno.valor_terreno vt 
        on vt.id_param = s.id_param_valor_terreno
  left join avaluo30.ah_valor_altura ah
        on ah.cod_comuna = vt.cod_comuna
       and ah.cod_ah = vt.cod_ah 
 where s.simulacion = 0
   and ah.cod_ah is null
   and exists (
       select 1
         from av30_catastro.predio p 
         join av30_catastro.linea l 
               on l.id_catastro = p.id_catastro 
              and l.rol = p.rol
              and l.tipo_terreno = 1
        where p.id_catastro = s.id_catastro
          and p.cod_comuna = vt.cod_comuna
          and p.tipo <> 'BC'
          and l.cod_ah = vt.cod_ah)
   and exists (
       select 1
         from av30_catastro.predio p 
         join av30_catastro.linea l 
               on l.id_catastro = p.id_catastro 
              and l.rol = p.rol
              and l.tipo_terreno = 1
        where p.id_catastro = s.id_catastro
          and p.cod_comuna = vt.cod_comuna
          and p.tipo = 'BC'
          and l.cod_ah = vt.cod_ah);

-- 01/08/2025:

load data infile '/Users/Shared/muestras_usadas.csv'
into table av30_simulacion.muestra_usada
character set latin1
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    rol,
    tipo_muestra,
    valor
);

insert into av30_simulacion.cp_predio(id_conjunto_predios, rol)
select 1, p.rol
  from av30_simulacion.muestra_usada m
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = m.rol
 where p.piso_maximo > 2
   and not exists (
       select 1
         from av30_catastro.linea l 
         join avaluo30.ah_valor_altura va 
               on va.cod_comuna = l.cod_comuna_cnp
              and va.cod_ah = l.cod_ah
        where l.id_catastro = p.id_catastro 
          and l.rol = p.rol 
          and l.tipo_terreno = 1
   );

-- valor UF 01/01/2022: $ 30996.73

-- 02/08/2025:

insert into av30_proceso.param_compuesto(
       nombre,
       fecha_creacion,
       eac,
       activo,
       descripcion,
       tipo_moneda_montos
) values (
       'valor_terreno',
       now(),
       '19',
       1,
       'valores terreno EAC 14, proceso inicial, sin factor',
       'UF'
);

insert into av30_proceso.param_compuesto(
       nombre,
       fecha_creacion,
       eac,
       activo,
       descripcion,
       tipo_moneda_montos
) values (
       'valor_construccion',
       now(),
       '19',
       1,
       'valores construccion EAC 14, proceso inicial, sin factor',
       'UF'
);

-- terreno:      397 -> 406
-- construccion: 398 -> 407

-- lo siguiente no se hizo,
-- se proceso en $,
-- y al optimizar se llevo el avaluo a UF para comparar con muestra
-- call avaluo30.activa_param_compuesto(406);
-- call avaluo30.activa_param_compuesto(407);

-- 04/08/2025:

select t1.cod_comuna,
       t1.cod_ah
  from avaluo30.tipo_predio_ah t1
 where t1.cod_ah <> '_'
   and not exists (
select 1
  from avaluo30.tipo_predio_ah t2
 where t2.cod_comuna = t1.cod_comuna
   and t2.cod_ah = t1.cod_ah
   and t2.tipo <> 'BC')
   and exists (
select 1
  from av30_catastro.predio p
  join av30_catastro.linea t
        on t.id_catastro = p.id_catastro
       and t.rol = p.rol
       and t.tipo_terreno = 1
       and t.cod_ah = t1.cod_ah
  join av30_catastro.linea c
        on c.id_catastro = p.id_catastro
       and c.rol = p.rol
       and c.tipo_construccion = 1
       and c.numero_piso > 2
 where p.id_catastro = 12
   and p.cod_comuna = t1.cod_comuna
   )
 order by 1, 2
  into outfile '/Users/Shared/ah_con_bc_3pisos.csv' 
fields terminated by ';' 
 lines terminated by '\n';

insert into av30_proceso.param_proceso (
    nombre,
    eac,
    es_simulacion0,
    factor_terreno,
    factor_construccion,
    ano_proceso,
    ano_depreciacion,
    moneda_simulacion,
    monto_exencion,
    monto_tasa_baja,
    exencion_plenos_derechos,
    cuota_vigente_minima,
    cuota_base_minima,
    usa_datos_catastro,
    usa_condicion_especial_construccion,
    usa_factor_altura,
    usa_factor_comercial,
    usa_factor_guia_terreno,
    usa_valores_indicados,
    calcula_factor_frente_fondo)
select 
    'NAG 2026, sim 16',
    eac,
    0,
    1,
    1,
    ano_proceso,
    ano_depreciacion,
    moneda_simulacion,
    monto_exencion,
    monto_tasa_baja,
    exencion_plenos_derechos,
    cuota_vigente_minima,
    cuota_base_minima,
    0, -- usa_datos_catastro,
    1, -- usa_condicion_especial_construccion,
    0,
    0, -- usa_factor_comercial,
    1, -- usa_factor_guia_terreno,
    1, -- usa_valores_indicados,
    0 -- calcula_factor_frente_fondo
  from av30_proceso.param_proceso 
 where id = 33;

insert into av30_proceso.proceso( 
       id_catastro,
       eac,
       tipo,
       simulacion,
       id_param_proceso,
       descripcion,
       es_final,
       fecha_proceso
) values (
       23,
       '19',
       'simulacion',
       15,
       34,
       'proceso auxiliar para habilitar param para sim 16',
       0,
       now()
);

-- 05/08/2025:

insert into av30_proceso.param_compuesto(
       nombre,
       fecha_creacion,
       eac,
       descripcion,
       tipo_moneda_montos,
       moneda_montos
) values (
       'valor_terreno',
       now(),
       '19',
       'valores corregidos para AH con solo BC, para optimizacion coef pisos',
       '$',
       20221
);

call avaluo30.activa_param_compuesto(5469);

load data infile '/Users/Shared/valores_terreno_ah_descartada.csv'
into table av30_param_terreno.valor_terreno
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
(
    @cod_comuna,
    cod_ah,
    @valor
)
set id_param   = 5469,
    cod_comuna = lpad(@cod_comuna, 5, '0'),
    valor      = nullif(trim(@valor), '');

-- 06/08/2025:

insert into av30_simulacion.cp_conjunto_predios(descripcion) values('predios con muestras, sin AH descartadas');
insert into av30_simulacion.cp_conjunto_predios(descripcion) values('predios con muestras, AH descartadas');

-- verificacion predios descartados: 232.016
select count(*)
  from avaluo30.predio_descartado d
  join avaluo30.ah_descartada a
        on a.cod_comuna = d.cod_comuna
       and a.cod_ah = d.cod_ah
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = d.rol
       and p.cod_comuna = d.cod_comuna
  and exists (select 1
                from av30_catastro.linea l
               where l.id_catastro = 12
                 and l.rol = d.rol
                 and l.tipo_terreno = 1
                 and l.cod_ah = d.cod_ah);

-- hay predios descartados que no aparecen en el select anterior,
-- es porque no tienen lineas de terreno pero tienen BC asociado
-- que tiene lineas de terreno en la AH
-- descartado: 011010015600001, HAB035
select bc.*
  from av30_catastro.predio p
  join av30_catastro.bien_comun bc
        on bc.id_catastro = 12
       and bc.rol_predio = p.rol 
  join av30_catastro.linea l
        on l.id_catastro = 12
       and l.rol = bc.rol_bien_comun
       and l.tipo_terreno = 1
       and l.cod_ah = 'HAB035'
 where p.id_catastro = 12
   and p.rol = '011010015600001';

-- conjunto de muestras en areas homogeneas descartadas
insert into av30_simulacion.cp_predio(id_conjunto_predios, rol)
select 74, m.rol
  from av30_simulacion.muestra_usada m
  join avaluo30.predio_descartado d
        on d.rol = m.rol;

-- conjunto de muestras no descartadas
insert into av30_simulacion.cp_predio(id_conjunto_predios, rol)
select 73, m.rol
  from av30_simulacion.muestra_usada m
  left join avaluo30.predio_descartado d
        on d.rol = m.rol
 where d.rol is null;

update av30_proceso.param_compuesto
   set activo = 0
 where eac = '19'
   and activo = 1
   and nombre = 'factor_altura'
   and id = 349;

-- 06/08/2025:

select rol
  from av30_simulacion.cp_predio
 where id_conjunto_predios = 73
 order by 1
  into outfile '/Users/Shared/muestras_sin_ah_descartadas.csv' 
fields terminated by ';' 
 lines terminated by '\n';

select rol
  from av30_simulacion.cp_predio
 where id_conjunto_predios = 74
 order by 1
  into outfile '/Users/Shared/muestras_ah_descartadas.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 08/08/2025:

select p.piso_maximo,
       sum(case when l.cod_clase = 'A' then 1 else 0 end) as clase_A,
       sum(case when l.cod_clase = 'B' then 1 else 0 end) as clase_B,
       sum(case when l.cod_clase = 'C' then 1 else 0 end) as clase_C,
       sum(case when l.cod_clase = 'E' then 1 else 0 end) as clase_E,
       sum(case when l.cod_clase = 'EA' then 1 else 0 end) as clase_EA,
       sum(case when l.cod_clase = 'EB' then 1 else 0 end) as clase_EB,
       sum(case when l.cod_clase = 'F' then 1 else 0 end) as clase_F,
       sum(case when l.cod_clase = 'G' then 1 else 0 end) as clase_G,
       sum(case when l.cod_clase = 'GA' then 1 else 0 end) as clase_GA,
       sum(case when l.cod_clase = 'GB' then 1 else 0 end) as clase_GB,
       sum(case when l.cod_clase = 'GC' then 1 else 0 end) as clase_GC,
       sum(case when l.cod_clase = 'GE' then 1 else 0 end) as clase_GE,
       sum(case when l.cod_clase = 'GF' then 1 else 0 end) as clase_GF,
       sum(case when l.cod_clase = 'GL' then 1 else 0 end) as clase_GL,
       sum(case when l.cod_clase = 'K' then 1 else 0 end) as clase_K,
       sum(case when l.cod_clase = 'L' then 1 else 0 end) as clase_L,
       sum(case when l.cod_clase = 'M' then 1 else 0 end) as clase_M,
       sum(case when l.cod_clase = 'OA' then 1 else 0 end) as clase_OA,
       sum(case when l.cod_clase = 'OB' then 1 else 0 end) as clase_OB,
       sum(case when l.cod_clase = 'OE' then 1 else 0 end) as clase_OE,
       sum(case when l.cod_clase = 'OP' then 1 else 0 end) as clase_OP,
       sum(case when l.cod_clase = 'P' then 1 else 0 end) as clase_P,
       sum(case when l.cod_clase = 'SA' then 1 else 0 end) as clase_SA,
       sum(case when l.cod_clase = 'SB' then 1 else 0 end) as clase_SB,
       sum(case when l.cod_clase = 'TA' then 1 else 0 end) as clase_TA,
       sum(case when l.cod_clase = 'TE' then 1 else 0 end) as clase_TE,
       sum(case when l.cod_clase = 'TL' then 1 else 0 end) as clase_TL,
       sum(case when l.cod_clase = 'W' then 1 else 0 end) as clase_W
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_construccion = 1
 where s.eac = '19'
   and s.simulacion = 13
 group by 1
 order by 1;

-- 11/08/2025:

-- se elimina exencion destino y giro para simulaciones 11..14
delete from av30_simulacion.predio_exencion_destino where id_proceso > 19988;
delete from av30_simulacion.predio_avaluo_exento where id_proceso > 19988;
delete from av30_simulacion.cuota_sag where id_proceso > 19988;
delete from av30_simulacion.cuota_semestral where id_proceso > 19988;
 
-- se calcula exencion habitacional para simulaciones 11..14
-- (codigo mas arriba)

---------

create table av30_muestras.ah as
select cod_comuna,
       cod_ah
  from av30_param_terreno.valor_terreno
 where id_param = 387;
 
alter table av30_muestras.ah add grupo varchar(100);

alter table av30_muestras.ah add primary key (cod_comuna, cod_ah);

-- actualizo 348 comunas en lugar de 350!
update av30_muestras.ah
   set grupo = 'descartada'
 where exists (select 1
                 from av30_muestras.ah_descartada ahd
                where ahd.cod_comuna = ah.cod_comuna
                  and ahd.cod_ah = ah.cod_ah);

update av30_muestras.ah
   set grupo = 'con FA > 1'
 where grupo is null
   and exists (select 1
                 from av30_param_terreno.factor_altura fa 
				where fa.id_param = 19
                  and fa.cod_comuna = ah.cod_comuna
                  and fa.cod_ah = ah.cod_ah
                  and fa.factor > 1);

update av30_muestras.muestra
   set descripcion = grupo
 where grupo = 'AH descartada';

update av30_muestras.muestra m
   set m.descripcion = 'en AH con FA > 1'
 where m.descripcion is null
   and exists (select 1
                 from av30_catastro.predio p 
                 join av30_catastro.linea l
                       on l.id_catastro = 12
                      and l.rol = m.rol
                      and l.tipo_terreno = 1
                 join av30_muestras.ah
                       on ah.cod_comuna = p.cod_comuna
                      and ah.cod_ah = l.cod_ah
                      and ah.grupo = 'con FA > 1'
                where p.id_catastro = 12
                  and p.rol = m.rol);

update av30_muestras.muestra m
   set m.descripcion = 'con predio hijo en AH con FA > 1'
 where m.descripcion is null
   and exists (select 1
                 from av30_catastro.predio p 
                 join av30_catastro.predio h 
                       on h.id_catastro = 12
                      and h.tipo = 'PA'
                      and h.rol_padre = p.rol 
                 join av30_catastro.linea l
                       on l.id_catastro = 12
                      and l.rol = h.rol
                      and l.tipo_terreno = 1
                 join av30_muestras.ah
                       on ah.cod_comuna = h.cod_comuna
                      and ah.cod_ah = l.cod_ah
                      and ah.grupo = 'con FA > 1'
                where p.id_catastro = 12
                  and p.rol = m.rol
                  and p.tipo = 'RP');

update av30_muestras.muestra m
   set m.descripcion = 'con BC en AH con FA > 1'
 where m.descripcion is null
   and exists (select 1
                 from av30_catastro.predio p 
                 join av30_catastro.bien_comun bc
                       on bc.id_catastro = 12
                      and bc.rol_predio = p.rol 
                 join av30_catastro.predio pbc 
                       on pbc.id_catastro = 12
                      and pbc.rol = bc.rol_bien_comun
                      and pbc.tipo = 'BC'
                 join av30_catastro.linea l
                       on l.id_catastro = 12
                      and l.rol = pbc.rol
                      and l.tipo_terreno = 1
                 join av30_muestras.ah
                       on ah.cod_comuna = pbc.cod_comuna
                      and ah.cod_ah = l.cod_ah
                      and ah.grupo = 'con FA > 1'
                where p.id_catastro = 12
                  and p.rol = m.rol
                  and p.tiene_bien_comun = 1);

alter table av30_muestras.muestra add grupo2 varchar(20);

update av30_muestras.muestra
   set grupo2 = descripcion
 where descripcion = 'AH descartada';

-- aprovechando que los casos sin FA > 1 tienen por ahora descripcion null (no entran en <>)
update av30_muestras.muestra
   set grupo2 = 'en AH con FA > 1'
 where descripcion <> 'AH descartada';

update av30_muestras.muestra
   set grupo2 = 'en AH sin FA > 1'
 where grupo2 is null;

-- completamos valores terreno Giovanni con existentes
insert into av30_param_terreno.valor_terreno(
       id_param,
       cod_comuna,
       cod_ah,
       valor
)
select 5469,
       v.cod_comuna,
       v.cod_ah,
       v.valor
  from av30_param_terreno.valor_terreno v
  left join av30_param_terreno.valor_terreno vg
        on vg.id_param = 5469
       and vg.cod_comuna = v.cod_comuna
       and vg.cod_ah = v.cod_ah
 where v.id_param = 397
   and vg.cod_ah is null;

-- 12/08/2025:

select p.rol,
       case p.tipo
            when 'RI' then 'individual'
            when 'RP' then 'padre'
            when 'PA' then 'hijo'
            when 'BC' then 'bien comun'
            else ''
	   end tipo,	
       count(*) cnt,
       sum(a.avaluo) avaluo,
       round(sum(l.superficie)) superficie,
       round(sum(a.avaluo) / sum(l.superficie)) valor_unitario
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.cod_comuna = '15108' 
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
	   and l.rol = p.rol
       and l.tipo_terreno = 1
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id
	   and a.rol = p.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.simulacion = 10
 group by 1, 2
 order by 1
  into outfile '/Users/Shared/vut_sim10.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- correccion para entregar padres en lugar de hijos
select p.rol,
       case p.tipo
            when 'RI' then 'individual'
            when 'RP' then 'padre'
            when 'BC' then 'bien comun'
            else ''
       end tipo,	
       a.avaluo_terreno,
       round(p.superficie_agregada),
       round(sum(a.avaluo_terreno) / sum(p.superficie_agregada)) valor_unitario
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.cod_comuna = '15108' 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
	   and a.rol = p.rol
 where s.simulacion = 10
   and p.tipo in ('RI', 'RP', 'BC')
   and p.superficie_agregada > 0
 group by 1, 2, 3, 4
 order by 1
  into outfile '/Users/Shared/vut_sim10.csv' 
fields terminated by ';' 
 lines terminated by '\n';
 