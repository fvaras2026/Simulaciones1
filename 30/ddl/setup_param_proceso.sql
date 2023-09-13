insert into av30_proceso.tipo_serie(
              codigo, 
              detalle,
              nombre, 
              num_cuotas, 
              procesa_suelo,
              procesa_terreno,
              incluye_sobretasa,
              incluye_adicional_025)
values(
              'A', 
              '',
              'agrícola', 
              8, 
              1,
              0,
              0,
              0);

insert into av30_proceso.tipo_serie(
              codigo, 
              detalle,
              nombre, 
              num_cuotas, 
              procesa_suelo,
              procesa_terreno,
              incluye_sobretasa,
              incluye_adicional_025)
values(
              'N', 
              '',
              'no agrícola', 
              2, -- confirmar 
              0,
              1,
              1,
              1);
