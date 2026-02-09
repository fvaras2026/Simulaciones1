delimiter ;
drop procedure if exists avaluo30.cat_calcula_exencion_linea;
drop procedure if exists avaluo30.cat_calcula_exencion_linea_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_exencion_linea_pais(
    p_id_catastro int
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

        call avaluo30.cat_calcula_exencion_linea(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_exencion_linea(
    p_id_catastro int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_calcula_exencion_linea') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_exencion_linea');

    insert into av30_catastro_ext.predio_exencion_lineas(
           id_catastro,
           rol,
           tipo,
           num_linea,
           avaluo,
           cod_exencion,
           factor_exencion)
    select c.id,
           p.rol,
           l.tipo,
           l.num_linea,
           l.avaluo * coalesce(frc.factor, 1),
           l.cod_exencion,
           e.factor
      from av30_catastro.catastro c
      join av30_proceso.eac eac 
            on eac.eac = c.eac
           and eac.serie = 'A'    -- exencion a nivel de lineas solo para serie agricola
      join av30_catastro.predio p
            on p.id_catastro = c.id
           and p.cod_comuna = p_cod_comuna
      join av30_catastro_ext.predio_avaluo_exento_recalc per
            on per.id_catastro = c.id
           and per.rol = p.rol
      join av30_catastro.linea l
            on l.id_catastro = c.id
           and l.rol = p.rol
           and l.tipo_terreno = 1 -- exencion solo para lineas de terreno
      join av30_proceso.param_compuesto pe
            on pe.eac = c.eac
           and pe.nombre = 'exencion'
           and pe.activo = 1
      join av30_param_predio.exencion e
            on e.id_param = pe.id
           and e.tipo = 'L' 
           and e.codigo = l.cod_exencion
      left join av30_catastro_ext.predio_factor frc
            on frc.id_catastro = c.id
           and frc.rol = p.rol
           and frc.cod_factor = 'RECAM'
           and l.tipo_terreno = 1
     where c.id = p_id_catastro;

    insert into av30_catastro_ext.predio_exencion_linea(
           id_catastro,
           rol,
           avaluo_exento)
    select c.id,
           p.rol,
           sum(e.avaluo_exento)
      from av30_catastro.catastro c
      join av30_catastro.predio p
            on p.id_catastro = c.id
           and p.cod_comuna = p_cod_comuna
      join av30_catastro_ext.predio_avaluo_exento_recalc per
            on per.id_catastro = c.id
           and per.rol = p.rol
      join av30_catastro_ext.predio_exencion_lineas e
            on e.id_catastro = c.id
           and e.rol = p.rol
     where c.id = p_id_catastro
     group by c.id, 
           p.rol;

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_exencion_linea');   
end;
//

delimiter ;
