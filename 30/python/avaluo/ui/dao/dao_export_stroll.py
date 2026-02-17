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
       round(coalesce(a.avaluo_terreno, 0) / 39133.45, 4) avaluo_terreno,
       round(coalesce(a.avaluo_construccion, 0) / 39133.45, 4) avaluo_construccion,
       round(coalesce(a.avaluo_bienes_comunes_terreno, 0) / 39133.45, 4) avaluo_bienes_comunes_terreno,
       round(coalesce(a.avaluo_bienes_comunes_construccion, 0) / 39133.45, 4) avaluo_bienes_comunes_construccion,
       round(coalesce(a.avaluo_global, 0) / 39133.45, 4) avaluo_global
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
       'CCA',
       'CS',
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
       coalesce(ls.cod_ah, '') ah,
       coalesce(p.tiene_bien_comun, 0) tiene_bc,
       coalesce(pm.piso_maximo, '') piso_maximo,
       -- coalesce(p.piso_maximo, '') piso_maximo,
       coalesce(min(lc.cod_clase), '') cod_clase,
       coalesce(min(lc.calidad), '') calidad,
       case when coalesce(max(fpi.factor), 1) <> 1 then 1 else 0 end cca,
       case when coalesce(lt.factor_superficie, 1) <> 1 then 1 else 0 end csu,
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
  left join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = s.id_catastro
       and pm.rol = p.rol 
  left join av30_catastro_ext.predio_terreno t
        on t.id_catastro = s.id_catastro
       and t.rol = p.rol
  left join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo
       and lt.rol = t.rol_superficie_maxima 
       and lt.num_linea = t.num_linea_superficie_maxima 
  left join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo
       and ls.rol = t.rol_superficie_maxima 
       and ls.tipo_terreno = 1
       and ls.num_linea = t.num_linea_superficie_maxima 
  left join av30_catastro.linea lc
        on lc.id_catastro = s.id_catastro 
       and lc.rol = p.rol 
       and lc.tipo_construccion = 1
  left join av30_param_construccion.factor_construccion_altura fpi
        on fpi.id_param = s.id_param_factor_construccion_altura
       and fpi.cod_clase = lc.cod_clase
       and fpi.calidad = lc.calidad
       and fpi.piso_desde <= coalesce(pm.piso_maximo, 0) 
       and (fpi.piso_hasta is null or coalesce(pm.piso_maximo, 0) <= fpi.piso_hasta)
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 13, 14
 order by 1) t
  into outfile '{directorio}/{archivo}' 
fields terminated by ';' 
 lines terminated by '\n'
'''

_SQL_CON_MUESTRAS_Y_COEF_SUPERFICIE = '''
select p.rol,
       coalesce(p.tiene_bien_comun, 0),
       p.superficie,
       p.superficie_agregada,
       lt.rol,
       lt.num_linea,
       lt.factor_superficie
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_muestras.muestra m
        on m.rol = p.rol
  join av30_catastro_ext.predio_terreno t
        on t.id_catastro = s.id_catastro
       and t.rol = p.rol
  join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo
       and lt.rol = t.rol_superficie_maxima 
       and lt.num_linea = t.num_linea_superficie_maxima
       and coalesce(lt.factor_superficie, 1) <> 1
 where s.eac = '19'
   and s.simulacion = 23
   -- and p.tiene_bien_comun = 1
   -- and p.superficie <> p.superficie_agregada
 order by 1
  into outfile '/Users/Shared/muestras_con_coef_superficie.csv' 
fields terminated by ';' 
lines terminated by '\n'
'''
