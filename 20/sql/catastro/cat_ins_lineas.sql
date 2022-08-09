use avaluo20;

delimiter ;
drop procedure if exists cat_ins_lineas;
drop procedure if exists cat_ins_lineas_pais;

delimiter //
create 
-- definer = jnavarro 
procedure cat_ins_lineas_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    if tarea_cerrada(p_id_proceso, '0', 'cat_ins_lineas_pais') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, '0', 'cat_ins_lineas_pais');

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call cat_ins_lineas(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'cat_ins_lineas_pais');
end;
//

create 
-- definer = jnavarro 
procedure cat_ins_lineas(
    p_id_proceso int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'cat_ins_lineas') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'cat_ins_lineas');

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
      join avaluo20.predio p
            on p.id_proceso = p_id_proceso
           and p.rol = l.rol
      left join avaluo20_stage.stg_linea l0
            on l0.rol = l.rol
           and l0.dec_tipo_lin = l.dec_tipo_lin
           and l0.dec_nro = l.dec_nro
           and (l0.dec_cod_eac > l.dec_cod_eac or 
                (l0.dec_cod_eac = l.dec_cod_eac and l0.fecha_carga_dw > l.fecha_carga_dw))
     where l.comuna = p_cod_comuna
       and l0.rol is null;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'cat_ins_lineas');
end;
//

delimiter ;
