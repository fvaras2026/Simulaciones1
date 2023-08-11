select 'cod_comuna',
       'nombre_comuna',
       'cod_direccion_regional',
       'nombre_direccion_regional'

 union all

select c.codigo cod_comuna,
       c.nombre comuna,
       c.cod_direccion_regional,
       dr.nombre direccion_regional
  from av30_general.comuna c
  left join av30_general.direccion_regional dr
        on dr.codigo = c.cod_direccion_regional
 order by c.codigo
 
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/comunas.csv' 
fields terminated by ';' 
 lines terminated by '\n';
