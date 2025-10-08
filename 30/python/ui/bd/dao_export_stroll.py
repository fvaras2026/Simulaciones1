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

SQL_EXPORT_MUESTRAS = r'''
select 'rol CNP',
       'tipo muestra',
       'tipo predio',
       'codigo comuna actual',
       'nombre comuna actual',
       'codigo direccion regional',
       'area homogenea',
       'tiene bien comun',
       'piso maximo',
       'clase',
       'calidad',
       'valor muestra (UF)'
 union all
select *
  from (
select p.rol,
       m.tipo_muestra,
       case p.tipo
           when 'BC' then 'bien comun'
           when 'PA' then 'hijo'
           when 'RI' then 'individual'
           when 'RP' then 'padre'
       end tipo_predio,
       p.cod_comuna,
       c.nombre,
       c.cod_direccion_regional,
       coalesce(lt.cod_ah, '') ah,
       coalesce(p.tiene_bien_comun, 0) tiene_bc,
       coalesce(p.piso_maximo, '') piso_maximo,
       coalesce(min(lc.cod_clase), '') cod_clase,
       coalesce(min(lc.calidad), '') calidad,
       m.valor avaluo_muestra_uf 
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_general.comuna c 
        on c.codigo = p.cod_comuna 
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_muestras.muestra m 
        on m.rol = p.rol
  left join av30_catastro_ext.predio_terreno t
        on t.id_catastro = s.id_catastro
       and t.rol = p.rol
  left join av30_catastro.linea lt
        on lt.id_catastro = s.id_catastro 
       and lt.rol = t.rol_superficie_maxima 
       and lt.tipo_terreno = 1
       and lt.num_linea = t.num_linea_superficie_maxima 
  left join av30_catastro.linea lc
        on lc.id_catastro = s.id_catastro 
       and lc.rol = p.rol 
       and lc.tipo_construccion = 1
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 12
 order by 1) t
  into outfile '{directorio}/{archivo}' 
fields terminated by ';' 
 lines terminated by '\n'
'''
