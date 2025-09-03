use avaluo30;

-- reav_ins_predios: insert predios (simulacion reavaluo)

delimiter ;
drop procedure if exists avaluo30.reav_ins_predios;
drop procedure if exists avaluo30.reav_ins_predios_conjunto;
drop procedure if exists avaluo30.reav_ins_predios_pais;
drop procedure if exists avaluo30.reav_ins_predios_rol;

delimiter //
create 
-- definer = jnavarro 
procedure reav_ins_predios_pais(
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

        call reav_ins_predios(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure reav_ins_predios(
    p_id_proceso int,
    p_cod_comuna varchar(5),
    -- TODO: eliminar p_rol, el manejo de un rol tomo otra forma
    p_rol varchar(15)
)
modifies sql data
proc_label:
begin
    call avaluo30.detiene_proceso_si_req(p_id_proceso);

    -- insert predios omitiendo hijos (que se procesan en insert siguiente)
 
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'reav_ins_predios, insert 1') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_predios, insert 1');

    insert into av30_simulacion.predio(
           id_proceso,
           rol,
           tipo,
           cod_comuna,
           cod_ubicacion,
           es_futuro
    )
    select s.id,
           p.rol,
           p.tipo,
           p.cod_comuna,
           coalesce(u.cod_ubicacion, p.cod_ubicacion),
           case when e.ano < p.ano_vigencia_desde or 
                     (e.ano <= p.ano_vigencia_desde and pp.es_simulacion0 = 0)
               then 1 
               else 0 
           end
      from av30_proceso.proceso s -- simulacion reavaluo
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and coalesce(p.eliminado, 0) = 0
           and p.cod_comuna = p_cod_comuna
           and (p.rol = p_rol or p_rol is null)
           and p.tipo <> 'PA'
      left join av30_param_predio.sne sne
            on sne.id_param = s.id_param_sne
           and sne.rol = p.rol
      left join av30_param_predio.ubicacion u
            on u.id_param = s.id_param_ubicacion
           and u.rol = p.rol_actual

     where s.id = p_id_proceso
       -- si el reavaluo es solo de SNE, solo copiamos predios
       -- que se encuentren en brtmpnosne.txt
       and (e.procesa_solo_sne = 0 or p.rol = sne.rol)
       -- (esto esta de mas, si no hay que reavaluar, no debe estar en el catastro)
       -- si esta en la lista sne, debe indicar reavaluo
       -- and (sne.rol is null or sne.aplica_reavaluo = '1')

       /*
       -- para pruebas
       and p.rol in (
           '082060702000003',
           '082060702000004'
       ) */
       ;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_predios, insert 1');

    -- insert predios hijos
    
    call inicia_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_predios, insert 2');

    insert into av30_simulacion.predio(
           id_proceso,
           rol,
           tipo,
           cod_comuna,
           cod_ubicacion,
           es_futuro
    )
    select s.id,
           p.rol,
           p.tipo,
           p.cod_comuna,
           coalesce(u.cod_ubicacion, p.cod_ubicacion),
           case when e.ano < p.ano_vigencia_desde or 
                     (e.ano <= p.ano_vigencia_desde and pp.es_simulacion0 = 0)
               then 1 
               else 0 
           end as es_futuro
      from av30_proceso.proceso s -- simulacion reavaluo
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and coalesce(p.eliminado, 0) = 0
           and p.cod_comuna = p_cod_comuna
           and (p.rol_padre = p_rol or p_rol is null)
           and p.tipo = 'PA'
      left join av30_param_predio.sne sne
            on sne.id_param = s.id_param_sne
           and sne.rol = p.rol_padre
      left join av30_param_predio.ubicacion u
            on u.id_param = s.id_param_ubicacion
           and u.rol = p.rol_actual
/*
      -- para cargar el avaluo exento anterior desde stg_contribucion,
      -- si es que existe (de lo contrario, hay que ver de donde leer el dato)
      left join avaluo20_stage.stg_contribucion cnt
            on cnt.rol = p.rol
           -- por ahora omitimos el avaluo exento de stg_contribucion
           and 1 = 2
*/
     where s.id = p_id_proceso
       -- si el reavaluo es solo de SNE, solo copiamos predios
       -- que se encuentren en brtmpnosne.txt  
       and (e.procesa_solo_sne = 0 or p.rol_padre = sne.rol)
       -- (esto esta de mas, si no hay que reavaluar, no debe estar en el catastro)
       -- si esta en la lista sne, debe indicar reavaluo
       -- and (sne.rol is null or sne.aplica_reavaluo = '1')

       /*
       -- para pruebas
       and p.rol in (
           '082060702000003',
           '082060702000004'
       ) */
       ;

    -- TODO: si p_rol no null, agregar bienes comunes asociados a rol

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'reav_ins_predios, insert 2');
end;
//

