delimiter ;
drop procedure if exists avaluo30.cat_calcula_unidades_bc;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_unidades_bc(
    p_id_catastro int
)
modifies sql data
proc_label:
begin
    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_calcula_unidades_bc, insert bc');

    insert into av30_catastro_ext.unidades_bc (
           id_catastro,
           rol,
           tipo,
           num_unidades
    )
    select p.id_catastro,
           p.rol,
           p.tipo,
           count(*)
      from av30_catastro.predio p
      join av30_catastro.bien_comun bc
            on bc.id_catastro = p.id_catastro
           and bc.rol_bien_comun = p.rol
      join av30_catastro.predio u 
            on u.id_catastro = p.id_catastro
           and u.rol = bc.rol_predio
           and u.tiene_bien_comun = 1
     where p.id_catastro = p_id_catastro
       and p.tipo = 'BC'
     group by 1, 2, 3;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_calcula_unidades_bc, insert bc');

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_calcula_unidades_bc, insert copropiedades');

    insert into av30_catastro_ext.unidades_bc (
           id_catastro,
           rol,
           tipo,
           num_unidades
    )
    select p.id_catastro,
           p.rol,
           p.tipo,
           sum(ubc.num_unidades)
      from av30_catastro.predio p
      join av30_catastro.bien_comun bc
            on bc.id_catastro = p.id_catastro
           and bc.rol_predio = p.rol
      join av30_catastro_ext.unidades_bc ubc 
            on ubc.id_catastro = p.id_catastro
           and ubc.rol = bc.rol_bien_comun 
     where p.id_catastro = p_id_catastro
       and p.tiene_bien_comun = 1
     group by 1, 2, 3;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_calcula_unidades_bc, insert copropiedades');
end;
//

delimiter ;
