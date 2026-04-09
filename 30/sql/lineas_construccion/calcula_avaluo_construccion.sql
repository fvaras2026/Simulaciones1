use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_avaluo_construccion;
drop procedure if exists avaluo30.calcula_avaluo_construccion_comuna;
drop procedure if exists avaluo30.calcula_avaluo_construccion_pais;
drop procedure if exists avaluo30.calcula_avaluo_construccion_todo;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_construccion_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call calcula_avaluo_construccion_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create procedure calcula_avaluo_construccion_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Calcula avaluo de linea (de construccion), SIM_LINEA.AVALUO
    --   SIM_LINEA.VALOR_UNITARIO = CALIDAD.VALOR_UF 
    --                            * SIMULACION.FACTOR_LINEA_CONSTRUCCION 
    --                            * SIMULACION.UF
    --   SIM_LINEA.AVALUO = SUPERFICIE 
    --                    * VALOR_UNITARIO 
    --                    * FACTOR_DEPRECIACION 
    --                    * FACTOR_GUIA_COMERCIAL 
    --                    * FACTOR_CORRECTOR_COMERCIAL 
    --                    * FACTOR_COMUNAL 
    --                    * FACTOR_CONDICION 
    --                    * FACTOR_OTROS
    --   SIM_LINEA.AVALUO es una columna calculada

    declare l_inflacion decimal(10,6);
    declare l_deflacion decimal(10,6);

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_construccion') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_construccion');

    drop temporary table if exists tmp_predio_comuna;

    create temporary table tmp_predio_comuna (
        rol varchar(15) not null,
        primary key (rol)
    )
    select pre.rol
      from av30_proceso.proceso s
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.tipo <> 'RP'
           and pre.cod_comuna = p_cod_comuna
     where s.id = p_id_proceso;

    select coalesce(infl.factor_actualizacion, 1),
           coalesce(defl.factor_actualizacion, 1)
      into l_inflacion,
           l_deflacion
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.param_compuesto vco
            on vco.id = s.id_param_valor_construccion
      join av30_proceso.eac e
            on e.eac = s.eac
      left join av30_proceso.eac eb
            on eb.eac = e.eac_base
           and pp.es_simulacion0 = 1
      left join av30_general.cambio_moneda infl -- inflacion
            on infl.moneda1 = vco.moneda_montos
           and infl.moneda2 = coalesce(eb.moneda, e.moneda)
      left join av30_general.cambio_moneda defl -- deflacion
            on defl.moneda1 = coalesce(eb.moneda, e.moneda)
           and defl.moneda2 = vco.moneda_montos
     where s.id = p_id_proceso;

    insert into av30_simulacion.linea_construccion(
           id_proceso,
           rol,
           num_linea,
           -- factores construccion
           factor_grupo_comunal,
           factor_condicion,
           factor_construccion_altura,
           factor_corrector_comercial,
           factor_depreciacion,
           factor_guia_comercial,
           factor_otros,
           -- avaluo
           valor_unitario)
    select s.id,
           lin.rol,
           lin.num_linea,
           lin.factor_comuna,
           lin.factor_condicion,
           fpi.factor as factor_construccion_altura,
           lin.factor_corrector_comercial,
           fde.factor as factor_depreciacion,
           lin.factor_guia_comercial,
           lic.factor_otros,
           -- version que replica calculo informatica (incluye ajuste en este punto, es raro)
           -- round(round(
           --     case when s.tipo_moneda_construccion = 'UF' then cal.valor_uf * s.monto_uf else cal.valor_pesos end
           --     * coalesce(s.factor_construccion, 1))
           --   * coalesce(cam.factor_actualizacion, 1)    -- ajuste hacia adelante
           --   / coalesce(camd.factor_actualizacion, 1))  -- ajuste hacia atras
           -- as valor_unitario
           /*
           round(
               case when s.tipo_moneda_construccion = 'UF' then cal.valor_uf * s.monto_uf else cal.valor_pesos end
             * coalesce(cam.factor_actualizacion, 1)    -- ajuste hacia adelante
             / coalesce(camd.factor_actualizacion, 1))  -- ajuste hacia atras
           as valor_unitario
           */
           round(
               vcc.valor -- TODO: reincorporar soporte de UF, si se justifica hacia adelante
             * coalesce(pp.factor_construccion, 1)
             -- * coalesce(cam.factor_actualizacion, 1)    -- ajuste hacia adelante
             * l_inflacion
             -- / coalesce(camd.factor_actualizacion, 1))  -- ajuste hacia atras
             / l_deflacion)
           as valor_unitario
      from av30_proceso.proceso s
      straight_join tmp_predio_comuna pre
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.rol = pre.rol
           and lin.tipo_construccion = 1
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
      -- TODO: parametrizar uso de valores! como en construccion...
      join av30_proceso.param_compuesto vco
            on vco.id = s.id_param_valor_construccion
      join av30_param_construccion.valor_construccion vcc
            on vcc.id_param = s.id_param_valor_construccion
           and vcc.cod_clase = lic.cod_clase
           and vcc.calidad = lic.calidad
      left join av30_simulacion.linea_factor fde
            on fde.id_proceso = s.id
           and fde.rol = lin.rol
           and fde.tipo = lin.tipo
           and fde.num_linea = lin.num_linea
           and fde.cod_factor = 'DEPRE'
      left join av30_simulacion.linea_factor fpi
            on fpi.id_proceso = s.id
           and fpi.rol = lin.rol
           and fpi.tipo = lin.tipo
           and fpi.num_linea = lin.num_linea
           and fpi.cod_factor = 'COALT'
      /*
      -- actualizacion valor UF a moneda EAC
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = case when pp.es_simulacion0 = 0
                            then s.eac
                            else pre.eac_base
                       end
      left join av30_general.cambio_moneda cam
            -- on cam.moneda1 = s.moneda_construccion
            on cam.moneda1 = vco.moneda_montos
           and cam.moneda2 = e.moneda
      left join av30_general.cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = e.moneda
           -- and camd.moneda2 = s.moneda_construccion
           and camd.moneda2 = vco.moneda_montos
      */
     where s.id = p_id_proceso;

    insert into av30_simulacion.linea_avaluo(
           id_proceso,
           rol,
           tipo,
           num_linea,
           superficie,
           -- avaluo
           valor_unitario,
           -- avaluo_calc,
           factor_actualizacion, -- ojo, el valor unitario ya incluye esta actualizacion
           avaluo)
    select s.id,
           lin.rol,
           lin.tipo,
           lin.num_linea,
           lic.superficie,
           -- valor unitario
           -- lco.valor_unitario * coalesce(s.factor_construccion, 1),
           lco.valor_unitario,
           -- IPC
           -- coalesce(cam.factor_actualizacion, 1)     -- ajuste hacia adelante
           -- / coalesce(camd.factor_actualizacion, 1), -- ajuste hacia atras
           l_inflacion / l_deflacion,
           -- avaluo
           -- round(lco.valor_unitario * coalesce(s.factor_construccion, 1))
           round(lco.valor_unitario
               * lic.superficie 
               * coalesce(lco.factor_grupo_comunal, 1)
               * coalesce(lco.factor_condicion, 1)
               * coalesce(lco.factor_construccion_altura, 1)
               * coalesce(lco.factor_corrector_comercial, 1)
               * coalesce(lco.factor_depreciacion, 1)
               * coalesce(lco.factor_guia_comercial, 1)
               * coalesce(lco.factor_otros, 1)
           )
      from av30_proceso.proceso s
      straight_join tmp_predio_comuna pre
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.param_compuesto vco
            on vco.id = s.id_param_valor_construccion
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.rol = pre.rol
           and lin.tipo_construccion = 1
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
      join av30_simulacion.linea_construccion lco
            on lco.id_proceso = s.id
           and lco.rol = lin.rol
           and lco.num_linea = lin.num_linea
      /*
      -- actualizacion valor UF a moneda EAC
      join av30_proceso.eac e
            on e.eac = case when pp.es_simulacion0 = 0
                            then s.eac
                            else pre.eac_base
                       end
      left join av30_general.cambio_moneda cam
            -- on cam.moneda1 = s.moneda_construccion
            on cam.moneda1 = vco.moneda_montos
           and cam.moneda2 = e.moneda
      left join av30_general.cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = e.moneda
           -- and camd.moneda2 = s.moneda_construccion
           and camd.moneda2 = vco.moneda_montos
      */
     where s.id = p_id_proceso;

    drop temporary table if exists tmp_predio_comuna;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_construccion');
