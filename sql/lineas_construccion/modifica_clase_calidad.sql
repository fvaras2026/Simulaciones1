delimiter ;
drop procedure if exists modifica_clase_calidad;

delimiter //
create procedure modifica_clase_calidad(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Realiza cambios de clase/calidad, desde EAC anterior (esto debe realizarse inicialmente, 
    -- es anterior al avaluo de lineas)
    --   se registra (SIM_LINEA.COD_CLASE_MAPEO, SIM_LINEA.CALIDAD_MAPEO) de acuerdo a tabla MAPEO_CLASE_CALIDAD
    --   se registra SIM_LINEA.CALIDAD_PARTICULAR de acuerdo a tabla CALIDAD_LINEA
    
    -- se registra cod_clase_mapeo, calidad_mapeo, a partir de mapeo_clase_calidad
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join mapeo_clase_calidad mcc
            on mcc.eac = p_eac
           and mcc.simulacion = p_simulacion
           and mcc.eac_origen = pre.eac_base
           and mcc.cod_clase_origen = lin.cod_clase_catastro
           and mcc.calidad_origen = lin.calidad_catastro
       set lin.cod_clase_mapeo = mcc.cod_clase,
           lin.calidad_mapeo = mcc.calidad
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO';

    -- se registra sim_linea.calidad_particular a partir de calidad_linea
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      left join calidad_linea cli_lin -- calidad configurada a nivel de linea
            on cli_lin.eac = p_eac
           and cli_lin.simulacion = p_simulacion
           and cli_lin.rol = lin.rol
           and cli_lin.num_linea = lin.num_linea
      left join calidad_linea cli_pre -- calidad configurada a nivel de predio
            on cli_pre.eac = p_eac
           and cli_pre.simulacion = p_simulacion
           and cli_pre.rol = lin.rol
           and cli_pre.num_linea is null
      left join calidad_linea cli_man -- calidad configurada a nivel de manzana
            on cli_man.eac = p_eac
           and cli_man.simulacion = p_simulacion
           and cli_man.cod_comuna = pre.cod_comuna
           and cli_man.manzana = pre.manzana
           and cli_man.rol is null
           and cli_man.num_linea is null
      left join calidad_linea cli_com -- calidad configurada a nivel de comuna
            on cli_com.eac = p_eac
           and cli_com.simulacion = p_simulacion
           and cli_com.cod_comuna = pre.cod_comuna
           and cli_com.manzana is null
           and cli_com.rol is null
           and cli_com.num_linea is null
       set lin.calidad_particular = coalesce(cli_lin.calidad,
                                             cli_pre.calidad,
                                             cli_man.calidad,
                                             cli_com.calidad)
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO'
       and (cli_lin.eac is not null or
            cli_pre.eac is not null or
            cli_man.eac is not null or
            cli_com.eac is not null);
end;
//

delimiter ;
