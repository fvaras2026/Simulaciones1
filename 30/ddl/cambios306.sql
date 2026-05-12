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

-- 21/04/2026

alter table av30_simulacion.predio_avaluo
    add avaluo_lineas_construccion_m3 decimal(20,0);

alter table av30_simulacion.predio_avaluo_lineas
    add avaluo_construccion_m3 decimal(20,0);

update av30_simulacion.predio_avaluo_lineas a
  join av30_proceso.proceso p
        on p.id = a.id_proceso
  join (
select l.rol,
       sum(a.avaluo) avaluo
  from av30_proceso.proceso s
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.tipo_construccion = 1
  join av30_general.clase_definicion cm3
        on cm3.cod_clase = l.cod_clase
       and cm3.unidad = 'm3'
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id
       and a.rol = l.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.eac = '17'
   and s.simulacion = 68
 group by 1) t
        on a.rol = t.rol
   set a.avaluo_construccion_m3 = t.avaluo
 where p.eac = '17'
   and p.simulacion = 68;

update av30_simulacion.predio_avaluo a
  join av30_proceso.proceso s
        on s.id = a.id_proceso
  join av30_simulacion.predio_avaluo_lineas l
        on l.id_proceso = s.id 
       and l.rol = a.rol
       and l.avaluo_construccion_m3 > 0
   set a.avaluo_lineas_construccion_m3 = l.avaluo_construccion_m3
 where s.eac = '17'
   and s.simulacion = 68;

alter table av30_catastro.bien_comun
    add num_bien_comun mediumint;

UPDATE av30_catastro.bien_comun bc
  JOIN (
      SELECT id_catastro, rol_predio, MIN(rol_bien_comun) AS min_rol_bien_comun
        FROM av30_catastro.bien_comun
       WHERE id_catastro = 26
       GROUP BY id_catastro, rol_predio
  ) x
       ON x.id_catastro = bc.id_catastro
      AND x.rol_predio = bc.rol_predio
      AND x.min_rol_bien_comun = bc.rol_bien_comun
  SET bc.num_bien_comun = 1
WHERE bc.id_catastro = 26;

UPDATE av30_catastro.bien_comun bc
   SET bc.num_bien_comun = 2
 WHERE bc.id_catastro = 26
   and bc.num_bien_comun is null;

update av30_result.predio rp
  join av30_catastro.predio p 
        on p.id_catastro = 26
       and p.rol = rp.rol_cnp 
   set rp.direccion = p.direccion,
       rp.propietario = p.propietario,
       rp.direccion_postal = p.direccion_postal,
       rp.cod_comuna_postal = p.cod_comuna_postal,
       rp.cod_postal = p.cod_postal,
       rp.rut_propietario = p.rut_propietario,
       rp.superficie_terreno = p.superficie_terreno,
       rp.superficie_construccion = p.superficie_construccion,
       rp.superficie_hijos = p.superficie_partes,
       rp.volumen_construccion = p.volumen_construccion,
       rp.tipo_sne = p.tipo_sne
 where rp.id_proceso = 742;

--  42.237 clase P
--   7.652 clase TA
--   5.498 clase TE
--   1.991 clase M
--   1.485 clase EB
--   1.247 clase SA
--     824 clase EA
--     634 clase SB
--      57 clase L
--      29 clase OP
--       9 clase TL

-- 05/05/2026

update av30_simulacion.predio_avaluo_bc a
   set a.avaluo_terreno_bc1 = 0,
       a.avaluo_terreno_bc2 = 0,
       a.avaluo_bc1 = 0,
       a.avaluo_bc2 = 0
 where a.id_proceso = 742;

update av30_simulacion.predio_avaluo_bc a
  join av30_catastro.bien_comun bc
        on bc.id_catastro = 26
       and bc.rol_predio = a.rol 
       and bc.num_bien_comun = 1
  join av30_simulacion.predio_avaluo_lineas b
        on b.id_proceso = a.id_proceso
       and b.rol = bc.rol_bien_comun
       and b.tipo = 'BC'
   set a.avaluo_terreno_bc1 = truncate(bc.factor_prorrateo * coalesce(b.avaluo_terreno, 0), 0),
       a.avaluo_bc1 = truncate(bc.factor_prorrateo * (coalesce(b.avaluo_terreno, 0) + coalesce(b.avaluo_construccion_no_patronal, 0)), 0) 
 where a.id_proceso = 742;

