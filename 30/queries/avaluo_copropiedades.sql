-- avaluo construccion copropiedades (solicitud de Cristian Salgado)
select p.cod_comuna,
       p.manzana,
       p.num_predio,
       round(ipc.factor_actualizacion * p.avaluo_construccion) as avaluo_construccion
  from av30_catastro.catastro c
  join av30_catastro.predio bc
        on bc.id_catastro = c.id
       and bc.rol = '131670233790037'
  join av30_catastro.bien_comun pbc 
        on pbc.id_catastro = c.id
       and pbc.rol_bien_comun = bc.rol
  join av30_catastro.predio p
        on p.id_catastro = c.id
       and p.rol = pbc.rol_predio
  join av30_general.cambio_moneda ipc
        on ipc.moneda1 = 20221
       and ipc.moneda2 = 20251 
 where c.id = 23
 order by 1, 2, 3
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/copropiedades.csv' 
fields terminated by ';' 
 lines terminated by '\n';
