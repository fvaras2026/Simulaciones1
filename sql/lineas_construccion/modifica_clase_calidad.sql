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

    -- se registra sim_linea.calidad particular a partir de calidad_linea, a nivel de comuna
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join calidad_linea cli
            on cli.eac = p_eac
           and cli.simulacion = p_simulacion
           and cli.cod_comuna = pre.cod_comuna
           and cli.manzana is null
           and cli.rol is null
           and cli.num_linea is null
       set lin.calidad_particular = cli.calidad
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO';

    -- se registra sim_linea.calidad particular a partir de calidad_linea, a nivel de manzana
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join calidad_linea cli
            on cli.eac = p_eac
           and cli.simulacion = p_simulacion
           and cli.cod_comuna = pre.cod_comuna
           and cli.manzana = pre.manzana
           and cli.rol is null
           and cli.num_linea is null
       set lin.calidad_particular = cli.calidad
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO';

    -- se registra sim_linea.calidad particular a partir de calidad_linea, a nivel de rol
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join calidad_linea cli
            on cli.eac = p_eac
           and cli.simulacion = p_simulacion
           and cli.rol = lin.rol
           and cli.num_linea is null
       set lin.calidad_particular = cli.calidad
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO';

    -- se registra sim_linea.calidad particular a partir de calidad_linea, a nivel de linea
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join calidad_linea cli
            on cli.eac = p_eac
           and cli.simulacion = p_simulacion
           and cli.rol = lin.rol
           and cli.num_linea = lin.num_linea
       set lin.calidad_particular = cli.calidad
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo = 'CO';
end;
//

delimiter ;
