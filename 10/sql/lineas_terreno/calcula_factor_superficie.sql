delimiter ;
drop procedure if exists calcula_factor_superficie;
drop function if exists factor_superficie;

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
    
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;
    
    -- padre.superficie_partes = sum(parte.superficie)
    update sim_predio p
      join (select pc.rol_predio rol,
                   sum(pa.superficie) superficie
			  from sim_predio_compuesto pc
              join sim_predio pa
                    on pa.id_simulacion = p_id_simulacion
                   and pa.rol = pc.rol_parte
             where pc.id_simulacion = p_id_simulacion
             group by pc.rol_predio) t
            on t.rol = p.rol
	   set p.superficie_partes = t.superficie
     where p.id_simulacion = p_id_simulacion
       and p.tipo = 'RP';
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_superficie() udate 1/2 finalizado');
    commit;

    -- parte.superficie_partes = padre.superficie_partes
    update sim_predio pa
      join sim_predio_compuesto pc
            on pc.id_simulacion = p_id_simulacion
           and pc.rol_parte = pa.rol
      join sim_predio p
            on p.id_simulacion = p_id_simulacion
           and p.rol = pc.rol_predio
       set pa.superficie_partes = p.superficie_partes
     where pa.id_simulacion = p_id_simulacion
       and pa.tipo = 'PA';
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_superficie() udate 2/2 finalizado');
    commit;

    -- formula general, obsoleta:
    -- lin.factor_superficie_general = 1 + (1 - C) * (R - S) / (FR * R + S)
    /*
    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = lin.rol
           and pre.tipo != 'BC'
           and pre.tiene_bien_comun is null
      join area_homogenea aho
            on aho.id_simulacion = p_id_simulacion
           and aho.cod_comuna = pre.cod_comuna_actual
           and aho.cod_ah = lin.cod_ah
      join simulacion sim
            on sim.id = p_id_simulacion
       set lin.factor_superficie_general = round(1
                                                 + (1 - sim.factor_pc)
                                                 * (aho.superficie_maxima - pre.superficie_agregada)
                                                 / (sim.factor_r * aho.superficie_maxima + pre.superficie_agregada),
                                                 2)
     where lin.id_simulacion = p_id_simulacion
       and lin.tipo_terreno = 1
       and pre.superficie_agregada > aho.superficie_maxima;
    
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_superficie() udate 3/4 finalizado');
    commit;
    */

    -- lin.factor_superficie_particular = sum(factor * (min(superficie_hasta, predio.superficie) - superficie_desde + 1)) / predio.superficie
    -- TODO: chequear que la superficie no tenga decimales (si tuviese, los límites de los rangos
    -- deberian coincidir, y habria que usar condicion: min < superficie <= max)

    open l_cur_comuna;
    read_loop: 
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        update sim_linea lin
          join sim_predio pre
                on pre.id_simulacion = p_id_simulacion
               and pre.cod_comuna = l_cod_comuna 
               and pre.rol = lin.rol
               and pre.tipo != 'BC'
               and pre.tiene_bien_comun is null
          join area_homogenea aho
                on aho.id_simulacion = p_id_simulacion
               and aho.cod_comuna = pre.cod_comuna_actual
               and aho.cod_ah = lin.cod_ah
          join (select l.rol,
                       l.num_linea,
                       sum(f.factor * (least(coalesce(f.superficie_hasta, p.superficie_agregada), p.superficie_agregada) - f.superficie_desde + 1)) suma
                  from sim_linea l
                  join sim_predio p
                        on p.id_simulacion = p_id_simulacion
                       and p.cod_comuna = l_cod_comuna 
                       and p.rol = l.rol
                  join factor_superficie f
                        on f.id_simulacion = p_id_simulacion
                       and f.cod_comuna = p.cod_comuna_actual
                       and f.cod_ah = l.cod_ah
                       and f.superficie_desde <= p.superficie_agregada
                 where l.id_simulacion = p_id_simulacion
                   and l.tipo_terreno = 1
                 group by l.rol, 
                       l.num_linea) fsu
                on fsu.rol = lin.rol
               and fsu.num_linea = lin.num_linea
           set lin.factor_superficie_particular = fsu.suma / pre.superficie_agregada
         where lin.id_simulacion = p_id_simulacion
           and lin.tipo_terreno = 1;

        insert into log(id_simulacion, texto) values(p_id_simulacion, concat('calcula_factor_superficie() udate comuna ', l_cod_comuna, ' finalizado'));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_factor_superficie() finalizado');
    commit;
end;
//

create 
-- definer = jnavarro 
function factor_superficie(
    p_rol varchar(15),
    p_id_simulacion int
) returns decimal(5,2) deterministic
begin
    declare l_factor decimal(5,2);

    select fsu.suma / pre.superficie_agregada
      into l_factor
      from sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = p_rol
           and pre.tipo != 'BC'
           and pre.tiene_bien_comun is null
      join area_homogenea aho
            on aho.id_simulacion = p_id_simulacion
           and aho.cod_comuna = pre.cod_comuna_actual
           and aho.cod_ah = lin.cod_ah
      join (select l.num_linea,
                   sum(f.factor * (least(coalesce(f.superficie_hasta, p.superficie_agregada), p.superficie_agregada) - f.superficie_desde + 1)) suma
              from sim_linea l
              join sim_predio p
                    on p.id_simulacion = p_id_simulacion
                   and p.rol = p_rol
              join factor_superficie f
                    on f.id_simulacion = p_id_simulacion
                   and f.cod_comuna = p.cod_comuna_actual
                   and f.cod_ah = l.cod_ah
                   and f.superficie_desde <= p.superficie_agregada
             where l.id_simulacion = p_id_simulacion
               and l.rol = p_rol
               and l.tipo_terreno = 1
             group by l.num_linea) fsu
            on fsu.num_linea = lin.num_linea
     where lin.id_simulacion = p_id_simulacion
       and lin.rol = p_rol
       and lin.tipo_terreno = 1
       -- and pre.superficie_agregada > aho.superficie_maxima
       ;
    
    return l_factor;
end;
//

delimiter ;
