delimiter ;
drop procedure if exists avaluo30.sim0_set_dif_coef_terreno;

delimiter //
create 
-- definer = jnavarro
procedure avaluo30.sim0_set_dif_coef_terreno(
    p_id_proceso int
) modifies sql data
begin
    update av30_verificacion.sim0_dif_avaluo_terreno d
      join av30_proceso.proceso s 
            on s.id = d.id_proceso
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = d.rol 
      join av30_catastro.linea l 
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol 
           and l.tipo_terreno = 1
      join av30_simulacion.linea_terreno t
            on t.id_proceso = s.id_avaluo
           and t.rol = l.rol
           and t.num_linea = l.num_linea
           and coalesce(t.factor_frente_fondo, 1) <> coalesce(l.factor_frente_fondo, 1)
       set d.analisis = 'diferencia en coef frente fondo'
     where d.id_proceso = p_id_proceso;

    commit;

    update av30_verificacion.sim0_dif_avaluo_terreno d
      join av30_proceso.proceso s 
            on s.id = d.id_proceso
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = d.rol 
      join av30_catastro.linea l 
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol 
           and l.tipo_terreno = 1
      join av30_simulacion.linea_terreno t
            on t.id_proceso = s.id_avaluo
           and t.rol = l.rol
           and t.num_linea = l.num_linea
           and coalesce(t.factor_superficie, 1) <> coalesce(l.factor_superficie, 1)
       set d.analisis = case when d.analisis is null 
                             then 'diferencia en coef superficie'
                             else concat(d.analisis, ', diferencia en coef superficie')
                        end
     where d.id_proceso = p_id_proceso;

    commit;

    update av30_verificacion.sim0_dif_avaluo_terreno d
      join av30_proceso.proceso s 
            on s.id = d.id_proceso
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = d.rol 
      join av30_catastro.linea l 
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol 
           and l.tipo_terreno = 1
      join av30_simulacion.linea_terreno t
            on t.id_proceso = s.id_avaluo
           and t.rol = l.rol
           and t.num_linea = l.num_linea
           and coalesce(t.factor_corrector_terreno, 1) <> coalesce(l.factor_corrector_terreno, 1)
       set d.analisis = case when d.analisis is null 
                             then 'diferencia en coef corrector terreno'
                             else concat('diferencia en coef corrector terreno, ', d.analisis)
                        end
     where d.id_proceso = p_id_proceso;

    commit;
end;
//

delimiter ;
