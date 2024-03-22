use avaluo30;

delimiter ;
drop procedure if exists cat_ins_predios_ext;
drop procedure if exists cat_ins_predios_ext_pais;

delimiter //
create 
-- definer = jnavarro 
procedure cat_ins_predios_ext_pais(
    p_id_proceso int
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

    if tarea_cerrada(p_id_proceso, '0', 'cat_ins_predios_ext_pais') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, '0', 'cat_ins_predios_ext_pais');

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        if not comuna_por_procesar(l_cod_comuna) then
            iterate read_loop;
        end if;

        call cat_ins_predios_ext(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call cierra_tarea(p_id_proceso, '0', 'cat_ins_predios_ext_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure cat_ins_predios_ext(
    p_id_proceso int,
    p_cod_comuna_cnp varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_ext') then
        leave proc_label;
    end if;

    call inicia_reinicia_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_ext');

    insert into av30_catastro_ext.predio(
           id_proceso,
           rol,
           num_lineas_terreno,
           num_lineas_construccion,
           sector,
           cod_clase,
           cod_excepcion,
           factor_ah,
           factor_altura,
           factor_comuna,
           factor_corrector_terreno,
           factor_excepcion,
           factor_frente_fondo,
           factor_guia_terreno,
           factor_rebaja_camino,
           factor_superficie
           )

    select p.id_proceso,
           p.rol,
           t.cnt,
           c.cnt,
           t.sector,
           t.cod_clase,
           t.cod_excepcion,
           t.factor_ah,
           t.factor_altura,
           c.factor_comuna,
           t.factor_corrector_terreno,
           t.factor_excepcion,
           t.factor_frente_fondo,
           t.factor_guia_terreno,
           t.factor_rebaja_camino,
           t.factor_superficie

      from av30_catastro.predio p

      left join (
           select pt.rol,
                  count(*) cnt,
                  max(lt.cod_excepcion) cod_excepcion,
                  max(lt.factor_ah) factor_ah,
                  max(lt.factor_altura) factor_altura,
                  max(lt.factor_corrector_terreno) factor_corrector_terreno,
                  max(lt.factor_excepcion) factor_excepcion,
                  max(lt.factor_frente_fondo) factor_frente_fondo,
                  max(lt.factor_guia_terreno) factor_guia_terreno,
                  max(lt.factor_rebaja_camino) factor_rebaja_camino,
                  max(lt.factor_superficie) factor_superficie,
                  min(lt.sector) sector,
                  min(lt.cod_clase) cod_clase
             from av30_catastro.predio pt
             join av30_catastro.linea lt
                   on lt.id_proceso = pt.id_proceso
                  and lt.rol = pt.rol
                  and lt.tipo_terreno = 1
            where pt.id_proceso = p_id_proceso
              and pt.cod_comuna = p_cod_comuna_cnp
            group by pt.rol) t
            on t.rol = p.rol  

      left join (
           select pc.rol,
                  count(*) cnt,
                  max(lc.factor_comuna) factor_comuna
             from av30_catastro.predio pc
             join av30_catastro.linea lc
                   on lc.id_proceso = pc.id_proceso
                  and lc.rol = pc.rol
                  and lc.tipo_construccion = 1
            where pc.id_proceso = p_id_proceso
              and pc.cod_comuna = p_cod_comuna_cnp
            group by pc.rol) c
            on c.rol = p.rol 

     where p.id_proceso = p_id_proceso
       and p.cod_comuna = p_cod_comuna_cnp;

    -- TODO: registrar av30_catastro_ext.predio.num_partes!
    
    update av30_catastro_ext.predio pe
      join (select p.id_proceso,
                   p.rol,
                   min(l.sector) sector
              from av30_catastro.predio p
              join av30_catastro.linea l
                    on l.id_proceso = p.id_proceso 
                   and l.rol = p.rol
                   and l.tipo_terreno = 1
             where p.id_proceso = p_id_proceso
               and p.cod_comuna = p_cod_comuna_cnp
             group by p.id_proceso,
                   p.rol) p
            on p.id_proceso = pe.id_proceso 
           and p.rol = pe.rol
       set pe.sector = p.sector
     where pe.id_proceso = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna_cnp, 'cat_ins_predios_ext');
end;
//

delimiter ;
