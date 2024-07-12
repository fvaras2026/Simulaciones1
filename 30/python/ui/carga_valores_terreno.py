import tkinter as tk

import acciones_ui
import bd_connection
import reav_config
import tk_utils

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
    '''
    result = acciones_ui.carga_valores(valores='valores de terreno', 
                                       tabla_stage='av30_stage.area_homogenea',
                                       nombre_param='valor_terreno',
                                       moneda_montos=reav_config.moneda_valores_terreno,
                                       f_carga_stage=carga_stage_valores_terreno,
                                       f_carga_modelo=carga_modelo_valores_terreno)
    '''
    result = (45, 46)
    if result:
        win = tk.Toplevel()
        win.geometry(reav_config.geometry)
        win.title('Valores de terreno')

        columns = {'anterior/nuevo': {'width': 100, 'anchor': tk.W}, 
                   'id':             {'width':  40, 'anchor': tk.E}, 
                   'fecha creación': {'width': 130, 'anchor': tk.W},
                   '# elementos':    {'width':  80, 'anchor': tk.E},
                   'descripción':    {'width': 300, 'anchor': tk.W},
                  }

        data = []
        sql = '''
              select p.id, p.fecha_creacion, count(*), p.descripcion
                from av30_proceso.param_compuesto p
                join av30_param_terreno.valor_terreno v
                       on v.id_param = p.id
               where p.nombre = 'valor_terreno'
                 and p.id = %s
               group by 1, 2, 4
              '''
        connection = bd_connection.get_connection()
        with connection.cursor() as cursor:
            if result[0]:
                cursor.execute(sql, (result[0], ))
                row = ['anterior']
                row.extend(cursor.fetchone())
                row[3] = "{:,}".format(row[3])
                data.append(row)

            cursor.execute(sql, (result[1], ))
            row = ['nuevo']
            row.extend(cursor.fetchone())
            data.append(row)

        tree = tk_utils.crea_treeview(win, columns, data)
        win.focus()
