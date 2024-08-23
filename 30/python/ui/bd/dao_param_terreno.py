SQL_DATOS_TERRENO_LINEA_INSERT_ARCHIVO = r'''
    load data infile '{archivo}' 
    into table av30_param_terreno.datos_terreno_linea
    character set utf8
    fields terminated by '|'
    lines terminated by '\n' 
    (
        @linea
    )
    set id_param            = {id_param},
        rol                 = substr(@linea, 3, 15),
        num_linea           = convert(substr(@linea, 18, 4), decimal(4)),
        cod_ah              = substr(@linea, 22, 6),
        factor_guia_terreno = convert(substr(@linea, 28, 4), decimal(4)) / 100.0,
        factor_excepcion    = convert(substr(@linea, 32, 3), decimal(4)) / 100.0,
        cod_excepcion       = substr(@linea, 35, 2)
'''

SQL_DATOS_TERRENO_LINEA_UPDATE = r'''
    update av30_param_terreno.datos_terreno_linea d
      join av30_general.rol_cambio_comuna rcc 
            on rcc.rol_actual = d.rol
       set d.rol = rcc.rol_cnp
     where d.id_param = %s
'''

SQL_DATOS_TERRENO_PREDIO_INSERT_ARCHIVO = r'''
    load data infile '{archivo}' 
    into table av30_stage.datos_terreno_predio
    character set utf8
    fields terminated by '|'
    lines terminated by '\n' 
    (
        @linea
    )
    set rol                 = substr(@linea, 1, 15),
        cod_ah              = substr(@linea, 16, 6),
        factor_guia_terreno = convert(substr(@linea, 22, 4), decimal(4)) / 100.0,
        factor_excepcion    = convert(substr(@linea, 26, 4), decimal(4)) / 100.0,
        cod_excepcion       = substr(@linea, 30, 2)
'''

# TODO: agregar join con av30_param_predio.predio_proceso
#       (pq archivo de datos, grande, puede incluir predios que no se usan)
SQL_DATOS_TERRENO_PREDIO_INSERT_PARAM = r'''
    insert into av30_param_terreno.datos_terreno_predio (
           id_param,
           rol,
           cod_ah,
           cod_excepcion,
           factor_excepcion,
           factor_guia_terreno)
    select %s,
           coalesce(rcc.rol_cnp, d.rol),
           d.cod_ah,
           d.cod_excepcion,
           d.factor_excepcion,
           d.factor_guia_terreno
      from av30_stage.datos_terreno_predio d
      left join av30_general.rol_cambio_comuna rcc 
            on rcc.rol_actual = d.rol
'''

SQL_FACTOR_ALTURA_INSERT_ARCHIVO = r'''
    load data infile '{archivo}' 
    into table av30_param_terreno.factor_altura
    character set utf8
    fields terminated by '|'
    lines terminated by '\n' 
    (
        @linea
    )
    set id_param   = {id_param},
        cod_comuna = substr(@linea, 1, 5),
        cod_ah     = substr(@linea, 6, 6),
        piso_desde = convert(substr(@linea, 12, 3), decimal(3)),
        piso_hasta = convert(substr(@linea, 15, 3), decimal(3)),
        factor     = convert(substr(@linea, 18, 3), decimal(3)) / 100.0
'''

SQL_FACTOR_SUPERFICIE_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
into table av30_param_terreno.factor_superficie
character set utf8
fields terminated by ';'
lines terminated by '\n' 
ignore 1 rows
(
    @cod_comuna,
    cod_ah,
    @superficie_desde,
    @superficie_hasta,
    @factor
)
set id_param         = {id_param},
    cod_comuna       = lpad(@cod_comuna, 5, '0'),
    superficie_desde = convert(@superficie_desde, decimal(9)),
    superficie_hasta = convert(nullif(trim(@superficie_hasta), ''), decimal(9)),
    factor           = convert(@factor, decimal(5,2))
'''

SQL_VALOR_TERRENO_INSERT_ARCHIVO = r'''
load data infile '{archivo}'
into table av30_param_terreno.valor_terreno
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows 
(
    @cod_comuna,
    cod_ah,
    @valor,
    @superficie_minima,
    @superficie_maxima
)
set id_param   = {id_param},
    cod_comuna = lpad(@cod_comuna, 5, '0'),
    valor      = nullif(trim(@valor), '')
'''
