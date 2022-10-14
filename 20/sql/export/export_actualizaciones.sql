use avaluo20;

select 'id_simulacion',
       'eac_base',
       'moneda_base',
       'eac',
       'factor_avaluo_global',
       'moneda_contribuciones',
       'factor_actualizacion'

 union all

select v.id as id_simulacion,
       v.eac_base,
       v.moneda_base,
       v.eac,
       v.factor_avaluo_global,
       v.moneda,
       v.factor_actualizacion

  from avaluo20.proceso_export exp
  join avaluo20.v_param_reav_nohab_act v
        on v.id = exp.id_proceso

  into outfile 'export/actualizaciones.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';
