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

-- parentesis con lineas EAC 16 para Belen e Issis
select p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp,
       l.num_linea,
       l.sector,
       l.cod_clase
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
 where s.eac = '16'
   and s.es_final = 1
 order by 1, 2, 3, 4
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/lineas_suelo_eac16.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- revision para chequear que el calculo de cuota neta se esta realizando correctamente,
-- el resultado no es el esperado, la division entre la cuota del catastro (que puede estar actualizada por IPC)
-- y la cuota neta calculada es 1.1565 en los 20 casos de este query, se ve bien por la consistencia,
-- pero no encuentro ningun valor de IPC igual a 1.1565
select p.rol,
       p.avaluo,
       p.avaluo_exento_dw,
       cu.neta,
       round((p.avaluo - p.avaluo_exento_dw) * 1.042 * 0.01 * 0.5) as cuota_neta_calc,
       cu.neta / round((p.avaluo - p.avaluo_exento_dw) * 1.1042 * 0.01 * 0.5) as divv
  from av30_catastro.gui_predio gp
  join av30_catastro.catastro c
        on c.eac = '19'
  join av30_catastro.predio p
        on p.id_catastro = c.id
       and p.rol = gp.rol
  join av30_catastro.catastro_cuota cc 
        on cc.id_catastro = c.id
       and cc.activo = 1
  join av30_catastro.cuota cu
        on cu.id_catastro_cuota = cc.id
       and cu.rol = p.rol
       and cu.num_cuota = 1
 where p.avaluo > p.avaluo_exento_dw
 limit 20;
