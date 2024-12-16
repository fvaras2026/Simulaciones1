use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_avaluo_suelo;
drop procedure if exists avaluo30.calcula_avaluo_suelo_pais;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_suelo_pais(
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
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call calcula_avaluo_suelo(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create procedure calcula_avaluo_suelo(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_suelo') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_suelo');

    insert into av30_simulacion.linea_terreno(
           id_proceso,
           rol,
           num_linea,

           -- factores suelo
           factor_rebaja_camino,

           -- avaluo
           valor_unitario)

    select s.id,
           lin.rol,
           lin.num_linea,
           frc.factor as factor_rebaja_camino,
           
           -- version informatica
           -- vsu.valor * coalesce(s.factor_terreno, 1) as valor_unitario
           
           -- version estandarizada
           vsc.valor 
               * case when s.tipo_moneda_terreno = 'UF' then s.monto_uf / 2.0 else 1 end
               * coalesce(cam.factor_actualizacion, 1)
               / coalesce(camd.factor_actualizacion, 1)
           as valor_unitario

      from av30_proceso.proceso s
      join av30_proceso.eac e
            on e.eac = s.eac  
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.tipo <> 'RP'
           and pre.cod_comuna = p_cod_comuna 
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.rol = pre.rol
           and lin.tipo_suelo = 1
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
      /*
      join av30_param_suelo.valor_suelo vsu
            on vsu.id_proceso = s.id
           and vsu.cod_comuna = pre.cod_comuna
           and vsu.sector = case when lic.sector = '0' then '1' else lic.sector end
           and vsu.clase = lic.cod_clase
      */
      join av30_proceso.param_compuesto vsu
            on vsu.id = s.id_param_valor_suelo
      join av30_param_suelo.valor_suelo vsc
            on vsc.id_param = s.id_param_valor_suelo
           and vsc.cod_comuna = pre.cod_comuna
           and vsc.sector = case when lic.sector = '0' then '1' else lic.sector end
           and vsc.clase = lic.cod_clase
      left join av30_simulacion.predio_factor frc
            on frc.id_proceso = s.id
           and frc.rol = lin.rol
           and frc.cod_factor = 'RECAM'

      -- actualizacion valor UF a moneda EAC
      left join av30_general.cambio_moneda cam
            -- on cam.moneda1 = s.moneda_terreno
            on cam.moneda1 = vsu.moneda_montos
           and cam.moneda2 = e.moneda
      left join av30_general.cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = e.moneda
           -- and camd.moneda2 = s.moneda_terreno
           and camd.moneda2 = vsu.moneda_montos

     where s.id = p_id_proceso;

    insert into av30_simulacion.linea_avaluo(
           id_proceso,
           rol,
           tipo,
           num_linea,
           superficie,

           -- avaluo
           valor_unitario,
           -- avaluo_calc,
           factor_actualizacion, -- no parece tener sentido registrar el factor de actualizacion aca
           avaluo)

    select s.id,
           lin.rol,
           lin.tipo,
           lin.num_linea,
           lic.superficie,

           -- valor unitario (version anterior)
           -- lsl.valor_unitario
           -- * case when s.tipo_moneda_terreno = 'UF' then s.monto_uf / 2.0 else 1 end
           -- * coalesce(cam.factor_actualizacion, 1)
           -- / coalesce(camd.factor_actualizacion, 1),
           
           -- version nueva
           lsl.valor_unitario * coalesce(pp.factor_terreno, s.factor_terreno, 1),

           -- factor actualizacion
           coalesce(cam.factor_actualizacion, 1)     -- ajuste hacia adelante
           / coalesce(camd.factor_actualizacion, 1), -- ajuste hacia atras
           
           -- avaluo (version anterior)
           -- round(
           --     lsl.valor_unitario
           --     * case when s.tipo_moneda_terreno = 'UF' then s.monto_uf / 2.0 else 1 end
           --     * coalesce(cam.factor_actualizacion, 1)
           --     / coalesce(camd.factor_actualizacion, 1))
           -- * lic.superficie

           -- avaluo (version actual)
           round(
               round(lsl.valor_unitario              -- round para reproducir logica de informatica
                     * coalesce(pp.factor_terreno, s.factor_terreno, 1)))
           * lic.superficie

      from av30_proceso.proceso s
      left join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.param_compuesto vsu
            on vsu.id = s.id_param_valor_suelo
      join av30_proceso.eac e
            on e.eac = s.eac  
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.tipo_suelo = 1
      join av30_catastro.linea lic
            on lic.id_catastro = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
      join av30_catastro.predio pre
            on pre.id_catastro = s.id_catastro
           and pre.rol = lin.rol
           and pre.cod_comuna = p_cod_comuna 
      join av30_simulacion.linea_terreno lsl
            on lsl.id_proceso = s.id
           and lsl.rol = lin.rol
           and lsl.num_linea = lin.num_linea

      -- actualizacion valor UF a moneda EAC
      left join av30_general.cambio_moneda cam
            -- on cam.moneda1 = s.moneda_terreno
            on cam.moneda1 = vsu.moneda_montos
           and cam.moneda2 = e.moneda
      left join av30_general.cambio_moneda camd -- ajuste hacia atras
            on camd.moneda1 = e.moneda
           -- and camd.moneda2 = s.moneda_terreno
           and camd.moneda2 = vsu.moneda_montos
           
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_suelo');
end;
//

delimiter ;
