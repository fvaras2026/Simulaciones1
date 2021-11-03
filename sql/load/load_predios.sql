-- load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/06/MAEPREEAC-REAV-2022.txt' 
load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/18/MAEPREEAC-REAV-2022.txt'
-- load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/18/SIMPREEAC-REAV-2022.txt'
into table stg_predio
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(de_cmn_cnp,
 de_mnz_cnp,
 de_prd_cnp,
 de_cod_eac,
 de_cod_dst,
 de_cod_per_vgn_ini,
 de_cod_per_vgn_fin,
 de_ubc,
 @de_mon_avl_tot,
 @de_mon_avl_exe,
 de_tip_avl_exe,
 @de_mon_avl_ter,
 @de_mon_avl_con,
 de_cod_exen_1,
 de_cod_exen_2,
 de_ano_ter_exen_1,
 de_ano_ter_exen_2,
 de_cod_grp_cmn_excep,
 @de_otro,
 de_ind_es_bcm,
 de_ind_tiene_bcm,
 de_ind_prd_padre,
 de_eac_padre,
 @de_rol_cnp_padre,
 de_tot_unid_padre,
 de_tot_unid_bc1,
 de_tot_unid_bc2,
 de_tip_anul_sobret,
 @de_mon_avl_glo,
 @de_mon_avl_glo_ant,
 de_area_homogenea,
 de_ind_abandono,
 de_per_ini_stasa,
 de_ia_per_term,
 @porc_exe_1,
 @porc_exe_2,
 de_piso_max,
 de_marca_mun,
 @sup_terreno,
 @columna_adicional) -- hay un | de mas al final...
set 
 de_mon_avl_tot = nullif(replace(trim(@de_mon_avl_tot), '.', ''), ''),
 de_mon_avl_exe = nullif(replace(trim(@de_mon_avl_exe), '.', ''), ''),
 de_mon_avl_ter = nullif(replace(trim(@de_mon_avl_ter), '.', ''), ''),
 de_mon_avl_con = nullif(replace(trim(@de_mon_avl_con), '.', ''), ''),
 de_otro = nullif(replace(@de_otro, ' ', ''), ''),
 de_rol_cnp_padre = nullif(replace(@de_rol_cnp_padre, ' ', ''), ''),
 de_mon_avl_glo = nullif(replace(trim(@de_mon_avl_glo), '.', ''), ''),
 de_mon_avl_glo_ant = nullif(replace(trim(@de_mon_avl_glo_ant), '.', ''), ''),
 porc_exe_1 = nullif(nullif(replace(replace(trim(@porc_exe_1), '.', ''), ',', '.'), ''), '.'),
 porc_exe_2 = nullif(nullif(replace(replace(trim(@porc_exe_2), '.', ''), ',', '.'), ''), '.'),
 de_sup_terreno = nullif(nullif(replace(replace(trim(@sup_terreno), '.', ''), ',', '.'), ''), '.');

commit;
