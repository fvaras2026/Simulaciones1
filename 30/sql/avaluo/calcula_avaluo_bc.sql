delimiter ;
drop function  if exists avaluo30.avaluo_bc;
drop procedure if exists avaluo30.calcula_avaluo_bc;
drop procedure if exists avaluo30.calcula_avaluo_bc_comuna;
drop procedure if exists avaluo30.calcula_avaluo_bc_pais;
drop procedure if exists avaluo30.calcula_avaluo_bc_todo;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.calcula_avaluo_bc_pais(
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

        call avaluo30.calcula_avaluo_bc_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.calcula_avaluo_bc_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_proceso, p_cod_comuna, 'calcula_avaluo_bc') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_bc');

    -- se calcula avaluo de bienes comunes
    insert into av30_simulacion.predio_avaluo_bc(
           id_proceso,
           rol,
           avaluo_terreno_bc1,
           avaluo_terreno_bc2,
           avaluo_terreno,
           avaluo_bc1,
           avaluo_bc2,
           avaluo)
    select s.id,
           p.rol,
           sum(case when c.num_bien_comun = 1 then truncate(c.factor_prorrateo * coalesce(b.avaluo_terreno, 0), 0) else 0 end),
           sum(case when c.num_bien_comun = 2 then truncate(c.factor_prorrateo * coalesce(b.avaluo_terreno, 0), 0) else 0 end),
           sum(truncate(c.factor_prorrateo * coalesce(b.avaluo_terreno, 0), 0)),
           -- TODO: considerar reemplazar truncate por round, probablemente se usa truncate por razones historicas para coincidir con sistema COBOL
           sum(case when c.num_bien_comun = 1 then
               truncate(c.factor_prorrateo *
                        (coalesce(b.avaluo_terreno, 0)
                         + coalesce(b.avaluo_construccion_no_patronal, 0)
                         + greatest(coalesce(b.avaluo_construccion_patronal, 0)
                                    - coalesce(pp.beneficio_casa_patronal, 0),
                                    0)),
                        0)
               else 0 end),
           sum(case when c.num_bien_comun = 2 then
               truncate(c.factor_prorrateo *
                        (coalesce(b.avaluo_terreno, 0)
                         + coalesce(b.avaluo_construccion_no_patronal, 0)
                         + greatest(coalesce(b.avaluo_construccion_patronal, 0)
                                    - coalesce(pp.beneficio_casa_patronal, 0),
                                    0)),
                        0)
               else 0 end),
           sum(truncate(c.factor_prorrateo *
                        (coalesce(b.avaluo_terreno, 0)
                         + coalesce(b.avaluo_construccion_no_patronal, 0)
                         + greatest(coalesce(b.avaluo_construccion_patronal, 0)
                                    - coalesce(pp.beneficio_casa_patronal, 0),
                                    0)),
                        0))
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac  
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
           and p.tiene_bien_comun = 1
           and p.tipo != 'BC' -- para evitar errores en catastro (un bien comun no tiene bienes comunes)
      join av30_catastro.bien_comun c
            on c.id_catastro = s.id_catastro
           and c.rol_predio = p.rol 
      join av30_simulacion.predio_avaluo_lineas b
            on b.id_proceso = s.id
           and b.rol = c.rol_bien_comun
           and b.tipo = 'BC'
     where s.id = p_id_proceso
     group by s.id,
           p.rol;

    call avaluo30.cierra_tarea(p_id_proceso, p_cod_comuna, 'calcula_avaluo_bc');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.calcula_avaluo_bc_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    -- se calcula avaluo de bienes comunes
    insert into av30_simulacion.predio_avaluo_bc(
           id_proceso,
           rol,
           avaluo_terreno_bc1,
           avaluo_terreno_bc2,
           avaluo_terreno,
           avaluo_bc1,
           avaluo_bc2,
           avaluo)
    select s.id,
           p.rol,
           sum(case when c.num_bien_comun = 1 then truncate(c.factor_prorrateo * coalesce(b.avaluo_terreno, 0), 0) else 0 end),
           sum(case when c.num_bien_comun = 2 then truncate(c.factor_prorrateo * coalesce(b.avaluo_terreno, 0), 0) else 0 end),
           sum(truncate(c.factor_prorrateo * coalesce(b.avaluo_terreno, 0), 0)),
           -- TODO: considerar reemplazar truncate por round, probablemente se usa truncate por razones historicas para coincidir con sistema COBOL
           sum(case when c.num_bien_comun = 1 then
               truncate(c.factor_prorrateo *
                        (coalesce(b.avaluo_terreno, 0)
                         + coalesce(b.avaluo_construccion_no_patronal, 0)
                         + greatest(coalesce(b.avaluo_construccion_patronal, 0)
                                    - coalesce(pp.beneficio_casa_patronal, 0),
                                    0)),
                        0)
               else 0 end),
           sum(case when c.num_bien_comun = 2 then
               truncate(c.factor_prorrateo *
                        (coalesce(b.avaluo_terreno, 0)
                         + coalesce(b.avaluo_construccion_no_patronal, 0)
                         + greatest(coalesce(b.avaluo_construccion_patronal, 0)
                                    - coalesce(pp.beneficio_casa_patronal, 0),
                                    0)),
                        0)
               else 0 end),
           sum(truncate(c.factor_prorrateo *
                        (coalesce(b.avaluo_terreno, 0)
                         + coalesce(b.avaluo_construccion_no_patronal, 0)
                         + greatest(coalesce(b.avaluo_construccion_patronal, 0)
                                    - coalesce(pp.beneficio_casa_patronal, 0),
                                    0)),
                        0))
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso
      join av30_proceso.eac e
            on e.eac = s.eac  
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.tiene_bien_comun = 1
           and p.tipo != 'BC' -- para evitar errores en catastro (un bien comun no tiene bienes comunes)
      join av30_catastro.bien_comun c
            on c.id_catastro = s.id_catastro
           and c.rol_predio = p.rol 
      join av30_simulacion.predio_avaluo_lineas b
            on b.id_proceso = s.id
           and b.rol = c.rol_bien_comun
           and b.tipo = 'BC'
     where s.id = p_id_proceso
     group by s.id,
           p.rol;
end;
//

create 
-- definer = jnavarro 
function avaluo30.avaluo_bc(
    p_rol varchar(15),
    p_id_proceso int
) returns decimal(5,2) deterministic
begin
    declare l_avaluo decimal(20,0);

    select sum(truncate(coalesce(b.avaluo_total, 0) * c.factor_prorrateo, 0))
      into l_avaluo
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = coalesce(s.id_catastro, s.id)
           and p.rol = p_rol
           and p.tiene_bien_comun = 1
           and p.tipo != 'BC' -- para evitar errores en catastro (un bien comun no tiene bienes comunes)
      join av30_catastro.bien_comun c
            on c.id_catastro = p.id_catastro
           and c.rol_predio = p_rol
      join av30_catastro.predio b
            on b.id_catastro = p.id_catastro
           and b.rol = c.rol_bien_comun
           and b.tipo = 'BC'
     where s.id = p_id_proceso;

    return l_avaluo;
end;
//

delimiter ;
