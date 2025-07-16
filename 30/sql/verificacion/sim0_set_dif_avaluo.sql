delimiter ;
drop procedure if exists avaluo30.sim0_set_dif_avaluo;

delimiter //
create 
-- definer = jnavarro
procedure avaluo30.sim0_set_dif_avaluo(
    p_id_proceso int
) modifies sql data
begin
    update av30_verificacion.sim0_dif_avaluo d
      join av30_proceso.proceso s 
            on s.id = d.id_proceso
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = d.rol 
      join av30_verificacion.sim0_dif_avaluo_terreno t
            on t.id_proceso = d.id_proceso 
           and t.rol = d.rol
           and t.analisis like 'diferencia en coef corrector terreno%' 
      join av30_verificacion.sim0_dif_avaluo_construccion c
            on c.id_proceso = d.id_proceso 
           and c.rol = d.rol
       set d.analisis = 'diferencia en terreno y construccion'
     where d.id_proceso = p_id_proceso
       and d.analisis is null;

    commit;

    update av30_verificacion.sim0_dif_avaluo d
      join av30_proceso.proceso s 
            on s.id = d.id_proceso
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = d.rol 
      join av30_verificacion.sim0_dif_avaluo_terreno t
            on t.id_proceso = d.id_proceso 
           and t.rol = d.rol
           and t.analisis like 'diferencia en coef corrector terreno%' 
       set d.analisis = 'diferencia en terreno'
     where d.id_proceso = p_id_proceso
       and d.analisis is null;

    commit;

    update av30_verificacion.sim0_dif_avaluo d
      join av30_proceso.proceso s 
            on s.id = d.id_proceso
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = d.rol 
      join av30_verificacion.sim0_dif_avaluo_construccion c
            on c.id_proceso = d.id_proceso 
           and c.rol = d.rol
       set d.analisis = 'diferencia en construccion'
     where d.id_proceso = p_id_proceso
       and d.analisis is null;

    commit;

    update av30_verificacion.sim0_dif_avaluo d
      join av30_proceso.proceso s 
            on s.id = d.id_proceso
      join av30_simulacion.predio_avaluo a 
            on a.id_proceso = s.id_avaluo
           and a.rol = d.rol 
       set d.analisis = 'participacion en bien comun dividida por 100'
     where d.id_proceso = p_id_proceso
       and d.analisis is null
       and d.tiene_bien_comun = 1
       and d.avaluo_vigente > d.avaluo_simulacion
       and (d.avaluo_vigente - d.avaluo_simulacion) / a.avaluo_bienes_comunes between 98 and 100;

    commit;

    update av30_verificacion.sim0_dif_avaluo d
      join av30_verificacion.sim0_dif_avaluo h
            on h.id_proceso = d.id_proceso 
           and h.rol_padre = d.rol
       set d.analisis = 'padre con hijo con diferencia'
     where d.id_proceso = p_id_proceso
       and d.analisis is null
       and d.tipo = 'RP';

    commit;

    update av30_verificacion.sim0_dif_avaluo d
      join av30_proceso.proceso s
            on s.id = d.id_proceso
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = d.rol
       set d.analisis = 'avaluo catastro no contempla bien comun'
     where d.id_proceso = p_id_proceso
       and d.analisis is null
       and d.tiene_bien_comun = 1
       and d.avaluo_simulacion > d.avaluo_vigente
       and (d.avaluo_simulacion - d.avaluo_vigente) / a.avaluo_bienes_comunes between 0.99 and 1.01;

    commit;

    update av30_verificacion.sim0_dif_avaluo d
      join av30_proceso.proceso s
            on s.id = d.id_proceso
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = d.rol
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = d.rol
      left join av30_catastro.bien_comun bc 
            on bc.id_catastro = s.id_catastro
           and bc.rol_predio = d.rol
       set d.analisis = 'participacion en bien comun no esta disponible'
     where d.id_proceso = p_id_proceso
       and d.analisis is null
       and p.tiene_bien_comun = 1
       and p.avaluo > a.avaluo
       and abs(p.avaluo_construccion - a.avaluo_lineas_construccion) < 1000
       and abs(p.avaluo_terreno - a.avaluo_lineas_terreno) < 1000
       and coalesce(a.avaluo_bienes_comunes, 0) = 0
       and bc.id_catastro is null;

    commit;
end;
//

delimiter ;
