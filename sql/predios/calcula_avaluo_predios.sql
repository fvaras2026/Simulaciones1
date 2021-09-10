delimiter ;
drop procedure if exists calcula_avaluo_predios;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_predios(
    p_eac varchar(10),
    p_simulacion decimal(4,0)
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
                   sum(case when l.tipo in ('TA','TN') then l.avaluo else 0 end) avaluo_lineas_terreno,
                   sum(case when l.tipo = 'CO' then l.avaluo else 0 end)         avaluo_lineas_construccion
              from sim_linea l
             where l.eac = p_eac
               and l.simulacion = p_simulacion 
             group by l.rol) lin 
            on lin.rol = pre.rol
       set pre.avaluo_lineas_terreno      = coalesce(lin.avaluo_lineas_terreno, 0),
           pre.avaluo_lineas_construccion = coalesce(lin.avaluo_lineas_construccion, 0)
     where pre.eac = p_eac
       and pre.simulacion = p_simulacion;

    -- se registra factor avaluo global
    update sim_predio pre
      join factor_avaluo_global fag
            on fag.eac = p_eac
           and fag.simulacion = p_simulacion
           and fag.eac_origen = pre.eac_base
       set pre.factor_avaluo_global = fag.factor
     where pre.eac = p_eac
       and pre.simulacion = p_simulacion;

    -- se calcula avaluo de bienes comunes
    update sim_predio pre
      join (select c.rol_predio,
                   sum(coalesce(b.avaluo_total, 0) * c.factor_prorrateo) avaluo_bienes_comunes
              from sim_participacion_bien_comun c
              join sim_predio b
                    on b.eac = p_eac
                   and b.simulacion = p_simulacion
                   and b.rol = c.rol_bien_comun
             where c.eac = p_eac
               and c.simulacion = p_simulacion
             group by c.rol_predio) bco
            on bco.rol_predio = pre.rol
       set pre.avaluo_bienes_comunes = bco.avaluo_bienes_comunes
     where pre.eac = p_eac
       and pre.simulacion = p_simulacion;

    -- se calcula avaluo de partes
    update sim_predio pre
      join (select c.rol_predio,
                   sum(coalesce(p.avaluo_total, 0)) avaluo_partes
              from sim_predio_compuesto c
              join sim_predio p
                    on p.eac = p_eac
                   and p.simulacion = p_simulacion
                   and p.rol = c.rol_parte
             where c.eac = p_eac
               and c.simulacion = p_simulacion
             group by c.rol_predio) par
            on par.rol_predio = pre.rol
       set pre.avaluo_partes = par.avaluo_partes
     where pre.eac = p_eac
       and pre.simulacion = p_simulacion;
end;
//

delimiter ;

/*
prueba:
    call calcula_avaluo_predios('14', 0);
*/
