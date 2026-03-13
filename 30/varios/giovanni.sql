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

-- 06/03/2026:

create table avaluo30.tramo_avaluo_vigente (
    desde decimal(6) not null,
    hasta decimal(6),
    primary key (desde)
);

create table avaluo30.tramo_variacion_avaluo (
    desde decimal(8,1) not null,
    hasta decimal(8,1),
    primary key (desde)
);

select 'id_proceso',
       'simulacion',
       'rol',
       'rol_cnp',
       'eac_base',
       'tipo',
       'tipo_sne',
       'tipo_camino',
       'distancia_a_camino',
       'rol_padre',
       'num_lineas_terreno',
       'num_lineas_construccion',
       'cod_comuna',
       'comuna',
       'sector',
       'cod_clase',
       'cod_direccion_regional',
       'direccion_regional',
       'anulacion_sobretasa',
       'tipo_abandono',
       'fin_periodo',
       'cod_ah_anterior',
       'cod_ah',
       'factor_altura',
       'cod_excepcion',
       'excepcion',
       'factor_excepcion',
       'factor_frente_fondo',
       'factor_superficie',
       'factor_ah',
       'factor_guia_terreno',
       'factor_corrector_terreno',
       'factor_rebaja_camino',
       'valor_unitario_terreno',
       'manzana',
       'num_predio',
       'cod_destino',
       'destino',
       'cod_ubicacion_anterior',
       'cod_ubicacion',
       'superficie',
       'ano_vigencia_desde',
       'ano_vigencia_hasta',
       'vigencia_futura',
       'piso_maximo',
       'cod_exencion',
       'ano_exencion',
       'factor_exencion',
       'tasa_menor_anterior',
       'tasa_mayor_anterior',
       'tasa_menor',
       'tasa_mayor',
       'avaluo_terreno_anterior',
       'avaluo_construccion_anterior',
       'avaluo_total_anterior',
       'rango_avaluo',
       'avaluo_exento_anterior',
       'ipc_avaluo_exento_anterior',
       'avaluo_terreno',
       'avaluo_construccion_patronal',
       'avaluo_construccion_no_patronal',
       'avaluo_construccion',
       'avaluo_global',
       'factor_avaluo_global',
       'avaluo_partes',
       'avaluo_bienes_comunes',
       'bc1_rol',
       'bc1_factor_prorrateo',
       'bc1_avaluo',
       'bc2_rol',
       'bc2_factor_prorrateo',
       'bc2_avaluo',
       'avaluo_total',
       'rango_variacion_avaluo',
       'avaluo_muestra',
       'avaluo_exento_comuna',
       'avaluo_exento_factor',
       'avaluo_exento_lineas',
       'avaluo_exento_partes',
       'avaluo_exento_destino',
       'avaluo_exento',
       'cuota_neta_anterior',
       'cuota_sobretasa_anterior',
       'cuota_adicional_anterior',
       'cuota_anterior',
       'cuota_comparacion',
       'cuota_base',
       'cuota_sin_benef_alza_gradual',
       'neta1',
       'adicional1',
       'sobretasa1',
       'cuota1',
       'concepto1',
       'neta2',
       'adicional2',
       'sobretasa2',
       'cuota2',
       'neta3',
       'adicional3',
       'sobretasa3',
       'cuota3',
       'neta4',
       'adicional4',
       'sobretasa4',
       'cuota4',
       'neta5',
       'adicional5',
       'sobretasa5',
       'cuota5',
       'neta6',
       'adicional6',
       'sobretasa6',
       'cuota6',
       'neta7',
       'adicional7',
       'sobretasa7',
       'cuota7',
       'neta8',
       'adicional8',
       'sobretasa8',
       'cuota8',
       'ipc_hasta_eac'
 union all
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       coalesce(tca.nombre, ''),
       coalesce(p.distancia_a_camino, ''),
       coalesce(p.rol_padre, ''),
       coalesce(pe.num_lineas_terreno, ''),
       coalesce(pe.num_lineas_construccion, ''),
       p.cod_comuna,
       cmn.nombre as comuna,
       coalesce(pe.sector, ''),
       coalesce(pe.cod_clase, ''),
       cmn.cod_direccion_regional,
       dre.nombre as direccion_regional,
       coalesce(p.anulacion_sobretasa, ''),
       coalesce(p.tipo_abandono, ''),
       coalesce(p.fin_periodo, ''),
       coalesce(pet.cod_ah, '') cod_ah_anterior,
       coalesce(lss.cod_ah, '') cod_ah,
       coalesce(pse.factor_altura, ''),
       coalesce(lss.cod_excepcion, ''),
       coalesce(concat(lss.cod_excepcion, ' - ', coalesce(cex.nombre, ' ')), '') as excepcion,
       coalesce(pse.factor_excepcion, ''),
       coalesce(pse.factor_frente_fondo, ''),
       coalesce(pse.factor_superficie, ''),
       '' as factor_ah,
       coalesce(pse.factor_guia_terreno, ''),
       coalesce(pse.factor_corrector_terreno, ''),
       coalesce(frc.factor, ''), -- factor rebaja camino (aun no cargamos av30_simulacion_ext.predio)
       coalesce(pse.valor_unitario, ''),
       coalesce(p.manzana, ''),
       coalesce(p.num_predio, ''),
       coalesce(p.cod_destino, ''),
       coalesce(d.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion_anterior,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, 0),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       -- TODO: usar parametro param_proceso.calcula_piso_maximo para ver de donde obtener el piso maximo
       -- coalesce(p.piso_maximo, ''),
       coalesce(pm.piso_maximo, ''),
       coalesce(ef.cod_exencion, ''),
       coalesce(ef.ano_exencion, ''),
       coalesce(ef.factor_exencion, ''),
       case when p.cod_destino = 'H' then tvh1.tasa else tv1.tasa end as tasa_vigente_1,
       case when p.cod_destino = 'H' then tvh2.tasa else tv2.tasa end as tasa_vigente_2,
       case when p.cod_destino = 'H' then  th1.tasa else  t1.tasa end as tasa_1,
       case when p.cod_destino = 'H' then  th2.tasa else  t2.tasa end as tasa_2,
       case when p.ano_vigencia_desde <= eac.ano 
           then round(coalesce(p.avaluo_terreno, 0) 
                      * coalesce(ipc_vigente.factor_actualizacion, 1.0))
           else 0 
       end avv_terreno,
       case when p.ano_vigencia_desde <= eac.ano 
           then round(coalesce(p.avaluo_construccion, 0)
                      * coalesce(ipc_vigente.factor_actualizacion, 1.0))
           else 0 
       end avv_construccion,
       case when p.ano_vigencia_desde <= eac.ano 
           then round(coalesce(p.avaluo, 0)
                      * coalesce(ipc_vigente.factor_actualizacion, 1.0))
           else 0 
       end avv_avaluo,
       concat('', tav.desde, ' - ', tav.hasta) as rango_avaluo,
       case when p.ano_vigencia_desde <= eac.ano 
           then round(coalesce(p.avaluo_exento_dw, 0) 
                      * coalesce(ipc_av_ex_vigente.factor_actualizacion, 1.0))
           else 0 
       end avv_exento,
       case when p.moneda_avaluo_exento_dw = eac.moneda 
           then 1.0 
           else coalesce(ipc_av_ex_vigente.factor_actualizacion, '') 
       end as ipc_avaluo_exento_anterior,
       coalesce(a.avaluo_terreno, ''),
       coalesce(al.avaluo_construccion_patronal, ''),
       coalesce(al.avaluo_construccion_no_patronal, ''),
       coalesce(a.avaluo_construccion, ''),
       coalesce(a.avaluo_global, ''),
       coalesce(a.factor_avaluo_global, ''),
       coalesce(a.avaluo_partes, ''),
       coalesce(a.avaluo_bienes_comunes, ''),
       coalesce(bc1.rol_bien_comun, '') as bc1_rol,
       coalesce(bc1.factor_prorrateo, 0) as bc1_factor_prorrateo,
       coalesce(round(bc1.factor_prorrateo * b1a.avaluo), 0) as bc1_avaluo,
       coalesce(bc2.rol_bien_comun, '') as bc2_rol,
       coalesce(bc2.factor_prorrateo, 0) as bc2_factor_prorrateo,
       coalesce(round(bc2.factor_prorrateo * b2a.avaluo), 0) as bc2_avaluo,
       coalesce(a.avaluo, ''),
       concat('', tva.desde, ' - ', tva.hasta) as rango_avaluo,
       coalesce(mu.valor, ''),
       coalesce(e.avaluo_exento_comuna, ''),
       coalesce(e.avaluo_exento_factor, ''),
       coalesce(e.avaluo_exento_linea, ''),
       coalesce(e.avaluo_exento_partes, ''),
       coalesce(e.avaluo_exento_destino, ''),
       coalesce(e.avaluo_exento, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.neta else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.sobretasa else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.adicional else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.total else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_comparacion else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_base else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cs.cuota_semestral else 0 end, ''),
       coalesce(cs1.neta, ''),
       coalesce(cs1.adicional, ''),
       coalesce(cs1.sobretasa, ''),
       coalesce(cs1.total, ''),
       coalesce(cs1.concepto, ''),
       coalesce(cs2.neta, ''),
       coalesce(cs2.adicional, ''),
       coalesce(cs2.sobretasa, ''),
       coalesce(cs2.total, ''),
       coalesce(cs3.neta, ''),
       coalesce(cs3.adicional, ''),
       coalesce(cs3.sobretasa, ''),
       coalesce(cs3.total, ''),
       coalesce(cs4.neta, ''),
       coalesce(cs4.adicional, ''),
       coalesce(cs4.sobretasa, ''),
       coalesce(cs4.total, ''),
       coalesce(cs5.neta, ''),
       coalesce(cs5.adicional, ''),
       coalesce(cs5.sobretasa, ''),
       coalesce(cs5.total, ''),
       coalesce(cs6.neta, ''),
       coalesce(cs6.adicional, ''),
       coalesce(cs6.sobretasa, ''),
       coalesce(cs6.total, ''),
       coalesce(cs7.neta, ''),
       coalesce(cs7.adicional, ''),
       coalesce(cs7.sobretasa, ''),
       coalesce(cs7.total, ''),
       coalesce(cs8.neta, ''),
       coalesce(cs8.adicional, ''),
       coalesce(cs8.sobretasa, ''),
       coalesce(cs8.total, ''),
       coalesce(ipc_vigente.factor_actualizacion, 1.0) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '01101'
  left join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = s.id_catastro
       and pm.rol = p.rol 
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  left join av30_muestras.muestra mu
        on mu.rol = p.rol
  left join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = s.id_avaluo
       and al.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = s.id_avaluo
       and ef.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_param_suelo.tipo_camino_map tcm
        on tcm.codigo1 = p.tipo_camino
  left join av30_param_suelo.tipo_camino tca
        on tca.codigo = tcm.codigo2
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_catastro_ext.predio_terreno prt -- predio catastro, data adicional terreno
        on prt.id_catastro = s.id_catastro
       and prt.rol = p.rol
  left join av30_catastro.linea pet -- linea catastro, con superficie maxima
        on pet.id_catastro = s.id_catastro
       and pet.rol = prt.rol_superficie_maxima
       and pet.tipo_terreno = 1
       and pet.num_linea = prt.num_linea_superficie_maxima
  left join av30_simulacion.linea_terreno pse -- linea terreno simulacion, con superficie maxima
        on pse.id_proceso = ps.id_proceso
       and pse.rol = prt.rol_superficie_maxima
       and pse.num_linea = prt.num_linea_superficie_maxima
  left join av30_simulacion.linea lss -- linea simulacion, con superficie maxima
        on lss.id_proceso = ps.id_proceso
       and lss.rol = prt.rol_superficie_maxima
       and lss.tipo_terreno = 1
       and lss.num_linea = prt.num_linea_superficie_maxima
  left join av30_general.caso_excepcional cex
        on cex.codigo = '0'  -- TODO: reponer pe.cod_excepcion en lugar de 0
  left join av30_catastro.bien_comun bc1
        on bc1.id_catastro = s.id_catastro
       and bc1.rol_predio = p.rol
  left join av30_catastro.predio b1
        on b1.id_catastro = s.id_catastro
       and b1.rol = bc1.rol_bien_comun
       and b1.tipo = 'BC'
  left join av30_simulacion.predio_avaluo b1a
        on b1a.id_proceso = s.id_avaluo
       and b1a.rol = bc1.rol_bien_comun
  left join av30_catastro.bien_comun bc1p
        on bc1p.id_catastro = s.id_catastro
       and bc1p.rol_predio = p.rol
       and bc1p.rol_bien_comun < bc1.rol_bien_comun
  left join av30_catastro.bien_comun bc2
        on bc2.id_catastro = s.id_catastro
       and bc2.rol_predio = p.rol
       and bc2.rol_bien_comun > bc1.rol_bien_comun
  left join av30_catastro.predio b2
        on b2.id_catastro = s.id_catastro
       and b2.rol = bc2.rol_bien_comun
       and b2.tipo = 'BC'
  left join av30_simulacion.predio_avaluo b2a
        on b2a.id_proceso = s.id_avaluo
       and b2a.rol = bc2.rol_bien_comun
  left join av30_catastro.bien_comun bc2p
        on bc2p.id_catastro = s.id_catastro
       and bc2p.rol_predio = p.rol
       and bc2p.rol_bien_comun <> bc1.rol_bien_comun
       and bc2p.rol_bien_comun < bc2.rol_bien_comun
  left join av30_proceso.tasas_eac tv1
        on tv1.eac = p.eac_base
       and tv1.cod_destino = '*'
       and tv1.tasa > 0
       and tv1.avaluo_hasta is not null
  left join av30_proceso.tasas_eac tvh1
        on tvh1.eac = p.eac_base
       and tvh1.cod_destino = 'H'
       and tvh1.tasa > 0
       and tvh1.avaluo_hasta is not null
  left join av30_proceso.tasas_eac tv2
        on tv2.eac = p.eac_base
       and tv2.cod_destino = '*'
       and tv2.tasa > 0
       and tv2.avaluo_hasta is null
  left join av30_proceso.tasas_eac tvh2
        on tvh2.eac = p.eac_base
       and tvh2.cod_destino = 'H'
       and tvh2.tasa > 0
       and tvh2.avaluo_hasta is null
  left join av30_simulacion.tasas t1
        on t1.id_proceso = s.id
       and t1.cod_destino = '*'
       and t1.tasa > 0
       and t1.avaluo_hasta is not null
  left join av30_simulacion.tasas th1
        on th1.id_proceso = s.id
       and th1.cod_destino = 'H'
       and th1.tasa > 0
       and th1.avaluo_hasta is not null
  left join av30_simulacion.tasas th2
        on th2.id_proceso = s.id
       and th2.cod_destino = 'H'
       and th2.tasa > 0
       and th2.avaluo_hasta is null
  left join av30_simulacion.tasas t2
        on t2.id_proceso = s.id
       and t2.cod_destino = '*'
       and t2.tasa > 0
       and t2.avaluo_hasta is null
  left join av30_simulacion.cuota_base cbs
        on cbs.id_proceso = s.id
       and cbs.rol = p.rol
  left join av30_simulacion.cuota_sag cs
        on cs.id_proceso = s.id
       and cs.rol = p.rol
  left join av30_simulacion.cuota_semestral cs1
        on cs1.id_proceso = s.id
       and cs1.rol = p.rol
       and cs1.cuota = 1
       and coalesce(cs1.es_futuro, 0) = 0
  left join av30_simulacion.cuota_semestral cs2
        on cs2.id_proceso = s.id
       and cs2.rol = p.rol
       and cs2.cuota = 2
       and coalesce(cs2.es_futuro, 0) = 0
  left join av30_simulacion.cuota_semestral cs3
        on cs3.id_proceso = s.id
       and cs3.rol = p.rol
       and cs3.cuota = 3
       and coalesce(cs3.es_futuro, 0) = 0
  left join av30_simulacion.cuota_semestral cs4
        on cs4.id_proceso = s.id
       and cs4.rol = p.rol
       and cs4.cuota = 4
       and coalesce(cs4.es_futuro, 0) = 0
  left join av30_simulacion.cuota_semestral cs5
        on cs5.id_proceso = s.id
       and cs5.rol = p.rol
       and cs5.cuota = 5
       and coalesce(cs5.es_futuro, 0) = 0
  left join av30_simulacion.cuota_semestral cs6
        on cs6.id_proceso = s.id
       and cs6.rol = p.rol
       and cs6.cuota = 6
       and coalesce(cs6.es_futuro, 0) = 0
  left join av30_simulacion.cuota_semestral cs7
        on cs7.id_proceso = s.id
       and cs7.rol = p.rol
       and cs7.cuota = 7
       and coalesce(cs7.es_futuro, 0) = 0
  left join av30_simulacion.cuota_semestral cs8
        on cs8.id_proceso = s.id
       and cs8.rol = p.rol
       and cs8.cuota = 8
       and coalesce(cs8.es_futuro, 0) = 0
  left join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
       and cc.activo = 1
  left join av30_catastro.cuota c01
        on c01.id_catastro_cuota = cc.id
       -- and c01.rol = coalesce(rcc.rol_actual, p.rol)
       and c01.rol = p.rol
       and c01.num_cuota = 1
       and coalesce(cs1.es_futuro, 0) = 0
  left join av30_simulacion.predio_factor frc
        on frc.id_proceso = s.id_avaluo
       and frc.rol = p.rol
       and frc.cod_factor = 'RECAM'
  left join av30_general.cambio_moneda ipc_vigente -- cambio moneda desde eac base a eac
        on ipc_vigente.moneda1 = eab.moneda
       -- se usa moneda de la simulacion y no del EAC, puede haber cambiado el semestre
       -- and ipc_vigente.moneda2 = eac.moneda
       and ipc_vigente.moneda2 = pp.moneda_simulacion
  left join av30_general.cambio_moneda ipc_av_ex_vigente
        on ipc_av_ex_vigente.moneda1 = coalesce(p.moneda_avaluo_exento_dw, eab.moneda)
       -- se usa moneda de la simulacion y no del EAC, puede haber cambiado el semestre
       -- and ipc_av_ex_vigente.moneda2 = eac.moneda
       and ipc_av_ex_vigente.moneda2 = pp.moneda_simulacion
  left join avaluo30.tramo_avaluo_vigente tav 
        on p.ano_vigencia_desde <= eac.ano
       and tav.desde * 1000000 <= p.avaluo * coalesce(ipc_vigente.factor_actualizacion, 1.0)
       and p.avaluo * coalesce(ipc_vigente.factor_actualizacion, 1.0) < tav.hasta * 1000000
  left join avaluo30.tramo_variacion_avaluo tva 
        on p.ano_vigencia_desde <= eac.ano
       and tva.desde <= a.avaluo / p.avaluo * coalesce(ipc_vigente.factor_actualizacion, 1.0) - 1
       and a.avaluo / p.avaluo * coalesce(ipc_vigente.factor_actualizacion, 1.0) - 1 < tva.hasta
 where s.eac = '17'
   and s.simulacion = 68
   and bc1p.rol_bien_comun is null
   and bc2p.rol_bien_comun is null
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/predios_68_gm.csv' 
fields terminated by ';' 
 lines terminated by '\n';

