delimiter ;
drop procedure if exists avaluo30.delete_proceso;
drop procedure if exists avaluo30.delete_proceso_id;
drop procedure if exists avaluo30.delete_proceso_todo;
drop procedure if exists avaluo30.delete_procesos_itune;

delimiter //

create 
-- definer = jnavarro
procedure avaluo30.delete_proceso(
    p_id_proceso int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by codigo;
    declare continue handler for not found set l_done = true;

    delete t
      from av30_proceso.proceso s
      join av30_simulacion.tasas t
            on t.id_proceso = s.id
     where s.id = p_id_proceso;

    open l_cur_comuna;
    comuna_loop: loop        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave comuna_loop;
        end if;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.cuota_semestral');
        commit;
        delete cs
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.cuota_semestral cs
                on cs.id_proceso = p_id_proceso
               and cs.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.cuota_semestral');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.cuota_sag');
        commit;
        delete cs
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.cuota_sag cs
                on cs.id_proceso = p_id_proceso
               and cs.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.cuota_sag');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.cuota_base');
        commit;
        delete cb
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.cuota_base cb
                on cb.id_proceso = p_id_proceso
               and cb.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.cuota_base');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.linea_avaluo');
        commit;
        delete l
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.linea_avaluo l
                on l.id_proceso = p_id_proceso
               and l.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.linea_avaluo');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.linea_construccion');
        commit;
        delete l
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.linea_construccion l
                on l.id_proceso = p_id_proceso
               and l.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.linea_construccion');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.linea_construccion_ml');
        commit;
        delete l
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.linea_construccion_ml l
                on l.id_proceso = p_id_proceso
               and l.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.linea_construccion_ml');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.linea_terreno');
        commit;
        delete l
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.linea_terreno l
                on l.id_proceso = p_id_proceso
               and l.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.linea_terreno');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.linea_factor');
        commit;
        delete l
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.linea_factor l
                on l.id_proceso = p_id_proceso
               and l.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.linea_factor');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.linea');
        commit;
        delete l
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.linea l
                on l.id_proceso = p_id_proceso
               and l.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.linea');
        commit;
    
        delete from av30_simulacion_ext.predio_terreno where id_proceso = p_id_proceso;
        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion_ext.predio_terreno');
        commit;
        delete t
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion_ext.predio_terreno t
                on t.id_proceso = p_id_proceso
               and t.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion_ext.predio_terreno');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_avaluo_exento');
        commit;
        delete a
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.predio_avaluo_exento a
                on a.id_proceso = p_id_proceso
               and a.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_avaluo_exento');
        commit;

        /*
        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_exencion_comuna');
        commit;
        delete e
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.predio_exencion_comuna e
                on e.id_proceso = p_id_proceso
               and e.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_exencion_comuna');
        commit;
        */

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_exencion_destino');
        commit;
        delete e
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.predio_exencion_destino e
                on e.id_proceso = p_id_proceso
               and e.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_exencion_destino');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_exencion_factor');
        commit;
        delete e
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.predio_exencion_factor e
                on e.id_proceso = p_id_proceso
               and e.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_exencion_factor');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_exencion_factores');
        commit;
        delete e
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.predio_exencion_factores e
                on e.id_proceso = p_id_proceso
               and e.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_exencion_factores');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_exencion_partes');
        commit;
        delete e
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.predio_exencion_partes e
                on e.id_proceso = p_id_proceso
               and e.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_exencion_partes');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_exencion_plena');
        commit;
        delete e
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.predio_exencion_plena e
                on e.id_proceso = p_id_proceso
               and e.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_exencion_plena');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.carta');
        commit;
        delete c
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.carta c
                on c.id_proceso = p_id_proceso
               and c.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.carta');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_avaluo');
        commit;
        delete a
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.predio_avaluo a
                on a.id_proceso = p_id_proceso
               and a.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_avaluo');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_avaluo_bc');
        commit;
        delete a
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.predio_avaluo_bc a
                on a.id_proceso = p_id_proceso
               and a.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_avaluo_bc');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_avaluo_partes');
        commit;
        delete a
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.predio_avaluo_partes a
                on a.id_proceso = p_id_proceso
               and a.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_avaluo_partes');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_avaluo_lineas');
        commit;
        delete a
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.predio_avaluo_lineas a
                on a.id_proceso = p_id_proceso
               and a.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_avaluo_lineas');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_factor');
        commit;
        delete f
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.predio_factor f
                on f.id_proceso = p_id_proceso
               and f.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio_factor');
        commit;

        call avaluo30.inicia_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio');
        commit;
        delete ps
          from av30_proceso.proceso s
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.cod_comuna = l_cod_comuna
          join av30_simulacion.predio ps
                on ps.id_proceso = p_id_proceso
               and ps.rol = p.rol 
         where s.id = p_id_proceso;
        call avaluo30.cierra_tarea(p_id_proceso, l_cod_comuna, 'delete_proceso: av30_simulacion.predio');
        commit;
    end loop;
    close l_cur_comuna;

    call avaluo30.inicia_tarea(p_id_proceso, '0', 'delete_proceso: av30_simulacion_ext.simulacion_resumen');
    commit;
    delete from av30_simulacion_ext.simulacion_resumen 
     where id_proceso = p_id_proceso;
    call avaluo30.cierra_tarea(p_id_proceso, '0', 'delete_proceso: av30_simulacion_ext.simulacion_resumen');
    commit;

    call avaluo30.inicia_tarea(p_id_proceso, '0', 'delete_proceso: av30_simulacion_ext.simulacion_sas');
    commit;
    delete av30_proceso.simulacion_sas
      from av30_proceso.simulacion_sas
      join av30_proceso.proceso s
            on s.eac = simulacion_sas.eac
           and s.simulacion = simulacion_sas.simulacion
     where s.id = p_id_proceso;
    call avaluo30.cierra_tarea(p_id_proceso, '0', 'delete_proceso: av30_simulacion_ext.simulacion_sas');
    commit;

    call avaluo30.inicia_tarea(p_id_proceso, '0', 'delete_proceso: av30_proceso.proceso');
    commit;
    -- delete from av30_proceso.proceso where id = p_id_proceso;
    update av30_proceso.proceso set eliminado = 1 where id = p_id_proceso;
    call avaluo30.cierra_tarea(p_id_proceso, '0', 'delete_proceso: av30_proceso.proceso');
    commit;
