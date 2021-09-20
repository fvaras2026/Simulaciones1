delimiter ;
drop procedure if exists calcula_factor_superficie;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_superficie(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
) modifies sql data
begin
    -- Calcula factor de superficie, SIM_LINEA.FACTOR_SUPERFICIE (default 1)
    -- si SIM_PREDIO.SUPERFICIE > COMUNA_AREA_HOMOGENEA.SUPERFICIE_MAXIMA
    --     SIM_LINEA.FACTOR_SUPERFICIE = 1 + (1 - C) * (R - S) * (R + S), donde
    --         C = SIMULACION.FACTOR_PC
    --         R = COMUNA_AREA_HOMOGENEA.SUPERFICIE_MAXIMA
    --         S = SIM_PREDIO.SUPERFICIE
    -- si hay match con tabla FACTOR_SUPERFICIE (FS) se sobre-escribe SIM_LINEA.FACTOR_SUPERFICIE (logica de calculo pág 28):
    --     FACTOR_SUPERFICIE = suma(FS.FACTOR * (min(FS.SUPERFICIE_HASTA, SIM_PREDIO.SUPERFICIE) - FS.SUPERFICIE_DESDE + 1)) / SIM_PREDIO.SUPERFICIE
    -- (el ultimo bloque de la tabla debe tener superficie null)
    
    -- lin.factor_superficie_general = 1 + (1 - C) * (R - S) * (R + S)
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join comuna_area_homogenea cah
            on cah.eac = p_eac
           and cah.simulacion = p_simulacion
           and cah.cod_ah = lin.cod_ah
           and cah.cod_comuna = pre.cod_comuna
      join simulacion sim
            on sim.eac = p_eac
           and sim.simulacion = p_simulacion
       set lin.factor_superficie_general = 1
                                         + (1 - sim.factor_pc)
                                         * (cah.superficie_maxima - pre.superficie)
                                         / (cah.superficie_maxima + pre.superficie)
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN')
       and pre.superficie > cah.superficie_maxima;
    
    -- lin.factor_superficie_particular = sum(factor * (min(superficie_hasta, predio.superficie) - superficie_desde + 1)) / predio.superficie
    -- TODO: chequear que la superficie no tenga decimales (si tuviese, los límites de los rangos
    -- deberian coincidir, y habria que usar condicion: min < superficie <= max)
    update sim_linea lin
      join sim_predio pre
            on pre.eac = p_eac
           and pre.simulacion = p_simulacion
           and pre.rol = lin.rol
      join (select l.rol,
                   l.num_linea,
                   sum(f.factor * (least(coalesce(f.superficie_hasta, p.superficie), p.superficie) - f.superficie_desde + 1)) suma
              from sim_linea l
              join sim_predio p
                    on p.eac = p_eac
                   and p.simulacion = p_simulacion
                   and p.rol = l.rol
              join factor_superficie f
                    on f.eac = p_eac
                   and f.simulacion = p_simulacion
                   and f.cod_ah = l.cod_ah
                   and f.cod_comuna = p.cod_comuna
                   and f.superficie_desde <= p.superficie
             where l.eac = p_eac
               and l.simulacion = p_simulacion
               and l.tipo in ('TA', 'TN')
             group by l.rol, 
                   l.num_linea) fsu
            on fsu.rol = lin.rol
           and fsu.num_linea = lin.num_linea
       set lin.factor_superficie_particular = fsu.suma / pre.superficie
     where lin.eac = p_eac
       and lin.simulacion = p_simulacion
       and lin.tipo in ('TA', 'TN');
end;
//

delimiter ;
