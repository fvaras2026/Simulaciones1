delimiter ;
drop procedure if exists calcula_contrib;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_contrib(
    p_id_simulacion int
) modifies sql data
begin
    -- tasa general
    update sim_contribuciones2 co
      join (
    select c.rol,
           sum(greatest(least(c.cnt_reav_avl_total, t.hasta_avaluo) - greatest(t.desde_avaluo, c.cnt_reav_avl_exento), 0) * t.tasa) contrib
      from sim_contribuciones2 c
      join tasa_contribucion t
            on t.id_simulacion = c.id_simulacion
           and t.cod_comuna is null
           and t.cod_destino is null
     where c.id_simulacion = p_id_simulacion
     group by c.rol) x
            on x.rol = co.rol
       set co.cont_sin_benef_alza_gradual = coalesce(x.contrib, 0)
                                          * 0.01 -- tasas son porcentajes
                                          * 0.5  -- cuota semestral
     where co.id_simulacion = p_id_simulacion;
           
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contrib.update tasa general finalizado');
    commit;

    -- tasa por destino (por ahora opera para habitacional)
    update sim_contribuciones2 co
      join (
    select c.rol,
           sum(greatest(least(c.cnt_reav_avl_total, t.hasta_avaluo) - greatest(t.desde_avaluo, c.cnt_reav_avl_exento), 0) * t.tasa) contrib
      from sim_contribuciones2 c
      join tasa_contribucion t
            on t.id_simulacion = c.id_simulacion
           and t.cod_comuna is null
           and t.cod_destino = c.cod_destino
     where c.id_simulacion = p_id_simulacion
     group by c.rol) x
            on x.rol = co.rol
       set co.cont_sin_benef_alza_gradual = coalesce(x.contrib, 0)
                                          * 0.01 -- tasas son porcentajes
                                          * 0.5  -- cuota semestral
     where co.id_simulacion = p_id_simulacion;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contrib.update tasa destino finalizado');
    commit;

    -- tasa por comuna
    update sim_contribuciones2 co
      join (
    select c.rol,
           sum(greatest(least(c.cnt_reav_avl_total, t.hasta_avaluo) - greatest(t.desde_avaluo, c.cnt_reav_avl_exento), 0) * t.tasa) contrib
      from sim_contribuciones2 c
      join tasa_contribucion t
            on t.id_simulacion = c.id_simulacion
           and t.cod_comuna = c.cod_comuna_actual
           and t.cod_destino is null
     where c.id_simulacion = p_id_simulacion
     group by c.rol) x
            on x.rol = co.rol
       set co.cont_sin_benef_alza_gradual = coalesce(x.contrib, 0)
                                          * 0.01 -- tasas son porcentajes
                                          * 0.5  -- cuota semestral
     where co.id_simulacion = p_id_simulacion;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contrib.update tasa comuna finalizado');
    commit;

    -- tasa por comuna y destino
    update sim_contribuciones2 co
      join (
    select c.rol,
           sum(greatest(least(c.cnt_reav_avl_total, t.hasta_avaluo) - greatest(t.desde_avaluo, c.cnt_reav_avl_exento), 0) * t.tasa) contrib
      from sim_contribuciones2 c
      join tasa_contribucion t
            on t.id_simulacion = c.id_simulacion
           and t.cod_comuna = c.cod_comuna_actual
           and t.cod_destino = c.cod_destino
     where c.id_simulacion = p_id_simulacion
     group by c.rol) x
            on x.rol = co.rol
       set co.cont_sin_benef_alza_gradual = coalesce(x.contrib, 0)
                                          * 0.01 -- tasas son porcentajes
                                          * 0.5  -- cuota semestral
     where co.id_simulacion = p_id_simulacion;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_contrib.update tasa comuna y destino finalizado');
    commit;

end;
//

delimiter ;

/*
prueba:

    call calcula_contrib2_cambio_tasas_v2(
        101,
        @simulacion_ley,
        @id_simulacion_ley);

*/
