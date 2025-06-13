create table av30_catastro.gui_linea as
select l.rol,
       l.tipo,
       l.num_linea,
       l.factor_guia_comercial,
       l.avaluo
  from av30_catastro.catastro c
  join av30_catastro.linea l
        on l.id_catastro = c.id
       and l.factor_guia_comercial <> 1
       and l.factor_guia_comercial > 0
 where c.eac = '19';

alter table av30_catastro.gui_linea
  add column avaluo_corregido decimal(20,0) as (avaluo / factor_guia_comercial);

alter table av30_catastro.gui_linea
  add primary key (rol, tipo, num_linea);

select p.cod_comuna,
       p.manzana,
       p.num_predio,
       l.num_linea,
       l.factor_guia_comercial,
       l.avaluo
  from av30_catastro.gui_linea l
  join av30_catastro.catastro c
        on c.eac = '19'
  join av30_catastro.predio p
        on p.id_catastro = c.id 
       and p.rol = l.rol 
 order by 1, 2, 3, 4
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/lineas_coef_guia_comercial.csv' 
fields terminated by ';' 
 lines terminated by '\n';

create table av30_catastro.gui_predio as
select p.rol,
       p.tipo,
       p.avaluo_terreno,
       p.avaluo_construccion,
       p.avaluo,
       p.avaluo_exento,
       p.avaluo_exento_dw,
       p.moneda_avaluo_exento_dw,
       sum(l.avaluo_corregido - l.avaluo) as diferencia_avaluo,
       count(*) as num_lineas_modificadas
  from av30_catastro.gui_linea l
  join av30_catastro.catastro c
        on c.eac = '19'
  join av30_catastro.predio p
        on p.id_catastro = c.id 
       and p.rol = l.rol
 group by 1, 2, 3, 4, 5, 6, 7, 8;

alter table av30_catastro.gui_predio
  add column avaluo_corregido decimal(20,0) as (avaluo + diferencia_avaluo);

alter table av30_catastro.gui_predio
  add primary key (rol);