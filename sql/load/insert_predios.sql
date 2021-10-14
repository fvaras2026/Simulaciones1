delimiter ;
drop procedure if exists insert_predios;

delimiter //
create 
-- definer = jnavarro 
procedure insert_predios(
    p_eac varchar(10)
)
modifies sql data
begin
    -- insert into predio
    insert into predio(
           rol,
           cod_comuna,
           manzana,
           num_predio) -- pendiente direccion
    select concat(de_cmn_cnp, de_mnz_cnp, de_prd_cnp) as rol,
           de_cmn_cnp,
           de_mnz_cnp,
           de_prd_cnp
      from stg_predio;

    insert into log(texto) values('insert into predio realizado');
    commit;

    -- insert into predio_eac
    insert into predio_eac(
           eac,
           -- tipo, -- pendiente
           rol,
           eac_base,
           cod_destino,
           cod_ubicacion,
           -- superficie, -- pendiente
           anulacion_sobretasa,
           -- esta_abandonado,
           -- ano_vigencia_desde,
           -- ano_vigencia_hasta,
           piso_maximo,
           cod_exencion1,
           ano_exencion1,
           cod_exencion2,
           ano_exencion2,
           avaluo_total_anterior,
           avaluo_exento_anterior,
           avaluo_global)
    select p_eac,
           concat(de_cmn_cnp, de_mnz_cnp, de_prd_cnp) as rol,
           de_cod_eac,
           de_cod_dst,
           de_ubc,
           de_tip_anul_sobret,
           -- de_ind_abandono, -- ver formato!
           -- de_cod_per_vgn_ini, -- parece incluir ano y semestre! se usa para algo?
           -- de_cod_per_vgn_fin, -- parece incluir ano y semestre! se usa para algo?
           de_piso_max,
           de_cod_exen_1,
           nullif(de_ano_ter_exen_1, 0) de_ano_ter_exen_1,
           de_cod_exen_2,
           nullif(de_ano_ter_exen_2, 0) de_ano_ter_exen_2,
           de_mon_avl_tot, -- verificar que sean datos de avaluo anterior!
           de_mon_avl_exe, -- verificar que sean datos de avaluo anterior!
           de_mon_avl_glo_ant
      from stg_predio;

    insert into log(texto) values('insert into predio_eac realizado');
    commit;
end;
//

delimiter ;
