use avaluo30;

delimiter ;
drop procedure if exists avaluo30.calcula_valor_terreno;
drop procedure if exists avaluo30.calcula_valor_terreno_pais;

delimiter //
create 
-- definer = jnavarro 
procedure calcula_valor_terreno_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call calcula_valor_terreno(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure calcula_valor_terreno(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_valor_terreno') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_valor_terreno');

    insert into linea_avaluo(
           id_proceso,
           rol,
           tipo,
           num_linea,
           superficie,

           -- factores terreno
           factor_altura,
           factor_ah,
           factor_corrector_terreno,
           factor_excepcion,
           factor_frente_fondo,
           factor_guia_terreno,
           factor_superficie,
    
           -- factores construccion
           factor_comuna,
           factor_condicion,
           factor_corrector_comercial,
           factor_depreciacion,
           factor_guia_comercial,
           factor_otros,
        
           -- avaluo
           valor_unitario,
           avaluo_calc,
           factor_actualizacion)

    select s.id,
           lin.rol,
           lin.tipo,
           lin.num_linea,
           lin.superficie,

           fal.factor factor_altura,
           null factor_ah,
           null factor_corrector_terreno,
           null factor_excepcion,
           null factor_frente_fondo,
           null factor_guia_terreno,
           fsu.factor factor_superficie,
    
           -- factores construccion
           null factor_comuna,
           null factor_condicion,
           null factor_corrector_comercial,
           null factor_depreciacion,
           null factor_guia_comercial,
           null factor_otros,
        
           -- avaluo
           0 valor_unitario,
           0 avaluo_calc,
           case when camd.factor_actualizacion is not null 
                then 1 / camd.factor_actualizacion  -- ajuste hacia atras
                else cam.factor_actualizacion       -- ajuste hacia adelante
	       end as factor_actualizacion

      from proceso s
      join eac
            on eac.eac = s.eac  
      join linea_param lin
            on lin.id_proceso = s.id
           and lin.tipo_terreno = 1
           and lin.cod_comuna = p_cod_comuna
      join area_homogenea aho
            on aho.id_proceso = s.id
           and aho.cod_comuna = p_cod_comuna 
           and aho.cod_ah = lin.cod_ah

      left join linea_factor fal
            on fal.id_proceso = s.id
           and fal.rol = lin.rol
           and fal.tipo = lin.tipo
           and fal.num_linea = lin.num_linea
           and fal.cod_factor = 'ALTRA'
      
      left join linea_factor fsu
            on fsu.id_proceso = s.id
           and fsu.rol = lin.rol
           and fsu.tipo = lin.tipo
           and fsu.num_linea = lin.num_linea
           and fsu.cod_factor = 'SUPER'
      
      -- actualizacion valor UF a moneda EAC
      left join cambio_moneda cam
            on s.tipo_moneda_terreno = 'UF' 
           and cam.moneda1 = s.semestre_uf
           and cam.moneda2 = eac.moneda
      left join cambio_moneda camd -- ajuste hacia atras
            on s.tipo_moneda_terreno = 'UF' 
           and camd.moneda1 = eac.moneda
           and camd.moneda2 = s.semestre_uf
      -- left join sne
      --       on sne.id_proceso = s.id
      --      and sne.rol = lin.rol
           
      /*
       set lin.factor_comuna_ah_calc = coalesce(aho.factor, 1),
           lin.valor_unitario =
               case when camd.factor_actualizacion is not null then
                   -- ajuste hacia atras
                   round(round(aho.valor_uf 
                               * coalesce(aho.factor, 1)
                               * sim.factor_linea_terreno 
                               * sim.uf) 
                         / camd.factor_actualizacion) 
               else
                   -- ajuste hacia adelante
                   round(round(aho.valor_uf 
	                           * coalesce(aho.factor, 1)
	                           * sim.factor_linea_terreno 
                               * sim.uf) 
                         * coalesce(cam.factor_actualizacion, 1)) 
	           end
	     */

     where s.id = p_id_proceso
       -- and (s.procesa_solo_sne = 0 or sne.id_proceso is not null)
       ;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_valor_terreno');
end;
//

delimiter ;
