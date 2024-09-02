_SQL_CONSOLIDA_SIMULACIONES_TOTALES = r'''
insert into av30_simulacion_ext.simulacion_totales (
       id_proceso,
       simulacion,
       descripcion,
       moneda_eac,
       moneda_simulacion,
       factor_terreno,
       factor_construccion,
       tasa,
       num_predios,
       avaluo_terreno_vig,
       avaluo_construccion_vig,
       avaluo_total_vig,
       avaluo_exento_vig,
       avaluo_terreno_sim,
       avaluo_construccion_sim,
       avaluo_bc_sim,
       avaluo_total_sim,
       avaluo_exento_sim)
select s.id,
       s.simulacion,
       s.descripcion,
       eac.moneda,
       pp.moneda_simulacion,
       pp.factor_terreno,
       pp.factor_construccion,
       s.tasa,
       count(*) num_predios,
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
       sum(spa.avaluo_terreno) avaluo_terreno_sim,
       sum(spa.avaluo_construccion) avaluo_construccion_sim,
       coalesce(sum(spa.avaluo_bienes_comunes), 0) avaluo_bienes_comunes_sim,
       sum(spa.avaluo) avaluo_total_sim,
       sum(spe.avaluo_exento) avaluo_exento_sim
  from av30_proceso.proceso s
  join av30_proceso.eac eac on eac.eac = s.eac
  join av30_proceso.param_proceso pp on pp.id = s.id_param_proceso 
  join av30_catastro.predio p on p.id_catastro = s.id_catastro
  join av30_simulacion.predio sp on sp.id_proceso = s.id_avaluo and sp.rol = p.rol
  left join av30_simulacion_ext.simulacion_totales st
        on st.id_proceso = s.id
  left join av30_simulacion.predio_avaluo spa on spa.id_proceso = s.id_avaluo and spa.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento spe on spe.id_proceso = s.id_avaluo and spe.rol = p.rol
  left join av30_general.cambio_moneda ipc_av_ex_vigente
        on ipc_av_ex_vigente.moneda1 = p.moneda_avaluo_exento_dw
       and ipc_av_ex_vigente.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_sim
        on ipc_sim.moneda1 = eac.moneda
       and ipc_sim.moneda2 = pp.moneda_simulacion 
 where s.eac = %s
   and s.tipo = 'simulacion'
   and st.id_proceso is null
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
       avaluo_terreno_vig,
       avaluo_construccion_vig,
       avaluo_total_vig,
       avaluo_exento_vig,
       avaluo_terreno_sim,
       avaluo_construccion_sim,
       avaluo_bc_sim,
       avaluo_total_sim,
       avaluo_exento_sim
  from av30_simulacion_ext.simulacion_totales
 order by 1 desc
'''

def get_simulaciones(connection, cursor, eac):
    cursor.execute(_SQL_CONSOLIDA_SIMULACIONES_TOTALES, (eac, ))
    connection.commit()

    cursor.execute(_SQL_SELECT_SIMULACIONES)
    return [{'simulacion':                int(s[0]),
             'descripcion':               s[1],
             'moneda_eac':                int(s[2]),
             'moneda_simulacion':         int(s[3]),
             'factor_terreno':            s[4],
             'factor_construccion':       s[5],
             'tasa':                      s[6],
             'num_predios':               int(s[7]),
             'avaluo_terreno_vig':        int(s[8]),
             'avaluo_construccion_vig':   int(s[9]),
             'avaluo_total_vig':          int(s[10]),
             'avaluo_exento_vig':         int(s[11]),
             'avaluo_terreno_sim':        int(s[12]),
             'avaluo_construccion_sim':   int(s[13]),
             'avaluo_bienes_comunes_sim': int(s[14]),
             'avaluo_total_sim':          int(s[15]),
             'avaluo_exento_sim':         int(s[16]),
            } for s in cursor.fetchall()]


if __name__ == '__main__':
    import bd_connection
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            for s in get_simulaciones(connection, cursor, '18'):
                print(s)
            # set_simulaciones_sas(cursor, '18', [2, 3])
            # print(f"simulaciones SAS: {get_simulaciones_sas(cursor, '18')}")
