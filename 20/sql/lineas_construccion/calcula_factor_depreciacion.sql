use avaluo20;

delimiter ;
drop procedure if exists calcula_factor_depreciacion;

delimiter //
create procedure calcula_factor_depreciacion(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    declare l_ano_depreciacion int;
    
    -- Realiza cambios de clase/calidad, desde EAC anterior (esto debe realizarse inicialmente, 
    -- es anterior al avaluo de lineas)
    --   se registra (SIM_LINEA.COD_CLASE_MAPEO, SIM_LINEA.CALIDAD_MAPEO) de acuerdo a tabla MAPEO_CLASE_CALIDAD
    --   se registra SIM_LINEA.CALIDAD_PARTICULAR de acuerdo a tabla CALIDAD_LINEA    
    -- Calcula factor de depreciacion, SIM_LINEA.FACTOR_DEPRECIACION (default 1)
    -- si LINEA.ANO_CONSTRUCCION < EAC.ANO
    --    SIM_LINEA.FACTOR_DEPRECIACION = 1 - min(CLASE.MAX_DEPRECIACION, (EAC.ANO - LINEA.ANO_CONSTRUCCION) * CLASE.DEPRECIACION)

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion');

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion, update linea.[cod_clase_mapeo,calidad_mapeo]');

    -- se registra cod_clase_mapeo, calidad_mapeo, a partir de mapeo_clase_calidad
    update linea lin
      join mapeo_clase_calidad mcc
            on mcc.eac_origen = lin.eac_base
           and mcc.cod_clase_origen = lin.cod_clase_catastro
           and mcc.calidad_origen = lin.calidad_catastro
           and mcc.id_proceso = p_id_proceso
       set lin.cod_clase_mapeo = mcc.cod_clase,
           lin.calidad_mapeo = mcc.calidad
     where lin.id_proceso = p_id_proceso
       and lin.cod_comuna = p_cod_comuna
       and lin.tipo_construccion = 1;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion, update linea.[cod_clase_mapeo,calidad_mapeo]');

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion, update linea.calidad_ext');

    -- se registra sim_linea.calidad_ext a partir de calidad_linea
    update linea lin
      left join calidad_linea cli_lin -- calidad configurada a nivel de linea
            on cli_lin.id_proceso = p_id_proceso
           and cli_lin.rol = lin.rol_actual
           and cli_lin.num_linea = lin.num_linea
      left join calidad_linea cli_pre -- calidad configurada a nivel de predio
            on cli_pre.id_proceso = p_id_proceso
           and cli_pre.rol = lin.rol_actual
           and cli_pre.num_linea is null
      left join calidad_linea cli_man -- calidad configurada a nivel de manzana
            on cli_man.id_proceso = p_id_proceso
           and cli_man.cod_comuna = lin.cod_comuna
           and cli_man.manzana = lin.manzana
           and cli_man.rol is null
           and cli_man.num_linea is null
      left join calidad_linea cli_com -- calidad configurada a nivel de comuna
            on cli_com.id_proceso = p_id_proceso
           and cli_com.cod_comuna = lin.cod_comuna
           and cli_com.manzana is null
           and cli_com.rol is null
           and cli_com.num_linea is null
       set lin.calidad_ext = coalesce(cli_lin.calidad,
                                      cli_pre.calidad,
                                      cli_man.calidad,
                                      cli_com.calidad)
     where lin.id_proceso = p_id_proceso
       and lin.cod_comuna = p_cod_comuna
       and lin.tipo_construccion = 1
       and (cli_lin.id_proceso is not null or
            cli_pre.id_proceso is not null or
            cli_man.id_proceso is not null or
            cli_com.id_proceso is not null);

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion, update linea.calidad_ext');

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion, update linea.factor_depreciacion_calc');

    select ano_depreciacion
      into l_ano_depreciacion
      from proceso
     where id = p_id_proceso;

    update linea lin
      join proceso sim
            on sim.id = p_id_proceso
      join eac
            on eac.eac = sim.eac
      join clase cla
            on cla.id_proceso = p_id_proceso
           and cla.cod_clase = lin.cod_clase
       set lin.factor_depreciacion_calc = 1 - least(cla.max_depreciacion / 100, (coalesce(l_ano_depreciacion, eac.ano) - coalesce(lin.ano_construccion, 0)) * cla.depreciacion / 100)
       -- JCN, 08/08: se considera año 2022 para coincidir con calculo simulacion 0:
       -- set lin.factor_depreciacion_calc = 1 - least(cla.max_depreciacion / 100, (2022 - coalesce(lin.ano_construccion, 0)) * cla.depreciacion / 100)
     where lin.id_proceso = p_id_proceso
       and lin.cod_comuna = p_cod_comuna
       and lin.tipo_construccion = 1
       and lin.ano_construccion < eac.ano
       -- and lin.ano_construccion > 0
       -- clases P y W (piscinas y pavimento) no se deprecian, segun anexo 3
       and lin.cod_clase not in ('P', 'W')
       -- clases con descripcion 'FALT*' no estan siendo consideradas por Informatica
       and not cla.descripcion like 'FALT%';

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion, update linea.factor_depreciacion_calc');
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion');
end;
//

delimiter ;
