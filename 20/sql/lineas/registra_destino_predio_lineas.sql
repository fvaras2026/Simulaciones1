use avaluo20;

delimiter ;
drop procedure if exists registra_destino_predio_lineas;
drop procedure if exists registra_destino_predio_lineas_comuna;

delimiter //
create 
-- definer = jnavarro 
procedure registra_destino_predio_lineas(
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

        call registra_destino_predio_lineas_comuna(p_id_simulacion, l_cod_comuna);
        insert into log(texto) values(concat('registra_ah_predios_comuna finalizado, comuna ', l_cod_comuna));
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure registra_destino_predio_lineas_comuna(
    p_id_simulacion int,
    p_cod_comuna_actual int
) modifies sql data
begin
    update linea l
      join predio p
            on p.id_simulacion = p_id_simulacion
           and p.rol = l.rol 
       set l.cod_destino_predio = p.cod_destino 
     where l.id_simulacion = p_id_simulacion
       and l.cod_comuna = p_cod_comuna_actual;

    insert into log(texto) values(concat('registra_destino_predio_lineas_comuna, comuna ', p_cod_comuna_actual, ' registrada'));
end;
//

delimiter ;
