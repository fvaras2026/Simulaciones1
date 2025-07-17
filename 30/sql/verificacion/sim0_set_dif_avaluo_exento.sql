delimiter ;
drop procedure if exists avaluo30.sim0_set_dif_avaluo_exento;

delimiter //
create 
-- definer = jnavarro
procedure avaluo30.sim0_set_dif_avaluo_exento(
    p_id_proceso int
) modifies sql data
begin
    update av30_verificacion.sim0_dif_avaluo_exento d
      join av30_verificacion.sim0_dif_avaluo_terreno t
            on t.id_proceso = d.id_proceso 
           and t.rol = d.rol
           and t.analisis like 'diferencia en coef corrector terreno%' 
       set d.analisis = 'diferencia en avaluo terreno'
     where d.id_proceso = p_id_proceso
       and d.analisis is null;

    commit;

    update av30_verificacion.sim0_dif_avaluo_exento d
      join av30_verificacion.sim0_dif_avaluo_construccion c
            on c.id_proceso = d.id_proceso 
           and c.rol = d.rol
       set d.analisis = 'diferencia en avaluo construccion'
     where d.id_proceso = p_id_proceso
       and d.analisis is null;

    commit;

    update av30_verificacion.sim0_dif_avaluo_exento d
      join av30_verificacion.sim0_dif_avaluo p
            on p.id_proceso = d.id_proceso 
           and p.rol = d.rol
       set d.analisis = 'diferencia en avaluo predio'
     where d.id_proceso = p_id_proceso
       and d.analisis is null;

    commit;

    update av30_verificacion.sim0_dif_avaluo_exento d
      join av30_proceso.proceso s 
            on s.id = d.id_proceso
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro
           and p.rol = d.rol 
           and p.tipo = 'RP'
           and coalesce(p.avaluo_exento, 0) = 0
       set d.analisis = 'predio padre sin avaluo exento en catastro'
     where d.id_proceso = p_id_proceso
       and d.analisis is null
       and d.avaluo_exento_simulacion > 0;

    commit;

    update av30_verificacion.sim0_dif_avaluo_exento d
      join av30_proceso.proceso s 
            on s.id = d.id_proceso
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro
           and p.rol = d.rol 
           and coalesce(p.avaluo_exento, 0) = 0
      join av30_simulacion.predio_avaluo_exento e 
            on e.id_proceso = s.id_avaluo 
           and e.rol = d.rol 
           and e.tipo_avaluo_exento = 'PLEDE'  
       set d.analisis = 'exencion plenos derechos no se registra en catastro'
     where d.id_proceso = p_id_proceso
       and d.analisis is null;

    commit;

    update av30_verificacion.sim0_dif_avaluo_exento d
      join av30_proceso.proceso s 
            on s.id = d.id_proceso
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro
           and p.rol = d.rol 
           and p.tipo = 'PA'
           and coalesce(p.avaluo_exento, 0) = 0
      join av30_simulacion.predio_avaluo_exento e 
            on e.id_proceso = s.id_avaluo 
           and e.rol = d.rol 
           and e.tipo_avaluo_exento = 'COMNA'  
       set d.analisis = 'comuna exenta, no registrada en catastro como exencion para predios hijos'
     where d.id_proceso = p_id_proceso
       and d.analisis is null;

    commit;

    update av30_verificacion.sim0_dif_avaluo_exento d
      join av30_proceso.proceso s 
            on s.id = d.id_proceso
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro
           and p.rol = d.rol 
           and coalesce(p.avaluo_exento, 0) = 0
      join av30_simulacion.predio_avaluo_exento e 
            on e.id_proceso = s.id_avaluo 
           and e.rol = d.rol 
           and e.tipo_avaluo_exento = 'COMNA'  
       set d.analisis = 'comuna exenta, no aplicada en catastro'
     where d.id_proceso = p_id_proceso
       and d.analisis is null;

    commit;

    update av30_verificacion.sim0_dif_avaluo_exento d
      join av30_proceso.proceso s 
            on s.id = d.id_proceso
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro
           and p.rol = d.rol 
      join av30_simulacion.predio_avaluo_exento e 
            on e.id_proceso = s.id_avaluo 
           and e.rol = d.rol 
           and e.tipo_avaluo_exento = 'DESTN'  
           and abs(d.avaluo_exento_simulacion - coalesce(d.avaluo_exento_vigente, 0)) < 25
       set d.analisis = 'diferencia en monto exencion habitacional'
     where d.id_proceso = p_id_proceso
       and d.analisis is null;

    commit;
end;
//

delimiter ;
