delimiter ;
drop procedure if exists registra_rol_actual;

delimiter //
create 
-- definer = jnavarro 
procedure registra_rol_actual(
    p_id_simulacion int
) modifies sql data
begin
    update sim_predio p
      join rol_cambio_comuna rcc on rcc.rol_cnp = p.rol
       set p.rol_actual = rcc.rol_actual,
           p.cod_comuna_actual = rcc.cod_comuna_actual,
           p.manzana_actual = rcc.manzana_actual,
           p.num_predio_actual = rcc.num_predio_actual
     where p.id_simulacion = p_id_simulacion;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'registra_rol_actual() finalizado');
    commit;
end;
//

delimiter ;
