import os
import pathlib
import string

_SQL_EXPORT_MAEBCM = r'''
select 'eac',
       'comuna_cnp',
       'manzana_cnp',
       'predio_cnp',
       'eac_bc',
       'comuna_cnp_bc',
       'manzana_cnp_bc',
       'predio_cnp_bc',
       'rol_cnp_bc',
       'pos',
       'factor_prorrateo'
 union all
select *
  from (
select s.eac,
       p.cod_comuna_cnp comuna,
       p.manzana_cnp manzana,
       p.num_predio_cnp predio,
       s.eac eac_bc,
       pb.cod_comuna_cnp comuna_bc,
       pb.manzana_cnp manzana_bc,
       pb.num_predio_cnp predio_bc,
       pb.rol rol_bc,
       1 as posicion, -- TODO: numerar los bienes comunes en av30_catastro.predio!
       bc.factor_prorrateo
  from av30_proceso.proceso s
  join av30_catastro.bien_comun bc
        on bc.id_catastro = s.id_catastro
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = bc.rol_predio 
       and p.tiene_bien_comun = 1
  join av30_catastro.predio pb
        on pb.id_catastro = s.id_catastro
       and pb.rol = bc.rol_bien_comun
       and pb.tipo = 'BC'
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by
       p.rol,
       pb.rol
       ) t
  -- into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim/maebcm.csv' 
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n';
'''

