create or replace package body avl_catastro.cat_import as

procedure import_predios is
begin
    insert into avl_catastro.predio(
           rol_cnp,
           fecha_creacion,
           eac,
           cod_comuna_actual,
           manzana_actual,
           predio_actual,
           tipo,
           tipo_camino,
           distancia_a_camino,
           tiene_bien_comun,
           cod_destino,
           cod_ubicacion,
           superficie,
           superficie_terreno,
           semestre_vigencia_desde,
           semestre_vigencia_hasta,
           otro,
           avaluo_terreno,
           avaluo_construccion,
           avaluo_global,
           avaluo_agroindustrial,
           avaluo_casa_patronal,
           avaluo_obras_complementarias,
           avaluo_total,
           avaluo_exento,
           moneda_avaluo_exento,
           tipo_abandono,
           anulacion_sobretasa,
           inicio_periodo_sobretasa,
           fin_periodo_sobretasa) 
    select p.rol,    -- TODO: dato CNP, pasar por conversion
           sysdate,  -- TODO: si se trae desde DW, deberia venir con fecha de creacion
           to_number(p.peac_eacs_codigo),
           p.comuna, -- TODO: dato actual!
           p.manzana,
           p.predio,
           case when p.peac_ind_copropiedad = 'B' then 'BC' -- revisar!
                when p.peac_ind_padre_hijo  = 'P' then 'PA' -- revisar!
                when p.peac_ind_padre_hijo  = 'H' then 'HI' -- revisar!
                else 'IN' 
           end,
           p.peac_tica_codigo,
           p.peac_distancia_a_camino,
           case when p.peac_ind_copropiedad = 'C' then 1
                else null 
           end,
           p.peac_dest_codigo,
           p.peac_ubicacion,
           p.peac_superficie_lin_tierra,
           p.peac_superficie_lin_tierra,
           nullif(p.peac_peri_agno_vig_desde, 0),
           nullif(p.peac_peri_agno_vig_hasta, 0),
           -- p.peac_piso_maximo,
           p.peac_ind_otro_1,
           coalesce(p.peac_avaluo_lin_tierra, 0),
           coalesce(p.peac_avaluo_lin_constr, 0),
           coalesce(p.peac_avaluo_global, 0),
           coalesce(p.peac_avaluo_agroindustrial, 0),
           coalesce(p.peac_avaluo_casa_patronal, 0),
           coalesce(p.peac_avaluo_oocc, 0),
           coalesce(p.peac_avaluo_total, 0),
           coalesce(p.peac_avaluo_exento, 0),
           p.peac_agno_calculo_exencion * 10 + p.peac_sem_calculo_exencion,
           p.peac_tian_codigo,
           p.peac_causal_apli_stasa,
           p.peac_cas_ini_ano * 10 + p.peac_cas_ini_sem,
           p.peac_cas_ter_ano * 10 + p.peac_cas_ter_sem
      from avl_stage.predio p
      left join avl_stage.predio p0
            on p0.rol = p.rol
           and (p0.peac_eacs_codigo > p.peac_eacs_codigo or 
                (p0.peac_eacs_codigo = p.peac_eacs_codigo and p0.fecha_registro > p.fecha_registro))
     where p.rol_padre is null
       and p0.rol is null;
end import_predios;

end cat_import;
/
