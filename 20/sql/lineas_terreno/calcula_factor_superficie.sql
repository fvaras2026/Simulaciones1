use avaluo20;

delimiter ;
drop procedure if exists calcula_factor_superficie;
drop function if exists factor_superficie;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_factor_superficie(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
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
    
    if tarea_finalizada(p_id_simulacion, p_cod_comuna, 'calcula_factor_superficie') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_superficie');

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_superficie, update superficie_partes (tipo = ''RP'')');

    -- padre.superficie_partes = sum(parte.superficie)
    update predio p
      join (select pa.rol_padre rol,
                   sum(pa.superficie) superficie
			  from predio pa
             where pa.id_simulacion = p_id_simulacion
             group by pa.rol_padre) t
            on t.rol = p.rol
	   set p.superficie_partes = t.superficie
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna
       and p.tipo = 'RP';
    
    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_superficie, update superficie_partes (tipo = ''RP'')');

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_superficie, update superficie_partes (tipo = ''PA'')');

    -- parte.superficie_partes = padre.superficie_partes
    update predio pa
      join predio p
            on p.id_simulacion = p_id_simulacion
           and p.cod_comuna = p_cod_comuna
           and p.rol = pa.rol_padre
       set pa.superficie_partes = p.superficie_partes
     where pa.id_simulacion = p_id_simulacion
       and pa.tipo = 'PA';
    
    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_superficie, update superficie_partes (tipo = ''PA'')');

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

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_superficie, update linea.factor_superficie_calc');
    
    update linea lin
      join predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.cod_comuna = p_cod_comuna 
           and pre.rol = lin.rol
           and pre.tipo != 'BC'
           and pre.tiene_bien_comun is null
      join area_homogenea aho
            on aho.id_simulacion = p_id_simulacion
           and aho.cod_comuna = pre.cod_comuna
           and aho.cod_ah = lin.cod_ah
      join (select l.rol,
                   l.num_linea,
                   sum(f.factor * (least(coalesce(f.superficie_hasta, p.superficie_agregada), p.superficie_agregada) - f.superficie_desde + 1)) suma
              from linea l
              join predio p
                    on p.id_simulacion = p_id_simulacion
                   and p.cod_comuna = p_cod_comuna 
                   and p.rol = l.rol
              join factor_superficie f
                    on f.id_simulacion = p_id_simulacion
                   and f.cod_comuna = p.cod_comuna
                   and f.cod_ah = l.cod_ah
                   and f.superficie_desde <= p.superficie_agregada
             where l.id_simulacion = p_id_simulacion
               and l.tipo_terreno = 1
             group by l.rol, 
                   l.num_linea) fsu
            on fsu.rol = lin.rol
           and fsu.num_linea = lin.num_linea
       set lin.factor_superficie_calc = fsu.suma / pre.superficie_agregada
     where lin.id_simulacion = p_id_simulacion
       and lin.tipo_terreno = 1;

    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_superficie, update linea.factor_superficie_calc');
    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'calcula_factor_superficie');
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
      from linea lin
      join predio pre
            on pre.id_simulacion = p_id_simulacion
           and pre.rol = p_rol
           and pre.tipo != 'BC'
           and pre.tiene_bien_comun is null
      join area_homogenea aho
            on aho.id_simulacion = p_id_simulacion
           and aho.cod_comuna = pre.cod_comuna
           and aho.cod_ah = lin.cod_ah
      join (select l.num_linea,
                   sum(f.factor * (least(coalesce(f.superficie_hasta, p.superficie_agregada), p.superficie_agregada) - f.superficie_desde + 1)) suma
              from linea l
              join predio p
                    on p.id_simulacion = p_id_simulacion
                   and p.rol = p_rol
              join factor_superficie f
                    on f.id_simulacion = p_id_simulacion
                   and f.cod_comuna = p.cod_comuna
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
