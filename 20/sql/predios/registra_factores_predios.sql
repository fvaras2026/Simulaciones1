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
    p_id_simulacion int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      where cod_comuna in ('01201',   -- Iquique
                           '01211',   -- Alto Hospicio
                           '03201',   -- Copiapo
                           '05301',   -- Valparaiso
                           '14505')   -- Padre Hurtado
      order by cod_comuna;
    declare continue handler for not found set l_done = true;
    
    open l_cur_comuna;
    read_loop: 
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        -- asocia a predio valores de linea de terreno: cod_ah, factor_altura, cod_excepcion, factor_excepcion
        call registra_factores_predios_comuna(p_id_simulacion, l_cod_comuna);

        commit;

    end loop;
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure registra_factores_predios_comuna(
    p_id_simulacion int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_finalizada(p_id_simulacion, p_cod_comuna, 'registra_factores_predios_comuna') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_simulacion, p_cod_comuna, 'registra_factores_predios_comuna');

    -- asocia a predio valores de linea de terreno: cod_ah, factor_altura, cod_excepcion, factor_excepcion
    update predio p
      left join (
           select lt.rol,
                  max(lt.factor_altura) factor_altura,
                  max(lt.cod_excepcion) cod_excepcion,
                  max(lt.factor_excepcion) factor_excepcion
             from linea lt
            where lt.id_simulacion = p_id_simulacion
              and lt.cod_comuna = p_cod_comuna
              and lt.tipo_terreno = 1
            group by lt.rol) t
            on t.rol = p.rol  
       set p.factor_altura = t.factor_altura,
           p.cod_excepcion = t.cod_excepcion,
           p.factor_excepcion = t.factor_excepcion
     where p.id_simulacion = p_id_simulacion
       and p.cod_comuna = p_cod_comuna;

    insert into log(id_simulacion, texto) 
    values(p_id_simulacion, concat('registra_factores_predios, comuna ', p_cod_comuna, ' registrada'));

    call finaliza_tarea(p_id_simulacion, p_cod_comuna, 'registra_factores_predios_comuna');
end;
//

delimiter ;
