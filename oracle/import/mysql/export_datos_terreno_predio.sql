-- export en mysql
select 'id_param',
       'rol_cnp',
       'area_homogenea',
       'cod_caso_excepcional',
       'coef_caso_excepcional',
       'coef_guia_terreno' 
 union all
select *
  from (
select 5 id_param,
       d.rol,
       d.cod_ah,
       d.cod_excepcion,
       d.factor_excepcion,
       d.factor_guia_terreno 
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.cod_comuna_cnp in ('01101',
                                '05306',
                                '06102',
                                '07306',
                                '09220',
                                '12401',
                                '13101',
                                '14201',
                                '15103',
                                '15105',
                                '15108',
                                '16110')
  join av30_param_terreno.datos_terreno_predio d
        on d.id_param = s.id_param_datos_terreno_predio 
       and d.rol = p.rol
 where s.eac = '18'
   and s.simulacion = 4
 order by d.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/param/datos_terreno_predio.csv' 
fields terminated by ';' 
 lines terminated by '\n';
