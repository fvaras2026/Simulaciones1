use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_factor_depreciacion;
drop procedure if exists avaluo30.calcula_factor_depreciacion_comuna;
drop procedure if exists avaluo30.calcula_factor_depreciacion_pais;
drop procedure if exists avaluo30.calcula_factor_depreciacion_todo;
drop function if exists avaluo30.factor_depreciacion;
drop function if exists avaluo30.factor_depreciacion_ano;

delimiter //

create 
-- definer = jnavarro 
procedure calcula_factor_depreciacion_pais(
    p_id_proceso int
) modifies sql data
begin
    declare l_ano_depreciacion int;
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    select pp.ano_proceso
      into l_ano_depreciacion
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
     where s.id = p_id_proceso;

    open l_cur_comuna;
    read_loop: 
    loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call calcula_factor_depreciacion_comuna(p_id_proceso, l_ano_depreciacion, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create procedure calcula_factor_depreciacion_comuna(
    p_id_proceso int,
    p_ano_depreciacion int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Realiza cambios de clase/calidad, desde EAC anterior (esto debe realizarse inicialmente, 
    -- es anterior al avaluo de lineas)
    --   se registra (SIM_LINEA.COD_CLASE_MAPEO, SIM_LINEA.CALIDAD_MAPEO) de acuerdo a tabla MAPEO_CLASE_CALIDAD
    --   se registra SIM_LINEA.CALIDAD_PARTICULAR de acuerdo a tabla CALIDAD_LINEA    
    -- Calcula factor de depreciacion, SIM_LINEA.FACTOR_DEPRECIACION (default 1)
    -- si LINEA.ANO_CONSTRUCCION < EAC.ANO
    --    SIM_LINEA.FACTOR_DEPRECIACION = 1 - min(CLASE.MAX_DEPRECIACION, (EAC.ANO - LINEA.ANO_CONSTRUCCION) * CLASE.DEPRECIACION)

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion');

    drop temporary table if exists tmp_predio_comuna;

    create temporary table tmp_predio_comuna (
        rol varchar(15) not null,
        primary key (rol)
    )
    select pre.rol
      from av30_proceso.proceso s
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.cod_comuna = p_cod_comuna
     where s.id = p_id_proceso;

    /* codigo antiguo para mapeo clase/calidad, ponerlo al dia si se requiere
    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion, update linea.[cod_clase_mapeo,calidad_mapeo]');

    -- se registra cod_clase_mapeo, calidad_mapeo, a partir de mapeo_clase_calidad
    update linea lin
      join mapeo_clase_calidad mcc
            on mcc.eac_origen = lin.eac_base
           and mcc.cod_clase_origen = lin.cod_clase_catastro
           and mcc.calidad_origen = lin.calidad_catastro
           and mcc.id_proceso = p_id_proceso
       set lin.cod_clase_mapeo = mcc.cod_clase,
           lin.calidad_mapeo = mcc.calidad
     where lin.id_proceso = p_id_proceso
       and lin.cod_comuna = p_cod_comuna
       and lin.tipo_construccion = 1;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion, update linea.[cod_clase_mapeo,calidad_mapeo]');
    */

    /* codigo antiguo para configuracion de calidad, ponerlo al dia si se requiere
    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion, update linea.calidad_ext');

    -- se registra sim_linea.calidad_ext a partir de calidad_linea
    update linea lin
      left join calidad_linea cli_lin -- calidad configurada a nivel de linea
            on cli_lin.id_proceso = p_id_proceso
           and cli_lin.rol = lin.rol_actual
           and cli_lin.num_linea = lin.num_linea
      left join calidad_linea cli_pre -- calidad configurada a nivel de predio
            on cli_pre.id_proceso = p_id_proceso
           and cli_pre.rol = lin.rol_actual
           and cli_pre.num_linea is null
      left join calidad_linea cli_man -- calidad configurada a nivel de manzana
            on cli_man.id_proceso = p_id_proceso
           and cli_man.cod_comuna = lin.cod_comuna
           and cli_man.manzana = lin.manzana
           and cli_man.rol is null
           and cli_man.num_linea is null
      left join calidad_linea cli_com -- calidad configurada a nivel de comuna
            on cli_com.id_proceso = p_id_proceso
           and cli_com.cod_comuna = lin.cod_comuna
           and cli_com.manzana is null
           and cli_com.rol is null
           and cli_com.num_linea is null
       set lin.calidad_ext = coalesce(cli_lin.calidad,
                                      cli_pre.calidad,
                                      cli_man.calidad,
                                      cli_com.calidad)
     where lin.id_proceso = p_id_proceso
       and lin.cod_comuna = p_cod_comuna
       and lin.tipo_construccion = 1
       and (cli_lin.id_proceso is not null or
            cli_pre.id_proceso is not null or
            cli_man.id_proceso is not null or
            cli_com.id_proceso is not null);

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion, update linea.calidad_ext');
    */

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion, update linea.factor_depreciacion_calc');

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
           'DEPRE',
           1 - least(fdp.max_depreciacion / 100, 
                     (coalesce(p_ano_depreciacion, e.ano) - lic.ano_construccion) * fdp.depreciacion / 100
                    )
      from av30_proceso.proceso s
      straight_join tmp_predio_comuna pre
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.rol = pre.rol
           and lin.tipo_construccion = 1
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
           and lic.ano_construccion < coalesce(p_ano_depreciacion, e.ano)
           -- and lic.ano_construccion > 0
           -- clases P y W (piscinas y pavimento) no se deprecian, segun anexo 3
           and lic.cod_clase not in ('P', 'W')
      join av30_param_construccion.clase_construccion cla
            on cla.cod_clase = lic.cod_clase
           and not cla.descripcion like 'FALT%'
      join av30_param_construccion.factor_depreciacion fdp
            on fdp.id_param = s.id_param_factor_depreciacion
           and fdp.cod_clase = lic.cod_clase
     where s.id = p_id_proceso;

    drop temporary table if exists tmp_predio_comuna;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion, update linea.factor_depreciacion_calc');
    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_depreciacion');
end;
//

create procedure calcula_factor_depreciacion_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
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
           'DEPRE',
           1 - least(fdp.max_depreciacion / 100, 
                     (coalesce(case when pp.ano_depreciacion is not null then pp.ano_depreciacion
                                    when pp.es_simulacion0 = 0 then pp.ano_proceso
                                    else eb.ano
                               end,
                               e.ano) 
                      - lic.ano_construccion
                     ) * fdp.depreciacion / 100
                    )
      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac
      left join av30_proceso.eac eb
            on eb.eac = e.eac_base
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.tipo_construccion = 1
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
           and lic.ano_construccion 
               < coalesce(case when pp.ano_depreciacion is not null then pp.ano_depreciacion
                               when pp.es_simulacion0 = 0 then pp.ano_proceso
                               else eb.ano
                          end, 
                          e.ano)
           -- and lic.ano_construccion > 0
           -- clases P y W (piscinas y pavimento) no se deprecian, segun anexo 3
           and lic.cod_clase not in ('P', 'W')
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.rol = lin.rol
      join av30_param_construccion.clase_construccion cla
            on cla.cod_clase = lic.cod_clase
           and not cla.descripcion like 'FALT%'
      join av30_param_construccion.factor_depreciacion fdp
            on fdp.id_param = s.id_param_factor_depreciacion
           and fdp.cod_clase = lic.cod_clase
     where s.id = p_id_proceso;
end;
//

create 
-- definer = jnavarro 
function avaluo30.factor_depreciacion(
    p_id_proceso int,
    p_rol varchar(15),
    p_num_linea int
) returns decimal(5,3) deterministic
begin
    declare l_factor decimal(5,3);
    declare l_ano_depreciacion int;

    select coalesce(pp.ano_proceso, e.ano_depreciacion)
      into l_ano_depreciacion
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac
     where s.id = p_id_proceso;

    set l_factor = avaluo30.factor_depreciacion_ano(p_id_proceso, p_rol, p_num_linea, l_ano_depreciacion);
    return l_factor;
end;
//

create 
-- definer = jnavarro 
function avaluo30.factor_depreciacion_ano(
    p_id_proceso int,
    p_rol varchar(15),
    p_num_linea int,
    p_ano_depreciacion int
) returns decimal(5,3) deterministic
begin
    declare l_factor decimal(5,3);

    select 1 - least(fdp.max_depreciacion / 100, 
                     (p_ano_depreciacion - coalesce(lic.ano_construccion, 0)) * fdp.depreciacion / 100
                    )
      into l_factor
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.rol = p_rol
           and lin.tipo_construccion = 1
           and lin.num_linea = p_num_linea
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
           and lic.ano_construccion < p_ano_depreciacion
           and lic.ano_construccion > 0
           -- and lin.ano_construccion > 0
           -- clases P y W (piscinas y pavimento) no se deprecian, segun anexo 3
           and lic.cod_clase not in ('P', 'W')
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.rol = lin.rol
      -- TODO: clase_construccion deberia ser parametro con estructura de otros parametros,
      --       puede cambiar de una simulacion a otra, hacer el cambio cuando se requiera
      join av30_param_construccion.clase_construccion cla
            on cla.cod_clase = lic.cod_clase
           and not cla.descripcion like 'FALT%'
      join av30_param_construccion.factor_depreciacion fdp
            on fdp.id_param = s.id_param_factor_depreciacion
           and fdp.cod_clase = lic.cod_clase
     where s.id = p_id_proceso;

    return l_factor;
end;
//

delimiter ;
