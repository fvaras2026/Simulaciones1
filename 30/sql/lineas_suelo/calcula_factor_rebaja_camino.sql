use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_factor_rebaja_camino_pais;
drop procedure if exists avaluo30.calcula_factor_rebaja_camino;
drop function if exists avaluo30.factor_rebaja_camino;

delimiter //

create 
-- definer = jnavarro 
procedure calcula_factor_rebaja_camino_pais(
    p_id_proceso int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: 
    loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call calcula_factor_rebaja_camino(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_factor_rebaja_camino(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_factor_rebaja_camino') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_rebaja_camino');

    -- insert para comunas de grupos particulares
    insert into av30_simulacion.linea_factor (
           id_proceso,
           rol,
           tipo,
           num_linea,
           cod_factor,
           factor_calc)
    select s.id,
           lin.rol,
           lin.tipo,
           lin.num_linea,
           'RECAM',
           round(1 - rca.porcentaje_deduccion / 100, 2)
      from av30_proceso.proceso s
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.tipo_terreno = 1
      join av30_catastro.linea lic
            on lic.id_proceso = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
      join av30_catastro.predio pre
            on pre.id_proceso = s.id_catastro
           and pre.rol = lin.rol
           and pre.cod_comuna = p_cod_comuna 
      join av30_param_suelo.comuna_grupo_comunas cgc
            on cgc.id_proceso = s.id
           and cgc.cod_comuna = pre.cod_comuna            
      join av30_param_suelo.rebaja_camino rca
            on rca.id_proceso = s.id
           and rca.cod_grupo_comunas = cgc.cod_grupo_comunas
           and rca.tipo_camino = lic.tipo_camino           
           and rca.distancia_desde <= lic.distancia_camino
           and (rca.distancia_hasta is null or lic.distancia_camino < rca.distancia_hasta)
     where s.id = p_id_proceso;

    -- insert datos default
    insert into av30_simulacion.linea_factor (
           id_proceso,
           rol,
           tipo,
           num_linea,
           cod_factor,
           factor_calc)
    select s.id,
           lin.rol,
           lin.tipo,
           lin.num_linea,
           'RECAM',
           round(1 - rca.porcentaje_deduccion / 100, 2)
      from av30_proceso.proceso s
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.tipo_terreno = 1
      join av30_catastro.linea lic
            on lic.id_proceso = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
      join av30_catastro.predio pre
            on pre.id_proceso = s.id_catastro
           and pre.rol = lin.rol
           and pre.cod_comuna = p_cod_comuna 
      join av30_param_suelo.rebaja_camino rca
            on rca.id_proceso = s.id
           and rca.cod_grupo_comunas is null
           and rca.tipo_camino = lic.tipo_camino           
           and rca.distancia_desde <= lic.distancia_camino
           and (rca.distancia_hasta is null or lic.distancia_camino < rca.distancia_hasta)
      left join av30_param_suelo.comuna_grupo_comunas cgc
            on cgc.id_proceso = s.id
           and cgc.cod_comuna = pre.cod_comuna            
     where s.id = p_id_proceso
       and cgc.cod_grupo_comunas is null;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_rebaja_camino');
end;
//

create 
-- definer = jnavarro 
function factor_rebaja_camino(
    p_id_proceso int,
    p_rol varchar(15)
) returns decimal(5,2) deterministic
begin
    declare l_factor decimal(5,2);

    return l_factor;
end;
//

delimiter ;
