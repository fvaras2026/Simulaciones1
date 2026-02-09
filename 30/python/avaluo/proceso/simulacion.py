#!/usr/bin/env python3

import argparse
import time

from .procesa_simulacion import procesa_simulacion

_EAC = '19'

if __name__ == '__main__':
    start = time.perf_counter()

    parser = argparse.ArgumentParser(description='simulaciones')
    
    # TODO: faltan parametros: monto_cambio_tasa, monto_exencion_vigente, monto_cambio_tasa_vigente,
    #                          tasa1, tasa2, ver si las tasas van a param_proceso o a proceso,
    #                          tal vez diferentes tasas, unas a param_proceso, otras a proceso

    parser.add_argument('-a, --ano_proceso',
                        dest='ano_proceso',
                        type=int,
                        metavar='AÑO',
                        help=('establece año de procesamiento, usado para calcular la depreciación,'
                              ' y para determinar el vencimiento de exenciones en simulaciones de tipo 0'))

    parser.add_argument('-c, --factor_construccion',
                        dest='factor_construccion',
                        type=float,
                        metavar='COEF',
                        help='establece coeficiente de construcción')

    parser.add_argument('--CAL',
                        dest='usa_factor_altura',
                        action='store_true',
                        help='habilita coeficiente de altura (terreno)')
    parser.add_argument('--CAL-',
                        dest='usa_factor_altura',
                        action='store_false',
                        help='deshabilita coeficiente de altura (terreno)')
    parser.set_defaults(usa_factor_altura=None)

    parser.add_argument('--catastro',
                        dest='usa_datos_catastro',
                        action='store_true',
                        help='usa datos y coeficientes del catastro')
    parser.add_argument('--catastro-',
                        dest='usa_datos_catastro',
                        action='store_false',
                        help='usa datos de la simulación, calcula coeficientes')
    parser.set_defaults(usa_datos_catastro=None)

    parser.add_argument('--CCE',
                        dest='usa_condicion_especial_construccion',
                        action='store_true',
                        help='habilita coeficiente de condición especial (construcción)')
    parser.add_argument('--CCE-',
                        dest='usa_condicion_especial_construccion',
                        action='store_false',
                        help='deshabilita coeficiente de condición especial (construcción)')
    parser.set_defaults(usa_condicion_especial_construccion=None)

    parser.add_argument('--CCO',
                        dest='usa_factor_comercial',
                        action='store_true',
                        help='habilita coeficientes comerciales (corrector y guía) (construcción)')
    parser.add_argument('--CCO-',
                        dest='usa_factor_comercial',
                        action='store_false',
                        help='deshabilita coeficientes comerciales (corrector y guía) (construcción)')
    parser.set_defaults(usa_factor_comercial=None)

    parser.add_argument('--CFF',
                        dest='calcula_factor_frente_fondo',
                        action='store_true',
                        help='habilita coeficiente de frente fondo (terreno)')
    parser.add_argument('--CFF-',
                        dest='calcula_factor_frente_fondo',
                        action='store_false',
                        help='deshabilita coeficiente de frente fondo (terreno)')
    parser.set_defaults(calcula_factor_frente_fondo=None)

    parser.add_argument('--CGT',
                        dest='usa_factor_guia_terreno',
                        action='store_true',
                        help='habilita coeficiente guía terreno')
    parser.add_argument('--CGT-',
                        dest='usa_factor_guia_terreno',
                        action='store_false',
                        help='deshabilita coeficiente guía terreno')
    parser.set_defaults(usa_factor_guia_terreno=None)

    parser.add_argument('--CSU',
                        dest='version_factor_superficie',
                        type=int,
                        choices=[0, 1, 2],
                        help='versión a usar para el coef de superficie: 0 (nada), 1 (tramos), 2 (fórmula)')

    parser.add_argument('--CSU_exp',
                        dest='exponente_calculo_coef_superficie',
                        type=float,
                        help='exponente a usar en cálculo de coef de superficie')

    parser.add_argument('--CSU_min',
                        dest='min_coef_superficie',
                        type=float,
                        help='valor mínimo para coef de superficie')

    parser.add_argument('--comuna',
                        dest='cod_comuna',
                        type=str,
                        metavar='COD_COMUNA',
                        help='comuna a procesar')

    parser.add_argument('--cp',
                        dest='id_conjunto_predios',
                        type=str,
                        metavar='ID_CONJUNTO_PREDIOS',
                        help='id conjunto de predios a procesar')

    parser.add_argument('--cuota_base_minima',
                        dest='cuota_base_minima',
                        type=int,
                        metavar='CUOTA_BASE_MINIMA',
                        help='establece la cuota base minima')

    parser.add_argument('-d, --ano_depreciacion',
                        dest='ano_depreciacion',
                        type=int,
                        metavar='AÑO',
                        help=('establece el año para el cálculo de la depreciación'
                              ' (si no se indica,' 
                              ' se utiliza el año de procesamiento en simulaciones normales,' 
                              ' y el año del EAC base en simulaciones de tipo 0)'))

    parser.add_argument('-e, --eac',
                        dest='eac',
                        type=int,
                        default=_EAC,
                        help='establece EAC interno (default: 19) (pendiente reemplazar por EAC negocio)')

    parser.add_argument('--id_catastro',
                        dest='id_catastro',
                        type=int,
                        metavar='ID_CATASTRO',
                        help='establece el catastro a utilizar')

    parser.add_argument('--id_param_bam',
                        dest='id_param_bam',
                        type=int,
                        metavar='ID_PARAM_BAM',
                        help='establece el id_param de BAM')

    parser.add_argument('--id_param_cca',
                        dest='id_param_factor_pisos',
                        type=int,
                        metavar='ID_PARAM_CCA',
                        help='establece el id_param del coef de construcción en altura')
    
    parser.add_argument('--id_param_sca',
                        dest='id_param_sin_coef_altura',
                        type=int,
                        metavar='ID_PARAM_SCA',
                        help='establece el id_param de predios sin coef de construcción en altura')

    parser.add_argument('--id_param_ccm',
                        dest='id_param_factor_construccion',
                        type=int,
                        metavar='ID_PARAM_CCM',
                        help='establece el id_param de coeficiente comunal')

    parser.add_argument('--id_param_cml',
                        dest='id_param_coef_construccion_ml',
                        type=int,
                        metavar='ID_PARAM_CML',
                        help='establece el id_param de coeficientes de construcción ML')

    parser.add_argument('--id_param_dfl',
                        dest='id_param_dfl2',
                        type=int,
                        metavar='ID_PARAM_DFL2',
                        help='establece el id_param de dfl/2')

    parser.add_argument('--id_param_dtl',
                        dest='id_param_datos_terreno_linea',
                        type=int,
                        metavar='ID_PARAM_DATOS_TERRENO_LINEA',
                        help='establece el id_param de datos terreno linea')

    parser.add_argument('--id_param_dtp',
                        dest='id_param_datos_terreno_predio',
                        type=int,
                        metavar='ID_PARAM_DATOS_TERRENO_PREDIO',
                        help='establece el id_param de datos terreno predio')

    parser.add_argument('--id_param_fs',
                        dest='id_param_factor_superficie',
                        type=int,
                        metavar='ID_PARAM_FACTOR_SUPERFICIE',
                        help='establece el id_param del coef de superficie (version 1)')

    parser.add_argument('--id_param_sne',
                        dest='id_param_sne',
                        type=int,
                        metavar='ID_PARAM_SNE',
                        help='establece el id_param de SNE')

    parser.add_argument('--id_param_vc',
                        dest='id_param_valor_construccion',
                        type=int,
                        metavar='ID_PARAM_VALOR_CONSTRUCCION',
                        help='establece el id_param de valores de construcción')

    parser.add_argument('--id_param_vt',
                        dest='id_param_valor_terreno',
                        type=int,
                        metavar='ID_PARAM_VALOR_TERRENO',
                        help='establece el id_param de valores de terreno')

    parser.add_argument('--id_param_ubi',
                        dest='id_param_ubicacion',
                        type=int,
                        metavar='ID_PARAM_UBICACION',
                        help='establece el id_param de los cambios de ubicación')

    parser.add_argument('--id_param_proceso',
                        dest='id_param_proceso',
                        type=int,
                        metavar='ID_PARAM_PROCESO',
                        help='establece el id de la tabla param_proceso')

    parser.add_argument('--MLC',
                        dest='usa_ml_construccion',
                        action='store_true',
                        help='usa machine learning en avaluo construccion')

    parser.add_argument('--moneda_simulacion',
                        dest='moneda_simulacion',
                        type=int,
                        metavar='MONEDA',
                        help='establece la moneda de operación (cálculo de giro, ...)')

    parser.add_argument('--monto_exencion',
                        dest='monto_exencion',
                        type=int,
                        metavar='MONTO_EXENCION',
                        help='establece el monto de exención (habitacional o agrícola, dependiendo de la serie)')

    parser.add_argument('--monto_cambio_tasa',
                        dest='monto_cambio_tasa',
                        type=int,
                        metavar='MONTO_CAMBIO_TASA',
                        help='establece el monto de cambio de tasa habitacional')

    parser.add_argument('--monto_ex_plenos_derechos',
                        dest='exencion_plenos_derechos',
                        type=int,
                        metavar='MONTO_EXENCION_PLENOS_DERECHOS',
                        help='establece el monto de exención de plenos derechos')

    parser.add_argument('-r, --rol',
                        dest='rol',
                        type=str,
                        metavar='ROL_CNP',
                        help='rol a procesar')

    parser.add_argument('-s, --simulacion',
                        dest='simulacion',
                        type=int,
                        metavar='SIM',
                        help='indica la simulación a usar como base')

    parser.add_argument('--sim0',
                        dest='es_simulacion0',
                        action='store_true',
                        help='activa modo simulación 0 (usa datos del catastro, tasas de los EAC, etc.)')
    parser.add_argument('--sim0-',
                        dest='es_simulacion0',
                        action='store_false',
                        help='desactiva modo simulación 0 (opera en modo normal)')
    parser.set_defaults(es_simulacion0=None)

    parser.add_argument('-t, --factor_terreno',
                        dest='factor_terreno',
                        type=float,
                        metavar='COEF',
                        help='establece coeficiente de terreno')

    parser.add_argument('--tasa_h1',
                        dest='tasa_baja',
                        type=float,
                        metavar='TASA_HABITACIONAL_1',
                        help='tasa habitacional tramo 1')

    parser.add_argument('--tasa_h2',
                        dest='tasa',
                        type=float,
                        metavar='TASA_HABITACIONAL_2',
                        help='tasa habitacional tramo 2')

    parser.add_argument('-v, --verbose',
                        dest='io',
                        action=argparse.BooleanOptionalAction,
                        help='indica interacción con el usuario')

    parser.add_argument('--VIN',
                        dest='usa_valores_indicados',
                        action='store_true',
                        help='para una simulación 0, indica que se usen los valores de terreno y construcción indicados, y no los del EAC original'
                        )
    parser.add_argument('--VIN-',
                        dest='usa_valores_indicados',
                        action='store_false',
                        help='desactiva el uso de valores indicados (para sim 0)')
    parser.set_defaults(usa_valores_indicados=None)

    args = vars(parser.parse_args())

    procesa_simulacion(**args)

    end = time.perf_counter()

    if args['io']:
        print(f"duración: {end - start:.6f} seconds")
