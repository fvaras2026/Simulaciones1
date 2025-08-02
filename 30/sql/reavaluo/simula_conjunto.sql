delimiter ;

drop procedure if exists avaluo30.sim_completa_conjunto_predios;
drop procedure if exists avaluo30.sim_crea_proceso_conjunto_predios;

delimiter //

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

create 
-- definer = jnavarro
procedure avaluo30.sim_completa_conjunto_predios(
    p_id_conjunto_predios int,
    p_id_catastro int
) modifies sql data
begin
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
end;
//

-- TODO: agregar procedimiento para iniciar el conjunto, idealmente sin ciclo por comuna!

delimiter ;
