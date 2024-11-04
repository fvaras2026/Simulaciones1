select 'id_param',
       'rol_cnp',
       'cod_ubicacion'
 union all
select *
  from (
select 142,
       u.rol,
       u.cod_ubicacion
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
  join comunas c
        on c.cod_comuna = p.cod_comuna_cnp 
  join av30_param_predio.ubicacion u 
        on u.id_param = s.id_param_ubicacion 
       and u.rol = p.rol
 where s.eac = '18'  
   and s.simulacion = 4
 order by u.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/ubicacion.csv' 
fields terminated by ';' 
 lines terminated by '\n';
