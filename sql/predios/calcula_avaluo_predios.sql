delimiter ;
drop function  if exists avaluo_bienes_comunes;
drop procedure if exists calcula_avaluo_predios;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_predios(
    p_id_simulacion int
) modifies sql data
begin
    -- Calcula avaluo predios, SIM_PREDIO.AVALUO_TOTAL (se calcula primero para bienes comunes y partes, luego el resto)
    -- SIM_PREDIO.AVALUO_LINEAS_TERRENO = sum(SIM_LINEA.AVALUO), para lineas terreno
    -- SIM_PREDIO.AVALUO_LINEAS_CONSTRUCCION = sum(SIM_LINEA.AVALUO), para líneas construcción
    -- SIM_PREDIO.AVALUO_TOTAL = AVALUO_LINEAS_TERRENO 
    --                         + AVALUO_LINEAS_CONSTRUCCION 
    --                         + AVALUO_GLOBAL * FACTOR_AVALUO_GLOBAL[eac origen, eac].FACTOR 
    --                         + suma(SIM_PREDIO[parte].AVALUO_TOTAL) 
    --                         + suma(SIM_PREDIO[bien comun].(AVALUO_TOTAL * FACTOR_PRORRATEO))

    -- se calcula avaluo de lineas (terreno y construccion)
    update sim_predio pre
      join (select l.rol,
                   sum(case when l.tipo_terreno      = 1 then l.avaluo else 0 end) avaluo_lineas_terreno,
                   sum(case when l.tipo_construccion = 1 then l.avaluo else 0 end) avaluo_lineas_construccion
              from sim_linea l
             where l.id_simulacion = p_id_simulacion 
             group by l.rol) lin 
            on pre.id_simulacion = p_id_simulacion and
               pre.rol = lin.rol
       set pre.avaluo_lineas_terreno      = coalesce(lin.avaluo_lineas_terreno, 0),
           pre.avaluo_lineas_construccion = coalesce(lin.avaluo_lineas_construccion, 0)
     where pre.id_simulacion = p_id_simulacion;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_predios.update 1/4 finalizado');
    commit;

    -- se registra factor avaluo global
    update sim_predio pre
      join factor_avaluo_global fag
            on fag.id_simulacion = p_id_simulacion
           and fag.eac_origen = pre.eac_base
       set pre.factor_avaluo_global = fag.factor
     where pre.id_simulacion = p_id_simulacion;

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_predios.update 2/4 finalizado');
    commit;

    -- se calcula avaluo de bienes comunes
    update sim_predio pre
      join (select c.rol_predio,
                   sum(coalesce(b.avaluo_total, 0) * c.factor_prorrateo) avaluo_bienes_comunes
              from sim_participacion_bien_comun c
              join sim_predio b
                    on b.id_simulacion = p_id_simulacion
                   and b.rol = c.rol_bien_comun
                   and b.tipo = 'BC'
             where c.id_simulacion = p_id_simulacion
             group by c.rol_predio) bco
            on pre.id_simulacion = p_id_simulacion and
               pre.rol = bco.rol_predio
       set pre.avaluo_bienes_comunes = bco.avaluo_bienes_comunes
     where pre.id_simulacion = p_id_simulacion
       and pre.tiene_bien_comun = 1
       and pre.tipo != 'BC'; -- para evitar errores en catastro (un bien comun no tiene bienes comunes)

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_predios.update 3/4 finalizado');
    commit;

    -- se calcula avaluo de partes
    update sim_predio pre
      join (select c.rol_predio,
                   sum(coalesce(p.avaluo_total, 0)) avaluo_partes
              from sim_predio_compuesto c
              join sim_predio p
                    on p.id_simulacion = p_id_simulacion
                   and p.rol = c.rol_parte
             where c.id_simulacion = p_id_simulacion
             group by c.rol_predio) par
            on pre.id_simulacion = p_id_simulacion and
               pre.rol = par.rol_predio
       set pre.avaluo_partes = par.avaluo_partes
     where pre.id_simulacion = p_id_simulacion
       and pre.tipo = 'RP';

    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_predios.update 4/4 finalizado');
    insert into log(id_simulacion, texto) values(p_id_simulacion, 'calcula_avaluo_predios() finalizado');
    commit;
end;
//

create 
-- definer = jnavarro 
function avaluo_bienes_comunes(
    p_rol varchar(15),
    p_id_simulacion int
) returns decimal(5,2) deterministic
begin
    declare l_avaluo decimal(20,0);

    select sum(coalesce(b.avaluo_total, 0) * c.factor_prorrateo)
      into l_avaluo
      from sim_predio p
      join sim_participacion_bien_comun c
            on c.id_simulacion = p_id_simulacion
           and c.rol_predio = p_rol
      join sim_predio b
            on b.id_simulacion = p_id_simulacion
           and b.rol = c.rol_bien_comun
           and b.tipo = 'BC'
     where p.id_simulacion = p_id_simulacion
       and p.rol = p_rol
       and p.tiene_bien_comun = 1
       and p.tipo != 'BC'; -- para evitar errores en catastro (un bien comun no tiene bienes comunes)

    return l_avaluo;
end;
//

delimiter ;
