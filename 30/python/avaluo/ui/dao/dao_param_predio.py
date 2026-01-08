SQL_PREDIO_SNE_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
into table av30_param_predio.sne
character set utf8
fields terminated by '|'
lines terminated by '\n' 
(
    rol
)
set id_param = {id_param}
'''

SQL_PREDIO_DESCARTADO_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
into table av30_stage.predio_descartado
character set utf8
fields terminated by '|'
lines terminated by '\n' 
(
    rol
)
'''

SQL_PREDIO_DESCARTADO_INSERT_PARAM = r'''
insert into av30_param_predio.sne (
       id_param,
       rol)
select %s,
       sne.rol
  from av30_proceso.param_compuesto ps
  join av30_param_predio.sne sne
        on sne.id_param = ps.id
  left join av30_stage.predio_descartado d
        on d.rol = sne.rol
 where ps.eac = {eac}
   and ps.nombre = 'sne'
   and ps.activo = 1
   and d.rol is null
'''

SQL_UBICACION_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
into table av30_param_predio.ubicacion
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @comuna,
    @manzana,
    @predio,
    @cod_ubicacion
)
set id_param = {id_param},
    rol = concat(lpad(@comuna, 5, '0'), lpad(@manzana, 5, '0'), lpad(@predio, 5, '0')),
    cod_ubicacion = substr(@cod_ubicacion, 1, 1)
'''

'''
-- borrador para carga de DFL/2:

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/param/51/SIMUS_3ER_DFL2_2026.txt' 
into table av30_param_predio.dfl2
character set utf8
fields terminated by '|'
lines terminated by '\n' 
(
    @linea
)
set id_param      = 545,
    rol           = substr(@linea, 1, 15),
    fraccion_dfl2 = convert(substr(@linea, 21, 4), decimal(4)) / 10000.0;

update av30_param_predio.dfl2 d
  join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = d.rol
   set d.rol = rcc.rol_cnp
 where d.id_param = 545;
'''