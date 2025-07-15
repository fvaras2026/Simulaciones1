delimiter ;
drop procedure if exists avaluo30.sim0_insert_dif_construccion;

delimiter //
create 
-- definer = jnavarro
procedure avaluo30.sim0_insert_dif_construccion(
    p_id_proceso int
) modifies sql data
begin
    insert into av30_verificacion.sim0_dif_avaluo_construccion(
           id_proceso,
           rol,
           linea,
           avaluo_vigente,
           avaluo_simulacion
    )
    select s.id,
           p.rol,
           l.num_linea,
           l.avaluo,
           a.avaluo
      from av30_proceso.proceso s 
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      join av30_catastro.linea l 
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol 
           and l.tipo_construccion = 1
      join av30_simulacion.linea_avaluo a 
            on a.id_proceso = s.id_avaluo 
           and a.rol = l.rol
           and a.tipo = l.tipo
           and a.num_linea = l.num_linea
     where s.id = p_id_proceso
       and abs(coalesce(l.avaluo, 0) - coalesce(a.avaluo, 0)) > 20;

    commit;
end;
//

delimiter ;
