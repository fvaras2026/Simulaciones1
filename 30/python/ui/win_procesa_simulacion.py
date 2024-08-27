# import threading
import tkinter as tk
from tkinter import ttk
import time

import busy_cursor
import export_sas
import export_sim
import reav_config
import win_main

from bd.bd_connection import get_connection, get_new_connection
from bd import dao_simulacion_sas

# variable para controlar ejecucion SQL (se omite SQL en pruebas)
_do_sql = True

class Simulacion(tk.Frame):
    def __init__(self, frame):
        super().__init__(frame)

        self._frame = frame

        connection = get_connection()
        with (connection.cursor() as cursor, busy_cursor.BusyCursor()):
            sql = '''select factor_terreno,
                            factor_construccion,
                            exencion_plenos_derechos,
                            cuota_base_minima
                        from av30_proceso.param_proceso
                        where eac = %s
                        order by id desc 
                        limit 1'''
            cursor.execute(sql, (reav_config.eac, ))
            param = cursor.fetchone()

            sql = 'select tasa from av30_proceso.proceso where eac=%s order by id desc limit 1'
            cursor.execute(sql, (reav_config.eac, ))
            tasa = cursor.fetchone()[0]

            # self._simulacion_0             = tk.BooleanVar(value=False)
            self._factor_terreno           = tk.DoubleVar( value=param[0])
            self._factor_construccion      = tk.DoubleVar( value=param[1])
            # self._calcula_monto_exencion   = tk.BooleanVar(value=False)
            # self._monto_exencion           = tk.IntVar()
            self._exencion_plenos_derechos = tk.IntVar(    value=param[2])
            self._tasa                     = tk.DoubleVar( value=tasa)
            self._cuota_base_minima        = tk.IntVar(    value=int(param[3]))
            self._descripcion_simulacion   = tk.StringVar( value='SNE 2025')

            self._param_row = 0

            '''
            self.add_param('Simulación 0',
                        ttk.Checkbutton(self._frame, variable=self._simulacion_0,           onvalue=True))
            '''
            self.add_param('Factor valores terreno',               self._factor_terreno,           justify=tk.RIGHT)
            self.add_param('Factor valores construcción',          self._factor_construccion,      justify=tk.RIGHT)
            '''
            self.add_param('Calcula monto de exención',
                        ttk.Checkbutton(self._frame, variable=self._calcula_monto_exencion, onvalue=True))
            self.add_param('Monto de exención',                    self._monto_exencion,           justify=tk.RIGHT)
            '''
            self.add_param('Monto de exención de plenos derechos', self._exencion_plenos_derechos, justify=tk.RIGHT)
            self.add_param('Tasa',                                 self._tasa,                     justify=tk.RIGHT)
            self.add_param('Cuota base mínima',                    self._cuota_base_minima,        justify=tk.RIGHT)
            self.add_param('Descripción simulación',               self._descripcion_simulacion)
            self.add_param('')

            self._param_row += 2
            
            self._botones = ttk.Frame(self._frame)
            self._botones.grid(row=self._param_row, column=0, columnspan=2)
            self.add_boton(0, 0, 'Simular', self.simula)

    def add_param(self, l, o=None, justify=tk.LEFT):
        if isinstance(l, str):
            l = ttk.Label(self._frame, text=l+'  ', anchor='e')
        l.grid(row=self._param_row, column=0, sticky='we')

        if isinstance(o, str):
            e = ttk.Entry(self._frame, justify=justify)
            e.insert(0, o)
            o = e
        elif isinstance(o, tk.Variable):
            o = ttk.Entry(self._frame, textvariable=o, justify=justify)
        if o:
            o.grid(row=self._param_row, column=1, sticky='w')

        self._param_row += 1

    def add_boton(self, row, column, text, command):
        b = ttk.Button(self._botones, text=text, command=command)
        b.grid(row=row, column=column)

    def simula(self):
        # ya no estoy considerando sim 0 en la interfaz
        '''
        simulacion0 = self._simulacion_0.get()
        if simulacion0:
            nombre_parametros = descripcion = 'SNE 2025, sim 0'
            tasa = 1.23
        '''

        factor_terreno           = self._factor_terreno.get()
        factor_construccion      = self._factor_construccion.get()
        exencion_plenos_derechos = self._exencion_plenos_derechos.get()
        tasa                     = self._tasa.get()
        cuota_base_minima        = self._cuota_base_minima.get()
        descripcion              = self._descripcion_simulacion.get()
        if (not descripcion) or not descripcion.strip():
            descripcion = 'SNE 2025'

        connection = get_connection()
        with (connection.cursor() as cursor, busy_cursor.BusyCursor()):
            sql = '''select nombre,
                            factor_terreno,
                            factor_construccion,
                            ano_proceso,
                            moneda_simulacion,
                            exencion_plenos_derechos,
                            moneda_exencion_plenos_derechos,
                            cuota_base_minima,
                            moneda_cuota_base_minima,
                            cuota_vigente_minima,
                            moneda_cuota_vigente_minima
                       from av30_proceso.param_proceso
                      where eac = %s
                      order by id desc 
                      limit 1'''
            cursor.execute(sql, (reav_config.eac, ))
            param = cursor.fetchone()
            p_nombre_param                    = param[0]
            p_factor_terreno                  = param[1]
            p_factor_construccion             = param[2]
            p_ano_proceso                     = int(param[3])
            p_moneda_simulacion               = int(param[4])
            p_exencion_plenos_derechos        = param[5]
            p_moneda_exencion_plenos_derechos = int(param[6])
            p_cuota_base_minima               = param[7]
            p_moneda_cuota_base_minima        = int(param[8])
            p_cuota_vigente_minima            = int(param[9])
            p_moneda_cuota_vigente_minima     = int(param[10])

            sql = 'select max(simulacion) from av30_proceso.proceso where eac = %s'
            cursor.execute(sql, (reav_config.eac, ))
            sim = int(cursor.fetchone()[0]) + 1

            # si hay cambios en param_proceso, se inserta registro
            if (    p_factor_terreno           != factor_terreno           or
                    p_factor_construccion      != factor_construccion      or
                    p_exencion_plenos_derechos != exencion_plenos_derechos or
                    p_cuota_base_minima        != cuota_base_minima):
                p_nombre_param = f'SNE 2025, sim {sim}'
                sql = '''insert into av30_proceso.param_proceso(
                                nombre,
                                eac,
                                es_simulacion0,
                                factor_terreno,
                                factor_construccion,
                                ano_proceso,
                                moneda_simulacion,
                                exencion_plenos_derechos,
                                moneda_exencion_plenos_derechos,
                                cuota_base_minima,
                                moneda_cuota_base_minima,
                                usa_datos_catastro,
                                calcula_factor_frente_fondo,
                                cuota_vigente_minima,
                                moneda_cuota_vigente_minima
                            )
                            values (
                                %(nombre)s,
                                %(eac)s,
                                0,
                                %(factor_terreno)s,
                                %(factor_construccion)s,
                                %(ano_proceso)s,
                                %(moneda_simulacion)s,
                                %(exencion_plenos_derechos)s,
                                %(moneda_exencion_plenos_derechos)s,
                                %(cuota_base_minima)s,
                                %(moneda_cuota_base_minima)s,
                                0,
                                0,
                                %(cuota_vigente_minima)s,
                                %(moneda_cuota_vigente_minima)s
                            )
                        '''
                valores = {'nombre':                          p_nombre_param, 
                           'eac':                             reav_config.eac,
                           'factor_terreno':                  factor_terreno,
                           'factor_construccion':             factor_construccion,
                           'ano_proceso':                     p_ano_proceso,
                           'moneda_simulacion':               p_moneda_simulacion,
                           'exencion_plenos_derechos':        exencion_plenos_derechos,
                           'moneda_exencion_plenos_derechos': p_moneda_exencion_plenos_derechos,
                           'cuota_base_minima':               cuota_base_minima,
                           'moneda_cuota_base_minima':        p_moneda_cuota_base_minima,
                           'cuota_vigente_minima':            p_cuota_vigente_minima,
                           'moneda_cuota_vigente_minima':     p_moneda_cuota_vigente_minima,
                          }
                cursor.execute(sql, valores)
                connection.commit()

            win_main.tkprintln(f"Procesando simulación {sim}, tasa={tasa}, param='{p_nombre_param}', descripcion='{descripcion}'...")

            id_simulacion = 404
            if _do_sql:
                # esto no esta funcionando, la salida ocurre al finalizar el procedimiento almacenado,
                # no se por que, por el momento omitimos la salida detallada de _print_output
                # cursor.execute('select max(id) from avaluo30.tarea')
                # id_tarea = cursor.fetchone()[0]
                # t = threading.Thread(target=_print_output, args=(id_tarea, ), daemon=True)
                # t.start()

                args = cursor.callproc('avaluo30.simula',  # procedimiento
                                       [p_nombre_param,
                                        tasa,
                                        descripcion,
                                        0,
                                       ]
                )
                id_simulacion = args[3]

                # por algun motivo, el join() impide que se realice el print en _out
                # t.join()

            connection.commit()

            win_main.tkprintln(f'Simulación {sim} procesada')

            self.presenta_totales(cursor, id_simulacion)

            export_sim.exporta_sim(cursor, self.totales.simulacion)

            self.presenta_exportacion(cursor)

    def presenta_totales(self, cursor, id_simulacion):        
        win_main.tkprintln('Obteniendo resumen simulación...')
        self.totales = totales = Totales(cursor, id_simulacion)
        win_main.tkprintln('Resumen simulación ok')

        form = tk.Frame(win_main.mainframe())
        form.pack(anchor=tk.W)

        ttk.Label(form, text='Simulación:').pack(anchor='w')
        tree = ttk.Treeview(form, 
                            columns=['id_simulacion', 'predios', 'lineas_terreno', 'lineas_construccion'], 
                            height=1,
                            show='headings')
        for i, text in enumerate(['id simulación', '# predios', '# líneas terreno', '# líneas construcción']):
            tree.heading(i, text=text, anchor=tk.CENTER)
            tree.column(i, anchor=tk.CENTER, width=150, minwidth=40, stretch=tk.YES)
        datos = [totales.simulacion, totales.num_predios, totales.num_lineas_terreno, totales.num_lineas_construccion]
        tree.insert("", tk.END, values=['{:,}'.format(t) for t in datos])
        tree.pack(anchor=tk.W)

        ttk.Label(form, text='Avalúo y predios afectos:').pack(anchor='w')
        tree = ttk.Treeview(form, 
                            columns=['item', 'vigente', 'simulado', 'variacion'], 
                            height=6,
                            show='headings')
        for i, text in enumerate(['', 'vigente', 'simulado', 'variación']):
            tree.heading(i, text=text, anchor=tk.E)
            tree.column(i, anchor=tk.E, width=150, minwidth=40, stretch=tk.YES)
        format = {int: '{:,}', float: '{:2.3%}'}
        for d in totales.data.values():
            tree.insert("", tk.END, values=[format.get(type(t)).format(t) if format.get(type(t)) else t for t in d])
        tree.pack(anchor=tk.W)

    def presenta_exportacion(self, cursor):
        form = tk.Frame(win_main.mainframe())
        form.pack(anchor=tk.W)
        ttk.Label(form, text='Simulaciones a exportar a SAS:').pack(anchor='w')
        simulaciones = dao_simulacion_sas.get_simulaciones_sas(cursor, reav_config.eac)
        simulaciones.append(self.totales.simulacion)
        simulaciones_entry = tk.StringVar(form, value=simulaciones.__str__()[1:-1])
        tk.Entry(form, textvariable=simulaciones_entry).pack(anchor=tk.W)

        def exporta():
            simulaciones = [int(s.strip()) for s in simulaciones_entry.get().split(',')]
            win_main.tkprintln(f'Exportando {simulaciones}...')
            connection = get_connection()
            with (connection.cursor() as cursor, busy_cursor.BusyCursor()):
                dao_simulacion_sas.set_simulaciones_sas(cursor, reav_config.eac, simulaciones)
                export_sas.exporta_a_sas(cursor, simulaciones)

        ttk.Button(form, text='Exportar', command=exporta).pack(anchor=tk.W)

