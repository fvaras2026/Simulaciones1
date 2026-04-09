delimiter ;

-- TODO: eliminar estos 4 drop
drop procedure if exists avaluo30.calcula_factor_pisos;
drop procedure if exists avaluo30.calcula_factor_pisos_pais;
drop procedure if exists avaluo30.calcula_factor_pisos_todo;
drop function if exists avaluo30.factor_pisos;

drop procedure if exists avaluo30.calcula_factor_construccion_altura;
drop procedure if exists avaluo30.calcula_factor_construccion_altura_comuna;
drop procedure if exists avaluo30.calcula_factor_construccion_altura_pais;
drop procedure if exists avaluo30.calcula_factor_construccion_altura_todo;
drop function if exists avaluo30.factor_construccion_altura;

delimiter //

create 
-- definer = jnavarro 
procedure calcula_factor_construccion_altura_pais(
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

        call calcula_factor_construccion_altura_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_factor_construccion_altura_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_factor_construccion_altura') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_construccion_altura');

    drop temporary table if exists tmp_predio_comuna;

    create temporary table tmp_predio_comuna (
        rol varchar(15) not null,
        _piso_maximo_calculado decimal(3,0),
        primary key (rol)
    )
    select pre.rol,
           pre._piso_maximo_calculado
      from av30_proceso.proceso s
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.cod_comuna = p_cod_comuna
     where s.id = p_id_proceso;

    if avaluo30.get_version_coeficiente_usada(p_id_proceso, 'COALT') = '1' then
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
               'COALT',
               round(fpi.factor, 2)
          from av30_proceso.proceso s
          straight_join tmp_predio_comuna pre
          join av30_simulacion.linea lin
                on lin.id_proceso = s.id
               and lin.rol = pre.rol
               and lin.tipo_construccion = 1
          join av30_catastro.linea lic
                on lic.id_catastro = s.id_catastro
               and lic.rol = lin.rol
               and lic.tipo = lin.tipo
               and lic.num_linea = lin.num_linea
          join av30_param_construccion.factor_construccion_altura fpi
                on fpi.id_param = s.id_param_factor_construccion_altura
               and (fpi.cod_clase is null or fpi.cod_clase = lic.cod_clase)
               and (fpi.calidad is null or fpi.calidad = lic.calidad)
               -- TODO: parametrizar uso de piso maximo de catastro o corregido
               -- and fpi.piso_desde <= coalesce(pre.piso_maximo, 0) 
               -- and (fpi.piso_hasta is null or coalesce(pre.piso_maximo, 0) <= fpi.piso_hasta)
               and fpi.piso_desde <= coalesce(pre._piso_maximo_calculado, 0) 
               and (fpi.piso_hasta is null or coalesce(pre._piso_maximo_calculado, 0) <= fpi.piso_hasta)
          left join av30_param_construccion.sin_coef_altura sca
                on sca.id_param = s.id_param_sin_coef_altura
               and sca.rol = pre.rol
         where s.id = p_id_proceso
           and sca.rol is null;
    end if;

    drop temporary table if exists tmp_predio_comuna;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_factor_construccion_altura');
end;
//

create 
-- definer = jnavarro 
procedure calcula_factor_construccion_altura_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    if avaluo30.get_version_coeficiente_usada(p_id_proceso, 'COALT') = '1' then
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
               'COALT',
               round(fpi.factor, 2)
          from av30_proceso.proceso s
          join av30_simulacion.linea lin
                on lin.id_proceso = s.id
               and lin.tipo_construccion = 1
          join av30_catastro.linea lic
                on lic.id_catastro = s.id_catastro
               and lic.rol = lin.rol
               and lic.tipo = lin.tipo
               and lic.num_linea = lin.num_linea
          join av30_catastro.predio pre
                on pre.id_catastro = s.id_catastro
               and pre.rol = lin.rol
          -- modificacion temporal, para sim 25
          -- left join av30_muestras.muestra m 
          --       on m.rol = lin.rol
          -- TODO: usar columna av30_proceso.param_proceso.calcula_piso_maximo,
          --       para determinar si se usa av30_catastro.predio.piso_maximo o ..._piso_maximo_calculado
          join av30_param_construccion.factor_construccion_altura fpi
                on fpi.id_param = s.id_param_factor_construccion_altura
               and (fpi.cod_clase is null or fpi.cod_clase = lic.cod_clase)
               -- version estandar
               and (fpi.calidad is null or fpi.calidad = lic.calidad)
               -- modificacion temporal, para sim 24
               -- and fpi.calidad = case when pre.tiene_bien_comun = 1 and pre.cod_destino in ('L', 'Z') then 1 else lic.calidad end
               -- modificacion temporal, para sim 25
               -- and fpi.calidad = case when pre.tiene_bien_comun = 1 and pre.cod_destino in ('L', 'Z') then coalesce(m.calidad_bc, lic.calidad) else lic.calidad end
               -- hasta aqui la modificacion
               -- and fpi.piso_desde <= coalesce(pre.piso_maximo, 0) 
               -- and (fpi.piso_hasta is null or coalesce(pre.piso_maximo, 0) <= fpi.piso_hasta)
               and fpi.piso_desde <= coalesce(pre._piso_maximo_calculado, 0) 
               and (fpi.piso_hasta is null or coalesce(pre._piso_maximo_calculado, 0) <= fpi.piso_hasta)
          left join av30_param_construccion.sin_coef_altura sca
                on sca.id_param = s.id_param_sin_coef_altura
               and sca.rol = pre.rol
         where s.id = p_id_proceso
           and sca.rol is null;
    end if;
end;
//

create 
-- definer = jnavarro 
function factor_construccion_altura(
    p_id_proceso int,
    p_rol varchar(15),
    p_linea int
) returns decimal(5,2) deterministic
begin
    declare l_factor decimal(5,2);

    select fpi.factor
      into l_factor
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.rol = p_rol 
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = p_rol
           and l.tipo_construccion = 1
           and l.num_linea = p_linea
      join av30_param_construccion.factor_construccion_altura fpi -- factor de altura configurado a nivel de area homogenea
            on fpi.id_param = s.id_param_factor_construccion_altura
           and (fpi.cod_clase is null or fpi.cod_clase = l.cod_clase)
           and (fpi.calidad is null or fpi.calidad = l.calidad)
           and fpi.piso_desde <= coalesce(p._piso_maximo_calculado, 0)
           and (fpi.piso_hasta is null or coalesce(p._piso_maximo_calculado, 0) <= fpi.piso_hasta)
      left join av30_param_construccion.sin_coef_altura sca
            on sca.id_param = s.id_param_sin_coef_altura
           and sca.rol = p.rol
     where s.id = p_id_proceso
       and sca.rol is null;

    return l_factor;
end;
//

delimiter ;
