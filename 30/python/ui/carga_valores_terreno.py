import carga_parametros
import reav_config
from win_resultados import *

sql_insert_stage = r'''
    load data infile '{archivo}'
    into table av30_stage.area_homogenea
    character set utf8
    fields terminated by ';' optionally enclosed by '"'
    lines terminated by '\n'
    ignore 1 rows
    (@cod_comuna,
     cod_ah,
     superficie_maxima,
     valor
    )
    set vers = 'V',
        cod_comuna = lpad(@cod_comuna, 5, '0')
    '''

sql_insert_param = r'''
    insert into av30_param_terreno.valor_terreno(
           id_param,
           cod_comuna,
           cod_ah,
           valor)
    select %s,
           cod_comuna,
           cod_ah,
           valor
      from av30_stage.area_homogenea
     where vers = 'V'
    '''

def carga_valores_terreno():
    carga_param = carga_parametros.CargaParametros(
                                       'valor_terreno',
                                       titulo_archivo='valores de terreno', 
                                       tabla_stage='av30_stage.area_homogenea',
                                       sql_insert_archivo=sql_insert_stage,
                                       sql_insert_param=sql_insert_param,
                                       moneda_montos=reav_config.moneda_valores_terreno,
    )
    result = carga_param.procesa()
    # result = (46, 47)
    if result:
        win_resultados(titulo='Valores de terreno', 
                       result=result, 
                       tabla_param='av30_param_terreno.valor_terreno', 
                       nombre_param='valor_terreno')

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
