delimiter ;
drop procedure if exists avaluo30.cat_calcula_exencion_factor;
drop procedure if exists avaluo30.cat_calcula_exencion_factor_pais;

delimiter //
create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_exencion_factor_pais(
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

        call avaluo30.cat_calcula_exencion_factor(p_id_catastro, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.cat_calcula_exencion_factor(
    p_id_catastro int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    declare l_id_param_exencion int;

    select pc.id
      into l_id_param_exencion
      from av30_catastro.catastro c
      join av30_proceso.param_compuesto pc
            on pc.eac = c.eac
           and pc.nombre = 'exencion'
           and pc.activo = 1
     where c.id = p_id_catastro;

    if avaluo30.tarea_cerrada(p_id_catastro, p_cod_comuna, 'cat_calcula_exencion_factor') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_exencion_factor');

    insert into av30_catastro_ext.predio_exencion_factores(
           id_catastro,
           rol,
           cod_exencion,
           ano_exencion,
           factor_exencion,
           fraccion_dfl2,
           factor_dfl2_500,
           avaluo_exento)
    select distinct
           c.id,
           p.rol,
           pe.cod_exencion,
           pe.ano_exencion,
           ex.factor,
           dfl2.fraccion_dfl2, -- fraccion DFL/2 configurado en archivo param
           d500.factor,        -- factor debido a que superficie predio > 500
           ex.factor 
           * coalesce(dfl2.fraccion_dfl2, 1)
           * coalesce(d500.factor, 1)
           * p.avaluo
      from av30_catastro.catastro c
      join av30_proceso.eac eac
            on eac.eac = c.eac
      join av30_catastro.predio p
            on p.id_catastro = c.id
           and p.cod_comuna = p_cod_comuna
      join av30_catastro_ext.predio_avaluo_exento_recalc per
            on per.id_catastro = c.id
           and per.rol = p.rol
      join av30_catastro.predio_exencion pe
            on pe.id_catastro = c.id
           and pe.rol = p.rol
      -- join av30_general.exencion ex
      join av30_param_predio.exencion ex
            on ex.id_param = l_id_param_exencion
           and ex.tipo = 'P' 
           and ex.codigo = pe.cod_exencion
           -- descarta exenciones vencidas
           and eac.ano  <= coalesce(pe.ano_exencion, 3000)
           -- descarta exenciones dfl2 para predios no habitacionales 
           and (ex.exencion_dfl2 = 0 or p.cod_destino = 'H')
      left join av30_proceso.param_compuesto pdfl2 
            on pdfl2.eac = c.eac
           and pdfl2.nombre = 'dfl2'
           and pdfl2.activo = 1
      left join av30_param_predio.dfl2 dfl2 
            on dfl2.id_param = pdfl2.id
           and dfl2.rol = p.rol
           and ex.exencion_dfl2 = 1
      left join av30_catastro_ext.predio_exencion_factor_dfl2_500 d500
            on d500.id_catastro = c.id
           and d500.rol = p.rol
           and ex.exencion_dfl2 = 1
     where c.id = p_id_catastro;

    insert into av30_catastro_ext.predio_exencion_factor(
           id_catastro,
           rol,
           avaluo,
           cod_exencion,
           ano_exencion,
           factor_exencion,
           fraccion_dfl2,
           factor_dfl2_500,
           avaluo_exento)
    select c.id,
           p.rol,
           p.avaluo,
           pf.cod_exencion,
           pf.ano_exencion,
           pf.factor_exencion,
           pf.fraccion_dfl2,
           pf.factor_dfl2_500,
           pf.avaluo_exento
      from av30_catastro.catastro c
      join av30_catastro.predio p
            on p.id_catastro = c.id
           and p.cod_comuna = p_cod_comuna
      join av30_catastro_ext.predio_exencion_factores pf
            on pf.id_catastro = c.id
           and pf.rol = p.rol
      left join av30_catastro_ext.predio_exencion_factores pf0 -- pf0 mejor que pf
            on pf0.id_catastro = c.id
           and pf0.rol = p.rol
           and (pf0.avaluo_exento > pf.avaluo_exento or
                (pf0.avaluo_exento = pf.avaluo_exento and coalesce(pf0.ano_exencion, 10000) > coalesce(pf.ano_exencion, 10000)) or
                (pf0.avaluo_exento = pf.avaluo_exento and coalesce(pf0.ano_exencion, 10000) = coalesce(pf.ano_exencion, 10000) and pf0.cod_exencion < pf.cod_exencion)
               ) 
     where c.id = p_id_catastro
       and pf0.id_catastro is null; -- no hay pf0 mejor que pf => pf es el mejor (max factor)

    call avaluo30.cierra_tarea(p_id_catastro, p_cod_comuna, 'cat_calcula_exencion_factor');   
end;
//

delimiter ;
