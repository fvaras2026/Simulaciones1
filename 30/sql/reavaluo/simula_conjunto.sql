delimiter ;

drop procedure if exists avaluo30.sim_completa_conjunto_predios;
drop procedure if exists avaluo30.sim_crea_proceso_conjunto_predios;
drop procedure if exists avaluo30.sim_procesa_conjunto_predios;

delimiter //

/*
create 
-- definer = jnavarro
procedure avaluo30.sim_crea_proceso_conjunto_predios(
    p_nombre_parametros varchar(100),
    p_id_conjunto_predios int,
    p_descripcion varchar(100),
    out p_id_proceso int
) modifies sql data
begin
    -- insert into av30_proceso.proceso;
    call avaluo30.sim_crea_proceso(
        p_nombre_parametros,
        0, -- por ahora, tasa 0 (no se esta usando)
        'catastro',
        'simulacion',
        p_descripcion,
        p_id_proceso
    );

    -- set proceso.id_conjunto_predios
    update av30_proceso.proceso 
       set id_conjunto_predios = p_id_conjunto_predios
     where id = p_id_proceso;
end;
//
*/

create 
-- definer = jnavarro
procedure avaluo30.sim_completa_conjunto_predios(
    p_id_conjunto_predios int,
    p_id_catastro int
) modifies sql data
begin
    declare l_count int;

    -- se completa conjunto con padres que faltan
    insert into av30_simulacion.cp_predio (
           id_conjunto_predios,
           rol
    )
    select distinct
           cp.id_conjunto_predios,
           h.rol_padre
      from av30_simulacion.cp_predio cp
      join av30_catastro.predio h
            on h.id_catastro = p_id_catastro 
           and h.rol = cp.rol
           and h.tipo = 'PA'
      join av30_catastro.predio p
            on p.id_catastro = h.id_catastro 
           and p.tipo = 'RP'
           and p.rol = h.rol_padre
      left join av30_simulacion.cp_predio cp0
            on cp0.id_conjunto_predios = cp.id_conjunto_predios
           and cp0.rol = p.rol
     where cp.id_conjunto_predios = p_id_conjunto_predios
       and cp0.rol is null; 

    /*
    select count(*)
      into l_count
      from av30_simulacion.cp_predio cp 
     where cp.id_conjunto_predios = p_id_conjunto_predios;

    insert into avaluo30.historia(texto) 
    values(concat('sim_crea_conjunto_predios_num_pisos: luego de agregar padres: # predios: ', l_count, 
                  ' (id_conjunto_predios ', p_id_conjunto_predios, ')'
                 ));
    */

    -- se completa conjunto con hijos de padres
    insert into av30_simulacion.cp_predio (
           id_conjunto_predios,
           rol
    )
    select cp.id_conjunto_predios,
           h.rol
      from av30_simulacion.cp_predio cp
      join av30_catastro.predio p 
            on p.id_catastro = p_id_catastro 
           and p.rol = cp.rol
           and p.tipo = 'RP'
      join av30_catastro.predio h
            on h.id_catastro = p.id_catastro 
           and h.tipo = 'PA'
           and h.rol_padre = cp.rol
      left join av30_simulacion.cp_predio cp0
            on cp0.id_conjunto_predios = cp.id_conjunto_predios
           and cp0.rol = h.rol
     where cp.id_conjunto_predios = p_id_conjunto_predios
       and cp0.rol is null; 

    /*
    select count(*)
      into l_count
      from av30_simulacion.cp_predio cp 
     where cp.id_conjunto_predios = p_id_conjunto_predios;

    insert into avaluo30.historia(texto) 
    values(concat('sim_crea_conjunto_predios_num_pisos: luego de agregar hijos: # predios: ', l_count, 
                  ' (id_conjunto_predios ', p_id_conjunto_predios, ')'
                 ));
    */

    -- se completa conjunto con bienes comunes
    insert into av30_simulacion.cp_predio (
           id_conjunto_predios,
           rol
    )
    select distinct
           cp.id_conjunto_predios,
           pbc.rol
      from av30_simulacion.cp_predio cp
      join av30_catastro.predio p 
            on p.id_catastro = p_id_catastro 
           and p.rol = cp.rol
           and p.tiene_bien_comun = 1
      join av30_catastro.bien_comun bc 
            on bc.id_catastro = p.id_catastro 
           and bc.rol_predio = p.rol
      join av30_catastro.predio pbc 
            on pbc.id_catastro = p.id_catastro 
	       and pbc.rol = bc.rol_bien_comun
      left join av30_simulacion.cp_predio cp0
            on cp0.id_conjunto_predios = cp.id_conjunto_predios
           and cp0.rol = pbc.rol
     where cp.id_conjunto_predios = p_id_conjunto_predios
       and cp0.rol is null; 

    /*
    select count(*)
      into l_count
      from av30_simulacion.cp_predio cp 
     where cp.id_conjunto_predios = p_id_conjunto_predios;

    insert into avaluo30.historia(texto) 
    values(concat('sim_crea_conjunto_predios_num_pisos: luego de agregar bienes comunes: # predios: ', l_count, 
                  ' (id_conjunto_predios ', p_id_conjunto_predios, ')'
                 ));
    */
end;
//

create 
-- definer = jnavarro
procedure avaluo30.sim_procesa_conjunto_predios(
    p_id_proceso int,
    p_id_conjunto_predios int
) modifies sql data
begin
    set autocommit = 0;

    -- set proceso.id_conjunto_predios
    update av30_proceso.proceso 
       set id_conjunto_predios = p_id_conjunto_predios
     where id = p_id_proceso;

    -- conjunto a procesar
    call avaluo30.reav_ins_predios_conjunto(p_id_proceso, p_id_conjunto_predios);
    call avaluo30.reav_ins_lineas_todo(p_id_proceso);

    -- terreno
    call avaluo30.calcula_factor_superficie_todo(p_id_proceso);
    call avaluo30.calcula_avaluo_terreno_todo(p_id_proceso);

    -- calcula factores de construccion
    call avaluo30.calcula_factor_depreciacion_todo(p_id_proceso);
    call avaluo30.calcula_factor_pisos_todo(p_id_proceso);
    call avaluo30.calcula_avaluo_construccion_todo(p_id_proceso);

    -- consolida avaluo
    call avaluo30.calcula_avaluo_lineas_todo(p_id_proceso);
    call avaluo30.calcula_avaluo_bc_todo(p_id_proceso);
    call avaluo30.calcula_avaluo_partes_todo(p_id_proceso);
    call avaluo30.calcula_avaluo_total_todo(p_id_proceso);
end;
//

delimiter ;
