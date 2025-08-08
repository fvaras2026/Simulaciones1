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
    declare l_id_catastro int;
    declare l_count int;

    -- obtenemos catastro sobre el que operar
    -- TODO: obtenerlo de parametros!
    set l_id_catastro := 12;

    insert into av30_simulacion.cp_conjunto_predios(
        descripcion
    ) values (
        concat('predios ', cast(p_num_pisos as char), ' pisos')
    );

    set p_id_conjunto_predios := last_insert_id();

    -- insertamos predios con numero de pisos requerido
    insert into av30_simulacion.cp_predio(
           id_conjunto_predios,
           rol
    )
    select p_id_conjunto_predios,
           p.rol
      from av30_simulacion.cp_predio cp 
      join av30_catastro.predio p 
            on p.id_catastro = l_id_catastro
           and p.rol = cp.rol   
           and p.piso_maximo = p_num_pisos
     where cp.id_conjunto_predios = p_id_conjunto_predios_base;

    /*
    select count(*)
      into l_count
      from av30_simulacion.cp_predio cp 
     where cp.id_conjunto_predios = p_id_conjunto_predios;

    insert into avaluo30.historia(texto) 
    values(concat('sim_crea_conjunto_predios_num_pisos: # predios: ', l_count, 
                  ' (id_conjunto_predios ', p_id_conjunto_predios, ')'
                 ));
    */

    -- completamos conjunto
    call avaluo30.sim_completa_conjunto_predios(p_id_conjunto_predios, l_id_catastro);
end;
//

delimiter ;
