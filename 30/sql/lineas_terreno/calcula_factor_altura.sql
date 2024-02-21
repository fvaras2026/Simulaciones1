use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_factor_altura_pais;
drop procedure if exists avaluo30.calcula_factor_altura;
drop function if exists avaluo30.factor_altura;

delimiter //

create 
-- definer = jnavarro 
procedure calcula_factor_altura_pais(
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

        call calcula_factor_altura(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

-- no se esta usando, el factor altura se esta cargando al crear las lineas, en reav_ins_lineas
create 
-- definer = jnavarro 
procedure calcula_factor_altura(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Calcula factor altura, SIM_LINEA.FACTOR_ALTURA (default 1)
    -- se consideran datos de FACTOR_ALTURA, con logica de match (comuna, ah),
    -- y SIM_PREDIO.PISO_MAXIMO between FACTOR_ALTURA.PISO_DESDE and FACTOR_ALTURA.PISO_HASTA

    -- TODO: piso 0 -> sin ajuste (i.e. ajuste 1)

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_factor_altura') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_altura');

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
           'ALTRA',
           round(fal_aho.factor, 2)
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
      join av30_param_terreno.factor_altura fal_aho -- factor de altura configurado a nivel de area homogenea
            -- on fal_aho.id_proceso = s.id
            on fal_aho.id_factores_altura = s.id_param_factores_altura
           and fal_aho.cod_comuna = pre.cod_comuna
           and fal_aho.cod_ah = lin.cod_ah
           and fal_aho.piso_desde <= coalesce(pre.piso_maximo, 0) 
           and (fal_aho.piso_hasta is null or coalesce(pre.piso_maximo, 0) <= fal_aho.piso_hasta)
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_altura');
end;
//

create 
-- definer = jnavarro 
function factor_altura(
    p_id_proceso int,
    p_rol varchar(15)
) returns decimal(5,2) deterministic
begin
    declare l_factor decimal(5,2);

    select fal_aho.factor
      into l_factor
      from av30_proceso.proceso s
      join av30_catastro.linea lin
            on lin.id_proceso = s.id_catastro
           and lin.tipo_terreno = 1
      join av30_catastro.predio pre
            on pre.id_proceso = lin.id_proceso
           and pre.rol = lin.rol
      join av30_param_terreno.factor_altura fal_aho -- factor de altura configurado a nivel de area homogenea
            on fal_aho.id_proceso = s.id
           and fal_aho.cod_comuna = lin.cod_comuna
           and fal_aho.cod_ah = lin.cod_ah
           and fal_aho.piso_desde <= coalesce(pre.piso_maximo, 0)
           and (fal_aho.piso_hasta is null or coalesce(pre.piso_maximo, 0) <= fal_aho.piso_hasta)
     where s.id = p_id_proceso;

    return l_factor;
end;
//

delimiter ;