update av30_simulacion.predio_avaluo_bc a
  join av30_catastro.bien_comun bc
        on bc.id_catastro = 26
       and bc.rol_predio = a.rol 
       and bc.num_bien_comun = 2
  join av30_simulacion.predio_avaluo_lineas b
        on b.id_proceso = a.id_proceso
       and b.rol = bc.rol_bien_comun
       and b.tipo = 'BC'
   set a.avaluo_terreno_bc2 = truncate(bc.factor_prorrateo * coalesce(b.avaluo_terreno, 0), 0),
       a.avaluo_bc2 = truncate(bc.factor_prorrateo * (coalesce(b.avaluo_terreno, 0) + coalesce(b.avaluo_construccion_no_patronal, 0)), 0) 
 where a.id_proceso = 742;

-- 07/05/2026

alter table av30_catastro_ext.piso_maximo
   add piso_maximo_propio_bak decimal(3,0),
   add piso_maximo_bc_bak decimal(3,0),
   add piso_maximo_bak decimal(3,0);

update av30_catastro_ext.piso_maximo
   set piso_maximo_propio_bak = piso_maximo_propio,
       piso_maximo_bc_bak = piso_maximo_bc,
       piso_maximo_bak = piso_maximo
 where id_catastro = 28
   and piso_maximo_propio > 62;

update av30_catastro_ext.piso_maximo
   set piso_maximo_propio = null,
       piso_maximo_bc = null
 where id_catastro = 28
   and piso_maximo_bak is not null;

update av30_catastro_ext.piso_maximo
   set piso_maximo_propio_bak = piso_maximo_propio,
       piso_maximo_bc_bak = piso_maximo_bc,
       piso_maximo_bak = piso_maximo
 where id_catastro = 28
   and piso_maximo_bc > 62;

update av30_catastro_ext.piso_maximo
   set piso_maximo_propio = null,
       piso_maximo_bc = null
 where id_catastro = 28
   and piso_maximo_bc > 62;

create table avaluo30.piso_maximo_propio as
select pm.rol,
       max(case when l.numero_piso <= 62 then l.numero_piso else 1 end) piso_maximo
  from av30_catastro.catastro c
  join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = c.id
       and pm.piso_maximo_bak is not null
  join av30_catastro.linea l
        on l.id_catastro = c.id
       and l.rol = pm.rol
       and l.tipo_construccion = 1
       and coalesce(l.cod_condicion, '_') not in ('SB', 'PZ')
 where c.id = 28
 group by 1;

select 'rol',
       'tipo',
       'piso_maximo_catastro',
       'piso_maximo_calculado'
 union all
select p.rol,
       case p.tipo
           when 'RI' then 'individual'
           when 'RP' then 'padre'
           when 'PA' then 'hijo'
           when 'BC' then 'bien comun'
           else ''
       end,
       coalesce(p.piso_maximo, ''),
       p._piso_maximo_calculado
  from av30_catastro.predio p
 where p.id_catastro = 28
   and (_piso_maximo_calculado <> coalesce(piso_maximo, 0) or p.piso_maximo > 62)
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/dif_piso_maximo_07052026.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 12/05/2026

-- se repone linea_avaluo para proceso 885 (simulacion 68) con nuevo calculo de avaluo que incluye factores de construccion altura y comercial, para validar impacto de estos factores en el avaluo de las lineas de construccion
    insert into av30_simulacion.linea_avaluo(
           id_proceso,
           rol,
           tipo,
           num_linea,
           superficie,
           valor_unitario,
           avaluo)
    select lc.id_proceso,
           l.rol,
           l.tipo,
           l.num_linea,
           l.superficie,
           lc.valor_unitario,
           round(lc.valor_unitario
               * l.superficie 
               * coalesce(lc.factor_grupo_comunal, 1)
               * coalesce(lc.factor_condicion, 1)
               * coalesce(lc.factor_construccion_altura, 1)
               * coalesce(lc.factor_corrector_comercial, 1)
               * coalesce(lc.factor_depreciacion, 1)
               * coalesce(lc.factor_guia_comercial, 1)
               * coalesce(lc.factor_otros, 1)
           ) avaluo
  from av30_simulacion.linea_construccion lc
  join av30_catastro.linea l
        on l.id_catastro = 28
       and l.rol = lc.rol 
       and l.tipo = 'CO'
       and l.num_linea = lc.num_linea
 where lc.id_proceso = 885;
