SQL_EXPORT_PREDIOS = r'''
select 'simulacion',
       'rol CNP',
       'avaluo lineas terreno',
       'avaluo lineas construccion',
       'avaluo bienes comunes terreno',
       'avaluo bienes comunes construccion',
       'avaluo global'
 union all
select *
  from (
select round(s.simulacion),
       p.rol,
       coalesce(a.avaluo_terreno, 0) avaluo_terreno,
       coalesce(a.avaluo_construccion, 0) avaluo_construccion,
       coalesce(a.avaluo_bienes_comunes_terreno, 0) avaluo_bienes_comunes_terreno,
       coalesce(a.avaluo_bienes_comunes_construccion, 0) avaluo_bienes_comunes_construccion,
       coalesce(a.avaluo_global, 0) avaluo_global
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo in ('RI', 'RP') 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by 1, 2) t
  into outfile '{directorio}/{archivo}' 
fields terminated by ';' 
 lines terminated by '\n'
'''

# AQUI VOY...
SQL_EXPORT_MUESTRAS = r'''
select 'rol CNP',
       'avaluo lineas terreno',
       'avaluo lineas construccion',
       'avaluo bienes comunes terreno',
       'avaluo bienes comunes construccion',
       'avaluo global'
 union all
select *
  from (
select p.rol,
       coalesce(a.avaluo_terreno, 0) avaluo_terreno,
       coalesce(a.avaluo_construccion, 0) avaluo_construccion,
       coalesce(a.avaluo_bienes_comunes_terreno, 0) avaluo_bienes_comunes_terreno,
       coalesce(a.avaluo_bienes_comunes_construccion, 0) avaluo_bienes_comunes_construccion,
       coalesce(a.avaluo_global, 0) avaluo_global
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo in ('RI', 'RP') 
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  join av30_muestras.muestra m 
        on m.rol = p.rol
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by 1, 2) t
  into outfile '{directorio}/{archivo}' 
fields terminated by ';' 
 lines terminated by '\n'
'''
