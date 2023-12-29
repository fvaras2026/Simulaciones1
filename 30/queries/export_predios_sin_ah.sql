select distinct l.rol
  from v_ultima_simulacion s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  join av30_catastro.linea l 
        on l.id_proceso = s.id_catastro 
       and l.rol = p.rol 
       and l.tipo_terreno = 1
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo  
       and ls.rol = p.rol 
       and ls.tipo = l.tipo 
       and ls.num_linea = l.num_linea
       and ls.cod_ah is null
 order by 1
   into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/predios_sin_ah.csv' 
fields terminated by ';' 
 lines terminated by '\n';
