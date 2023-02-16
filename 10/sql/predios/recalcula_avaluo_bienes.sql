delimiter ;
drop procedure if exists recalcula_avaluo_bienes;

delimiter //
create 
-- definer = jnavarro 
procedure recalcula_avaluo_bienes(
    p_id_simulacion int
) modifies sql data
begin
    -- se calcula avaluo de bienes comunes
    update sim_predio pre
      join (select c.rol_predio,
                   sum(coalesce(case when b.tipo = 'BC' then b.avaluo_total else 0 end, 0) * c.factor_prorrateo) avaluo_bienes_comunes
              from sim_participacion_bien_comun c
              join sim_predio b
                    on b.id_simulacion = 42
                   and b.rol = c.rol_bien_comun
             where c.id_simulacion = 42
             group by c.rol_predio) bco
            on pre.id_simulacion = 42 and
               pre.rol = bco.rol_predio
       set pre.avaluo_bienes_comunes = bco.avaluo_bienes_comunes,
           pre.situacion = 'reav2'
     where pre.id_simulacion = 42
       and pre.tiene_bien_comun = 1
       and pre.avaluo_bienes_comunes != bco.avaluo_bienes_comunes;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'recalcula_avaluo_bienes finalizado');
    commit;
end;
//

delimiter ;
