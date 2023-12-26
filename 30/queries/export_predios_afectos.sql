select 'direccion_regional',
       'comuna',
       'manzana',
       'predio',
       'num_lineas_terreno',
       'num_lineas_construccion',
       'destino',
       'cod_ubicacion_vigente',
       'cod_ubicacion_simulacion',
       'superficie',
       'av_terreno_vigente',
       'av_terreno_simulacion',
       'var_terreno',
       'av_construccion_vigente',
       'av_construccion_simulacion',
       'var_construccion',
       'av_vigente',
       'av_simulacion',
       'var_avaluo',
       'avaluo_exento_vigente',
       'avaluo_exento_simulacion',
       'tipo_camino',
       'distancia_a_camino',
       'factor_rebaja_camino'
union all
select * from (
select dr.nombre region,
       c.nombre comuna,
       p.manzana,
       p.num_predio,
       pe.num_lineas_terreno,
       pe.num_lineas_construccion,
       dst.nombre destino,
       p.cod_ubicacion cod_ubicacion_vigente,
       ps.cod_ubicacion,
       p.superficie,
       round(p.avaluo_terreno * ipc.factor_actualizacion) av_terreno_vigente,
       a.avaluo_terreno av_terreno_simulacion,
       (a.avaluo_terreno / round(p.avaluo_terreno * ipc.factor_actualizacion) - 1) * 100 as var_terreno,
       round(p.avaluo_construccion * ipc.factor_actualizacion) av_construccion_vigente,
       a.avaluo_construccion av_construccion_simulacion,
       (a.avaluo_construccion / round(p.avaluo_construccion * ipc.factor_actualizacion) - 1) * 100 as var_construccion,
       round(p.avaluo * ipc.factor_actualizacion) av_vigente,
       a.avaluo av_simulacion,
       (a.avaluo/ round(p.avaluo * ipc.factor_actualizacion) - 1) * 100 as var_avaluo,
       pa.avaluo_exento avaluo_exento_vigente,
       ae.avaluo_exento,
       p.tipo_camino,
       p.distancia_a_camino,
       pf.factor factor_rebaja_camino
  from av30_proceso.proceso s
  join av30_proceso.eac
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro 
  join av30_proceso.eac eab
        on eab.eac = p.eac_base 
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_general.direccion_regional dr 
        on dr.codigo = c.cod_direccion_regional 
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  join av30_simulacion.cuota_semestral cs
        on cs.id_proceso = s.id
       and cs.rol = p.rol
       and cs.cuota = 1
  left join av30_general.destino dst
        on dst.codigo = p.cod_destino 
  left join av30_catastro_ext.predio pe
        on pe.id_proceso = 74 -- s.id_catastro 
       and pe.rol = p.rol
  left join av30_catastro.predio_avaluo_ajust pa
        on pa.id_proceso = s.id_catastro 
       and pa.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento ae
        on ae.id_proceso = s.id_avaluo 
       and ae.rol = p.rol
  left join av30_simulacion.predio_factor pf
        on pf.id_proceso = s.id_avaluo 
       and pf.rol = p.rol
       and pf.cod_factor = 'RECAM'
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.id = 144
 order by 1, 2, 3, 4) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/predios_afectos.csv' 
fields terminated by ';' 
lines terminated by '\n';
