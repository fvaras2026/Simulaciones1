delimiter ;

drop procedure if exists avaluo30.sim_crea_conjunto_predios_num_pisos;

delimiter //

-- crea conjunto de predios para numero de pisos,
-- se ejecuta una vez por numero de pisos
create 
-- definer = jnavarro
procedure avaluo30.sim_crea_conjunto_predios_num_pisos(
    p_id_conjunto_predios_base int,
    p_num_pisos int,
    out p_id_conjunto_predios int
) modifies sql data
begin
    insert into av30_simulacion.cp_conjunto_predios(
           id_catastro,
           descripcion)
    select cp.id_catastro,
           concat('predios ', cast(p_num_pisos as char), ' pisos')
      from av30_simulacion.cp_conjunto_predios cp
     where cp.id = p_id_conjunto_predios_base;

    set p_id_conjunto_predios := last_insert_id();

    -- insertamos predios con numero de pisos requerido
    insert into av30_simulacion.cp_predio(
           id_conjunto_predios,
           rol
    )
    select p_id_conjunto_predios,
           p.rol
      from av30_simulacion.cp_conjunto_predios cp
      join av30_simulacion.cp_predio cpp
            on cpp.id_conjunto_predios = cp.id
      join av30_catastro.predio p 
            on p.id_catastro = cp.id_catastro
           and p.rol = cpp.rol   
           and p.piso_maximo = p_num_pisos
     where cp.id = p_id_conjunto_predios_base;

    -- completamos conjunto
    call avaluo30.completa_conjunto_predios(p_id_conjunto_predios);
end;
//

delimiter ;
