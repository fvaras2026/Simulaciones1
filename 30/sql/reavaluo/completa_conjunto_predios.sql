delimiter ;

drop procedure if exists avaluo30.completa_conjunto_predios;
-- TODO: eliminar los siguientes drop...
drop procedure if exists avaluo30.sim_completa_conjunto_predios;
drop procedure if exists avaluo30.sim_crea_proceso_conjunto_predios;
drop procedure if exists avaluo30.sim_procesa_conjunto_predios;

delimiter //

create 
-- definer = jnavarro
procedure avaluo30.completa_conjunto_predios(
    p_id_conjunto_predios int
) modifies sql data
begin
    declare l_count int;

    -- se completa conjunto con padres que faltan
    insert into av30_simulacion.cp_predio (
           id_conjunto_predios,
           rol
    )
    select distinct
           cps.id,
           h.rol_padre
      from av30_simulacion.cp_conjunto_predios cps
      join av30_simulacion.cp_predio cp
            on cp.id_conjunto_predios = cps.id
      join av30_catastro.predio h
            on h.id_catastro = cps.id_catastro 
           and h.rol = cp.rol
           and h.tipo = 'PA'
      join av30_catastro.predio p
            on p.id_catastro = cps.id_catastro 
           and p.tipo = 'RP'
           and p.rol = h.rol_padre
      left join av30_simulacion.cp_predio cp0
            on cp0.id_conjunto_predios = cps.id
           and cp0.rol = p.rol
     where cps.id = p_id_conjunto_predios
       and cp0.rol is null; 

    -- se completa conjunto con hijos de padres
    insert into av30_simulacion.cp_predio (
           id_conjunto_predios,
           rol
    )
    select cp.id_conjunto_predios,
           h.rol
      from av30_simulacion.cp_conjunto_predios cps
      join av30_simulacion.cp_predio cp
            on cp.id_conjunto_predios = cps.id
      join av30_catastro.predio p 
            on p.id_catastro = cps.id_catastro 
           and p.rol = cp.rol
           and p.tipo = 'RP'
      join av30_catastro.predio h
            on h.id_catastro = cps.id_catastro 
           and h.tipo = 'PA'
           and h.rol_padre = cp.rol
      left join av30_simulacion.cp_predio cp0
            on cp0.id_conjunto_predios = cps.id
           and cp0.rol = h.rol
     where cps.id = p_id_conjunto_predios
       and cp0.rol is null; 

    -- se completa conjunto con bienes comunes
    insert into av30_simulacion.cp_predio (
           id_conjunto_predios,
           rol
    )
    select distinct
           cp.id_conjunto_predios,
           pbc.rol
      from av30_simulacion.cp_conjunto_predios cps
      join av30_simulacion.cp_predio cp
            on cp.id_conjunto_predios = cps.id
      join av30_catastro.predio p 
            on p.id_catastro = cps.id_catastro 
           and p.rol = cp.rol
           and p.tiene_bien_comun = 1
      join av30_catastro.bien_comun bc 
            on bc.id_catastro = cps.id_catastro 
           and bc.rol_predio = p.rol
      join av30_catastro.predio pbc 
            on pbc.id_catastro = cps.id_catastro 
           and pbc.rol = bc.rol_bien_comun
           and pbc.tipo = 'BC'
      left join av30_simulacion.cp_predio cp0
            on cp0.id_conjunto_predios = cps.id
           and cp0.rol = pbc.rol
     where cps.id = p_id_conjunto_predios
       and cp0.rol is null; 
end;
//

delimiter ;
