delimiter ;
drop procedure if exists avaluo30.sim0_insert_dif_avaluo_exento;

delimiter //
create 
-- definer = jnavarro
procedure avaluo30.sim0_insert_dif_avaluo_exento(
    p_id_proceso int
) modifies sql data
begin
    insert into av30_verificacion.sim0_dif_avaluo_exento(
           id_proceso,
           rol,
           tipo,
           rol_padre,
           avaluo_vigente,
           avaluo_exento_vigente,
           avaluo_simulacion,
           avaluo_exento_simulacion
    )
    select s.id,
           p.rol,
           p.tipo,
           p.rol_padre,
           p.avaluo,
           p.avaluo_exento_dw / coalesce(ipc.factor_actualizacion, 1),
           a.avaluo,
           e.avaluo_exento
      from av30_proceso.proceso s 
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      join av30_proceso.eac eac 
            on eac.eac = p.eac_base
      join av30_simulacion.predio_avaluo a 
            on a.id_proceso = s.id_avaluo 
           and a.rol = p.rol
      left join av30_simulacion.predio_avaluo_exento e 
            on e.id_proceso = s.id_avaluo 
           and e.rol = p.rol
      left join av30_general.cambio_moneda ipc 
            on ipc.moneda1 = eac.moneda
           and ipc.moneda2 = p.moneda_avaluo_exento_dw
     where s.id = p_id_proceso
       and abs(coalesce(p.avaluo_exento_dw, 0) / coalesce(ipc.factor_actualizacion, 1) - coalesce(e.avaluo_exento, 0)) > 20
       -- dif avaluo afecto > 20
       and abs(coalesce(p.avaluo, 0) 
               - coalesce(p.avaluo_exento_dw, 0) / coalesce(ipc.factor_actualizacion, 1)
               - coalesce(a.avaluo, 0)
               + coalesce(e.avaluo_exento, 0)
           ) > 20;

    commit;
end;
//

delimiter ;
