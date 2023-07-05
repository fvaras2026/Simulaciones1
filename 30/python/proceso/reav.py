import argparse
import pymysql
import sys

hostName = '127.0.0.1'
userName = 'root'
userPassword = ''
dbName = 'avaluo30'
databaseCharset = 'utf8mb4'
cusrorType = pymysql.cursors.DictCursor

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Simula un reavaluo de predios')
    parser.add_argument('-e, --eac', type=int, metavar='EAC', dest='eac')
    parser.add_argument('-c, --fcnst', type=float, metavar='factor_construccion', dest='factor_construccion')
    parser.add_argument('-t, --fterr', type=float, metavar='factor_terreno', dest='factor_terreno')
    parser.add_argument('-s, --sim', type=int, metavar='simulacion', dest='simulacion')
    parser.add_argument('-d, --dsim', type=str, metavar='descripcion_simulacion', dest='descripcion_simulacion')
    parser.add_argument('--calc_m_ex', action=argparse.BooleanOptionalAction, dest='calcula_montos_exencion')
    parser.add_argument('--val_cnst', type=int, metavar='id_sim_valores_construccion', dest='id_sim_valores_construccion')
    parser.add_argument('--exec', action=argparse.BooleanOptionalAction)
    parser.add_argument('--tasa', type=float, metavar='tasa', dest='tasa')
    parser.set_defaults(exec=True)
    args = parser.parse_args()

    with pymysql.connect(host=hostName,
                         user=userName,
                         password=userPassword,
                         db=dbName,
                         charset=databaseCharset,
                         cursorclass=cusrorType) as connection:

        if args.eac:
            with connection.cursor() as cursor:
                cursor.callproc('avaluo30.set_eac_operacion', [str(args.eac)])
                connection.commit()

        if args.factor_construccion:
            with connection.cursor() as cursor:
                cursor.execute('update av30_proceso.proceso set factor_construccion = %s where id = -1', 
                               [args.factor_construccion])
                connection.commit()

        if args.factor_terreno:
            with connection.cursor() as cursor:
                cursor.execute('update av30_proceso.proceso set factor_terreno = %s where id = -1', 
                               [args.factor_terreno])
                connection.commit()

        if args.calcula_montos_exencion is not None:
            with connection.cursor() as cursor:
                cursor.execute('update av30_proceso.proceso set calcula_montos_exencion = %s where id = -1', 
                               [1 if args.calcula_montos_exencion else 0])
                connection.commit()

        if args.id_sim_valores_construccion:
            with connection.cursor() as cursor:
                cursor.callproc('avaluo30.set_valores_constr_sim', [args.id_sim_valores_construccion])
                connection.commit()

        if args.tasa:
            with connection.cursor() as cursor:
                cursor.execute("update av30_param_giro.tasa set tasa = %s where id_proceso = -1 and coalesce(cod_destino, '_') <> 'H' and tasa > 0", 
                               [args.tasa])
                connection.commit()

        if args.exec:
            with connection.cursor() as cursor:
                cursor.callproc('avaluo30.reav_main')
                connection.commit()

            if args.simulacion:
                with connection.cursor() as cursor:
                    cursor.callproc('avaluo30.set_simulacion', [args.simulacion, args.descripcion_simulacion])
                    connection.commit()

        else:
            print('args', args)
