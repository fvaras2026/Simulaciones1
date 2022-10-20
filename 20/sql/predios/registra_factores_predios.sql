-- Copia informacion de linea a predio, para visualizacion en SAS:
--    predio.factor_altura = linea.factor_altura
--    predio.cod_excepcion = linea.cod_excepcion
--    factor_excepcion = linea. factor_excepcion

use avaluo20;

delimiter ;
drop procedure if exists registra_factores_predios;
drop procedure if exists registra_factores_predios_comuna;

delimiter //
create 
-- definer = jnavarro 
procedure registra_factores_predios(
    p_id_proceso int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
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

        -- asocia a predio valores de linea de terreno: cod_ah, factor_altura, cod_excepcion, factor_excepcion
        call registra_factores_predios_comuna(p_id_proceso, l_cod_comuna);

        commit;
    end loop;
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure registra_factores_predios_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'registra_factores_predios_comuna') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'registra_factores_predios_comuna');

    -- asocia a predio valores de linea de terreno: cod_ah, factor_altura, cod_excepcion, factor_excepcion
    update predio p
      left join (
           select lt.rol,
                  count(*) cnt,
                  max(coalesce(lt.factor_altura_ext, lt.factor_altura_calc)) factor_altura,
                  max(lt.cod_excepcion) cod_excepcion,
                  max(coalesce(lt.factor_excepcion_ext, lt.factor_excepcion_catastro_rev)) factor_excepcion,
                  max(coalesce(lt.factor_frente_fondo_ext, lt.factor_frente_fondo_calc)) factor_frente_fondo,
                  max(coalesce(lt.factor_superficie_ext, lt.factor_superficie_calc)) factor_superficie,
                  max(coalesce(lt.factor_comuna_ah_ext, lt.factor_comuna_ah_calc)) factor_comuna_ah,
                  max(coalesce(lt.factor_guia_terreno_ext, lt.factor_guia_terreno_calc)) factor_guia_terreno,
                  max(coalesce(lt.factor_corrector_terreno_ext, lt.factor_corrector_terreno_calc)) factor_corrector_terreno,
                  min(lt.factor_terreno_utilizado) factor_terreno_utilizado,
                  max(lt.valor_unitario) valor_unitario_terreno
             from linea lt
            where lt.id_proceso = p_id_proceso
              and lt.cod_comuna = p_cod_comuna
              and lt.tipo_terreno = 1
            group by lt.rol) t
            on t.rol = p.rol  
       set p.num_lineas_terreno = t.cnt,
           p.factor_altura = t.factor_altura,
           p.cod_excepcion = t.cod_excepcion,
           p.factor_excepcion = t.factor_excepcion,
           p.factor_frente_fondo = t.factor_frente_fondo,
           p.factor_superficie = t.factor_superficie,
           p.factor_comuna_ah = t.factor_comuna_ah,
           p.factor_guia_terreno = t.factor_guia_terreno,
           p.factor_corrector_terreno = t.factor_corrector_terreno,
           p.factor_terreno_utilizado = t.factor_terreno_utilizado,
           p.valor_unitario_terreno = t.valor_unitario_terreno
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna;

    -- registra numero de lineas de construccion
    update predio p
      left join (
           select lc.rol,
                  count(*) cnt
             from linea lc
            where lc.id_proceso = p_id_proceso
              and lc.cod_comuna = p_cod_comuna
              and lc.tipo_construccion = 1
            group by lc.rol) c
            on c.rol = p.rol  
       set p.num_lineas_construccion = c.cnt
     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'registra_factores_predios_comuna');
end;
//

delimiter ;
