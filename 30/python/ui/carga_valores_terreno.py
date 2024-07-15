import carga_parametros
import reav_config
from win_resultados import *

sql_insert_stage = '''
          load data infile '{}'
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

sql_insert_param = '''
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
                                       sql_insert_stage=sql_insert_stage,
                                       sql_insert_param=sql_insert_param,
                                       moneda_montos=reav_config.moneda_valores_terreno,
    )
    # result = carga_param.procesa()
    result = (46, 47)
    if result:
        win_resultados(titulo='Valores de terreno', 
                       result=result, 
                       tabla_param='av30_param_terreno.valor_terreno', 
                       nombre_param='valor_terreno')
