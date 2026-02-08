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
