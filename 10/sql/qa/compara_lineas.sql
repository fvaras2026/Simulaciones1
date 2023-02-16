delimiter ;
drop procedure if exists compara_lineas_sim;
drop procedure if exists compara_lineas;

delimiter //

create 
-- definer = jnavarro 
procedure compara_lineas_sim(
    p_simulacion int
) modifies sql data
begin
    declare l_id_simulacion_a int;
    declare l_id_simulacion_i int;

    select s.id
      into l_id_simulacion_a
      from simulacion s
     where s.origen = 'A'
       and s.simulacion = p_simulacion;
    
    select s.id
      into l_id_simulacion_i
      from simulacion s
     where s.origen = 'I'
       and s.simulacion = p_simulacion;
    
    call compara_lineas(l_id_simulacion_a, l_id_simulacion_i);

    insert into log(id_simulacion, texto) values(l_id_simulacion_a, concat('compara_lineas_sim(', 
                                                                           p_simulacion, 
                                                                           ') finalizado'));
    commit;
end;
//

create 
-- definer = jnavarro 
procedure compara_lineas(
    p_id_simulacion_1 int,
    p_id_simulacion_2 int
) modifies sql data
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select cod_comuna
       from comuna
      order by cod_comuna;
    declare continue handler for not found set l_done = true;
    
    truncate table sim_linea_comp;

    open l_cur_comuna;
    read_loop: 
    loop
        
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        insert into sim_linea_comp(
            id_simulacion_1,
            id_simulacion_2,
            rol,
            rol_actual,
            tipo,
            num_linea,
            cod_comuna,
            cod_comuna_actual,
    
            -- datos terreno
            cod_ah_1,
            cod_ah_2,
            factor_altura_1,
            factor_altura_2,
            factor_comuna_ah_1,
            factor_comuna_ah_2,
            cod_excepcion_1,
            cod_excepcion_2,
            factor_excepcion_1,
            factor_excepcion_2,
            factor_frente_fondo_1,
            factor_frente_fondo_2,
            factor_guia_terreno_1,
            factor_guia_terreno_2,
            factor_superficie_1,
            factor_superficie_2,
            factor_terreno_1,
            factor_terreno_2,

            -- datos construccion
            factor_depreciacion_1,
            factor_depreciacion_2,
            factor_guia_comercial_1,
            factor_guia_comercial_2,
            factor_corrector_comercial_1,
            factor_corrector_comercial_2,
            factor_comunal_1,
            factor_comunal_2,
            factor_otros_1,
            factor_otros_2,
            cod_condicion_1,
            cod_condicion_2,
            factor_condicion_1,
            factor_condicion_2,
    
            avaluo_1,
            avaluo_2)
        
        select 
            p_id_simulacion_1,
            p_id_simulacion_2,
            p.rol,
            p.rol_actual,
            li1.tipo,
            li1.num_linea,
            p.cod_comuna,
            p.cod_comuna_actual,
            
            li1.cod_ah,
            li2.cod_ah,
            li1.factor_altura,
            li2.factor_altura,
            li1.factor_comuna_ah,
            li2.factor_comuna_ah,
            li1.cod_excepcion,
            li2.cod_excepcion,
            li1.factor_excepcion,
            li2.factor_excepcion,
            li1.factor_frente_fondo,
            li2.factor_frente_fondo,
            li1.factor_guia_terreno,
            li2.factor_guia_terreno,
            li1.factor_superficie,
            li2.factor_superficie,
            li1.factor_terreno,
            li2.factor_terreno,
            
            li1.factor_depreciacion,
            li2.factor_depreciacion,
            li1.factor_guia_comercial,
            li2.factor_guia_comercial,
            li1.factor_corrector_comercial,
            li2.factor_corrector_comercial,
            li1.factor_comunal,
            li2.factor_comunal,
            li1.factor_otros,
            li2.factor_otros,
            li1.cod_condicion,
            li2.cod_condicion,
            li1.factor_condicion,
            li2.factor_condicion,
    
            li1.avaluo,
            li2.avaluo

          from sim_linea li1
          join sim_linea li2
                on li2.id_simulacion = p_id_simulacion_2
               and li2.rol = li1.rol
               and li2.tipo = li1.tipo
               and li2.num_linea = li1.num_linea 
          join sim_predio p
                on p.id_simulacion = li1.id_simulacion
               and p.rol = li1.rol
         where li1.id_simulacion = p_id_simulacion_1
           and li1.cod_comuna = l_cod_comuna
           and p.ano_vigencia_desde < 2022 -- eac.ano
           
           -- alguna diferencia
           and (
            -- diferencias terreno
            (li1.tipo_terreno = 1 and 
              (
                   coalesce(li1.cod_ah, '-')                   <> coalesce(li2.cod_ah, '-')
                or coalesce(li1.factor_altura, 1)              <> coalesce(li2.factor_altura, 1)
                or coalesce(li1.factor_comuna_ah, 1)           <> coalesce(li2.factor_comuna_ah, 1)
                or coalesce(li1.factor_excepcion, 1)           <> coalesce(li2.factor_excepcion, 1)
                or coalesce(li1.factor_frente_fondo, 1)        <> coalesce(li2.factor_frente_fondo, 1)
                or coalesce(li1.factor_guia_terreno, 1)        <> coalesce(li2.factor_guia_terreno, 1)
                or coalesce(li1.factor_superficie, 1)          <> coalesce(li2.factor_superficie, 1)
                or coalesce(li1.factor_terreno, 1)             <> coalesce(li2.factor_terreno, 1)
              ))

            -- diferencias construccion
            or
            (li1.tipo_construccion = 1 and 
              (
                   coalesce(li1.factor_depreciacion, 1)        <> coalesce(li2.factor_depreciacion, 1)
                or coalesce(li1.factor_guia_comercial, 1)      <> coalesce(li2.factor_guia_comercial, 1)
                or coalesce(li1.factor_corrector_comercial, 1) <> coalesce(li2.factor_corrector_comercial, 1)
                or coalesce(li1.factor_otros, 1)               <> coalesce(li2.factor_otros, 1)
                -- or coalesce(li1.factor_condicion, 1)           <> coalesce(li2.factor_condicion, 1)
                or coalesce(li1.cod_condicion, 1)              <> coalesce(li2.cod_condicion, 1)
              ))

            -- diferencias avaluo (omitimos diferencia 1, redondeo)
            or abs(coalesce(li1.avaluo, 0) - coalesce(li2.avaluo, 0)) > 1
           )
           -- and p.num_predio < '70000'
           ;
   
        insert into log(texto) values(concat('compara_lineas() comuna ', l_cod_comuna, ' finalizado'));
        commit;

    end loop;
    
    close l_cur_comuna;

    insert into log(id_simulacion, texto) values(p_id_simulacion_1, 'compara_lineas() finalizado');
    commit;
end;
//

delimiter ;
