-- esto deberia cargarse desde maelinpre.csv,
-- por ahora lo cargamos desde simlinpre.csv
insert into av30_catastro.linea (
       id_catastro,
       rol,
       tipo,
       num_linea,
       frente,
       cod_ah,
       cod_destino,
       superficie,
       ano_construccion,
       cod_clase,
       calidad,
       numero_piso,
       cod_condicion,
       fondo_ext,
       cod_excepcion,
       factor_altura,
       factor_corrector_terreno,
       factor_excepcion,
       factor_frente_fondo,
       factor_guia_terreno,
       factor_superficie,
       factor_corrector_comercial,
       factor_depreciacion,
       factor_guia_comercial,
       factor_otros
)
select r.id_catastro,
       concat(l.dec_cmn_cnp, l.dec_mnz_cnp, l.dec_prd_cnp) as rol,
       case when l.dec_tipo_lin = 'C' then 'CO' else 'TN' end as tipo,
       l.dec_nro,
       l.det_frn,
       l.det_cod_ah,
       l.dec_cod_dst,
       l.des_sup,
       l.dec_ano_cons,
       l.dec_cod_cls_cons,
       l.dec_cod_cld_cons,
       l.dec_nro_piso,
       l.dec_cod_cnd_esp,
       l.det_fondo,
       l.det_aj_cod_excep,
       l.det_aj_alt,
       l.det_cfc_crr,
       l.det_aj_fac_excep,
       l.det_aj_ff,
       l.det_cfc_gui,
       l.det_aj_sup,
       l.dec_cfc_crr_cmr,
       l.dec_cfc_dep, 
       l.dec_cfc_gui_cmr,
       l.dec_cfc_otro
  from av30_stage.simlinpre l
  join av30_proceso.proceso r -- simulacion reavaluo
        on r.id = 360;

insert into av30_simulacion.linea (
       id_proceso,
       rol,
       tipo,
       num_linea,
       frente,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno,
       factor_altura,
       factor_guia_comercial,
       factor_corrector_comercial,
       factor_condicion
)
select r.id,
       concat(l.dec_cmn_cnp, l.dec_mnz_cnp, l.dec_prd_cnp) as rol,
       case when l.dec_tipo_lin = 'C' then 'CO' else 'TN' end as tipo,
       l.dec_nro,
       l.det_frn,
       l.det_cod_ah,
       l.det_aj_cod_excep,
       l.det_aj_fac_excep,
       l.det_cfc_gui,
       l.det_aj_alt,
       l.dec_cfc_gui_cmr,
       l.dec_cfc_crr_cmr,
       l.dec_cfc_otro
  from av30_stage.simlinpre l
  join av30_proceso.proceso r -- simulacion reavaluo
        on r.id = 360;

insert into av30_simulacion.linea_terreno (
       id_proceso,
       rol,
       num_linea,
       factor_altura,
       factor_corrector_terreno,
       factor_excepcion,
       factor_frente_fondo,
       factor_guia_terreno,
       factor_superficie,
       valor_unitario
)
select r.id,
       concat(l.dec_cmn_cnp, l.dec_mnz_cnp, l.dec_prd_cnp) as rol,
       l.dec_nro,
       l.det_aj_alt,
       l.det_cfc_crr,
       l.det_aj_fac_excep,
       l.det_aj_ff,
       l.det_cfc_gui,
       l.det_aj_sup,
       0 -- al parecer el valor unitario no esta en simlinpre
  from av30_stage.simlinpre l
  join av30_proceso.proceso r -- simulacion reavaluo
        on r.id = 360
 where l.dec_tipo_lin = 'T';

insert into av30_simulacion.linea_avaluo (
       id_proceso,
       rol,
       tipo,
       num_linea,
       superficie,
       valor_unitario,
       avaluo
)
select r.id,
       concat(l.dec_cmn_cnp, l.dec_mnz_cnp, l.dec_prd_cnp) as rol,
       case when l.dec_tipo_lin = 'C' then 'CO' else 'TN' end as tipo,
       l.dec_nro,
       coalesce(case when l.dec_tipo_lin = 'C' then 
           cast(coalesce(case when l.dec_sup_vol regexp '^[0-9,.]+$' = 0 then '0' else l.dec_sup_vol end, '0') as decimal(11,2)) 
           else l.des_sup end, 0) as superficie,
       0,
       coalesce(l.dec_avaluo, 0)
  from av30_stage.simlinpre l
  join av30_proceso.proceso r -- simulacion reavaluo
        on r.id = 360;

