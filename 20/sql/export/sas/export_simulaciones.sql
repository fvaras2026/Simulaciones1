use avaluo20;

select 'id_simulacion',
       'eac',
       'simulacion',
       'tasa',
       'ajuste_terreno',
       'ajuste_construccion',
       'moneda_eac',
       'moneda_contribuciones',
       'factor_actualizacion',
       'activo'

 union all

select *
  from (
select v.id as id_simulacion,
       v.eac,
       v.nombre as simulacion,
       v.tasa,
       v.ajuste_terreno,
       v.ajuste_construccion,
       v.moneda_eac,
       v.moneda_contribuciones,
       v.factor_actualizacion,
       1 as activo

  from avaluo20.proceso_export exp
  join avaluo20.v_param_reav_nohab v
        on v.id = exp.id_proceso
 order by v.nombre) t

  into outfile 'export/simulaciones.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';