insert into av30_param_construccion.factor_construccion_altura(
       id_param,
       cod_clase,
       calidad,
       piso_desde,
       piso_hasta,
       factor
)
select 598,
       fca.cod_clase,
       fca.calidad,
       fp.piso,
       fp.piso,
       fp.factor
  from avaluo30.factor_pisos fp
  join av30_param_construccion.factor_construccion_altura fca 
        on fca.id_param = 509
 where fp.piso <= 44;

insert into av30_param_construccion.factor_construccion_altura(
       id_param,
       cod_clase,
       calidad,
       piso_desde,
       piso_hasta,
       factor
)
select 598,
       fca.cod_clase,
       fca.calidad,
       45,
       62,
       2.2
  from av30_param_construccion.factor_construccion_altura fca 
 where fca.id_param = 509;

-- 09/03/2026

select 'id_proceso',
       'simulacion',
       'rol',
       'rol_cnp',
       'eac_base',
       'tipo',
       'tipo_sne',
       'tipo_camino',
       'distancia_a_camino',
       'rol_padre',
       'num_lineas_terreno',
       'num_lineas_construccion',
       'cod_comuna',
       'comuna',
       'sector',
       'cod_clase',
       'cod_direccion_regional',
       'direccion_regional',
       'anulacion_sobretasa',
       'tipo_abandono',
       'fin_periodo',
       'cod_ah_anterior',
       'cod_ah',
       'factor_altura',
       'cod_excepcion',
       'excepcion',
       'factor_excepcion',
       'factor_frente_fondo',
       'factor_superficie',
       'factor_ah',
       'factor_guia_terreno',
       'factor_corrector_terreno',
       'valor_unitario_terreno',
       'manzana',
       'num_predio',
       'cod_destino',
       'destino',
       'cod_ubicacion_anterior',
       'cod_ubicacion',
       'superficie',
       'ano_vigencia_desde',
       'ano_vigencia_hasta',
       'vigencia_futura',
       'piso_maximo',
       'cod_exencion',
       'ano_exencion',
       'factor_exencion',
       'avaluo_terreno_anterior',
       'avaluo_construccion_anterior',
       'avaluo_total_anterior',
       'rango_avaluo',
       'avaluo_exento_anterior',
       'ipc_avaluo_exento_anterior',
       'avaluo_terreno',
       'avaluo_construccion_patronal',
       'avaluo_construccion_no_patronal',
       'avaluo_construccion',
       'avaluo_global',
       'factor_avaluo_global',
       'avaluo_partes',
       'avaluo_bienes_comunes',
       'bc1_rol',
       'bc1_factor_prorrateo',
       'bc1_avaluo',
       'bc2_rol',
       'bc2_factor_prorrateo',
       'bc2_avaluo',
       'avaluo_total',
       'rango_variacion_avaluo',
       'avaluo_muestra',
       'avaluo_exento_comuna',
       'avaluo_exento_factor',
       'avaluo_exento_lineas',
       'avaluo_exento_partes',
       'avaluo_exento_destino',
       'avaluo_exento',
       'cuota_neta_anterior',
       'cuota_sobretasa_anterior',
       'cuota_adicional_anterior',
       'cuota_anterior',
       'cuota_comparacion',
       'cuota_base',
       'cuota_sin_benef_alza_gradual',
       'neta1',
       'adicional1',
       'sobretasa1',
       'cuota1',
       'concepto1',
       'ipc_hasta_eac'
 union all
