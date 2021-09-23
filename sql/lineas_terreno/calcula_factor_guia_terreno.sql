delimiter ;
drop procedure if exists calcula_factor_guia_terreno;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_guia_terreno(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Calcula factor guia terreno, SIM_LINEA.FACTOR_GUIA_TERRENO (default 1)
    -- si hay match en FACTOR_PREDIO_AH, con logica de match (comuna, manzana, rol, ah)
    --     SIM_LINEA.FACTOR_GUIA_TERRENO = FACTOR_PREDIO_AH.FACTOR_GUIA_TERRENO

    -- se registra el factor guia terreno configurado a nivel de comuna
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_predio_ah fpa
            on fpa.eac = p_eac
           and fpa.simulacion = p_simulacion
           and fpa.cod_comuna = pre.cod_comuna
           and fpa.cod_ah is null
           and fpa.manzana is null
           and fpa.rol is null
       set lin.factor_guia_terreno = fpa.factor_guia_terreno
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN');

    -- se registra el factor guia terreno configurado a nivel de area homogenea
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_predio_ah fpa
            on fpa.eac = p_eac
           and fpa.simulacion = p_simulacion
           and fpa.cod_comuna = pre.cod_comuna
           and fpa.cod_ah = lin.cod_ah
           and fpa.manzana is null
           and fpa.rol is null
       set lin.factor_guia_terreno = fpa.factor_guia_terreno
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN');

    -- se registra el factor guia terreno configurado a nivel de manzana
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_predio_ah fpa
            on fpa.eac = p_eac
           and fpa.simulacion = p_simulacion
           and fpa.cod_comuna = pre.cod_comuna
           and fpa.cod_ah = lin.cod_ah
           and fpa.manzana = pre.manzana
           and fpa.rol is null
       set lin.factor_guia_terreno = fpa.factor_guia_terreno
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN');

    -- se registra el factor guia terreno configurado a nivel de rol
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join factor_predio_ah fpa
            on fpa.eac = p_eac
           and fpa.simulacion = p_simulacion
           and fpa.rol = pre.rol
       set lin.factor_guia_terreno = fpa.factor_guia_terreno
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN');
end;
//

delimiter ;
