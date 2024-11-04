select 'id_param',
       'rol_cnp'
 union all
select *
  from (
select 141,
       ss.rol
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro 
  join comunas c
        on c.cod_comuna = p.cod_comuna_cnp 
  join av30_param_giro.sin_sobretasa ss 
        on ss.id_param = s.id_param_sin_sobretasa 
       and ss.rol = p.rol
 where s.eac = '18'  
   and s.simulacion = 4
 order by ss.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/predios_sin_sobretasa.csv' 
fields terminated by ';' 
 lines terminated by '\n';