def _print_output(id_tarea):
    sql = r'''select id, cod_comuna, tarea 
                from avaluo30.tarea 
               where id > %s 
                 and tarea in ('calcula_avaluo_total',
                               'calcula_avaluo_exento',
                               'calcula_cuota_semestral',
                               'simulacion finalizada'
                              )
               order by id'''
    with get_new_connection() as connection:
        connection.start_transaction(consistent_snapshot=False,
                                     isolation_level='READ COMMITTED',
                                     readonly=True)
        with connection.cursor() as cursor:
            # cursor.execute('SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;')
            # print('READ COMMITTED')
            while True:
                cursor.execute(sql, (id_tarea, ))
                row = None
                for row in cursor:
                    if row[1]:
                        print(f'{row[2]} (comuna={row[1]})')
                        win_main.tkprintln(f'{row[2]} (comuna={row[1]})')
                    id_tarea = row[0]

                if row and row[2] == 'simulacion finalizada':
                    return

                time.sleep(2)

    '''
    while True:
        with get_new_connection() as connection:
            print('conexion temporal', id(connection))
            with connection.cursor() as cursor:
                print('cursor creado')
                # cursor.execute('SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;')
                # print('READ COMMITTED')
                cursor.execute(sql, (id_tarea, ))
                print('query ejecutada')
                for row in cursor:
                    win_main.tkprintln(f'{row[2]} (comuna={row[1]})')
                    print(f'{row[2]} (comuna={row[1]})')
                    id_tarea = row[0]
                print('print ejecutado')
                connection.commit() # default isolation level es repeteable read
                print('commit ejecutado')
                time.sleep(2)
                print('espera lista')
    '''

