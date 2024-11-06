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