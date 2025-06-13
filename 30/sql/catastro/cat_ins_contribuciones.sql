delimiter ;
drop procedure if exists avaluo30.cat_ins_contribuciones;
drop procedure if exists avaluo30.cat_ins_contribuciones_base;
drop procedure if exists avaluo30.cat_ins_contribuciones_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_ins_contribuciones_pais(
    p_id_catastro int,
    p_moneda_original decimal(5,0),
    p_moneda decimal(5,0)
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

    if avaluo30.tarea_cerrada(p_id_catastro, '0', 'cat_ins_contribuciones_pais') then
        leave proc_label;
    end if;

    call avaluo30.inicia_reinicia_tarea(p_id_catastro, '0', 'cat_ins_contribuciones_pais');

    call avaluo30.cat_ins_contribuciones_base(p_id_catastro, p_moneda_original, p_moneda);

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.cat_ins_contribuciones(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_ins_contribuciones_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_ins_contribuciones_base(
    p_id_catastro int,
    p_moneda_original decimal(5,0),
    p_moneda decimal(5,0)
)
modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, '0', 'cat_ins_contribuciones_base') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_ins_contribuciones_base');

    -- el calculo que se esta realizando pasa a ser el activo,
    -- los anteriores, si hubiera, quedan inactivos
    update av30_catastro.catastro_cuota
       set activo = 0
     where id_catastro = p_id_catastro;

    insert into av30_catastro.catastro_cuota (
           id_catastro,
           fecha_creacion,
           moneda_original,
           moneda,
           activo)
    values(p_id_catastro,
           sysdate(),
           p_moneda_original,
           p_moneda,
           1);

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_ins_contribuciones_base');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_ins_contribuciones(
    p_id_catastro int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_ins_contribuciones') then
        leave proc_label;
    end if;

    call avaluo30.inicia_reinicia_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_contribuciones');

    insert into av30_catastro.cuota (
           id_catastro_cuota,
           rol,
           num_cuota,
           neta,
           sobretasa,
           adicional,
           total)
    select c.id,
           coalesce(rcc.rol_cnp, g.rol),
           1,
           round(coalesce(ipc.factor_actualizacion, 1) * g.neta_sem),
           round(coalesce(ipc.factor_actualizacion, 1) * g.sobretasa_sem),
           round(coalesce(ipc.factor_actualizacion, 1) * g.adicional_sem),
           round(coalesce(ipc.factor_actualizacion, 1) * (coalesce(g.neta_sem, 0) + coalesce(g.sobretasa_sem, 0) + coalesce(g.adicional_sem, 0)))
      from av30_catastro.catastro_cuota c
      join av30_stage.giro g
            on g.comuna = p_cod_comuna
      left join av30_general.rol_cambio_comuna rcc 
            on rcc.rol_actual = g.rol
      left join av30_general.cambio_moneda ipc
            on ipc.moneda1 = c.moneda_original
           and ipc.moneda2 = c.moneda
     where c.id_catastro = p_id_catastro
       and c.activo = 1;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_ins_contribuciones');
end;
//

delimiter ;
