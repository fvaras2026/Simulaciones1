use avaluo20;

select 'id_simulacion',
       'simulacion',
       'descripcion',
       'activo'

 union all

select id as id_simulacion,
       concat(origen, lpad(simulacion, 3, '0')) as simulacion,
       descripcion,
       1 as activo
  from proceso
 where id >= 40

  into outfile 'export/simulaciones.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';
