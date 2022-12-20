select 'simulación',
       'EAC',
       'año EAC',
       'moneda avalúo EAC',
       'cuota base mínima',
       'factor terreno',
       'factor construcción',
       'UF',
       'semestre UF',
       'moneda',
       'tasa'

 union all

select *
  from (
select simulacion,
       eac,
       ano_eac,
       moneda_avaluo_eac,
       cuota_base_minima,
       factor_terreno,
       factor_construccion,
       uf,
       semestre_uf,
       moneda,
       tasa
  from avaluo20.v_impacto_param) t
 
  into outfile 'export/impacto_param.csv' 
fields terminated by ';' 
 lines terminated by '\n';
