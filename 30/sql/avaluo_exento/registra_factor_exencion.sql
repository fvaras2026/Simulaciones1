use avaluo30;

delimiter ;
drop procedure if exists avaluo30.registra_factor_exencion;
drop procedure if exists avaluo30.registra_factor_exencion_pais;

delimiter //
create 
-- definer = jnavarro 
procedure registra_factor_exencion_pais(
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

        call registra_factor_exencion(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure registra_factor_exencion(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    -- Calculo de monto exento y avaluo afecto, SIM_PREDIO.AVALUO_EXENTO y SIM_PREDIO.AVALUO_AFECTO 
    -- (se calcula primero para partes) (se omiten bienes comunes)
    --   Para predios en comunas en TASA_COMUNA, con tasa = 0
    --     SIM_PREDIO.AVALUO_EXENTO = AVALUO_TOTAL
    --   Para predios con TIPO = 'PA'
    --     SIM_PREDIO.AVALUO_EXENTO = max(EXENCION[COD_EXENCIONn].FACTOR, EXENCION_PREDIO.FACTOR) * AVALUO_TOTAL (con ANO_EXENCIONn >= EAC.ANO)
    --   Para predios compuestos
    --     SIM_PREDIO.AVALUO_EXENTO = sum(SIM_PREDIO[parte].AVALUO_EXENTO)
    --   Para predios no compuestos
    --     SIM_PREDIO.AVALUO_EXENTO = max(EXENCION[COD_EXENCIONn].FACTOR, EXENCION_PREDIO.FACTOR) * AVALUO_TOTAL (con ANO_EXENCIONn >= EAC.ANO)
    --   Para predios habitacionales (COD_DESTINO = 'H', compuestos o no)
    --     SIM_PREDIO.AVALUO_EXENTO = max(AVALUO_EXENTO, SIMULACION.AVALUO_EXENTO_HAB_PROYECTADO)
    --   SIM_PREDIO.AVALUO_AFECTO = AVALUO_TOTAL - AVALUO_EXENTO

    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'registra_factor_exencion') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'registra_factor_exencion');


    insert into predio_factor_exencion(
           id_proceso,
           rol,
           cod_exencion1,
           ano_exencion1,
           factor_exencion1,
           cod_exencion2,
           ano_exencion2,
           factor_exencion2)

    select s.id,
           p.rol,
           p.cod_exencion1,
           p.ano_exencion1,
           e1.factor,
           p.cod_exencion2,
           p.ano_exencion2,
           e2.factor
      from proceso s
      join eac 
            on eac.eac = s.eac
      join predio p
            on p.id_proceso = s.id_catastro
           and p.cod_comuna = p_cod_comuna
      left join exencion e1 
            on e1.cod_exencion = p.cod_exencion1
           and (p.ano_exencion1 is null or p.ano_exencion1 >= eac.ano) 
      left join exencion e2 
            on e2.cod_exencion = p.cod_exencion2
           and (p.ano_exencion2 is null or p.ano_exencion2 >= eac.ano) 
     where s.id = p_id_proceso;

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'registra_factor_exencion');   
end;
//

delimiter ;
