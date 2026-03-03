select count(*)
  from av30_catastro.catastro c
  join av30_catastro.predio p
        on p.id_catastro = c.id 
  join avaluo30.predio pr
        on pr.rol = p.rol_actual 
 where c.id = 26;

select pr.rol
  from avaluo30.predio pr
  join av30_catastro.catastro c
        on c.id = 26
  left join av30_catastro.predio p
        on p.id_catastro = c.id 
       and p.rol_actual = pr.rol
 where p.rol is null;

create table avaluo30.predio_giovanni_260226 (
    rol varchar(15) not null,
    comuna varchar(5),
    manzana varchar(5),
    predio varchar(5),
    rut int not null,
    dv varchar(1),
    derechos decimal(5,2),
    fojas varchar(20),
    numero varchar(20),
    ano_ins varchar(20),
    fecha_ins varchar(20),
    primary key (rol, rut)
);

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/giovanni_260226_2.csv'
into table avaluo30.predio_giovanni_260226
character set utf8
fields terminated by ','
lines terminated by '\r\n'
ignore 1 rows 
(
    rol,
    @comuna,
    @manzana,
    @predio,
    rut,
    @dv,
    derechos,
    @fojas,
    @numero,
    @ano_ins,
    @fecha_ins
)
set comuna = lpad(@comuna, 5, '0'),
    manzana = lpad(@manzana, 5, '0'),
    predio = lpad(@predio, 5, '0'),
    dv = nullif(trim(@dv), ''),
    fojas = nullif(trim(@fojas), ''),
    numero = nullif(trim(@numero), ''),
    ano_ins = nullif(trim(@ano_ins), ''),
    fecha_ins = nullif(trim(@fecha_ins), '');

update avaluo30.predio p
  join (
select p.rol,
       count(*) cnt,
       sum(l.superficie) superficie
  from av30_catastro.catastro c
  join av30_catastro.predio p
        on p.id_catastro = c.id 
  join avaluo30.predio pr
        on pr.rol = p.rol_actual 
  join av30_catastro.linea l
        on l.id_catastro = c.id 
       and l.rol = p.rol
       and l.tipo_construccion = 1
       and l.cod_clase not in ('P', 'OP', 'W')
 where c.id = 26
 group by 1) t on t.rol = p.rol 
   set p.num_lineas = t.cnt,
       p.superficie_construccion = t.superficie;

-- 02/03/2026

create table avaluo30.linea_construccion_avaluo (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    -- avaluo
    avaluo_alges decimal(20,0),
    avaluo_sii decimal(20,0),
    tipo varchar(1) as (case when avaluo_alges is not null then 'A' else 'S' end),
    avaluo_sii_usado decimal(20,0) as (case when avaluo_alges is null then avaluo_sii else 0 end),
    avaluo decimal(20,0) as (coalesce(avaluo_alges, avaluo_sii)),
    primary key (id_proceso, rol, num_linea)
);

create table avaluo30.predio_construccion_avaluo (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    -- avaluo
    num_lineas_alges int,
    num_lineas_sii int,
    avaluo_alges decimal(20,0) not null,
    avaluo_sii decimal(20,0) not null,
    avaluo_alges_bc decimal(20,0) not null,
    avaluo_sii_bc decimal(20,0) not null,
    avaluo decimal(20,0) as (avaluo_alges + avaluo_sii),
    avaluo_bc decimal(20,0) as (avaluo_alges_bc + avaluo_sii_bc),
    primary key (id_proceso, rol)
);

insert into avaluo30.linea_construccion_avaluo (
    id_proceso,
    rol,
    num_linea,
    avaluo_alges,
    avaluo_sii
)
select s.id,
       l.rol,
       l.num_linea,
       aml.avaluo avaluo_alges,
       a.avaluo avaluo_sii
  from av30_proceso.proceso s
  join av30_simulacion.linea l 
        on l.id_proceso = s.id_avaluo 
       and l.tipo_construccion = 1
  left join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  left join av30_simulacion.linea_avaluo_ml aml
        on aml.id_proceso = s.id_avaluo
       and aml.rol = l.rol
       and aml.num_linea = l.num_linea
 where s.eac = '17'
   and s.simulacion in (68, 96, 97); -- conjuntos muy grandes, lo hacemos por partes: =68, luego =96, luego =97

-- 03/03/2026:

select coalesce(pm.piso_maximo, p.piso_maximo) as piso_maximo,
       count(*),
       sum(coalesce(a96.avaluo_construccion, 0) + coalesce(a96.avaluo_bienes_comunes_construccion, 0)) as avaluo_construccion_96,
       sum(coalesce(a97.avaluo_construccion, 0) + coalesce(a97.avaluo_bienes_comunes_construccion, 0)) as avaluo_construccion_97,
       round(
           avg((coalesce(a96.avaluo_construccion, 0) + coalesce(a96.avaluo_bienes_comunes_construccion, 0))
               / 
               (coalesce(a97.avaluo_construccion, 0) + coalesce(a97.avaluo_bienes_comunes_construccion, 0))
              ),
           3) as avg_avaluo_construccion,
       round(
           sum(coalesce(a96.avaluo_construccion, 0) + coalesce(a96.avaluo_bienes_comunes_construccion, 0))
           / 
           sum(coalesce(a97.avaluo_construccion, 0) + coalesce(a97.avaluo_bienes_comunes_construccion, 0)),
           3) as avg_pond_avaluo_construccion
  from av30_proceso.proceso s96
  join av30_proceso.proceso s97
        on s97.eac = '17'
       and s97.simulacion = 97
  join av30_catastro.predio p
        on p.id_catastro = s96.id_catastro
       and p.tipo not in ('BC', 'PA')
       and p.ano_vigencia_desde <= 2026
  left join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = s96.id_catastro
       and pm.rol = p.rol
  join av30_simulacion.predio_avaluo a96
        on a96.id_proceso = s96.id_avaluo
       and a96.rol = p.rol
  join av30_simulacion.predio_avaluo a97
        on a97.id_proceso = s97.id_avaluo
       and a97.rol = p.rol
 where s96.eac = '17'
   and s96.simulacion = 96
 group by 1
 order by 1
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/sim96_sim97_nacional.csv' 
fields terminated by ';' 
lines terminated by '\n';

