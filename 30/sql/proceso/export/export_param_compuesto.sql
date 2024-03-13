select 'id',
       'nombre',
       'fecha_creacion',
       'eac',
       'id_ref',
       'activo',
       'descripcion',
       'tipo_moneda_montos',
       'moneda_montos'
 union all
select *
  from (
select id,
       nombre,
       fecha_creacion,
       eac,
       coalesce(id_ref, ''),
       coalesce(activo, ''),
       coalesce(descripcion, ''),
       coalesce(tipo_moneda_montos, ''),
       coalesce(moneda_montos, '')
  from av30_proceso.param_compuesto
 order by id) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/param_compuesto.csv' 
fields terminated by '|' 
 lines terminated by '\n';
