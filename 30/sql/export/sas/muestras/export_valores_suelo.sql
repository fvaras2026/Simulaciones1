select 'id_simulacion',
       'cod_comuna',
       'comuna',
       'direccion_regional',
       'sector', 
       'clase',
       'valor_unitario'
 union all
select *
  from (
select v.id_proceso,
       v.cod_comuna,
       c.nombre comuna,
       dr.nombre direccion_regional,
       v.sector,
       v.clase,
       v.valor
  from av30_param_suelo.valor_suelo v
  join av30_general.comuna c
        on c.codigo = v.cod_comuna
  join av30_general.direccion_regional dr
        on dr.codigo = c.cod_direccion_regional
 where v.id_proceso = 46 -- valores vigentes, moneda 2023/2
 order by v.id_proceso,
       v.cod_comuna,
       v.sector,
       v.clase) t
  -- into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/valores_vigentes_muestras.csv' 
  into outfile 'export/sas/valores_vigentes_muestras.csv' 
fields terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';
