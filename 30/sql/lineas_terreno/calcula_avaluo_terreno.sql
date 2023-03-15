use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_avaluo_terreno;
drop procedure if exists avaluo30.calcula_avaluo_terreno_pais;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_avaluo_terreno_pais(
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

        call calcula_avaluo_terreno(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_avaluo_terreno(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_terreno') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_terreno');

    insert into av30_simulacion.linea_terreno(
           id_proceso,
           rol,
           num_linea,

           -- factores terreno
           factor_ah,
           factor_altura,
           factor_corrector_terreno,
           factor_excepcion,
           factor_frente_fondo,
           factor_guia_terreno,
           factor_superficie,
           
           -- avaluo
           valor_unitario)

    select s.id,
           lin.rol,
           lin.num_linea,

           aho.factor as factor_ah,
           fal.factor as factor_altura,
           case when coalesce(lin.factor_excepcion, 1) > 1 
                then coalesce(fal.factor, 1) * coalesce(lin.factor_excepcion, 1)
                else coalesce(fal.factor, 1) * least(coalesce(lin.factor_excepcion, 1), 
                                                     coalesce(fff.factor, 1) * coalesce(fsu.factor, 1))
           end as factor_corrector_terreno,
           lin.factor_excepcion,
           fff.factor as factor_frente_fondo,
           lin.factor_guia_terreno,
           fsu.factor as factor_superficie,

           case when s.tipo_moneda_terreno = 'UF' then aho.valor_uf * s.monto_uf else aho.valor_pesos end
               * coalesce(aho.factor, 1)
               * coalesce(s.factor_terreno, 1)
             as valor_unitario

      from av30_proceso.proceso s
      join av30_proceso.eac e
            on e.eac = s.eac  
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.tipo_terreno = 1
      join av30_catastro.linea lic
            on lic.id_proceso = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
      join av30_catastro.predio pre
            on pre.id_proceso = s.id_catastro
           and pre.rol = lin.rol
           and pre.cod_comuna = p_cod_comuna 
      join av30_param_terreno.area_homogenea aho
            on aho.id_proceso = s.id
           and aho.cod_comuna = p_cod_comuna 
           and aho.cod_ah = lin.cod_ah
      left join av30_simulacion.linea_factor fal
            on fal.id_proceso = s.id
           and fal.rol = lin.rol
           and fal.tipo = lin.tipo
           and fal.num_linea = lin.num_linea
           and fal.cod_factor = 'ALTRA'
      left join av30_simulacion.linea_factor fff
            on fff.id_proceso = s.id
           and fff.rol = lin.rol
           and fff.tipo = lin.tipo
           and fff.num_linea = lin.num_linea
           and fff.cod_factor = 'FREFO'
      left join av30_simulacion.linea_factor fsu
            on fsu.id_proceso = s.id
           and fsu.rol = lin.rol
           and fsu.tipo = lin.tipo
           and fsu.num_linea = lin.num_linea
           and fsu.cod_factor = 'SUPER'
     where s.id = p_id_proceso;

    insert into av30_simulacion.linea_avaluo(
           id_proceso,
           rol,
           tipo,
           num_linea,
           superficie,

           -- avaluo
           valor_unitario,
           avaluo_calc,
           factor_actualizacion)

    select s.id,
           lin.rol,
           lin.tipo,
           lin.num_linea,
           lic.superficie,

           -- avaluo
           lit.valor_unitario,
           lit.valor_unitario
           * lic.superficie 
           * coalesce(lit.factor_guia_terreno, 1)
           * coalesce(lit.factor_corrector_terreno, 1) as avaluo_calc,
           
           case when camd.factor_actualizacion is not null 
                then 1 / camd.factor_actualizacion  -- ajuste hacia atras
                else cam.factor_actualizacion       -- ajuste hacia adelante
	       end as factor_actualizacion

      from av30_proceso.proceso s
      join av30_proceso.eac e
            on e.eac = s.eac  
      join av30_simulacion.linea lin
            on lin.id_proceso = s.id
           and lin.tipo_terreno = 1
      join av30_catastro.linea lic
            on lic.id_proceso = s.id_catastro
           and lic.rol = lin.rol
           and lic.tipo = lin.tipo
           and lic.num_linea = lin.num_linea
      join av30_catastro.predio pre
            on pre.id_proceso = s.id_catastro
           and pre.rol = lin.rol
           and pre.cod_comuna = p_cod_comuna 
      join av30_simulacion.linea_terreno lit
            on lit.id_proceso = s.id
           and lit.rol = lin.rol
           and lit.num_linea = lin.num_linea
      join av30_param_terreno.area_homogenea aho
            on aho.id_proceso = s.id
           and aho.cod_comuna = pre.cod_comuna 
           and aho.cod_ah = lin.cod_ah

            -- actualizacion valor UF a moneda EAC
      left join av30_general.cambio_moneda cam
            on s.tipo_moneda_terreno = 'UF' 
           and cam.moneda1 = s.semestre_uf
           and cam.moneda2 = e.moneda
      left join av30_general.cambio_moneda camd -- ajuste hacia atras
            on s.tipo_moneda_terreno = 'UF' 
           and camd.moneda1 = e.moneda
           and camd.moneda2 = s.semestre_uf
           
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_terreno');
end;
//

delimiter ;
