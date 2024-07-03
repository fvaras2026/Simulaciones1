use avaluo30;

delimiter ;
drop procedure if exists avaluo30.cat_registra_superficie_construccion;
drop procedure if exists avaluo30.cat_registra_superficie_construccion_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_registra_superficie_construccion_pais(
    p_id_catastro int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by codigo;
    declare continue handler for not found set l_done = true;

    if tarea_cerrada(p_id_catastro, '0', 'cat_registra_superficie_construccion_pais') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_catastro, '0', 'cat_registra_superficie_construccion_pais');

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call cat_registra_superficie_construccion(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_catastro, '0', 'cat_registra_superficie_construccion_pais');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_registra_superficie_construccion(
    p_id_catastro int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_registra_superficie_construccion') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_registra_superficie_construccion');

    -- padre.superficie_partes = sum(parte.superficie)
    update av30_catastro.predio pr
      join (select p.rol,
                   sum(l.superficie) superficie
			  from av30_catastro.predio p
			  join av30_catastro.linea l
			        on l.id_catastro = p.id_catastro
			       and l.rol = p.rol
                   and l.tipo_construccion = 1
             where p.id_catastro = p_id_catastro
               and p.cod_comuna = p_cod_comuna
             group by p.rol) t
            on t.rol = pr.rol
	   set pr.superficie_construccion = t.superficie
     where pr.id_catastro = p_id_catastro
       and pr.cod_comuna = p_cod_comuna;
    
    call cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_registra_superficie_construccion');
end;
//

delimiter ;