def win_procesa_simulacion():
    win_main.clear()
    form = tk.Frame(win_main.mainframe())
    form.pack(anchor=tk.W)

    Simulacion(form)

class Totales:
    AFECTOS             = '# predios afectos'
    PORC_AFECTOS        = '% predios afectos'
    AVALUO_TERRENO      = 'avalúo terreno'
    AVALUO_CONSTRUCCION = 'avalúo construcción'
    AVALUO_TOTAL        = 'avalúo total'
    AVALUO_EXENTO       = 'avalúo exento'

    def __init__(self, cursor, id_simulacion):
        self.data = {}
        self.get_totales(cursor, id_simulacion)
        self.get_predios_afectos(cursor, id_simulacion)
        self.get_avaluo(cursor, id_simulacion)
        
    def get_totales(self, cursor, id_simulacion):
        sql = '''select s.simulacion,
                        count(*)
                   from av30_proceso.proceso s
                   join av30_simulacion.predio p on p.id_proceso = s.id_avaluo
                  where s.id = %s
                  group by 1
              '''
        cursor.execute(sql, (id_simulacion, ))
        row = cursor.fetchone()
        self.simulacion  = int(row[0])
        self.num_predios = row[1]

        sql = '''select sum(case when l.tipo_terreno      = 1 then 1 else 0 end) as num_lineas_terreno,
                        sum(case when l.tipo_construccion = 1 then 1 else 0 end) as num_lineas_construccion
                   from av30_proceso.proceso s
                   join av30_simulacion.linea l on l.id_proceso = s.id_avaluo
                  where s.id = %s
              '''
        cursor.execute(sql, (id_simulacion, ))
        row = cursor.fetchone()
        self.num_lineas_terreno = int(row[0])
        self.num_lineas_construccion = int(row[1])

    def get_predios_afectos(self, cursor, id_simulacion):
        sql = '''select count(*)
                   from av30_proceso.proceso s
                   join av30_catastro.catastro_cuota cc on cc.id_catastro = s.id_catastro and cc.activo = 1
                   join av30_catastro.cuota c on c.id_catastro_cuota = cc.id and c.num_cuota = 1 and c.total > 0
                   join av30_simulacion.predio p on p.id_proceso = s.id_avaluo and p.rol = c.rol
                  where s.id = %s
              '''
        cursor.execute(sql, (id_simulacion, ))
        vigente = cursor.fetchone()[0]

        sql = '''select count(*)
                   from av30_proceso.proceso s
                   join av30_simulacion.cuota_semestral c on c.id_proceso = s.id and c.cuota = 1
                  where s.id = %s
              '''
        cursor.execute(sql, (id_simulacion, ))
        row = cursor.fetchone()
        simulado = int(row[0])

        self.add_variacion(Totales.AFECTOS, vigente, simulado)
        self.add_variacion(Totales.PORC_AFECTOS, 
                           vigente / self.num_predios, 
                           simulado / self.num_predios,
                           formato_vigente = '{:2.2%}',
                           formato_simulado = '{:2.2%}')

    def get_avaluo(self, cursor, id_simulacion):
        sql = '''
              select sum(round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_terreno)),
                     sum(round(coalesce(ipc.factor_actualizacion, 1) * a.avaluo_terreno)),
                     sum(round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_construccion)),
                     sum(round(coalesce(ipc.factor_actualizacion, 1) * a.avaluo_construccion)),
                     sum(round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo)),
                     sum(round(coalesce(ipc.factor_actualizacion, 1) * a.avaluo)),
                     sum(round(coalesce(ipc.factor_actualizacion, 1) *
                               round(case when p.moneda_avaluo_exento_dw = eac.moneda 
                                          then 1.0 
                                          else coalesce(ipc0.factor_actualizacion, 1) 
                                     end
                                     * p.avaluo_exento_dw))),
                     sum(round(coalesce(ipc.factor_actualizacion, 1) * e.avaluo_exento))
                from av30_proceso.proceso s
                join av30_proceso.eac eac on eac.eac = s.eac
                join av30_proceso.param_proceso pp on pp.id = s.id_param_proceso 
                join av30_catastro.predio p on p.id_catastro = s.id_catastro and p.ano_vigencia_desde <= eac.ano
                join av30_simulacion.predio_avaluo a on a.id_proceso = s.id_avaluo and a.rol = p.rol
                left join av30_simulacion.predio_avaluo_exento e on e.id_proceso = s.id_avaluo and e.rol = p.rol
                left join av30_general.cambio_moneda ipc0 on ipc0.moneda1 = p.moneda_avaluo_exento_dw and ipc0.moneda2 = eac.moneda
                left join av30_general.cambio_moneda ipc on ipc.moneda1 = eac.moneda and ipc.moneda2 = pp.moneda_simulacion 
               where s.id = %s
              '''
        cursor.execute(sql, (id_simulacion, ))
        row = cursor.fetchone()
        av_terreno_vigente       = int(row[0])
        av_terreno_simulado      = int(row[1])
        av_construccion_vigente  = int(row[2])
        av_construccion_simulado = int(row[3])
        av_vigente               = int(row[4])
        av_simulado              = int(row[5])
        av_exento_vigente        = int(row[6])
        av_exento_simulado       = int(row[7])
        self.add_variacion(Totales.AVALUO_TERRENO,      av_terreno_vigente,      av_terreno_simulado)
        self.add_variacion(Totales.AVALUO_CONSTRUCCION, av_construccion_vigente, av_construccion_simulado)
        self.add_variacion(Totales.AVALUO_TOTAL,        av_vigente,              av_simulado)
        self.add_variacion(Totales.AVALUO_EXENTO,       av_exento_vigente,       av_exento_simulado)

    def add_variacion(self, nombre, *args, **keys):
        self.data[nombre] = Variacion(nombre, *args, **keys)

class Variacion:
    def __init__(self, nombre, vigente, simulado, formato_vigente=None, formato_simulado=None):
        self.nombre = nombre
        self.vigente = vigente
        self.simulado = simulado
        self.variacion = simulado / vigente - 1
        self._formato_vigente = formato_vigente
        self._formato_simulado = formato_simulado

    def __repr__(self):
        formato = ('{}: ' + 
                   (self._formato_vigente if self._formato_vigente else '{:,}') +
                   ' -> ' +
                   (self._formato_simulado if self._formato_simulado else '{:,}') +
                   ' ({:2.3%})'
                  )
        return formato.format(self.nombre,
                              self.vigente,
                              self.simulado,
                              self.variacion)

    def __str__(self):
        return self.__repr__()
    
    def __iter__(self):
        yield(self.nombre)
        yield(self.vigente)
        yield(self.simulado)
        yield(self.variacion)

if __name__ == '__main__':
    totales = Totales(404)
    s = '# predios = {:,}, # líneas terreno = {:,}, # líneas construcción = {:,}'
    print(s.format(totales.num_predios, totales.num_lineas_terreno, totales.num_lineas_construccion))
    for e in totales.data.values():
        print(e)