select dr.codigo, 
       dr.nombre,
       coalesce(pm.piso_maximo, p.piso_maximo) as piso_maximo,
       count(*),
       sum(coalesce(a96.avaluo_construccion, 0) + coalesce(a96.avaluo_bienes_comunes_construccion, 0)) as avaluo_construccion_96,
       sum(coalesce(a97.avaluo_construccion, 0) + coalesce(a97.avaluo_bienes_comunes_construccion, 0)) as avaluo_construccion_97,
       round(
           avg((coalesce(a96.avaluo_construccion, 0) + coalesce(a96.avaluo_bienes_comunes_construccion, 0))
               / 
               (coalesce(a97.avaluo_construccion, 0) + coalesce(a97.avaluo_bienes_comunes_construccion, 0))
              ),
           3) as avg_avaluo_construccion,
       round(
           sum(coalesce(a96.avaluo_construccion, 0) + coalesce(a96.avaluo_bienes_comunes_construccion, 0))
           / 
           sum(coalesce(a97.avaluo_construccion, 0) + coalesce(a97.avaluo_bienes_comunes_construccion, 0)),
           3) as avg_pond_avaluo_construccion
  from av30_proceso.proceso s96
  join av30_proceso.proceso s97
        on s97.eac = '17'
       and s97.simulacion = 97
  join av30_catastro.predio p
        on p.id_catastro = s96.id_catastro
       and p.tipo not in ('BC', 'PA')
       and p.ano_vigencia_desde <= 2026
  join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  join av30_general.direccion_regional dr 
        on dr.codigo = cmn.cod_direccion_regional
  left join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = s96.id_catastro
       and pm.rol = p.rol
  join av30_simulacion.predio_avaluo a96
        on a96.id_proceso = s96.id_avaluo
       and a96.rol = p.rol
  join av30_simulacion.predio_avaluo a97
        on a97.id_proceso = s97.id_avaluo
       and a97.rol = p.rol
 where s96.eac = '17'
   and s96.simulacion = 96
 group by 1, 2, 3
 order by 1, 2, 3
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/sim96_sim97_dr.csv' 
fields terminated by ';' 
lines terminated by '\n';

select dr.codigo, 
       dr.nombre,
       cmn.codigo,
       cmn.nombre,
       coalesce(pm.piso_maximo, p.piso_maximo) as piso_maximo,
       count(*),
       sum(coalesce(a96.avaluo_construccion, 0) + coalesce(a96.avaluo_bienes_comunes_construccion, 0)) as avaluo_construccion_96,
       sum(coalesce(a97.avaluo_construccion, 0) + coalesce(a97.avaluo_bienes_comunes_construccion, 0)) as avaluo_construccion_97,
       round(
           avg((coalesce(a96.avaluo_construccion, 0) + coalesce(a96.avaluo_bienes_comunes_construccion, 0))
               / 
               (coalesce(a97.avaluo_construccion, 0) + coalesce(a97.avaluo_bienes_comunes_construccion, 0))
              ),
           3) as avg_avaluo_construccion,
       round(
           sum(coalesce(a96.avaluo_construccion, 0) + coalesce(a96.avaluo_bienes_comunes_construccion, 0))
           / 
           sum(coalesce(a97.avaluo_construccion, 0) + coalesce(a97.avaluo_bienes_comunes_construccion, 0)),
           3) as avg_pond_avaluo_construccion
  from av30_proceso.proceso s96
  join av30_proceso.proceso s97
        on s97.eac = '17'
       and s97.simulacion = 97
  join av30_catastro.predio p
        on p.id_catastro = s96.id_catastro
       and p.tipo not in ('BC', 'PA')
       and p.ano_vigencia_desde <= 2026
  join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  join av30_general.direccion_regional dr 
        on dr.codigo = cmn.cod_direccion_regional
  left join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = s96.id_catastro
       and pm.rol = p.rol
  join av30_simulacion.predio_avaluo a96
        on a96.id_proceso = s96.id_avaluo
       and a96.rol = p.rol
  join av30_simulacion.predio_avaluo a97
        on a97.id_proceso = s97.id_avaluo
       and a97.rol = p.rol
 where s96.eac = '17'
   and s96.simulacion = 96
 group by 1, 2, 3, 4, 5
 order by 1, 2, 3, 4, 5
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/sim96_sim97_comuna.csv' 
fields terminated by ';' 
lines terminated by '\n';
