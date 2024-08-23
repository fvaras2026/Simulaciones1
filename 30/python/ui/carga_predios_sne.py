import carga_parametros
from win_carga_parametros_result import *

sql_insert_archivo = r'''
    load data infile '{archivo}' 
    into table av30_param_predio.sne
    character set utf8
    fields terminated by '|'
    lines terminated by '\n' 
    (
        rol
    )
    set id_param = {id_param}
'''

def carga_predios_sne():
    carga_param = carga_parametros.CargaParametros(
                                       'sne',
                                       titulo_archivo='predios SNE', 
                                       sql_insert_archivo=sql_insert_archivo,
    )
    result = carga_param.procesa()
    # result = (46, 47)
    if result:
        win_carga_parametros_result(
            titulo='Predios SNE', 
            result=result, 
            tabla_param='av30_param_predio.sne', 
            nombre_param='sne')

# base para determinacion de diferencias
'''
select count(*)
  from av30_proceso.param_compuesto p0
  join av30_param_terreno.valor_terreno v0
        on v0.id_param = coalesce(p0.id_ref, p0.id)
  join av30_param_terreno.valor_terreno v1
        on v1.id_param = 47
       and v1.cod_comuna = v0.cod_comuna
       and v1.cod_ah = v0.cod_ah
       and v1.valor <> v0.valor
 where p0.id = 21;
'''