_SQL_EXPORT_MAECONTOT = r'''
select 'comuna_actual',
       'manzana_actual',
       'predio_actual',
       'pre_avl_total',
       'pre_avl_exento',
       'pre_avl_afecto',
       'pre_avl_exento_ajustado', -- igual a pre_avl_exento, a menos que la exencion venza el anho de la simulacion
       'reav_avl_total',
       'reav_avl_exento',
       'reav_avl_afecto',
       'pre_neta',
       'pre_adicional',
       'pre_sobretasa',
       'pre_st_0275',
       'cuota_comparacion',
       'cuota_base',
       'ind_cuota_base',
       'pre_total_pago', -- cuota anterior, ajustada
       'pre_concepto',
       'reav1_neta',
       'reav1_adicional',
       'reav1_sobretasa',
       'reav1_sin_alza_gradual',
       'reav1_total',
       'reav1_concepto',
       'reav2_neta',
       'reav2_adicional',
       'reav2_sobretasa',
       'reav2_sin_alza_gradual',
       'reav2_total',
       'reav2_concepto',
       'destino',
       'ubicacion',
       'ano_termino_exencion',
       'simulacion',
       'es_sne',
       'afecto_coef_comercial',
       'es_dfl2',
       'vigencia_futura',
       'area_homogenea',
       'tiene_bien_comun',
       'es_padre',
       'tipo_carta',
       'eac_origen',
       'area_homogenea_origen',
       'contribucion_con_bam',
       'cod_exencion1',
       'fin_exencion1',
       'cod_exencion2',
       'fin_exencion2',
       'rut_propietario',
       'rut_propietario_dv',
       'comuna_cnp',
       'manzana_cnp',
       'predio_cnp'
 union all
select *
  from (
select p.cod_comuna,
       p.manzana,
       p.num_predio,
       case when p.ano_vigencia_desde >= eac.ano then 0 else coalesce(cb.avaluo_anterior, 0) end as avaluo_vig,
       case when p.ano_vigencia_desde >= eac.ano then 0 else coalesce(cb.avaluo_exento_anterior, 0) end as avaluo_exento_vig,
       case when p.ano_vigencia_desde >= eac.ano then 0 else coalesce(cb.avaluo_anterior, 0) - coalesce(cb.avaluo_exento_anterior, 0) end as avaluo_afecto_vig,
       -- esta columna es el avaluo exento ajustado, evalua si la exencion sigye siendo valida para esta simulacion, 
       -- de lo contrario la descarta y usa la de destino, u otra mejor si hubiese
       case when p.ano_vigencia_desde >= eac.ano then 0 else coalesce(cb.avaluo_exento_anterior, 0) end as avaluo_afecto_vig_ajust,
       coalesce(cb.avaluo, 0) as avaluo_sim,
       coalesce(cb.avaluo_exento, 0) as avaluo_exento_sim,
       coalesce(cb.avaluo, 0) - coalesce(cb.avaluo_exento, 0) as avaluo_afecto_sim,
       -- TODO: revisar, falta IPC, supongo que deberia agregarse!
       case when p.ano_vigencia_desde >= eac.ano or c.total < pp.cuota_vigente_minima * coalesce(ipc3.factor_actualizacion, 1)
            then 0 
            else coalesce(c.neta, 0) 
       end as cuota_neta_vig,
       case when p.ano_vigencia_desde >= eac.ano or c.total < pp.cuota_vigente_minima * coalesce(ipc3.factor_actualizacion, 1)
            then 0 
            else coalesce(c.adicional, 0) 
       end as cuota_adicional_vig,
       case when p.ano_vigencia_desde >= eac.ano or c.total < pp.cuota_vigente_minima * coalesce(ipc3.factor_actualizacion, 1)
            then 0 
            else coalesce(c.sobretasa, 0) 
       end as cuota_sobretasa_vig,
       0 as sobretasa0275_vig,
       -- TODO: datos de giro de la simulacion, deberian estar actualizados en la base de datos
       case when p.ano_vigencia_desde >= eac.ano then 0 else coalesce(cb.cuota_comparacion, 0) end as cuota_comparacion,
       coalesce(cb.cuota_base, 0) as cuota_base,
       case when cs1.bam_aplica = 1 then 3 else 1 end ind_cuota_base, -- falta caso 2 (ficticia)
       case when p.ano_vigencia_desde >= eac.ano
              -- or round(round(coalesce(c.total, 0) * coalesce(ipc1.factor_actualizacion, 1)) * coalesce(ipc2.factor_actualizacion, 1)) <= 2734
              -- TODO: multiplicar c.total por IPC entre moneda_giro_vigente y moneda_simulacion
              -- TODO: reemplazar 2734 por parametro, actualizado por IPC
              or coalesce(c.total, 0) <= 2734
            then 0 
            -- else round(round(coalesce(c.total, 0) * coalesce(ipc1.factor_actualizacion, 1)) * coalesce(ipc2.factor_actualizacion, 1))
              -- TODO: multiplicar por IPC entre moneda_giro_vigente y moneda_simulacion
            else c.total
       end as cuota_vig,
       case when p.ano_vigencia_desde >= eac.ano
           then '0' 
           else '1' -- TODO: recuperar concepto!
       end as concepto_vig,
       coalesce(cs1.neta, 0) as neta1,
       coalesce(cs1.adicional, 0) as adicional1,
       coalesce(cs1.sobretasa, 0) as sobretasa1,
       coalesce(cs1.sin_alza_gradual, 0) as sin_alza_gradual1,
       coalesce(cs1.total, 0) as cuota1,
       coalesce(cs1.concepto, 0) as concepto1,
       coalesce(cs2.neta, 0) as neta2,
       coalesce(cs2.adicional, 0) as adicional2,
       coalesce(cs2.sobretasa, 0) as sobretasa2,
       coalesce(cs2.sin_alza_gradual, 0) as sin_alza_gradual2,
       coalesce(cs2.total, 0) as cuota2,
       coalesce(cs2.concepto, 0) as concepto2,
       coalesce(p.cod_destino, ' ') destino,
       coalesce(ps.cod_ubicacion, p.cod_ubicacion, ' ') ubicacion,
       coalesce(pef.ano_exencion, ' ') ano_exencion,
       lpad(cast(cast(s.simulacion as unsigned) as char), 2, '0') simulacion,
       -- case when coalesce(p.es_sne, 0) = 1 then 'S' else 'N' end es_sne,
       case when p.tipo_sne = 'PA'  then 'A'
            when p.tipo_sne = 'PL'  then 'P'
            when p.tipo_sne = 'SNE' then 'S'
            else                         'N' 
       end tipo_sne,
       -- TODO: ver afecto_coef_comercial!
       -- case when coalesce(pse.afecto_coef_comercial, 0) = 1 then 'S' else 'N' end afecto_coef_comercial,
       'S',
       case when dfl.codigo is null then 'N' else 'S' end es_dfl2,
       case when (p.ano_vigencia_desde > eac.ano and pp.es_simulacion0 = 0) or p.ano_vigencia_desde >= eac.ano then 'S' else 'N' end as vigencia_futura,
       coalesce(pt.cod_ah, ' ') area_homogenea,
       case when p.tiene_bien_comun = 1 then 'S' else 'N' end tiene_bien_comun,
       case when p.tipo = 'RP' then 'S' else 'N' end es_padre,       
       coalesce(car.tipo_carta, '') tipo_carta,
       p.eac_base eac_origen,
       coalesce(pe.cod_ah, '') area_homogenea_vig,
       coalesce(cs1.total, 0) as contrib_con_bam,
       coalesce(lpad(pe1.cod_exencion, 3, '0'), ' ') exencion1,
       coalesce(pe1.ano_exencion, ' ') fin_exencion1,
       coalesce(lpad(pe2.cod_exencion, 3, '0'), ' ') exencion2,
       coalesce(pe2.ano_exencion, ' ') fin_exencion2,
       lpad(coalesce(p.rut_propietario_num, ' '), 8, ' ') rut_propietario,
       lpad(coalesce(p.rut_propietario_dv, ' '), 1, ' ') dv_propietario,
       p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.ano_vigencia_desde < eac.ano
  join av30_simulacion.predio ps -- predio simulacion
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  left join av30_simulacion.cuota_base cb -- simulacion
        on cb.id_proceso = s.id
       and cb.rol = p.rol
  left join av30_simulacion.cuota_semestral cs1 -- contribuciones simulacion
        on cs1.id_proceso = s.id
       and cs1.rol = p.rol
       and cs1.cuota = 1
  left join av30_catastro_ext.predio_terreno pe -- predio catastro
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_simulacion_ext.predio_terreno pt
        on pt.id_proceso = s.id_avaluo
       and pt.rol = p.rol
  left join av30_simulacion.carta car
        on car.id_proceso = s.id
       and car.rol = p.rol
  -- left join av30_general.rol_cambio_comuna rcc 
  --       on rcc.rol_cnp = p.rol
  left join av30_catastro.catastro_cuota cc -- cuota
        on cc.id_catastro = s.id_catastro
       and cc.activo = 1 
  left join av30_catastro.cuota c -- cuota
        on c.id_catastro_cuota = cc.id
       -- and c.rol = coalesce(rcc.rol_actual, p.rol)
       and c.rol = p.rol
       and c.num_cuota = 1 -- Ojo, deberia ser 2, deberia generalizarse
  left join av30_simulacion.cuota_semestral cs2 -- contribuciones simulacion
        on cs2.id_proceso = s.id
       and cs2.rol = p.rol
       and cs2.cuota = 2
  left join av30_simulacion.predio_exencion_factor pef 
        on pef.id_proceso = s.id
       and pef.rol = p.rol 
  left join av30_catastro.predio_exencion pe1
        on pe1.id_catastro = s.id_catastro
       and pe1.rol = p.rol
       and pe1.numero = 1
  left join av30_catastro.predio_exencion pe2
        on pe2.id_catastro = s.id_catastro
       and pe2.rol = p.rol
       and pe2.numero = 2
  left join av30_proceso.eac eab
        on eab.eac = p.eac_base
  left join av30_general.cambio_moneda ipc1 -- cambio moneda desde eac vigente a eac destino
        on ipc1.moneda1 = eab.moneda
       and ipc1.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc2 -- cambio moneda desde eac destino a moneda actual
        on ipc2.moneda1 = eac.moneda
       and ipc2.moneda2 = pp.moneda_simulacion
  left join av30_general.cambio_moneda ipc3 -- cambio moneda desde eac destino a moneda actual
        on ipc3.moneda1 = pp.moneda_cuota_vigente_minima
       and ipc3.moneda2 = pp.moneda_simulacion
  left join av30_general.exencion dfl
        on dfl.codigo = pef.cod_exencion
       and dfl.exencion_dfl2 = 1
       and pef.ano_exencion > eac.ano 
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by
       p.cod_comuna,
       p.manzana,
       p.num_predio
       ) t
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

def _procesa_sql(cursor, config, sql, simulacion, archivo, log=print):
    log(f'Exportando archivo {archivo}...')

    carpeta = '{}/{:02d}'.format(config.dir_export_sim, simulacion)
    try:
        os.mkdir(carpeta)
    except OSError:
        pass

    pathlib.Path('/'.join([carpeta, archivo])).unlink(missing_ok=True)

    kwargs = {}
    if '{directorio}' in sql:
        # param directorio, reemplaza param configurado por vista desde servidor MySQL
        kwargs['directorio'] = carpeta.replace(config.dir_servidor, 
                                               config.dir_servidor_vista_servidor)
    if '{archivo}' in sql:
        # param archivo
        kwargs['archivo'] = archivo
    if '{eac}' in sql:
        # param EAC: '18'
        kwargs['eac'] = f"'{config.eac}'"        
    if '{simulacion}' in sql:
        kwargs['simulacion'] = simulacion
    sql = string.Formatter().vformat(format_string=sql, args=None, kwargs=kwargs)

    # print(sql)
    cursor.execute(sql)

def export_maebcm(cursor, config, simulacion, log=print):
    _procesa_sql(cursor, config, _SQL_EXPORT_MAEBCM, simulacion, 'maebcm.csv', log)

def export_maecontot(cursor, config, simulacion, log=print):
    _procesa_sql(cursor, config, _SQL_EXPORT_MAECONTOT, simulacion, 'maecontot.csv', log)