/*
-- reavinf_ins_lineas: insert lineas (reavaluo informatica)

use avaluo20;

delimiter ;
drop procedure if exists reavinf_ins_lineas;

delimiter //
create 
-- definer = jnavarro 
procedure reavinf_ins_lineas(
    p_id_proceso int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'reavinf_ins_lineas') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'reavinf_ins_lineas');

    insert into avaluo20.linea(
           id_proceso,
           eac_base,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           tipo,
           num_linea,
           ano_construccion,
           cod_ah,
           cod_destino_predio,
           cod_destino,
           cod_clase_catastro,
           calidad_catastro,
           superficie,
           numero_piso,
           frente,
           fondo_ext,
           factor_frente_fondo_ext,
           factor_superficie_ext,
           cod_excepcion_ext,
           factor_excepcion_ext,
           factor_altura_ext,
           factor_guia_terreno_ext,
           factor_corrector_terreno_ext,
           factor_depreciacion_ext,
           factor_guia_comercial_ext,
           factor_corrector_comercial_ext,
           factor_otros_ext,
           cod_condicion,
           avaluo_ext

           /*
           -- columnas aun no manejadas
           dec_cod_est_cons_agr,
           des_tipo_lna_trr,
           des_cod_sec_cmn_agr,
           des_cod_tip_exn,
           des_cod_suelo,
           det_ind_geo,
           det_cfc_uso_exclu
           */
           )
    select p_id_proceso,
           l.dec_cod_eac,
           concat(l.dec_cmn_cnp, l.dec_mnz_cnp, l.dec_prd_cnp) as rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           case when l.dec_tipo_lin = 'C' then 'CO' else 'TN' end as tipo,
           l.dec_nro,
           l.dec_ano_cons,
           l.det_cod_ah,
           p.cod_destino,
           l.dec_cod_dst,
           l.dec_cod_cls_cons,
           convert(l.dec_cod_cld_cons, decimal(2,0)) calidad, 
           coalesce(case when l.dec_tipo_lin = 'C' then 
               cast(coalesce(case when l.dec_sup_vol regexp '^[0-9,.]+$' = 0 then '0' else l.dec_sup_vol end, '0') as decimal(11,2)) 
               else l.des_sup end, 0) as superficie,
           convert(l.dec_nro_piso, decimal(3,0)) numero_piso,
           l.det_frn,
           convert(l.det_fondo, decimal(9,0)) fondo,
           l.det_aj_ff,
           l.det_aj_sup,
           l.det_aj_cod_excep,
           l.det_aj_fac_excep,
           l.det_aj_alt,
           l.det_cfc_gui,
           l.det_cfc_crr,
           l.dec_cfc_dep,
           l.dec_cfc_gui_cmr,
           l.dec_cfc_crr_cmr,
           l.dec_cfc_otro,
           l.dec_cod_cnd_esp,
           l.dec_avaluo

           /*
           -- columnas aun no manejadas
           dec_cod_est_cons_agr,
           des_tipo_lna_trr,
           des_cod_sec_cmn_agr,
           des_cod_tip_exn,
           des_cod_suelo,
           det_ind_geo,
           det_cfc_uso_exclu
           */
      from avaluo20_stage.stg_sim_linea l
      join avaluo20.predio p
            on p.id_proceso = p_id_proceso
           and p.rol = concat(l.dec_cmn_cnp, l.dec_mnz_cnp, l.dec_prd_cnp) 
     where l.dec_cmn_cnp = p_cod_comuna;

    insert into avaluo20.log(texto) values(concat('insert into avaluo20.linea realizado para comuna ', p_cod_comuna));

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'reavinf_ins_lineas');
end;
//

delimiter ;
*/