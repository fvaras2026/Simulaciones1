_SQL_CONSOLIDA_SIMULACIONES_TOTALES = r'''
insert into av30_simulacion_ext.simulacion_resumen (
       id_proceso,
       simulacion,
       descripcion,
       moneda_eac,
       moneda_simulacion,
       factor_terreno,
       factor_construccion,
       tasa,
       num_predios,
       num_predios_afectos_vig,
       num_predios_afectos_sim,
       avaluo_terreno_vig,
       avaluo_construccion_vig,
       avaluo_total_vig,
       avaluo_exento_vig,
       avaluo_terreno_sim,
       avaluo_construccion_sim,
       avaluo_bc_sim,
       avaluo_total_sim,
       avaluo_exento_sim,
       cuota_comparacion,
       cuota_neta_1,
       num_predios_alza_gradual)
select s.id,
       s.simulacion,
       s.descripcion,
       eac.moneda,
       pp.moneda_simulacion,
       pp.factor_terreno,
       pp.factor_construccion,
       s.tasa,
       count(*) num_predios,
       sum(case when csag.cuota_sin_alza_gradual > 0 then 1 else 0 end) cnt_afectos_vig,
       sum(case when cs1.total > 0 then 1 else 0 end) cnt_afectos_sim,
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           p.avaluo_terreno)) avaluo_terreno_vig,
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           p.avaluo_construccion)) avaluo_construccion_vig,
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           p.avaluo)) avaluo_total_vig,
       sum(round(
           coalesce(ipc_sim.factor_actualizacion, 1.0) *
           round(
           p.avaluo_exento_dw *
           case when p.moneda_avaluo_exento_dw = eac.moneda 
                then 1.0 
                else coalesce(ipc_av_ex_vigente.factor_actualizacion, 1.0) 
           end
           ))) as avaluo_exento_vig,
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           spa.avaluo_terreno)) avaluo_terreno_sim,
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           spa.avaluo_construccion)) avaluo_construccion_sim,
       coalesce(
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           spa.avaluo_bienes_comunes)), 0) avaluo_bienes_comunes_sim,
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           spa.avaluo)) avaluo_total_sim,
       sum(round(coalesce(ipc_sim.factor_actualizacion, 1.0) *
           spe.avaluo_exento)) avaluo_exento_sim,
       sum(cb.cuota_comparacion) cuota_comparacion,
       sum(cs1.neta) cuota_neta_1,
       sum(case when cs1.concepto = '2' then 1 else 0 end) cnt_alza_gradual
  from av30_proceso.proceso s
  join av30_proceso.eac eac on eac.eac = s.eac
  join av30_proceso.param_proceso pp on pp.id = s.id_param_proceso 
  join av30_catastro.predio p on p.id_catastro = s.id_catastro
  join av30_simulacion.predio sp on sp.id_proceso = s.id_avaluo and sp.rol = p.rol
  left join av30_simulacion_ext.simulacion_resumen sr
        on sr.id_proceso = s.id
  left join av30_simulacion.predio_avaluo spa on spa.id_proceso = s.id_avaluo and spa.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento spe on spe.id_proceso = s.id_avaluo and spe.rol = p.rol
  left join av30_catastro.catastro_cuota_sag ccs
        on ccs.id_catastro = s.id_catastro 
       and ccs.activo = 1
  left join av30_catastro.cuota_sag csag
        on csag.id_catastro_cuota_sag = ccs.id
       and csag.rol = p.rol
  left join av30_simulacion.cuota_base cb
        on cb.id_proceso = s.id
       and cb.rol = p.rol
  left join av30_simulacion.cuota_semestral cs1
        on cs1.id_proceso = s.id
       and cs1.rol = p.rol
       and cs1.cuota = 1
  left join av30_general.cambio_moneda ipc_av_ex_vigente
        on ipc_av_ex_vigente.moneda1 = p.moneda_avaluo_exento_dw
       and ipc_av_ex_vigente.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_sim
        on ipc_sim.moneda1 = eac.moneda
       and ipc_sim.moneda2 = pp.moneda_simulacion 
 where s.eac = %s
   and s.tipo = 'simulacion'
   and sr.id_proceso is null
 group by 1, 2, 3, 4, 5, 6, 7
'''

_SQL_SELECT_SIMULACIONES = r'''
select simulacion,
       descripcion,
       moneda_eac,
       moneda_simulacion,
       factor_terreno,
       factor_construccion,
       tasa,
       num_predios,
       num_predios_afectos_vig,
       num_predios_afectos_sim,
       avaluo_terreno_vig,
       avaluo_construccion_vig,
       avaluo_total_vig,
       avaluo_exento_vig,
       avaluo_terreno_sim,
       avaluo_construccion_sim,
       avaluo_bc_sim,
       avaluo_total_sim,
       avaluo_exento_sim,
       cuota_comparacion,
       cuota_neta_1,
       num_predios_alza_gradual
  from av30_simulacion_ext.simulacion_resumen
 order by 1 desc
'''

def get_simulaciones(connection, cursor, eac, as_dict=True):
    cursor.execute(_SQL_CONSOLIDA_SIMULACIONES_TOTALES, (eac, ))
    connection.commit()

    cursor.execute(_SQL_SELECT_SIMULACIONES)

    result = []
    for s in cursor.fetchall():
        row = []
        if as_dict:
            row = {}

        def add_column(name, value):
            if as_dict:
                row[name] = value
            else:
                row.append(value)

        add_column('simulacion',                int(s[0]))
        add_column('descripcion',               s[1])
        add_column('moneda_eac',                int(s[2]))
        add_column('moneda_simulacion',         int(s[3]))
        add_column('factor_terreno',            s[4])
        add_column('factor_construccion',       s[5])
        add_column('tasa',                      s[6])
        add_column('num_predios',               int(s[7]))
        add_column('num_predios_afectos_vig',   int(s[8]))
        add_column('prc_predios_exentos_vig',   int(s[8]) / int(s[7]))
        add_column('num_predios_afectos_sim',   int(s[9]))
        add_column('prc_predios_exentos_sim',   int(s[9]) / int(s[7]))
        add_column('avaluo_terreno_vig',        int(s[10]))
        add_column('avaluo_construccion_vig',   int(s[11]))
        add_column('avaluo_total_vig',          int(s[12]))
        add_column('avaluo_exento_vig',         int(s[13]))
        add_column('avaluo_terreno_sim',        int(s[14]))
        add_column('avaluo_construccion_sim',   int(s[15]))
        add_column('avaluo_bienes_comunes_sim', int(s[16]))
        add_column('avaluo_total_sim',          int(s[17]))
        add_column('avaluo_exento_sim',         int(s[18]))
        add_column('prc_var_avaluo_total',      int(s[17]) / int(s[12]) - 1)
        add_column('prc_var_avaluo_exento',     int(s[18]) / int(s[13]) - 1)
        add_column('cuota_comparacion',         int(s[19]))
        add_column('cuota_neta_1',              int(s[20]))
        add_column('prc_var_giro',              int(s[20]) / int(s[19]) - 1)
        add_column('num_predios_alza_gradual',  int(s[21]))
        add_column('prc_predios_alza_gradual',  int(s[21]) / int(s[7]))

        result.append(row)

    return result

if __name__ == '__main__':
    import bd_connection
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            for s in get_simulaciones(connection, cursor, '18'):
                print(s)
            # set_simulaciones_sas(cursor, '18', [2, 3])
            # print(f"simulaciones SAS: {get_simulaciones_sas(cursor, '18')}")