create 
-- definer = jnavarro 
procedure reav_ins_predios_conjunto(
    p_id_proceso int,
    p_id_conjunto_predios int
)
modifies sql data
proc_label:
begin
    -- TODO: revisar por que la separacion con hijos,
    --       tal vez tenga mas sentido completar aca con hijos y predios,
    --       en lugar de modificar el conjunto!
    insert into av30_simulacion.predio(
           id_proceso,
           rol,
           tipo,
           cod_comuna,
           cod_ubicacion,
           es_futuro
    )
    select s.id,
           p.rol,
           p.tipo,
           p.cod_comuna,
           coalesce(u.cod_ubicacion, p.cod_ubicacion),
           case when e.ano < p.ano_vigencia_desde or 
                     (e.ano <= p.ano_vigencia_desde and pp.es_simulacion0 = 0)
               then 1 
               else 0 
           end
      from av30_proceso.proceso s -- simulacion reavaluo
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_simulacion.cp_predio cp 
            on cp.id_conjunto_predios = p_id_conjunto_predios
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = cp.rol
           and coalesce(p.eliminado, 0) = 0
           and p.tipo <> 'PA'
      left join av30_param_predio.sne sne
            on sne.id_param = s.id_param_sne
           and sne.rol = p.rol
      left join av30_param_predio.ubicacion u
            on u.id_param = s.id_param_ubicacion
           and u.rol = p.rol_actual
     where s.id = p_id_proceso
       and (e.procesa_solo_sne = 0 or p.rol = sne.rol);

    insert into av30_simulacion.predio(
           id_proceso,
           rol,
           tipo,
           cod_comuna,
           cod_ubicacion,
           es_futuro
    )
    select s.id,
           p.rol,
           p.tipo,
           p.cod_comuna,
           coalesce(u.cod_ubicacion, p.cod_ubicacion),
           case when e.ano < p.ano_vigencia_desde or 
                     (e.ano <= p.ano_vigencia_desde and pp.es_simulacion0 = 0)
               then 1 
               else 0 
           end as es_futuro
      from av30_proceso.proceso s -- simulacion reavaluo
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_simulacion.cp_predio cp 
            on cp.id_conjunto_predios = p_id_conjunto_predios
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = cp.rol
           and coalesce(p.eliminado, 0) = 0
           and p.tipo = 'PA'
      left join av30_param_predio.sne sne
            on sne.id_param = s.id_param_sne
           and sne.rol = p.rol_padre
      left join av30_param_predio.ubicacion u
            on u.id_param = s.id_param_ubicacion
           and u.rol = p.rol_actual
     where s.id = p_id_proceso
       and (e.procesa_solo_sne = 0 or p.rol_padre = sne.rol);
end;
//

create 
-- definer = jnavarro 
procedure reav_ins_predios_rol(
    p_id_proceso int,
    p_rol varchar(15)
)
modifies sql data
proc_label:
begin
    insert into av30_simulacion.predio(
           id_proceso,
           rol,
           tipo,
           cod_comuna,
           cod_ubicacion,
           es_futuro
    )
    select s.id,
           p.rol,
           p.tipo,
           p.cod_comuna,
           coalesce(u.cod_ubicacion, p.cod_ubicacion),
           case when e.ano < p.ano_vigencia_desde or 
                     (e.ano <= p.ano_vigencia_desde and pp.es_simulacion0 = 0)
               then 1 
               else 0 
           end
      from av30_proceso.proceso s -- simulacion reavaluo
      join av30_proceso.param_proceso pp 
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      left join av30_param_predio.ubicacion u
            on u.id_param = s.id_param_ubicacion
           and u.rol = p.rol_actual
     where s.id = p_id_proceso
       and p.rol = p_rol;

    -- hijos asociados
    insert into av30_simulacion.predio(
           id_proceso,
           rol,
           tipo,
           cod_comuna,
           cod_ubicacion,
           es_futuro
    )
    select s.id,
           h.rol,
           h.tipo,
           h.cod_comuna,
           coalesce(u.cod_ubicacion, h.cod_ubicacion),
           case when e.ano < h.ano_vigencia_desde or 
                     (e.ano <= h.ano_vigencia_desde and pp.es_simulacion0 = 0)
               then 1 
               else 0 
           end as es_futuro
      from av30_proceso.proceso s -- simulacion reavaluo
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      join av30_catastro.predio h
            on h.id_catastro = s.id_catastro
           and h.tipo = 'PA'
           and h.rol_padre = p.rol 
      left join av30_param_predio.ubicacion u
            on u.id_param = s.id_param_ubicacion
           -- TODO: revisar lo de rol_actual, deberia estandarizarse a CNP!
           and u.rol = h.rol_actual
     where s.id = p_id_proceso
       and p.rol = p_rol
       and p.tipo = 'RP';

    -- bienes comunes asociados
    insert into av30_simulacion.predio(
           id_proceso,
           rol,
           tipo,
           cod_comuna,
           cod_ubicacion,
           es_futuro
    )
    select s.id,
           b.rol,
           b.tipo,
           b.cod_comuna,
           coalesce(u.cod_ubicacion, b.cod_ubicacion),
           case when e.ano < b.ano_vigencia_desde or 
                     (e.ano <= b.ano_vigencia_desde and pp.es_simulacion0 = 0)
               then 1 
               else 0 
           end as es_futuro
      from av30_proceso.proceso s -- simulacion reavaluo
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
      join av30_catastro.bien_comun bc
            on bc.id_catastro = s.id_catastro
           and bc.rol_predio = p.rol
      join av30_catastro.predio b
            on b.id_catastro = s.id_catastro
           and b.rol = bc.rol_bien_comun
           and b.tipo = 'BC' 
      left join av30_param_predio.ubicacion u
            on u.id_param = s.id_param_ubicacion
           -- TODO: revisar lo de rol_actual, deberia estandarizarse a CNP!
           and u.rol = b.rol_actual
     where s.id = p_id_proceso
       and p.rol = p_rol
       and p.tiene_bien_comun = 1;
end;
//

delimiter ;