end;
//

create 
-- definer = jnavarro
procedure avaluo30.delete_proceso_todo(
    p_eac varchar(5),
    p_simulacion int
) modifies sql data
begin
    delete t
      from av30_proceso.proceso s
      join av30_simulacion.tasas t
            on t.id_proceso = s.id
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete cs
      from av30_proceso.proceso s
      join av30_simulacion.cuota_semestral cs
            on cs.id_proceso = s.id
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete cs
      from av30_proceso.proceso s
      join av30_simulacion.cuota_sag cs
            on cs.id_proceso = s.id
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete cb
      from av30_proceso.proceso s
      join av30_simulacion.cuota_base cb
            on cb.id_proceso = s.id
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete l
      from av30_proceso.proceso s
      join av30_simulacion.linea_avaluo l
            on l.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete l
      from av30_proceso.proceso s
      join av30_simulacion.linea_construccion l
            on l.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete l
      from av30_proceso.proceso s
      join av30_simulacion.linea_construccion_ml l
            on l.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete l
      from av30_proceso.proceso s
      join av30_simulacion.linea_terreno l
            on l.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete l
      from av30_proceso.proceso s
      join av30_simulacion.linea_factor l
            on l.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete l
      from av30_proceso.proceso s
      join av30_simulacion.linea l
            on l.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;
    
    delete p
      from av30_proceso.proceso s
      join av30_simulacion_ext.predio_terreno p
            on p.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete a
      from av30_proceso.proceso s
      join av30_simulacion.predio_avaluo_exento a
            on a.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete e
      from av30_proceso.proceso s
      join av30_simulacion.predio_exencion_destino e
            on e.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete e
      from av30_proceso.proceso s
      join av30_simulacion.predio_exencion_factor e
            on e.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete e
      from av30_proceso.proceso s
      join av30_simulacion.predio_exencion_factores e
            on e.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete e
      from av30_proceso.proceso s
      join av30_simulacion.predio_exencion_partes e
            on e.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete e
      from av30_proceso.proceso s
      join av30_simulacion.predio_exencion_plena e
            on e.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete c
      from av30_proceso.proceso s
      join av30_simulacion.carta c
            on c.id_proceso = s.id
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete a
      from av30_proceso.proceso s
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete a
      from av30_proceso.proceso s
      join av30_simulacion.predio_avaluo_bc a
            on a.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete a
      from av30_proceso.proceso s
      join av30_simulacion.predio_avaluo_partes a
            on a.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete a
      from av30_proceso.proceso s
      join av30_simulacion.predio_avaluo_lineas a
            on a.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete f
      from av30_proceso.proceso s
      join av30_simulacion.predio_factor f
            on f.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete ps
      from av30_proceso.proceso s
      join av30_simulacion.predio ps
            on ps.id_proceso = s.id_avaluo
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete sr 
      from av30_proceso.proceso s
      join av30_simulacion_ext.simulacion_resumen sr
            on sr.id_proceso = s.id
     where s.eac = p_eac
       and s.simulacion = p_simulacion;

    delete 
      from av30_proceso.simulacion_sas
     where eac = p_eac
       and simulacion = p_simulacion;

    /*
    update av30_proceso.proceso 
       set eliminado = 1
     where eac = p_eac
       and simulacion = p_simulacion;
    */

    delete 
      from av30_proceso.proceso 
     where eac = p_eac
       and simulacion = p_simulacion;
