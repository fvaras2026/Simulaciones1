use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_avaluo_lineas;
drop procedure if exists avaluo30.calcula_avaluo_lineas_comuna;
drop procedure if exists avaluo30.calcula_avaluo_lineas_pais;
drop procedure if exists avaluo30.calcula_avaluo_lineas_todo;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.calcula_avaluo_lineas_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_procesa_suelo int;
    declare l_procesa_terreno int;
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    select ts.procesa_suelo,
           ts.procesa_terreno
      into l_procesa_suelo,
           l_procesa_terreno
      from av30_proceso.proceso s
      join av30_proceso.eac e
            on e.eac = s.eac
      join av30_proceso.serie ts
            on ts.codigo = e.serie
           and ts.detalle = coalesce(e.detalle, '')
     where s.id = p_id_proceso;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.calcula_avaluo_lineas_comuna(p_id_proceso, l_procesa_suelo, l_procesa_terreno, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.calcula_avaluo_lineas_comuna(
    p_id_proceso int,
    p_procesa_suelo int,
    p_procesa_terreno int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Calcula avaluo predios, SIM_PREDIO.AVALUO_TOTAL (se calcula primero para bienes comunes y partes, luego el resto)
    -- SIM_PREDIO.AVALUO_LINEAS_TERRENO = sum(SIM_LINEA.AVALUO), para lineas terreno
    -- SIM_PREDIO.AVALUO_LINEAS_CONSTRUCCION = sum(SIM_LINEA.AVALUO), para líneas construcción
    -- SIM_PREDIO.AVALUO_TOTAL = AVALUO_LINEAS_TERRENO 
    --                         + AVALUO_LINEAS_CONSTRUCCION 
    --                         + AVALUO_GLOBAL * FACTOR_AVALUO_GLOBAL[eac origen, eac].FACTOR 
    --                         + suma(SIM_PREDIO[parte].AVALUO_TOTAL) 
    --                         + suma(SIM_PREDIO[bien comun].(AVALUO_TOTAL * FACTOR_PRORRATEO))

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_lineas') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_lineas');

    -- se calcula avaluo de lineas (terreno y construccion)
    insert into av30_simulacion.predio_avaluo_lineas(
           id_proceso,
           rol,
           tipo,
           avaluo_terreno,
           avaluo_construccion_patronal,
           avaluo_construccion_no_patronal,
           avaluo_construccion_m3)
    select t.id_proceso,
           t.rol,
           t.tipo,
           -- TODO: revisar, factor rebaja camino se aplica sobre el total de las lineas,
           --       y las exenciones a las lineas se aplican sobre cada linea (eso esta
           --       bien, las lineas podrian tener exenciones diferentes), lo que se traduce
           --       en posibles incompatibilidades por aproximacion: en predio 164040013400015,
           --       el avaluo exento resulto mayor (en $ 2) que el avaluo total.
           --       Por ahora corregire haciendo que el avaluo exento no pueda superar el total,
           --       pero esto no corrige el posible error al reves (que el exento resulte inferior
           --       al total en $ 2).
           --       El ideal seria que el factor de rebaja de camino se aplicara sobre cada linea
           --       y se redondeara sobre cada linea, de modo que el avaluo exento sobre la linea
           --       se aplicara correctamente.
           t.av_terreno * coalesce(frc.factor, 1),
           t.av_const_pat,
           t.av_const_no_pat,
           t.av_const_m3
      from (
    select s.id as id_proceso,
           p.rol,
           p.tipo,
           coalesce(sum(case when l.tipo_terreno = 1 then a.avaluo else 0 end), 0) av_terreno,
           coalesce(sum(case when l.tipo_construccion = 1 and coalesce(l.cod_destino, '-') = 'P'
                             then coalesce(aml.avaluo, a.avaluo)
                             else 0 
                        end), 0) av_const_pat,
           coalesce(sum(case when l.tipo_construccion = 1 and coalesce(l.cod_destino, '-') <> 'P' 
                             then coalesce(aml.avaluo, a.avaluo)
                             else 0 
                        end), 0) av_const_no_pat,
           coalesce(sum(case when cm3.cod_clase is not null
                             then coalesce(aml.avaluo, a.avaluo)
                             else 0 
                        end), 0) av_const_m3
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
           and p.tipo <> 'RP'
      join av30_simulacion.predio ps
            on ps.id_proceso = s.id
           and ps.rol = p.rol
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol
      left join av30_simulacion.linea_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
           and a.tipo = l.tipo
           and a.num_linea = l.num_linea
      left join av30_simulacion.linea_avaluo_ml aml
            on l.tipo_construccion = 1
           and s.usa_ml_construccion = 1 
           and aml.id_proceso = s.id
           and aml.rol = p.rol
           and aml.num_linea = l.num_linea
      left join av30_general.clase_definicion cm3
            on l.tipo_construccion = 1
           and cm3.cod_clase = l.cod_clase
           and cm3.unidad = 'm3'
     where s.id = p_id_proceso
     group by s.id,
           p.rol,
           p.tipo) t
      left join av30_simulacion.predio_factor frc
            on frc.id_proceso = t.id_proceso
           and frc.rol = t.rol
           and frc.cod_factor = 'RECAM';

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_lineas');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.calcula_avaluo_lineas_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    -- se calcula avaluo de lineas (terreno y construccion)
    insert into av30_simulacion.predio_avaluo_lineas(
           id_proceso,
           rol,
           tipo,
           avaluo_terreno,
           avaluo_construccion_patronal,
           avaluo_construccion_no_patronal,
           avaluo_construccion_m3)
    select t.id_proceso,
           t.rol,
           t.tipo,
           t.av_terreno * coalesce(frc.factor, 1),
           t.av_const_pat,
           t.av_const_no_pat,
           t.av_const_m3
      from (
    select s.id as id_proceso,
           p.rol,
           p.tipo,
           coalesce(sum(case when l.tipo_terreno = 1 then a.avaluo else 0 end), 0) av_terreno,
           coalesce(sum(case when l.tipo_construccion = 1 and coalesce(l.cod_destino, '-') = 'P'
                             then coalesce(aml.avaluo, a.avaluo)
                             else 0 
                        end), 0) av_const_pat,
           coalesce(sum(case when l.tipo_construccion = 1 and coalesce(l.cod_destino, '-') <> 'P' 
                             then coalesce(aml.avaluo, a.avaluo)
                             else 0 
                        end), 0) av_const_no_pat,
           coalesce(sum(case when cm3.cod_clase is not null
                             then coalesce(aml.avaluo, a.avaluo)
                             else 0 
                        end), 0) av_const_m3
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.tipo <> 'RP'
      join av30_simulacion.predio ps
            on ps.id_proceso = s.id
           and ps.rol = p.rol
      join av30_catastro.linea l
            on l.id_catastro = s.id_catastro
           and l.rol = p.rol
      left join av30_simulacion.linea_avaluo a
            on a.id_proceso = s.id
           and a.rol = p.rol
           and a.tipo = l.tipo
           and a.num_linea = l.num_linea
      left join av30_simulacion.linea_avaluo_ml aml
            on l.tipo_construccion = 1
           and s.usa_ml_construccion = 1 
           and aml.id_proceso = s.id
           and aml.rol = p.rol
           and aml.num_linea = l.num_linea
      left join av30_general.clase_definicion cm3
            on l.tipo_construccion = 1
           and cm3.cod_clase = l.cod_clase
           and cm3.unidad = 'm3'
     where s.id = p_id_proceso
     group by s.id,
           p.rol,
           p.tipo) t
      left join av30_simulacion.predio_factor frc
            on frc.id_proceso = t.id_proceso
           and frc.rol = t.rol
           and frc.cod_factor = 'RECAM';
end;
//

delimiter ;