select s.id as id_simulacion,
       round(cast(s.simulacion as signed)) as simulacion,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       coalesce(tca.nombre, ''),
       coalesce(p.distancia_a_camino, ''),
       coalesce(p.rol_padre, ''),
       coalesce(pe.num_lineas_terreno, ''),
       coalesce(pe.num_lineas_construccion, ''),
       p.cod_comuna,
       cmn.nombre as comuna,
       coalesce(pe.sector, ''),
       coalesce(pe.cod_clase, ''),
       cmn.cod_direccion_regional,
       dre.nombre as direccion_regional,
       coalesce(p.anulacion_sobretasa, ''),
       coalesce(p.tipo_abandono, ''),
       coalesce(p.fin_periodo, ''),
       coalesce(pet.cod_ah, '') cod_ah_anterior,
       coalesce(lss.cod_ah, '') cod_ah,
       coalesce(pse.factor_altura, ''),
       coalesce(lss.cod_excepcion, ''),
       coalesce(concat(lss.cod_excepcion, ' - ', coalesce(cex.nombre, ' ')), '') as excepcion,
       coalesce(pse.factor_excepcion, ''),
       coalesce(pse.factor_frente_fondo, ''),
       coalesce(pse.factor_superficie, ''),
       '' as factor_ah,
       coalesce(pse.factor_guia_terreno, ''),
       coalesce(pse.factor_corrector_terreno, ''),
       coalesce(pse.valor_unitario, ''),
       coalesce(p.manzana, ''),
       coalesce(p.num_predio, ''),
       coalesce(p.cod_destino, ''),
       coalesce(d.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion_anterior,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, 0),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       -- TODO: usar parametro param_proceso.calcula_piso_maximo para ver de donde obtener el piso maximo
       -- coalesce(p.piso_maximo, ''),
       coalesce(pm.piso_maximo, ''),
       coalesce(ef.cod_exencion, ''),
       coalesce(ef.ano_exencion, ''),
       coalesce(ef.factor_exencion, ''),
       case when p.ano_vigencia_desde <= eac.ano 
           then round(coalesce(p.avaluo_terreno, 0) 
                      * coalesce(ipc_vigente.factor_actualizacion, 1.0))
           else 0 
       end avv_terreno,
       case when p.ano_vigencia_desde <= eac.ano 
           then round(coalesce(p.avaluo_construccion, 0)
                      * coalesce(ipc_vigente.factor_actualizacion, 1.0))
           else 0 
       end avv_construccion,
       case when p.ano_vigencia_desde <= eac.ano 
           then round(coalesce(p.avaluo, 0)
                      * coalesce(ipc_vigente.factor_actualizacion, 1.0))
           else 0 
       end avv_avaluo,
       concat('', tav.desde, ' - ', tav.hasta) as rango_avaluo,
       case when p.ano_vigencia_desde <= eac.ano 
           then round(coalesce(p.avaluo_exento_dw, 0) 
                      * coalesce(ipc_av_ex_vigente.factor_actualizacion, 1.0))
           else 0 
       end avv_exento,
       case when p.moneda_avaluo_exento_dw = eac.moneda 
           then 1.0 
           else coalesce(ipc_av_ex_vigente.factor_actualizacion, '') 
       end as ipc_avaluo_exento_anterior,
       coalesce(case when p.rol = '011010342000085' then a68.avaluo_terreno else a.avaluo_terreno end, ''),
       coalesce(al.avaluo_construccion_patronal, ''),
       coalesce(al.avaluo_construccion_no_patronal, ''),
       coalesce(a.avaluo_construccion, ''),
       coalesce(a.avaluo_global, ''),
       coalesce(a.factor_avaluo_global, ''),
       coalesce(a.avaluo_partes, ''),
       coalesce(a.avaluo_bienes_comunes, ''),
       coalesce(bc1.rol_bien_comun, '') as bc1_rol,
       coalesce(bc1.factor_prorrateo, 0) as bc1_factor_prorrateo,
       coalesce(round(bc1.factor_prorrateo * b1a.avaluo), 0) as bc1_avaluo,
       coalesce(bc2.rol_bien_comun, '') as bc2_rol,
       coalesce(bc2.factor_prorrateo, 0) as bc2_factor_prorrateo,
       coalesce(round(bc2.factor_prorrateo * b2a.avaluo), 0) as bc2_avaluo,
       coalesce(case when p.rol = '011010342000085' then a68.avaluo else a.avaluo end, ''),
       concat('', tva.desde, ' - ', tva.hasta) as rango_avaluo,
       coalesce(mu.valor, ''),
       coalesce(e.avaluo_exento_comuna, ''),
       coalesce(e.avaluo_exento_factor, ''),
       coalesce(e.avaluo_exento_linea, ''),
       coalesce(e.avaluo_exento_partes, ''),
       coalesce(e.avaluo_exento_destino, ''),
       coalesce(e.avaluo_exento, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.neta else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.sobretasa else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.adicional else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.total else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_comparacion else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_base else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cs.cuota_semestral else 0 end, ''),
       coalesce(cs1.neta, ''),
       coalesce(cs1.adicional, ''),
       coalesce(cs1.sobretasa, ''),
       coalesce(cs1.total, ''),
       coalesce(cs1.concepto, ''),
       coalesce(ipc_vigente.factor_actualizacion, 1.0) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.proceso s68
        on s68.eac = '17'
       and s68.simulacion = 68 
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
  left join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = s.id_catastro
       and pm.rol = p.rol 
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  join av30_simulacion.predio_avaluo a68
        on a68.id_proceso = s68.id_avaluo
       and a68.rol = p.rol
  left join av30_muestras.muestra mu
        on mu.rol = p.rol
  left join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = s.id_avaluo
       and al.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = s.id_avaluo
       and ef.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_param_suelo.tipo_camino_map tcm
        on tcm.codigo1 = p.tipo_camino
  left join av30_param_suelo.tipo_camino tca
        on tca.codigo = tcm.codigo2
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_catastro_ext.predio_terreno prt -- predio catastro, data adicional terreno
        on prt.id_catastro = s.id_catastro
       and prt.rol = p.rol
  left join av30_catastro.linea pet -- linea catastro, con superficie maxima
        on pet.id_catastro = s.id_catastro
       and pet.rol = prt.rol_superficie_maxima
       and pet.tipo_terreno = 1
       and pet.num_linea = prt.num_linea_superficie_maxima
  left join av30_simulacion.linea_terreno pse -- linea terreno simulacion, con superficie maxima
        on pse.id_proceso = case when p.rol = '011010342000085' then s68.id_avaluo else ps.id_proceso end
       and pse.rol = prt.rol_superficie_maxima
       and pse.num_linea = prt.num_linea_superficie_maxima
  left join av30_simulacion.linea lss -- linea simulacion, con superficie maxima
        on lss.id_proceso = case when p.rol = '011010342000085' then s68.id_avaluo else ps.id_proceso end
       and lss.rol = prt.rol_superficie_maxima
       and lss.tipo_terreno = 1
       and lss.num_linea = prt.num_linea_superficie_maxima
  left join av30_general.caso_excepcional cex
        on cex.codigo = '0'  -- TODO: reponer pe.cod_excepcion en lugar de 0
  left join av30_catastro.bien_comun bc1
        on bc1.id_catastro = s.id_catastro
       and bc1.rol_predio = p.rol
  left join av30_catastro.predio b1
        on b1.id_catastro = s.id_catastro
       and b1.rol = bc1.rol_bien_comun
       and b1.tipo = 'BC'
  left join av30_simulacion.predio_avaluo b1a
        on b1a.id_proceso = s.id_avaluo
       and b1a.rol = bc1.rol_bien_comun
  left join av30_catastro.bien_comun bc1p
        on bc1p.id_catastro = s.id_catastro
       and bc1p.rol_predio = p.rol
       and bc1p.rol_bien_comun < bc1.rol_bien_comun
  left join av30_catastro.bien_comun bc2
        on bc2.id_catastro = s.id_catastro
       and bc2.rol_predio = p.rol
       and bc2.rol_bien_comun > bc1.rol_bien_comun
  left join av30_catastro.predio b2
        on b2.id_catastro = s.id_catastro
       and b2.rol = bc2.rol_bien_comun
       and b2.tipo = 'BC'
  left join av30_simulacion.predio_avaluo b2a
        on b2a.id_proceso = s.id_avaluo
       and b2a.rol = bc2.rol_bien_comun
  left join av30_catastro.bien_comun bc2p
        on bc2p.id_catastro = s.id_catastro
       and bc2p.rol_predio = p.rol
       and bc2p.rol_bien_comun <> bc1.rol_bien_comun
       and bc2p.rol_bien_comun < bc2.rol_bien_comun
  left join av30_simulacion.cuota_base cbs
        on cbs.id_proceso = s.id
       and cbs.rol = p.rol
  left join av30_simulacion.cuota_sag cs
        on cs.id_proceso = s.id
       and cs.rol = p.rol
  left join av30_simulacion.cuota_semestral cs1
        on cs1.id_proceso = s.id
       and cs1.rol = p.rol
       and cs1.cuota = 1
       and coalesce(cs1.es_futuro, 0) = 0
  left join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
       and cc.activo = 1
  left join av30_catastro.cuota c01
        on c01.id_catastro_cuota = cc.id
       -- and c01.rol = coalesce(rcc.rol_actual, p.rol)
       and c01.rol = p.rol
       and c01.num_cuota = 1
       and coalesce(cs1.es_futuro, 0) = 0
  left join av30_general.cambio_moneda ipc_vigente -- cambio moneda desde eac base a eac
        on ipc_vigente.moneda1 = eab.moneda
       -- se usa moneda de la simulacion y no del EAC, puede haber cambiado el semestre
       -- and ipc_vigente.moneda2 = eac.moneda
       and ipc_vigente.moneda2 = pp.moneda_simulacion
  left join av30_general.cambio_moneda ipc_av_ex_vigente
        on ipc_av_ex_vigente.moneda1 = coalesce(p.moneda_avaluo_exento_dw, eab.moneda)
       -- se usa moneda de la simulacion y no del EAC, puede haber cambiado el semestre
       -- and ipc_av_ex_vigente.moneda2 = eac.moneda
       and ipc_av_ex_vigente.moneda2 = pp.moneda_simulacion
  left join avaluo30.tramo_avaluo_vigente tav 
        on p.ano_vigencia_desde <= eac.ano
       and tav.desde * 1000000 <= p.avaluo * coalesce(ipc_vigente.factor_actualizacion, 1.0)
       and p.avaluo * coalesce(ipc_vigente.factor_actualizacion, 1.0) < tav.hasta * 1000000
  left join avaluo30.tramo_variacion_avaluo tva 
        on p.ano_vigencia_desde <= eac.ano
       and tva.desde <= a.avaluo / p.avaluo * coalesce(ipc_vigente.factor_actualizacion, 1.0) - 1
       and a.avaluo / p.avaluo * coalesce(ipc_vigente.factor_actualizacion, 1.0) - 1 < tva.hasta
 where s.eac = '17'
   and s.simulacion in (68, 1068)
   and bc1p.rol_bien_comun is null
   and bc2p.rol_bien_comun is null
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/predios_68_1068_gm.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 12/03/2026

