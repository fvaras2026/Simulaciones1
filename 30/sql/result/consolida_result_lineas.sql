delimiter ;

drop procedure if exists avaluo30.consolida_result_lineas;
drop procedure if exists avaluo30.consolida_result_lineas_comuna;
drop procedure if exists avaluo30.consolida_result_lineas_pais;
drop procedure if exists avaluo30.consolida_result_lineas_todo;

delimiter //

create 
-- definer = jnavarro 
procedure avaluo30.consolida_result_lineas_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.consolida_result_lineas_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.consolida_result_lineas_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_proceso, p_cod_comuna, 'consolida_result_lineas') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_proceso, p_cod_comuna, 'consolida_result_lineas');

    insert into av30_result.linea (
        id_proceso,
        rol_cnp,
        tipo,
        num_linea,
        cod_destino,
        superficie,
        -- datos linea construccion    
        ano_construccion,
        cod_clase,
        calidad,
        numero_piso,
        cod_condicion,
        -- datos linea suelo
        sector,
        -- datos linea terreno
        cod_ah_vigente,
        cod_ah,
        frente,
        fondo,
        cuoc_frente_fondo,
        cod_caso_excepcional,
        -- factores terreno
        factor_altura,
        factor_caso_excepcional,
        factor_corrector_terreno,
        factor_frente_fondo,
        factor_guia_terreno,
        factor_superficie,
        -- factores suelo
        factor_distancia_camino,
        -- factores construccion
        factor_condicion_especial,
        factor_construccion_altura,
        factor_corrector_comercial,
        factor_depreciacion,
        factor_grupo_comunal,
        factor_guia_comercial,
        factor_otros,
        -- avaluo
        avaluo_vigente,
        valor_unitario,
        factor_actualizacion,
        valor_unitario_actualizado,
        avaluo,
        -- avaluo exento
        cod_exencion,
        factor_exencion,
        avaluo_exento
    )
    select s.id,
           p.rol,
           l.tipo,
           l.num_linea,
           l.cod_destino,
           l.superficie,
           l.ano_construccion,
           l.cod_clase,
           l.calidad,
           l.numero_piso,
           l.cod_condicion,
           l.sector,
           l.cod_ah,
           ls.cod_ah,
           ls.frente,
           l.fondo,
           ls.cuoc_frente_fondo,
           ls.cod_excepcion,
           lt.factor_altura,
           lt.factor_excepcion,
           lt.factor_corrector_terreno,
           lt.factor_frente_fondo,
           lt.factor_guia_terreno,
           lt.factor_superficie,
           lt.factor_rebaja_camino,
           lc.factor_condicion_especial,
           lc.factor_construccion_altura,
           lc.factor_corrector_comercial,
           lc.factor_depreciacion,
           lc.factor_grupo_comunal,
           lc.factor_guia_comercial,
           lc.factor_otros,
           l.avaluo avaluo_vigente,
           coalesce(lt.valor_unitario, lc.valor_unitario) valor_unitario,
           a.factor_actualizacion,
           a.valor_unitario valor_unitario_actualizado,
           a.avaluo,
           -- pendiente exencion
           null as cod_exencion,
           null as factor_exencion,
           null as avaluo_exento
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso 
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro 
           and p.cod_comuna = p_cod_comuna
	  join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
	       and l.rol = p.rol
	  join av30_simulacion.linea ls
            on ls.id_proceso = s.id_avaluo
	       and ls.rol = p.rol
           and ls.tipo = l.tipo
           and ls.num_linea = l.num_linea
      join av30_simulacion.linea_avaluo a
            on a.id_proceso = s.id_avaluo
	       and a.rol = p.rol
           and a.tipo = l.tipo
           and a.num_linea = l.num_linea
      left join av30_simulacion.linea_terreno lt
            on lt.id_proceso = s.id_avaluo
           and l.tipo_terreno = 1
	       and lt.rol = p.rol
           and lt.num_linea = l.num_linea
      left join av30_simulacion.linea_construccion lc
            on lc.id_proceso = s.id_avaluo
           and l.tipo_construccion = 1
	       and lc.rol = p.rol
           and lc.num_linea = l.num_linea
      left join av30_proceso.eac eab 
            on eab.eac = p.eac_base 
      left join av30_general.cambio_moneda ipc
            on ipc.moneda1 = eab.moneda 
           and ipc.moneda2 = pp.moneda_simulacion
     where s.id = p_id_proceso;

    call avaluo30.cierra_tarea(p_id_proceso, p_cod_comuna, 'consolida_result_lineas');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.consolida_result_lineas_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    insert into av30_result.linea (
        id_proceso,
        rol_cnp,
        tipo,
        num_linea,
        cod_destino,
        superficie,
        -- datos linea construccion    
        ano_construccion,
        cod_clase,
        calidad,
        numero_piso,
        cod_condicion,
        -- datos linea suelo
        sector,
        -- datos linea terreno
        cod_ah_vigente,
        cod_ah,
        frente,
        fondo,
        cuoc_frente_fondo,
        cod_caso_excepcional,
        -- factores terreno
        factor_altura,
        factor_caso_excepcional,
        factor_corrector_terreno,
        factor_frente_fondo,
        factor_guia_terreno,
        factor_superficie,
        -- factores suelo
        factor_distancia_camino,
        -- factores construccion
        factor_condicion_especial,
        factor_construccion_altura,
        factor_corrector_comercial,
        factor_depreciacion,
        factor_grupo_comunal,
        factor_guia_comercial,
        factor_otros,
        -- avaluo
        avaluo_vigente,
        valor_unitario,
        factor_actualizacion,
        valor_unitario_actualizado,
        avaluo,
        -- avaluo exento
        cod_exencion,
        factor_exencion,
        avaluo_exento
    )
    select s.id,
           p.rol,
           l.tipo,
           l.num_linea,
           l.cod_destino,
           l.superficie,
           l.ano_construccion,
           l.cod_clase,
           l.calidad,
           l.numero_piso,
           l.cod_condicion,
           l.sector,
           l.cod_ah,
           ls.cod_ah,
           ls.frente,
           l.fondo,
           ls.cuoc_frente_fondo,
           ls.cod_excepcion,
           lt.factor_altura,
           lt.factor_excepcion,
           lt.factor_corrector_terreno,
           lt.factor_frente_fondo,
           lt.factor_guia_terreno,
           lt.factor_superficie,
           lt.factor_rebaja_camino,
           lc.factor_condicion,
           lc.factor_construccion_altura,
           lc.factor_corrector_comercial,
           lc.factor_depreciacion,
           lc.factor_grupo_comunal,
           lc.factor_guia_comercial,
           lc.factor_otros,
           l.avaluo avaluo_vigente,
           coalesce(lt.valor_unitario, lc.valor_unitario) valor_unitario,
           a.factor_actualizacion,
           a.valor_unitario valor_unitario_actualizado,
           a.avaluo,
           -- pendiente exencion
           null as cod_exencion,
           null as factor_exencion,
           null as avaluo_exento
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso 
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro 
	  join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
	       and l.rol = p.rol
	  join av30_simulacion.linea ls
            on ls.id_proceso = s.id_avaluo
	       and ls.rol = p.rol
           and ls.tipo = l.tipo
           and ls.num_linea = l.num_linea
      join av30_simulacion.linea_avaluo a
            on a.id_proceso = s.id_avaluo
	       and a.rol = p.rol
           and a.tipo = l.tipo
           and a.num_linea = l.num_linea
      left join av30_simulacion.linea_terreno lt
            on lt.id_proceso = s.id_avaluo
           and l.tipo_terreno = 1
	       and lt.rol = p.rol
           and lt.num_linea = l.num_linea
      left join av30_simulacion.linea_construccion lc
            on lc.id_proceso = s.id_avaluo
           and l.tipo_construccion = 1
	       and lc.rol = p.rol
           and lc.num_linea = l.num_linea
      left join av30_proceso.eac eab 
            on eab.eac = p.eac_base 
      left join av30_general.cambio_moneda ipc
            on ipc.moneda1 = eab.moneda 
           and ipc.moneda2 = pp.moneda_simulacion
     where s.id = p_id_proceso;
end;
//

delimiter ;
