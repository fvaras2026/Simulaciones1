delimiter ;
drop procedure if exists avaluo30.cat_calcula_cuota_sag;
drop procedure if exists avaluo30.cat_calcula_cuota_sag_base;
drop procedure if exists avaluo30.cat_calcula_cuota_sag_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_cuota_sag_pais(
    p_id_catastro int,
    p_exencion_plenos_derechos decimal(20,0)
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

    if avaluo30.tarea_cerrada(p_id_catastro, '0', 'cat_calcula_cuota_sag_pais') then
        leave proc_label;
    end if;

    call avaluo30.inicia_reinicia_tarea(p_id_catastro, '0', 'cat_calcula_cuota_sag_pais');

    call avaluo30.cat_calcula_cuota_sag_base(p_id_catastro, p_exencion_plenos_derechos);

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.cat_calcula_cuota_sag(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_calcula_cuota_sag_pais');
    commit;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_cuota_sag_base(
    p_id_catastro int,
    p_exencion_plenos_derechos decimal(20,0)
)
modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, '0', 'cat_calcula_cuota_sag_base') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, '0', 'cat_calcula_cuota_sag_base');

    -- el calculo que se esta realizando pasa a ser el activo,
    -- los anteriores, si hubiera, quedan inactivos
    update av30_catastro.catastro_cuota_sag
       set activo = 0
     where id_catastro = p_id_catastro;

    insert into av30_catastro.catastro_cuota_sag (
           id_catastro,
           fecha_creacion,
           moneda,
           exencion_plenos_derechos,
           activo)
    select c.id,
           sysdate(),
           e.moneda,
           p_exencion_plenos_derechos,
           1
      from av30_catastro.catastro c 
      join av30_proceso.eac e
            on e.eac = c.eac
     where c.id = p_id_catastro;

    call avaluo30.cierra_tarea(p_id_catastro, '0', 'cat_calcula_cuota_sag_base');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_cuota_sag(
    p_id_catastro int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_calcula_cuota_sag') then
        leave proc_label;
    end if;

    call avaluo30.inicia_reinicia_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_cuota_sag');

    insert into av30_catastro.cuota_sag (
           id_catastro_cuota_sag,
           rol,
           avaluo_terreno,
           avaluo_construccion,
           avaluo,
           avaluo_exento,
           cuota_sin_alza_gradual
    )
    select x.id_catastro_cuota_sag,
           x.rol,
           x.avaluo_terreno,
           x.avaluo_construccion,
           x.avaluo,
           x.avaluo_exento,
           round(sum(0.01
                   * 0.5
                   * t.tasa 
                   * (least(
                          x.avaluo,
                          coalesce(round(t.avaluo_hasta * ipc_eac), x.avaluo)
                      )
                      - 
                      greatest(
                          round(t.avaluo_desde * ipc_eac),
                          x.avaluo_exento
                      )
                     ) 
           )) 
      from (
           select c.id as id_catastro_cuota_sag,
                  p.rol,
                  p.eac_base,
                  p.cod_destino,
                  coalesce(ipc.factor_actualizacion, 1) as ipc_eac,
                  round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_terreno)      as avaluo_terreno,
                  round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_construccion) as avaluo_construccion,
                  round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo)              as avaluo,
                  case when e.rol is not null
                      -- avaluo exento ajustado
                      then round(coalesce(ipc.factor_actualizacion, 1) * e.avaluo_exento)
                      -- avaluo exento vigente
                      else round(coalesce(ipc_av_ex_vigente.factor_actualizacion, 1) * p.avaluo_exento_dw)
                  end as avaluo_exento
             from av30_catastro.catastro_cuota_sag c
             join av30_catastro.predio p -- predio catastro
                   on p.id_catastro = c.id_catastro
                  and p.cod_comuna = p_cod_comuna
             left join av30_catastro_ext.predio_avaluo_exento e
                   on e.id_catastro = c.id_catastro 
                  and e.rol = p.rol
             join av30_proceso.eac eab -- eac base (origen)
                   on eab.eac = p.eac_base
             left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
                   on ipc.moneda1 = eab.moneda
                  and ipc.moneda2 = c.moneda
             left join av30_general.cambio_moneda ipc_av_ex_vigente
                   on ipc_av_ex_vigente.moneda1 = coalesce(p.moneda_avaluo_exento_dw, eab.moneda)
                  and ipc_av_ex_vigente.moneda2 = c.moneda
            where c.id_catastro = p_id_catastro
              and c.activo = 1
           ) x
      join av30_proceso.tasas_eac t
            on t.eac = x.eac_base
           and (t.cod_destino = x.cod_destino or (t.cod_destino = '*' and x.cod_destino <> 'H'))
           and t.tasa > 0
           and (t.avaluo_desde * ipc_eac < x.avaluo)
           and (t.avaluo_hasta is null or (x.avaluo_exento < t.avaluo_hasta * ipc_eac))
     group by 1, 2, 3, 4, 5, 6;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_cuota_sag');
end;
//

delimiter ;
