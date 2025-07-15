delimiter ;
drop procedure if exists avaluo30.sim0_insert_dif_avaluo;

delimiter //
create 
-- definer = jnavarro
procedure avaluo30.sim0_insert_dif_avaluo(
    p_id_proceso int
) modifies sql data
begin
    insert into av30_verificacion.sim0_dif_avaluo(
           id_proceso,
           rol,
           tipo,
           rol_padre,
           tiene_bien_comun,
           avaluo_vigente,
           avaluo_simulacion
    )
    select s.id,
           p.rol,
           p.tipo,
           p.rol_padre,
           p.tiene_bien_comun,
           p.avaluo,
           a.avaluo
      from av30_proceso.proceso s 
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      join av30_simulacion.predio_avaluo a 
            on a.id_proceso = s.id_avaluo 
           and a.rol = p.rol
     where s.id = p_id_proceso
       and abs(coalesce(p.avaluo, 0) - coalesce(a.avaluo, 0)) > 20;

    commit;
end;
//

delimiter ;
