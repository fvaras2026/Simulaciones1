delimiter ;
drop procedure if exists calcula_factor_superficie;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_superficie(
    p_id_simulacion int
) modifies sql data
begin
    -- Calcula factor de superficie, SIM_LINEA.FACTOR_SUPERFICIE (default 1)
    -- si SIM_PREDIO.SUPERFICIE > COMUNA_AREA_HOMOGENEA.SUPERFICIE_MAXIMA
    --     SIM_LINEA.FACTOR_SUPERFICIE = 1 + (1 - C) * (R - S) / (FR * R + S), donde
    --         C  = SIMULACION.FACTOR_PC
    --         FR = SIMULACION.FACTOR_R
    --         R  = AREA_HOMOGENEA.SUPERFICIE_MAXIMA
    --         S  = SIM_PREDIO.SUPERFICIE
    -- si hay match con tabla FACTOR_SUPERFICIE (FS) se sobre-escribe SIM_LINEA.FACTOR_SUPERFICIE (logica de calculo pág 28):
    --     FACTOR_SUPERFICIE = suma(FS.FACTOR * (min(FS.SUPERFICIE_HASTA, SIM_PREDIO.SUPERFICIE) - FS.SUPERFICIE_DESDE + 1)) / SIM_PREDIO.SUPERFICIE
    -- (el ultimo bloque de la tabla debe tener superficie null)
    
    -- lin.factor_superficie_general = 1 + (1 - C) * (R - S) / (FR * R + S)
    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
           and pre.tipo != 'BC'
      join area_homogenea aho
            on aho.id_simulacion = p_id_simulacion
           and aho.cod_comuna = pre.cod_comuna_actual
           and aho.cod_ah = lin.cod_ah
      join simulacion sim
            on sim.id = p_id_simulacion
      left join sim_participacion_bien_comun bc
            on bc.id_simulacion = p_id_simulacion
           and bc.rol_predio = lin.rol 
       set lin.factor_superficie_general = round(1
                                                 + (1 - sim.factor_pc)
                                                 * (aho.superficie_maxima - pre.superficie)
                                                 / (sim.factor_r * aho.superficie_maxima + pre.superficie),
                                                 2)
     where lin.id_simulacion = p_id_simulacion
       and lin.tipo in ('TA', 'TN')
       and pre.superficie > aho.superficie_maxima
       and bc.id_simulacion is null
       ;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_superficie() udate 1/2 finalizado');
    commit;

    -- lin.factor_superficie_particular = sum(factor * (min(superficie_hasta, predio.superficie) - superficie_desde + 1)) / predio.superficie
    -- TODO: chequear que la superficie no tenga decimales (si tuviese, los límites de los rangos
    -- deberian coincidir, y habria que usar condicion: min < superficie <= max)
    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
      join (select l.rol,
                   l.num_linea,
                   sum(f.factor * (least(coalesce(f.superficie_hasta, p.superficie), p.superficie) - f.superficie_desde + 1)) suma
              from sim_linea l
              join sim_predio p
                    on p.id_simulacion = p_id_simulacion
                   and p.rol = l.rol
              join factor_superficie f
                    on f.id_simulacion = p_id_simulacion
                   and f.cod_comuna = p.cod_comuna_actual
                   and f.cod_ah = l.cod_ah
                   and f.superficie_desde <= p.superficie
             where l.id_simulacion = p_id_simulacion
               -- and l.tipo in ('TA', 'TN')
               and l.tipo_terreno = 1
             group by l.rol, 
                   l.num_linea) fsu
            on fsu.rol = lin.rol
           and fsu.num_linea = lin.num_linea
       set lin.factor_superficie_particular = fsu.suma / pre.superficie
     where lin.id_simulacion = p_id_simulacion
       -- and lin.tipo in ('TA', 'TN');
       and lin.tipo_terreno = 1;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_superficie() udate 2/2 finalizado');
    commit;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_superficie() finalizado');
    commit;
end;
//

delimiter ;
