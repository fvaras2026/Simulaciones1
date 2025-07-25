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

-- 24/07/2025:

alter table av30_catastro.linea 
change column factor_superficie factor_superficie decimal(8,2) null;

alter table av30_catastro_ext.predio_terreno 
change column factor_superficie factor_superficie decimal(8,2) null;

alter table av30_param_terreno.factor_superficie 
change column factor factor decimal(8,2) not null;

alter table av30_simulacion.linea_terreno 
change column factor_superficie factor_superficie decimal(8,2) null;

alter table av30_simulacion_ext.predio_terreno 
change column factor_superficie factor_superficie decimal(8,2) null;
