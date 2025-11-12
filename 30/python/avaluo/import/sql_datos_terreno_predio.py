SQL_DATOS_TERRENO_PREDIO_LOAD = r'''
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