end;
//

create 
-- definer = jnavarro
procedure avaluo30.delete_proceso_id(
    p_id_proceso int
) modifies sql data
begin
    delete from av30_simulacion.cuota_semestral where id_proceso = p_id_proceso;
    delete from av30_simulacion.cuota_sag where id_proceso = p_id_proceso;
    delete from av30_simulacion.cuota_base where id_proceso = p_id_proceso;
    delete from av30_simulacion.linea_avaluo where id_proceso = p_id_proceso;
    delete from av30_simulacion.linea_construccion where id_proceso = p_id_proceso;
    delete from av30_simulacion.linea_terreno where id_proceso = p_id_proceso;
    delete from av30_simulacion.linea_factor where id_proceso = p_id_proceso;
    delete from av30_simulacion.linea where id_proceso = p_id_proceso;
    delete from av30_simulacion_ext.predio_terreno where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_avaluo_exento where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_exencion_destino where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_exencion_factor where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_exencion_factores where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_exencion_partes where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_exencion_plena where id_proceso = p_id_proceso;
    delete from av30_simulacion.carta where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_avaluo where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_avaluo_bc where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_avaluo_partes where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_avaluo_lineas where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio_factor where id_proceso = p_id_proceso;
    delete from av30_simulacion.predio where id_proceso = p_id_proceso;
    delete from av30_simulacion_ext.simulacion_resumen where id_proceso = p_id_proceso;

    delete sas
      from av30_proceso.proceso s
      join av30_proceso.simulacion_sas sas
            on sas.eac = s.eac
           and sas.simulacion = s.simulacion
     where s.id = p_id_proceso;

    delete 
      from av30_proceso.proceso 
     where id = p_id_proceso;
end;
//

create 
-- definer = jnavarro
procedure avaluo30.delete_procesos_itune(
) modifies sql data
begin
    declare l_id_proceso int;
    declare l_done int default false;
    declare l_cursor cursor for
     select id 
       from av30_proceso.proceso 
      where descripcion like 'iteracion id_iter%' 
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cursor;
    delete_loop: loop
        fetch l_cursor into l_id_proceso;
        if l_done then
            leave delete_loop;
        end if;

        call avaluo30.inicia_tarea(l_id_proceso, l_id_proceso, 'delete_proceso_id');
        call avaluo30.delete_proceso_id(l_id_proceso);
        call avaluo30.cierra_tarea(l_id_proceso, l_id_proceso, 'delete_proceso_id');
        commit;
    end loop;
    close l_cursor;
end;
//

delimiter ;
