select p.rol,
       a0.num_linea,
       round(a0.avaluo * ipc.factor_actualizacion) avaluo0,
       a2.avaluo,
       round(a0.avaluo * ipc.factor_actualizacion) - a2.avaluo dif
  from av30_proceso.proceso s0
  join av30_proceso.proceso s2
        on s2.id = 197
  join av30_proceso.eac e0
        on e0.eac = s0.eac 
  join av30_catastro.predio p
        on p.id_proceso = s0.id_catastro 
  join av30_simulacion.linea_avaluo a0
        on a0.id_proceso = s0.id_avaluo  
       and a0.rol = p.rol
       and a0.tipo_terreno = 1
  join av30_simulacion.linea_avaluo a2
        on a2.id_proceso = s2.id_avaluo  
       and a2.rol = p.rol
       and a2.tipo = a0.tipo
       and a2.num_linea = a0.num_linea
  join av30_general.cambio_moneda ipc
        on ipc.moneda1 = e0.moneda 
       and ipc.moneda2 = 20232 
 where s0.id = 180
   and a0.avaluo * ipc.factor_actualizacion - a2.avaluo > 1000
 order by a0.avaluo * ipc.factor_actualizacion - a2.avaluo desc 
 limit 100
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/bajas_terreno.csv' 
fields terminated by ';' 
 lines terminated by '\n';
