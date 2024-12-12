select 'peac_eacs_codigo',
       'pnb_comuna_cnp',
       'pnb_manzana_cnp',
       'pnb_predio_cnp',
       'peac_tian_codigo',
       'peac_causal_anu_stasa',
       'peac_cas_anu_ano',
       'peac_cas_anu_sem',
       'peac_causal_apli_stasa',
       'peac_cas_ini_ano',
       'peac_cas_ini_sem',
       'peac_cas_ter_ano',
       'peac_cas_ter_sem',
       'peac_marca_munic_1',
       'peac_marca_munic_2',
       'peac_marca_munic_3',
       'peac_marca_munic_4'
 union all
select distinct * from (
select peac_eacs_codigo,
       pnb_comuna_cnp,
       pnb_manzana_cnp,
       pnb_predio_cnp,
       peac_tian_codigo,
       peac_causal_anu_stasa,
       peac_cas_anu_ano,
       peac_cas_anu_sem,
       peac_causal_apli_stasa,
       peac_cas_ini_ano,
       peac_cas_ini_sem,
       peac_cas_ter_ano,
       peac_cas_ter_sem,
       peac_marca_munic_1,
       peac_marca_munic_2,
       peac_marca_munic_3,
       peac_marca_munic_4
  from av30_stage.predio p 
 where trim(peac_causal_anu_stasa) <> ''
   and peac_cas_anu_ano > 0
 union all 
select * from (
select peac_eacs_codigo,
       pnb_comuna_cnp,
       pnb_manzana_cnp,
       pnb_predio_cnp,
       peac_tian_codigo,
       peac_causal_anu_stasa,
       peac_cas_anu_ano,
       peac_cas_anu_sem,
       peac_causal_apli_stasa,
       peac_cas_ini_ano,
       peac_cas_ini_sem,
       peac_cas_ter_ano,
       peac_cas_ter_sem,
       peac_marca_munic_1,
       peac_marca_munic_2,
       peac_marca_munic_3,
       peac_marca_munic_4
  from av30_stage.predio p 
 where trim(peac_causal_apli_stasa) <> trim(peac_tian_codigo)
 limit 10) t
 union all 
select * from (
select peac_eacs_codigo,
       pnb_comuna_cnp,
       pnb_manzana_cnp,
       pnb_predio_cnp,
       peac_tian_codigo,
       peac_causal_anu_stasa,
       peac_cas_anu_ano,
       peac_cas_anu_sem,
       peac_causal_apli_stasa,
       peac_cas_ini_ano,
       peac_cas_ini_sem,
       peac_cas_ter_ano,
       peac_cas_ter_sem,
       peac_marca_munic_1,
       peac_marca_munic_2,
       peac_marca_munic_3,
       peac_marca_munic_4
  from av30_stage.predio p 
 where p.peac_marca_munic_1 is not null
 limit 5) t2
 union all 
select * from (
select peac_eacs_codigo,
       pnb_comuna_cnp,
       pnb_manzana_cnp,
       pnb_predio_cnp,
       peac_tian_codigo,
       peac_causal_anu_stasa,
       peac_cas_anu_ano,
       peac_cas_anu_sem,
       peac_causal_apli_stasa,
       peac_cas_ini_ano,
       peac_cas_ini_sem,
       peac_cas_ter_ano,
       peac_cas_ter_sem,
       peac_marca_munic_1,
       peac_marca_munic_2,
       peac_marca_munic_3,
       peac_marca_munic_4
  from av30_stage.predio p 
 where p.peac_marca_munic_3 is not null
 limit 5) t3
 union all 
select * from (
select peac_eacs_codigo,
       pnb_comuna_cnp,
       pnb_manzana_cnp,
       pnb_predio_cnp,
       peac_tian_codigo,
       peac_causal_anu_stasa,
       peac_cas_anu_ano,
       peac_cas_anu_sem,
       peac_causal_apli_stasa,
       peac_cas_ini_ano,
       peac_cas_ini_sem,
       peac_cas_ter_ano,
       peac_cas_ter_sem,
       peac_marca_munic_1,
       peac_marca_munic_2,
       peac_marca_munic_3,
       peac_marca_munic_4
  from av30_stage.predio p 
 where p.peac_marca_munic_4 is not null
 limit 5) t4
 order by 1, 2, 3, 4
 ) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/varios/bbrr_predio_eac.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 07/11/2024:

-- carga SNE:

update av30_proceso.param_compuesto
   set activo = 0
 where eac = '18'
   and nombre = 'sne'
   and activo = 1;

insert into av30_proceso.param_compuesto(nombre, fecha_creacion, eac, activo, descripcion)
values ('sne', current_date(), '18', 1, 'sne para EAC 18, simulacion 10');

load data infile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/param/sne.csv'
into table av30_stage.sne
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @tipo,
    @periodo,
    @comuna,
    @manzana,
    @predio,
    @estado,
    @observacion
)
set rol = concat(lpad(@comuna,  5, '0'),
                 lpad(@manzana, 5, '0'),
                 lpad(@predio,  5, '0'));

insert into av30_param_predio.sne(id_param, rol)
select distinct 218, coalesce(rcc.rol_cnp, s.rol)
  from av30_stage.sne s
  left join av30_general.rol_cambio_comuna rcc on rcc.rol_actual = s.rol;

-- 13/11/2024:

-- carga de catastro (asumo por ahora que moneda de giro es 2024/2, por revisar)
call cat_insert('18', date'2024-11-13', 20242, 20242, 'catastro SNE 13-nov-2024');

insert into av30_proceso.param_compuesto(nombre, fecha_creacion, eac, activo, descripcion)
values ('sne', current_date(), '18', 0, 'sne para EAC 18, simulacion 11');

insert into av30_param_predio.sne(id_param, rol)
select distinct 222, coalesce(rcc.rol_cnp, s.rol)
  from av30_stage.sne s
  left join av30_general.rol_cambio_comuna rcc on rcc.rol_actual = s.rol;

-- 10/12/2024:

update av30_proceso.tasa
   set tasa = 1.23
 where eac = '17'
   and tasa = 1.137;

update av30_proceso.tasas
   set tasa1 = 1.23
 where eac = '17'
   and tasa1 = 1.137;

update av30_proceso.tasas
   set tasa2 = 1.23
 where eac = '17'
   and tasa2 = 1.137;

update av30_catastro.cuota_sag cs
  join av30_catastro.predio p on p.id_catastro = 21 and p.rol = cs.rol and p.eac_base = '15'
   set cs.cuota_sin_alza_gradual = (cs.avaluo - coalesce(cs.avaluo_exento, 0)) * 1.23 / 200
 where cs.id_catastro_cuota_sag = 14;
