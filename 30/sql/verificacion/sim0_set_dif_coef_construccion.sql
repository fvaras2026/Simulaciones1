delimiter ;
drop procedure if exists avaluo30.sim0_set_dif_coef_construccion;

delimiter //
create 
-- definer = jnavarro
procedure avaluo30.sim0_set_dif_coef_construccion(
    p_id_proceso int
) modifies sql data
begin
    update av30_verificacion.sim0_dif_avaluo_construccion d
      join av30_proceso.proceso s 
            on s.id = d.id_proceso
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = d.rol 
      join av30_catastro.linea l 
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol 
           and l.tipo_construccion = 1
      join av30_simulacion.linea_construccion c
            on c.id_proceso = s.id_avaluo
	       and c.rol = l.rol
           and c.num_linea = l.num_linea
           and coalesce(c.factor_depreciacion, 1) <> coalesce(l.factor_depreciacion, 1)
       set d.analisis = 'diferencia en coef depreciacion'
     where d.id_proceso = p_id_proceso;

    commit;
end;
//

delimiter ;
