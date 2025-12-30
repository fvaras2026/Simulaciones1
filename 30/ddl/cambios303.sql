-- 29/12/2025

select 'rol',
       'año inicio vigencia',
       'vigencia',
       'linea',
       'area homogenea'
 union all 
select *
  from (
select p.rol,
       p.ano_vigencia_desde,
       case when p.ano_vigencia_desde < e.ano then 'vigente' else 'futuro' end vigencia,
       l.num_linea,
       coalesce(ls.cod_ah, '') cod_ah
  from av30_proceso.proceso s
  join av30_proceso.eac e 
        on e.eac = s.eac
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol 
       and l.tipo_terreno = 1
       and l.superficie > 0
  join av30_simulacion.linea ls 
        on ls.id_proceso = s.id_avaluo 
       and ls.rol = p.rol
       and ls.tipo = l.tipo
       and ls.num_linea = l.num_linea
  left join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
 where s.eac = '19'
   and s.simulacion = 44
   and coalesce(a.avaluo, 0) = 0
 order by 1, 2) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/lineas_terreno_sin_avaluo.csv' 
fields terminated by ';' 
lines terminated by '\n';

select 'clase',
       'calidad',
       'valor'
 union all
select *
  from (
select v.cod_clase,
       v.calidad,
       round(v.valor)
  from av30_proceso.proceso s
  join av30_param_construccion.valor_construccion v
        on v.id_param = s.id_param_valor_construccion
 where s.eac = '19'
   and s.simulacion = 44
 order by 1, 2) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/valores_construccion.csv' 
fields terminated by ';' 
lines terminated by '\n';
