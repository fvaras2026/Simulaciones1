delimiter ;
drop procedure if exists avaluo30.cat_calcula_piso_maximo;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_piso_maximo(
    p_id_catastro int
)
modifies sql data
proc_label:
begin
    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, insert into piso_maximo');

    insert into av30_catastro_ext.piso_maximo(
           id_catastro,
           rol,
           tipo,
           tiene_bien_comun,
           num_lineas_terreno,
           piso_maximo_propio
    )
    select p.id_catastro,
           p.rol,
           p.tipo,
           p.tiene_bien_comun,
           coalesce(sum(case when l.tipo_terreno then 1 else 0 end), 0),
           coalesce(max(case when l.tipo_construccion = 1 
                              and coalesce(l.cod_condicion, '_') not in ('SB', 'PZ')
                             then case when l.numero_piso <= 62 then l.numero_piso else 1 end
                             else 0 end
                       ), 0)
      from av30_catastro.predio p
      left join av30_catastro.linea l
            on l.id_catastro = p.id_catastro
           and l.rol = p.rol
     where p.id_catastro = p_id_catastro
     group by 1, 2, 3, 4;

    update av30_catastro_ext.piso_maximo u
      join (select p.rol, 
                   max(pm.piso_maximo_propio) piso_maximo
              from av30_catastro.predio p 
              join av30_catastro.bien_comun bc 
                    on bc.id_catastro = p.id_catastro 
                   and bc.rol_predio = p.rol 
              join av30_catastro.predio b 
                    on b.id_catastro = p.id_catastro
                   and b.rol = bc.rol_bien_comun 
                   and b.tipo = 'BC'
              join av30_catastro_ext.piso_maximo pm
                    on pm.id_catastro = p.id_catastro 
                   and pm.rol = b.rol 
             where p.id_catastro = p_id_catastro
               and p.tiene_bien_comun = 1
             group by 1
            ) m on m.rol = u.rol
       set u.piso_maximo_bc = m.piso_maximo
     where u.id_catastro = p_id_catastro
       and u.tiene_bien_comun = 1
       and u.piso_maximo_bc is null; 

    update av30_catastro_ext.piso_maximo p
      join (select p.rol, 
                   max(pm.piso_maximo_propio) piso_maximo
              from av30_catastro.predio p 
              join av30_catastro.predio h 
                    on h.id_catastro = p.id_catastro
                   and h.rol_padre = p.rol
                   and h.tipo = 'PA'
              join av30_catastro_ext.piso_maximo pm
                    on pm.id_catastro = p.id_catastro 
                   and pm.rol = h.rol 
             where p.id_catastro = p_id_catastro
               and p.tipo = 'RP'
             group by 1
            ) m on m.rol = p.rol
       set p.piso_maximo_propio = m.piso_maximo
     where p.id_catastro = p_id_catastro
       and p.tipo = 'RP';

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, insert into piso_maximo');

    /* version inicial
    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, insert into piso_maximo');

    insert into av30_catastro_ext.piso_maximo(
           id_catastro,
           rol,
           piso_maximo_propio
    )
    select p.id_catastro,
           p.rol,
           max(l.numero_piso) num_pisos
      from av30_catastro.predio p
      join av30_catastro.linea l
            on l.id_catastro = p.id_catastro
           and l.rol = p.rol
           and l.tipo_construccion = 1
           and coalesce(l.cod_condicion, '_') not in ('SB', 'SC')
           and l.numero_piso <= 75
     where p.id_catastro = p_id_catastro
     group by 1, 2;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, insert into piso_maximo');
    commit;

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, insert into piso_maximo sin linea constr');

    -- se completa piso_maximo con predios que no tienen linea de construccion
    insert into av30_catastro_ext.piso_maximo(
           id_catastro,
           rol
    )
    select p.id_catastro,
           p.rol
      from av30_catastro.catastro c
      join av30_catastro.predio p 
            on p.id_catastro = c.id 
      left join av30_catastro_ext.piso_maximo p0 
            on p0.id_catastro = c.id 
           and p0.rol = p.rol
     where c.id = p_id_catastro
       and p0.rol is null;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, insert into piso_maximo sin linea constr');
    commit;

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, insert into av30_catastro_ext.bien_comun tipo B');

    insert into av30_catastro_ext.bien_comun(
           id_catastro,
           rol,
           tipo
    ) 
    select b.id_catastro,
           b.rol,
           'B'
      from av30_catastro.predio b
     where b.id_catastro = p_id_catastro
       and b.tipo = 'BC'
       and exists (
    select 1
      from av30_catastro.bien_comun bc
      join av30_catastro.predio p
            on p.id_catastro = bc.id_catastro
           and p.rol = bc.rol_predio
           and p.tiene_bien_comun = 1
      join av30_catastro.linea l
            on l.id_catastro = bc.id_catastro
           and l.rol = p.rol
           and l.tipo_terreno = 1
     where bc.id_catastro = b.id_catastro
       and bc.rol_bien_comun = b.rol);

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, insert into av30_catastro_ext.bien_comun tipo B');
    commit;

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, insert into av30_catastro_ext.bien_comun tipo A');

    insert into av30_catastro_ext.bien_comun(
           id_catastro,
           rol,
           tipo
    ) 
    select b.id_catastro,
           b.rol,
           'A'
      from av30_catastro.predio b
      left join av30_catastro_ext.bien_comun b0
            on b0.id_catastro = b.id_catastro
           and b0.rol = b.rol
     where b.id_catastro = p_id_catastro
       and b.tipo = 'BC'
       and b0.rol is null;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, insert into av30_catastro_ext.bien_comun tipo A');
    commit;

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, update av30_catastro_ext.bien_comun B->C');

    update av30_catastro_ext.bien_comun
       set clase = 'C'
     where id_catastro = p_id_catastro
       and tipo = 'B';

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, update av30_catastro_ext.bien_comun B->C');
    commit;

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, update av30_catastro_ext.bien_comun A->E');

    update av30_catastro_ext.bien_comun b
       set b.clase = 'E'
     where b.id_catastro = p_id_catastro
       and b.tipo = 'A'
       and exists (
    select 1
      from av30_catastro.linea l
     where l.id_catastro = b.id_catastro
       and l.rol = b.rol
       and l.tipo_construccion = 1
       and coalesce(l.cod_condicion, '_') not in ('SB', 'SC')
       and l.numero_piso between 3 and 75
    );

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, update av30_catastro_ext.bien_comun A->E');
    commit;

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, update av30_catastro_ext.bien_comun A->C');

    update av30_catastro_ext.bien_comun b
       set b.clase = 'C'
     where b.id_catastro = p_id_catastro
       and b.tipo = 'A'
       and b.clase is null;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, update av30_catastro_ext.bien_comun A->C');
    commit;

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, update av30_catastro_ext.piso_maximo para deptos');

    -- set piso maximo para departamentos
    update av30_catastro_ext.piso_maximo u
      join (select p.rol, 
                   max(pm.piso_maximo) piso_maximo
              from av30_catastro.predio p 
              join av30_catastro.bien_comun bc 
                on bc.id_catastro = p.id_catastro 
               and bc.rol_predio = p.rol 
              join av30_catastro.predio b 
                    on b.id_catastro = p.id_catastro
                   and b.rol = bc.rol_bien_comun 
                   and b.tipo = 'BC'
              join av30_catastro_ext.bien_comun ebc
                    on ebc.id_catastro = p.id_catastro 
                   and ebc.rol = b.rol
                   and ebc.clase = 'E' -- edificio
              join av30_catastro_ext.piso_maximo pm
                    on pm.id_catastro = p.id_catastro 
                   and pm.rol = b.rol 
             where p.id_catastro = p_id_catastro
               and p.tiene_bien_comun = 1
             group by 1
            ) m on m.rol = u.rol
       set u.piso_maximo_bc = m.piso_maximo
     where u.id_catastro = p_id_catastro
       and u.piso_maximo_bc is null; 

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_calcula_piso_maximo, update av30_catastro_ext.piso_maximo para deptos');
    commit;
    */
end;
//

delimiter ;
