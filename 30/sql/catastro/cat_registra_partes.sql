delimiter ;
drop procedure if exists avaluo30.cat_registra_partes;
drop procedure if exists avaluo30.cat_registra_partes_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_registra_partes_pais(
    p_id_catastro int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from av30_general.comuna_proceso
      order by 1;
    declare continue handler for not found set l_done = true;

    if avaluo30.tarea_cerrada(p_id_catastro, '0', 'cat_registra_partes_pais') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_registra_partes_pais');

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.cat_registra_partes(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_registra_partes_pais');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_registra_partes(
    p_id_catastro int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_registra_partes') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_registra_partes');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_registra_partes, update superficie_partes (tipo = ''RP'')');

    -- padre.superficie_partes = sum(parte.superficie)
    update av30_catastro.predio p
      join (select pa.rol_padre rol,
                   count(pa.rol) cnt,
                   sum(pa.superficie) superficie
			  from av30_catastro.predio pa
             where pa.id_catastro = p_id_catastro
               and pa.cod_comuna = p_cod_comuna
             group by pa.rol_padre) t
            on t.rol = p.rol
	   set -- p.num_partes = t.cnt,
	       p.superficie_partes = t.superficie
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna
       and p.tipo = 'RP';
    
    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_registra_partes, update superficie_partes (tipo = ''RP'')');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_registra_partes, update superficie_partes (tipo = ''PA'')');

    -- parte.superficie_partes = padre.superficie_partes
    update av30_catastro.predio pa
      join av30_catastro.predio p
            on p.id_catastro = p_id_catastro
           and p.cod_comuna = p_cod_comuna
           and p.rol = pa.rol_padre
       set pa.superficie_partes = p.superficie_partes
     where pa.id_catastro = p_id_catastro
       and pa.tipo = 'PA';
    
    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_registra_partes, update superficie_partes (tipo = ''PA'')');
    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_registra_partes');
end;
//

delimiter ;