select 'direccion_regional',
       'destino',
       'desde_avaluo_vigente',
       'hasta_avaluo_vigente',
       'desde_razon_avaluo',
       'hasta_razon_avaluo',
       'frecuencia'
union all
select * from (
select dr.nombre dr,
       d.nombre destino,
       tav.desde desde_av,
       tav.hasta hasta_av,
       tva.desde desde_ra,
       tva.hasta hasta_ra,
       count(*) frec
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '01101'
  join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna 
  join av30_general.direccion_regional dr 
        on dr.codigo = cmn.cod_direccion_regional 
       -- and dr.nombre = 'ANTOFAGASTA'
  join av30_general.destino d 
        on d.codigo = p.cod_destino 
  join av30_proceso.eac eab 
        on eab.eac = p.eac_base
  join av30_general.cambio_moneda ipc
        on ipc.moneda1 = eab.moneda 
       and ipc.moneda2 = 20261
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  join avaluo30.tramo_avaluo_vigente tav
        on tav.desde * 1000000 <= round(p.avaluo * ipc.factor_actualizacion)
       and (tav.hasta is null or round(p.avaluo * ipc.factor_actualizacion) < tav.hasta * 1000000)
  join avaluo30.tramo_variacion_avaluo tva 
        on tva.desde <= a.avaluo / round(p.avaluo * ipc.factor_actualizacion)
       and (tva.hasta is null or a.avaluo / round(p.avaluo * ipc.factor_actualizacion) < tva.hasta)
 where s.eac = '17'
   and s.simulacion = 68
 group by 1, 2, 3, 4, 5, 6
 order by 1, 2, 3, 4, 5, 6) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/resumen_sim68.csv' 
fields terminated by ';' 
lines terminated by '\n';
