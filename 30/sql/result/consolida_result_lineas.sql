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

    drop temporary table if exists tmp_predio_comuna;

    create temporary table tmp_predio_comuna (
        rol_cnp varchar(15) not null,
        rol_actual varchar(15) not null,
        manzana_actual varchar(5) not null,
        num_predio_actual varchar(5) not null,
        cod_direccion_regional varchar(5) not null,
        nombre_direccion_regional varchar(100) not null,
        tipo varchar(5) not null,
        eac_base varchar(10) not null,
        ano_vigencia_desde decimal(4,0),
        es_futuro decimal(1,0) not null,
        tiene_bien_comun decimal(1),
        cod_destino varchar(5) not null,
        nombre_destino varchar(100),
        superficie decimal(12,2) not null,
        superficie_agregada decimal(12,2) not null,
        ah_simulacion varchar(6),
        avaluo_vigente decimal(20,0),
        avaluo decimal(20,0),
        cuota_neta_vigente_sin_beneficios decimal(20,0),
        cuota_total_vigente decimal(20,0),
        cuota_neta decimal(20,0),
        cuota_total_1 decimal(20,0),
        primary key (rol_cnp)
    )
    select p.rol_cnp,
           p.rol_actual,
           p.manzana_actual,
           p.num_predio_actual,
           p.cod_direccion_regional,
           p.nombre_direccion_regional,
           p.tipo,
           p.eac_base,
           p.ano_vigencia_desde,
           p.es_futuro,
           p.tiene_bien_comun,
           p.cod_destino,
           p.nombre_destino,
           p.superficie,
           p.superficie_agregada,
           p.ah_simulacion,
           p.avaluo_vigente,
           p.avaluo,
           p.cuota_neta_vigente_sin_beneficios,
           p.cuota_total_vigente,
           p.cuota_neta,
           p.cuota_total_1
      from av30_result.predio p
     where p.id_proceso = p_id_proceso
       and p.cod_comuna_actual = p_cod_comuna;

    insert into av30_result.linea (
           id_proceso,
           rol_cnp,
           rol_actual,
           cod_comuna_cnp,
           cod_comuna_actual,
           manzana_actual,
           num_predio_actual,
           nombre_comuna_actual,
           cod_direccion_regional,
           nombre_direccion_regional,
           tipo,
           num_linea,
           tipo_predio,
           eac_base,
           ano_vigencia_predio_desde,
           es_futuro,
           tiene_bien_comun,
           cod_destino,
           nombre_destino,
           cod_destino_predio,
           nombre_destino_predio,
           superficie,
           superficie_predio,
           superficie_agregada_predio,
           -- datos linea construccion    
           ano_construccion,
           cod_clase,
           descripcion_clase,
           calidad,
           numero_piso,
           cod_condicion_sim,
           -- datos linea suelo
           sector,
           -- datos linea terreno
           ah_vigente,
           ah_simulacion,
           ah_predio_simulacion,
           frente,
           fondo,
           cuoc_frente_fondo,
           cod_caso_excepcional_vig,
           cod_caso_excepcional_sim,
           nombre_caso_excepcional_vig,
           nombre_caso_excepcional_sim,
           -- factores terreno
           factor_altura_vig,
           factor_altura_sim,
           factor_caso_excepcional_vig,
           factor_caso_excepcional_sim,
           factor_corrector_terreno_vig,
           factor_corrector_terreno_sim,
           factor_frente_fondo_vig,
           factor_frente_fondo_sim,
           factor_guia_terreno_vig,
           factor_guia_terreno_sim,
           factor_superficie_vig,
           factor_superficie_sim,
           -- factores suelo
           factor_distancia_camino_vig,
           factor_distancia_camino_sim,
           -- factores construccion
           factor_condicion_especial_vig,
           factor_condicion_especial_sim,
           factor_construccion_altura_vig,
           factor_construccion_altura_sim,
           factor_corrector_comercial_vig,
           factor_corrector_comercial_sim,
           factor_depreciacion_vig,
           factor_depreciacion_sim,
           factor_grupo_comunal_vig,
           factor_grupo_comunal_sim,
           factor_guia_comercial_vig,
           factor_guia_comercial_sim,
           factor_otros_vig,
           factor_otros_sim,
           -- avaluo
           avaluo_vig,
           valor_unitario,
           factor_actualizacion,
           valor_unitario_actualizado,
           avaluo_sim,
           avaluo_predio_vig,
           avaluo_predio_sim,
           -- avaluo exento
           cod_exencion,
           factor_exencion,
           avaluo_exento,
           -- contribucion vigente (cuota semestral)
           cuota_neta_sin_benef_vig,
           cuota_total_vig,
           -- contribucion simulacion (cuota semestral, valores sin beneficios)
           cuota_neta_sim,
           cuota_total_1_sim
    )
    select s.id,
           p.rol_cnp,
           p.rol_actual,
           l.cod_comuna_cnp,
           cmn.codigo as cod_comuna_actual,
           p.manzana_actual,
           p.num_predio_actual,
           cmn.nombre as nombre_comuna_actual,
           p.cod_direccion_regional,
           p.nombre_direccion_regional,
           l.tipo,
           l.num_linea,
           p.tipo as tipo_predio,
           p.eac_base,
           p.ano_vigencia_desde ano_vigencia_predio_desde,
           p.es_futuro,
           p.tiene_bien_comun,
           l.cod_destino,
           d.nombre as nombre_destino,
           p.cod_destino as cod_destino_predio,
           p.nombre_destino as nombre_destino_predio,
           l.superficie,
           p.superficie,
           p.superficie_agregada,
           l.ano_construccion,
           l.cod_clase,
           cls.descripcion as descripcion_clase,
           l.calidad,
           l.numero_piso,
           l.cod_condicion,
           l.sector,
           l.cod_ah,
           ls.cod_ah,
           p.ah_simulacion,
           ls.frente,
           l.fondo,
           ls.cuoc_frente_fondo,
           l.cod_excepcion as cod_caso_excepcional_vig,
           ls.cod_excepcion as cod_caso_excepcional_sim,
           cec.nombre as nombre_caso_excepcional_vig,
           cex.nombre as nombre_caso_excepcional_sim,
           l.factor_altura,
           lt.factor_altura,
           l.factor_excepcion,
           lt.factor_excepcion,
           l.factor_corrector_terreno,
           lt.factor_corrector_terreno,
           l.factor_frente_fondo,
           lt.factor_frente_fondo,
           l.factor_guia_terreno,
           lt.factor_guia_terreno,
           l.factor_superficie,
           lt.factor_superficie,
           l.factor_rebaja_camino,
           fdc.factor, -- factor distancia camino sim
           l.factor_condicion,
           lc.factor_condicion,
           null as factor_construccion_altura_vig,
           lc.factor_construccion_altura,
           l.factor_corrector_comercial,
           lc.factor_corrector_comercial,
           l.factor_depreciacion,
           lc.factor_depreciacion,
           l.factor_comuna,
           lc.factor_grupo_comunal,
           l.factor_guia_comercial,
           lc.factor_guia_comercial,
           l.factor_otros,
           lc.factor_otros,
           round(l.avaluo * coalesce(ipc.factor_actualizacion, 1)) as avaluo_vigente,
           coalesce(lt.valor_unitario, lc.valor_unitario) valor_unitario,
           a.factor_actualizacion,
           a.valor_unitario valor_unitario_actualizado,
           a.avaluo,
           p.avaluo_vigente avaluo_predio_vig,
           p.avaluo avaluo_predio_sim,
           -- TODO: revisar exencion
           l.cod_exencion,
           ep.factor as factor_exencion,
           null as avaluo_exento,
           p.cuota_neta_vigente_sin_beneficios as cuota_neta_sin_benef_vig,
           p.cuota_total_vigente as cuota_total_vig,
           p.cuota_neta as cuota_neta_sim,
           p.cuota_total_1 as cuota_total_1_sim
      from av30_proceso.proceso s
      straight_join tmp_predio_comuna p
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso 
      join av30_proceso.eac eac
            on eac.eac = s.eac
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol_cnp
      -- TODO: considerar clase de suelo si EAC agricola
      left join av30_param_construccion.clase_construccion cls
            on cls.cod_clase = l.cod_clase
      join av30_general.comuna cmn
            on cmn.codigo = p_cod_comuna -- TODO: l.cod_comuna_actual! (por ahora no la tenemos registrada en catastro)
      left join av30_general.destino d
            on d.codigo = l.cod_destino
      join av30_simulacion.linea ls
            on ls.id_proceso = s.id_avaluo
           and ls.rol = p.rol_cnp
           and ls.tipo = l.tipo
           and ls.num_linea = l.num_linea
      join av30_simulacion.linea_avaluo a
            on a.id_proceso = s.id_avaluo
           and a.rol = p.rol_cnp
           and a.tipo = l.tipo
           and a.num_linea = l.num_linea
      left join av30_simulacion.linea_terreno lt
            on lt.id_proceso = s.id_avaluo
           and l.tipo = 'TN'
           and lt.rol = p.rol_cnp
           and lt.num_linea = l.num_linea
      left join av30_simulacion.linea_construccion lc
            on lc.id_proceso = s.id_avaluo
           and l.tipo = 'CO'
           and lc.rol = p.rol_cnp
           and lc.num_linea = l.num_linea
      left join av30_simulacion.predio_factor fdc
            on fdc.id_proceso = s.id_avaluo
           and fdc.rol = p.rol_cnp
           and fdc.cod_factor = 'RECAM'
           and l.tipo = 'TN'
      left join av30_general.caso_excepcional cec
            on cec.codigo = case when l.cod_excepcion = '00' then ' ' else l.cod_excepcion end
      left join av30_general.caso_excepcional cex 
            on cex.codigo = ls.cod_excepcion
      left join av30_param_predio.exencion ep
            on ep.id_param = s.id_param_exencion
           and ep.tipo = 'P' 
           and ep.codigo = l.cod_exencion
           and (ep.exencion_dfl2 = 0 or l.cod_destino = 'H') -- descarta exenciones dfl2 para predios no habitacionales 
      join av30_proceso.eac eab 
            on eab.eac = p.eac_base 
      left join av30_general.cambio_moneda ipc
            on ipc.moneda1 = eab.moneda 
           and ipc.moneda2 = pp.moneda_simulacion
     where s.id = p_id_proceso;

    drop temporary table if exists tmp_predio_comuna;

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
