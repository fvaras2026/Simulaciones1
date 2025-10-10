SQL_DATOS_TERRENO_LINEA_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
into table av30_param_terreno.datos_terreno_linea
character set utf8
fields terminated by ';'
lines terminated by '\n' 
ignore 1 rows
(
    @comuna,
    @manzana,
    @predio,
    num_linea,
    cod_ah,
    factor_guia_terreno,
    @factor_excepcion,
    @cod_excepcion
)
set id_param      = {id_param},
    rol           = concat(lpad(@comuna, 5, '0'), lpad(@manzana, 5, '0'), lpad(@predio, 5, '0')),
    cod_excepcion = lpad(replace(@cod_excepcion, '\r', ''), 2, '0'),
    factor_excepcion = nullif(trim(@factor_excepcion), '');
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

# TODO: analizar si agregar join con av30_param_predio.predio_proceso
#       ademas de av30_catastro.predio...
# PENSAR ESTO! TAL VEZ SE DEBA CARGAR EL CONJUNTO DE PREDIOS A PROCESAR (PARAMETRO COMPUESTO)
# ANTES DE LOS DATOS TERRENO (PARA PODER HACER EL JOIN), Y EL JOIN ES CON EL PARAMETRO
# Y NO CON EL CATASTRO! POR AHORA LO DEJO ASI PARA AVANZAR, EN ESTA VERSION EL CATASTRO
# ESTA ORIENTADO A LA SIMULACION ASI QUE POR AHORA ESTA BIEN ASI...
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
  join av30_catastro.catastro c
        on c.tipo = 'catastro'
       and c.eac = {eac}
       and c.activo = 1
  left join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = d.rol
  left join av30_general.rol_cambio_comuna rccx 
        on rccx.rol_cnp = d.rol
  -- para omitir predios que no estan en el catastro
  join av30_catastro.predio p 
        on p.id_catastro = c.id
       and p.rol = coalesce(rcc.rol_cnp, d.rol)
 -- para omitir predios que han cambiado de comuna y que vienen con rol_cnp
 -- (deben venir con rol actual!)
 where rccx.rol_cnp is null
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
    superficie_desde = convert(@superficie_desde, decimal(12)),
    superficie_hasta = convert(nullif(trim(@superficie_hasta), ''), decimal(12)),
    factor           = convert(@factor, decimal(8,2))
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
    valor      = nullif(trim(@valor), ''),
    superficie_minima = nullif(trim(@superficie_minima), ''),
    superficie_maxima = nullif(trim(@superficie_maxima), '')
'''
