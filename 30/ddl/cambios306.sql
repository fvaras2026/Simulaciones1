insert into av30_catastro.linea (
    id_catastro,
    rol,
    tipo,
    num_linea,
    cod_destino_predio,
    cod_destino,
    superficie,
    cod_exencion,
    ano_construccion,
    cod_clase,
    cod_clase_bak,
    calidad,
    numero_piso,
    cod_condicion,
    sector,
    sector_bak,
    cod_ah,
    frente,
    fondo_ext,
    cod_excepcion,
    factor_altura,
    factor_corrector_terreno,
    factor_excepcion,
    factor_frente_fondo,
    factor_guia_terreno,
    factor_superficie,
    factor_rebaja_camino,
    factor_comuna,
    factor_condicion,
    factor_corrector_comercial,
    factor_depreciacion,
    factor_guia_comercial,
    factor_otros,
    avaluo
)
select 
    id_catastro,
    rol,
    tipo,
    num_linea,
    cod_destino_predio,
    cod_destino,
    superficie,
    cod_exencion,
    ano_construccion,
    cod_clase,
    cod_clase_bak,
    calidad,
    numero_piso,
    cod_condicion,
    sector,
    sector_bak,
    cod_ah,
    frente,
    fondo_ext,
    cod_excepcion,
    factor_altura,
    factor_corrector_terreno,
    factor_excepcion,
    factor_frente_fondo,
    factor_guia_terreno,
    factor_superficie,
    factor_rebaja_camino,
    factor_comuna,
    factor_condicion,
    factor_corrector_comercial,
    factor_depreciacion,
    factor_guia_comercial,
    factor_otros,
    avaluo
  from av30_catastro.linea_bak
 where id_catastro = 26;

-- 07/04/2026

alter table av30_proceso.eac
    add exencion_habitacional decimal(20),
    add monto_cambio_tasa_habitacional decimal(20),
    add exencion_agricola decimal(20),
    add tasa_habitacional_tramo1 decimal(5,3),
    add tasa_habitacional_tramo2 decimal(5,3),
    add tasa_no_habitacional decimal(5,3),
    add tasa_agricola decimal(5,3);

alter table av30_result.predio 
    add tasa_vig_tramo1 decimal(5,3),
    add tasa_vig_tramo2 decimal(5,3),
    add tasa_sim_tramo1 decimal(5,3),
    add tasa_sim_tramo2 decimal(5,3);

-- 09/04/2026

select cmn.cod_direccion_regional,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       l.num_linea,
       coalesce(l.factor_superficie, 1) as factor_superficie_vig,
       coalesce(lt.factor_superficie, 1) as factor_superficie_sim
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.cod_comuna = '04201'
  join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna 
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = p.rol
       and l.tipo = 'TN'
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo 
       and ls.rol = p.rol
       and ls.tipo = 'TN'
       and ls.num_linea = l.num_linea 
  left join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo 
       and lt.rol = p.rol
       and lt.num_linea = l.num_linea 
 where s.eac = '17'
   and s.simulacion = 109
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/sim109_coef_superficie.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 10/04/2026

insert into av30_proceso.param_compuesto(
    nombre,
    fecha_creacion,
    eac,
    activo,
    descripcion
) values (
    'factor_superficie',
    now(),
    '17',
    0,
    'a=0, b=-0.5(H),-0.25(NH)'
);

insert into av30_param_terreno.factor_superficie_funcion (
    id_param,
    cod_destino,
    base,
    exponente
) values (
    608,
    '*',
    0,
    -0.25
);

select s.id,
       s.simulacion,
       s.descripcion,
       s.id_param_factor_superficie,
       pc.descripcion,
       pp.exponente_calculo_coef_superficie,
       pp.min_coef_superficie 
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso 
  left join av30_proceso.param_compuesto pc 
        on pc.id = s.id_param_factor_superficie 
 where s.eac = '17'
   and s.simulacion in (68, 109, 111, 112, 113)
 order by s.simulacion;

-- # factor superficie
select s.id,
       s.simulacion,
       s.descripcion,
       s.id_param_factor_superficie,
       count(*)
  from av30_proceso.proceso s
  join av30_simulacion.linea_terreno t 
        on t.id_proceso = s.id_avaluo 
       and t.factor_superficie <> 1
 where s.eac = '17'
   and s.simulacion in (109, 113)
 group by 1, 2, 3, 4
 order by s.simulacion;

