import acciones_ui
import bd_connection
import reav_config

def carga_stage_valores_terreno(filepath):
    sql = '''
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
    with bd_connection.get_connection().cursor() as cursor:
        cursor.execute(sql.format(filepath))

def carga_modelo_valores_terreno(id_param):
    sql = '''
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
    with bd_connection.get_connection().cursor() as cursor:
        cursor.execute(sql, (id_param,))

def carga_valores_terreno():
    command=acciones_ui.carga_valores(valores='valores de terreno', 
                                      tabla_stage='av30_stage.area_homogenea',
                                      nombre_param='valor_terreno',
                                      moneda_montos=reav_config.moneda_valores_terreno,
                                      f_carga_stage=carga_stage_valores_terreno,
                                      f_carga_modelo=carga_modelo_valores_terreno)
