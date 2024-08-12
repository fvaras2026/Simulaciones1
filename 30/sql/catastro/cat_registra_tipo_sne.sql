delimiter ;
drop procedure if exists avaluo30.cat_registra_tipo_sne;
drop procedure if exists avaluo30.cat_registra_tipo_sne_pais;

delimiter //

create 
-- definer = jnavarro 
procedure avaluo30.cat_registra_tipo_sne_pais(
    p_id_catastro int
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

        if not avaluo30.comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call avaluo30.cat_registra_tipo_sne(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_registra_tipo_sne(
    p_id_catastro int,
    p_cod_comuna_actual varchar(5)
)
modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne, update predios individuales');

    -- (a) predios no padres, hijos, ni bienes comunes (es decir, individuales)
    --     sin lineas de construccion salvo pavimento
    update av30_catastro.predio p
       set p.tipo_sne = 'SNE'
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna_actual
       and p.tipo not in ('RP', 'PA', 'BC') -- != rol padre, parte, bien comun
       and p.cod_ubicacion in ('E', 'U')
       and p.cod_destino != 'H'
       and coalesce(p.anulacion_sobretasa, '_') not in ('C', 'N')
       and exists (
           select 1 
             from av30_catastro.linea lt
            where lt.id_catastro = p.id_catastro
              and lt.rol = p.rol
              and lt.tipo_terreno = 1)
       and not exists (
           select 1 
             from av30_catastro.linea lc
            where lc.id_catastro = p.id_catastro
              and lc.rol = p.rol
              and lc.tipo_construccion = 1
              and coalesce(lc.cod_clase, '_') != 'P');

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne, update predios individuales');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne, update predios padre sin construccion');

    -- (b.1) predios padre sin lineas de construccion salvo pavimento
    update av30_catastro.predio p
      left join av30_catastro.predio h
            on h.id_catastro = p.id_catastro
           and h.tipo = 'PA'
           and h.rol_padre = p.rol
           and exists (select 1
                         from av30_catastro.linea lc
                        where lc.id_catastro = p.id_catastro
                          and lc.rol = h.rol
                          and lc.tipo_construccion = 1
                          and coalesce(lc.cod_clase, '_') != 'P')
       set p.tipo_sne = 'SNE'
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna_actual
       and p.tipo = 'RP' -- rol padre
       and p.cod_ubicacion in ('E', 'U')
       and p.cod_destino != 'H'
       and coalesce(p.anulacion_sobretasa, '_') not in ('C', 'N')
       and h.id_catastro is null;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne, update predios padre sin construccion');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne, descarta predios padre con hijos sin terreno');

    -- (b.2) se descartan predios padre con algun hijo sin terreno
    update av30_catastro.predio p
      join av30_catastro.predio h
            on h.id_catastro = p.id_catastro
           and h.tipo = 'PA'
           and h.rol_padre = p.rol
           and not exists (select 1
                             from av30_catastro.linea lt
                            where lt.id_catastro = p.id_catastro
                              and lt.rol = h.rol
                              and lt.tipo_terreno = 1)
       set p.tipo_sne = null
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna_actual
       and p.tipo = 'RP' -- rol padre
       and p.cod_ubicacion in ('E', 'U')
       and p.cod_destino != 'H'
       and coalesce(p.anulacion_sobretasa, '_') not in ('C', 'N')
       and p.tipo_sne = 'SNE';

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne, descarta predios padre con hijos sin terreno');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne, update predios no hijos con marcas');

    -- (c) predios "no hijos" con marcas
    update av30_catastro.predio p
      join av30_catastro.catastro c
            on c.id = p.id_catastro
      join av30_proceso.eac eac
            on eac.eac = c.eac
       set p.tipo_sne = case when p.tipo_abandono = 'A' then 'PA' else 'PL' end
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna_actual
       and p.tipo in ('RI', 'RP')
       and p.cod_ubicacion in ('E', 'U')
       and p.cod_destino != 'H'
       and coalesce(p.anulacion_sobretasa, '_') not in ('C', 'N')
       and p.tipo_abandono in ('A', 'P')
       and (coalesce(p.fin_periodo, 0) = 0 or p.fin_periodo > eac.ano * 10);

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne, update predios no hijos con marcas');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne, update bienes comunes');

    -- (d) marca de bienes comunes asociados a predios SNE
    update av30_catastro.predio p
      join av30_catastro.bien_comun bc
            on bc.id_catastro = p.id_catastro
           and bc.rol_predio = p.rol
      join av30_catastro.predio pbc
            on pbc.id_catastro = p.id_catastro
           and pbc.tipo = 'BC' 
           and pbc.rol = bc.rol_bien_comun
       set pbc.tipo_sne = p.tipo_sne
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna_actual
       and p.tiene_bien_comun = 1
       and p.tipo_sne is not null;
    
    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne, update bienes comunes');

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne, update hijos de predios SNE');

    -- (e) marca de hijos asociados a padres SNE
    update av30_catastro.predio p
      join av30_catastro.predio pa
            on pa.id_catastro = p_id_catastro
           and pa.tipo = 'PA' 
           and pa.rol_padre = p.rol
       set pa.tipo_sne = p.tipo_sne
     where p.id_catastro = p_id_catastro
       and p.cod_comuna = p_cod_comuna_actual
       and p.tipo = 'RP'
       and p.tipo_sne is not null;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne, update hijos de predios SNE');

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna_actual, 'cat_registra_tipo_sne');
end;
//

delimiter ;