end;
//

create procedure calcula_avaluo_construccion_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    declare l_inflacion decimal(10,6);
    declare l_deflacion decimal(10,6);

    select coalesce(infl.factor_actualizacion, 1),
           coalesce(defl.factor_actualizacion, 1)
      into l_inflacion,
           l_deflacion
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.param_compuesto vco
            on vco.id = s.id_param_valor_construccion
      join av30_proceso.eac e
            on e.eac = s.eac
      left join av30_proceso.eac eb
            on eb.eac = e.eac_base
           and pp.es_simulacion0 = 1
      left join av30_general.cambio_moneda infl -- inflacion
            on infl.moneda1 = vco.moneda_montos
           and infl.moneda2 = coalesce(eb.moneda, e.moneda)
      left join av30_general.cambio_moneda defl -- deflacion
            on defl.moneda1 = coalesce(eb.moneda, e.moneda)
           and defl.moneda2 = vco.moneda_montos
     where s.id = p_id_proceso;

    insert into av30_simulacion.linea_construccion(
           id_proceso,
           rol,
           num_linea,
           -- factores construccion
           factor_grupo_comunal,
           factor_condicion,
           factor_construccion_altura,
           factor_corrector_comercial,
           factor_depreciacion,
           factor_guia_comercial,
           factor_otros,
           -- avaluo
           valor_unitario)
    select s.id,
           lin.rol,
           lin.num_linea,
           lin.factor_comuna,
           lin.factor_condicion,
           fpi.factor as factor_construccion_altura,
           lin.factor_corrector_comercial,
           fde.factor as factor_depreciacion,
           lin.factor_guia_comercial,
           lic.factor_otros,
           round(
               vcc.valor -- TODO: reincorporar soporte de UF, si se justifica hacia adelante
             * coalesce(pp.factor_construccion, 1)
             * l_inflacion
             / l_deflacion)
           as valor_unitario
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.tipo_construccion = 1
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.rol = lin.rol
           and pre.tipo <> 'RP'
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
      -- TODO: parametrizar uso de valores! como en construccion...
      join av30_proceso.param_compuesto vco
            on vco.id = s.id_param_valor_construccion
      join av30_param_construccion.valor_construccion vcc
            on vcc.id_param = s.id_param_valor_construccion
           and vcc.cod_clase = lic.cod_clase
           -- version estandar
           and vcc.calidad = lic.calidad
           -- modificacion temporal, para sim 25
           -- and vcc.calidad = case when pre.tiene_bien_comun = 1 and pre.cod_destino in ('L', 'Z') then coalesce(m.calidad_bc, lic.calidad) else lic.calidad end
      left join av30_simulacion.linea_factor fde
            on fde.id_proceso = s.id
           and fde.rol = lin.rol
           and fde.tipo = lin.tipo
           and fde.num_linea = lin.num_linea
           and fde.cod_factor = 'DEPRE'
      left join av30_simulacion.linea_factor fpi
            on fpi.id_proceso = s.id
           and fpi.rol = lin.rol
           and fpi.tipo = lin.tipo
           and fpi.num_linea = lin.num_linea
           and fpi.cod_factor = 'COALT'
     where s.id = p_id_proceso;

    insert into av30_simulacion.linea_avaluo(
           id_proceso,
           rol,
           tipo,
           num_linea,
           superficie,
           valor_unitario,
           factor_actualizacion, -- ojo, el valor unitario ya incluye esta actualizacion
           avaluo)
    select s.id,
           lin.rol,
           lin.tipo,
           lin.num_linea,
           lic.superficie,
           -- valor unitario
           lco.valor_unitario,
           -- IPC
           l_inflacion / l_deflacion,
           -- avaluo
           round(lco.valor_unitario
               * lic.superficie 
               * coalesce(lco.factor_grupo_comunal, 1)
               * coalesce(lco.factor_condicion, 1)
               * coalesce(lco.factor_construccion_altura, 1)
               * coalesce(lco.factor_corrector_comercial, 1)
               * coalesce(lco.factor_depreciacion, 1)
               * coalesce(lco.factor_guia_comercial, 1)
               * coalesce(lco.factor_otros, 1)
           )
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.param_compuesto vco
            on vco.id = s.id_param_valor_construccion
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.tipo_construccion = 1
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.rol = lin.rol
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
      join av30_simulacion.linea_construccion lco
            on lco.id_proceso = s.id
           and lco.rol = lin.rol
           and lco.num_linea = lin.num_linea
     where s.id = p_id_proceso;
end;
//

delimiter ;
