-- 08/09/2025

select a.rol,
       round(a.avaluo_terreno / 0.6) as avaluo_terreno
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id
 where s.simulacion = 15
 order by 1
  into outfile '/Users/Shared/avaluo_terreno.csv' 
fields terminated by ';' 
 lines terminated by '\n';

select v0.cod_clase,
       v0.calidad,
       v0.valor
  from av30_param_construccion.valor_construccion v0
 where v0.id_param = 398
 order by 1, 2
  into outfile '/Users/Shared/valor_construccion.csv' 
fields terminated by ';' 
 lines terminated by '\n';
