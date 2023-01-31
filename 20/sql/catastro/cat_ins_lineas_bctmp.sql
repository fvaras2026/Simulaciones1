use avaluo20;

delimiter ;
drop procedure if exists cat_ins_lineas_bctmp;

delimiter //
create 
-- definer = jnavarro 
procedure cat_ins_lineas_bctmp(
    p_id_proceso int
)
modifies sql data
begin
    insert into linea(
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
           cod_excepcion_catastro,
           factor_excepcion_catastro,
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
           avaluo_ext)
    select p_id_proceso,
           l.dec_cod_eac,
           l.rol,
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
           convert(l.dec_cod_cld_cons, decimal(2,0)) calidad_catastro,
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
      from avaluo20_stage.stg_linea l
      join (
            select b.rol
              from brtmpnosne b
              left join brtmpnosne a
                    on a.id_proceso = 509
                   and a.rol = b.rol 
             where b.id_proceso = 510
               and a.id_proceso is null
           ) t on t.rol = l.rol
      join avaluo20.predio p
            on p.id_proceso = p_id_proceso
           and p.rol = l.rol
      left join avaluo20_stage.stg_linea l0
            on l0.rol = l.rol
           and l0.dec_tipo_lin = l.dec_tipo_lin
           and l0.dec_nro = l.dec_nro
           and (l0.dec_cod_eac > l.dec_cod_eac or 
                (l0.dec_cod_eac = l.dec_cod_eac and l0.fecha_carga_dw > l.fecha_carga_dw))
     where l0.rol is null;
end;
//

delimiter ;