-- valores de avaluo y otros
select s.id,
       s.simulacion,
       s.descripcion,
       -- s.id_param_factor_superficie,
       count(*),
       -- sum(round(p.avaluo_terreno * 1.267527)) avaluo_terreno_vigente,
       sum(a.avaluo_terreno) as av_terreno,
       sum(a.avaluo_terreno) / sum(round(p.avaluo_terreno * 1.267527)) - 1 as var_av_terreno,
       sum(a.avaluo) / sum(round(p.avaluo * 1.267527)) - 1 as var_av_total,
       sum(case when p.cod_destino = 'H' then a.avaluo_terreno else 0 end) 
       / sum(case when p.cod_destino = 'H' then round(p.avaluo_terreno * 1.267527) else 0 end) - 1 as var_av_terreno_hab,
       sum(case when p.cod_destino = 'H' then a.avaluo else 0 end) 
       / sum(case when p.cod_destino = 'H' then round(p.avaluo * 1.267527) else 0 end) - 1 as var_av_total_hab
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
 where s.eac = '17'
   and s.simulacion in (68, 109, 111, 112, 113)
 group by 1, 2, 3
 order by s.simulacion;

-- 14/04/2026

select cmn.cod_direccion_regional,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       l.num_linea,
       coalesce(ls.cod_ah, ''),
       vt.superficie_maxima,
       l.superficie,
       p.superficie_agregada,
       coalesce(l.factor_superficie, 1) as factor_superficie_vig,
       coalesce(lt.factor_superficie, 1) as factor_superficie_sim,
       a.avaluo_terreno,
       a.avaluo_construccion,
       coalesce(a.avaluo_bienes_comunes_terreno, 0) avaluo_bc_terreno,
       coalesce(a.avaluo_bienes_comunes_construccion, 0) avaluo_bc_construccion,
       a.avaluo
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.cod_comuna = '04201' -- Ovalle
  join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = p.rol
       and l.tipo = 'TN'
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo 
       and ls.rol = p.rol
       and ls.tipo = 'TN'
       and ls.num_linea = l.num_linea 
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo 
       and lt.rol = p.rol
       and lt.num_linea = l.num_linea 
  join av30_param_terreno.valor_terreno vt 
        on vt.id_param = s.id_param_valor_terreno 
       and vt.cod_comuna = p.cod_comuna
       and vt.cod_ah = ls.cod_ah 
 where s.eac = '17'
   and s.simulacion = 115
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/sim115_coef_superficie.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 15/04/2026

select 'direccion_regional',
       'comuna',
       'manzana',
       'predio',
       'rol_CNP',
       'linea',
       'area_homogenea',
       'superficie_maxima',
       'superficie_linea',
       'superficie_predio',
       'factor_superficie_vigente',
       'factor_superficie_simulacion',
       'avaluo_terreno',
       'avaluo_construccion',
       'avaluo_bc_terreno',
       'avaluo_bc_construccion',
       'avaluo_total'
 union all
select cmn.cod_direccion_regional,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       l.num_linea,
       coalesce(ls.cod_ah, ''),
       vt.superficie_maxima,
       l.superficie,
       p.superficie_agregada,
       coalesce(l.factor_superficie, 1) as factor_superficie_vig,
       coalesce(lt.factor_superficie, 1) as factor_superficie_sim,
       a.avaluo_terreno,
       a.avaluo_construccion,
       coalesce(a.avaluo_bienes_comunes_terreno, 0) avaluo_bc_terreno,
       coalesce(a.avaluo_bienes_comunes_construccion, 0) avaluo_bc_construccion,
       a.avaluo
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.cod_comuna = '04201'
  join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = p.rol
       and l.tipo = 'TN'
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo 
       and ls.rol = p.rol
       and ls.tipo = 'TN'
       and ls.num_linea = l.num_linea 
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo 
       and lt.rol = p.rol
       and lt.num_linea = l.num_linea 
  join av30_param_terreno.valor_terreno vt 
        on vt.id_param = s.id_param_valor_terreno 
       and vt.cod_comuna = p.cod_comuna
       and vt.cod_ah = ls.cod_ah 
 where s.eac = '17'
   and s.simulacion = 114
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/sim114_coef_superficie.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 20/04/2026

call avaluo30.cat_insert('17',                          # EAC
                         '2026-04-20 00:00:00',         # fecha catastro
                         20261,                         # moneda giro
                         20261,                         # moneda simulacion
                         266341,                        # monto exencion plenos derechos  
                         'catastro no agrícola 20-abr-2026'    # nombre catastro
);
