create or replace package body avl_calculo.calculo_pkg as

procedure calcula(
    p_id_proceso integer, 
    p_id_parametros integer default null,
    p_descripcion varchar2 default null,
    p_fecha_creacion date default sysdate,
    p_es_simulacion integer default 0
) is
    l_id_calculo integer;
begin
    insert_calculo(
        p_id_proceso,
        l_id_calculo,
        p_id_parametros,
        p_descripcion,
        p_fecha_creacion,
        -- p_es_simulacion);
        1); -- mientras programo para reavaluo...
    commit;

    calculo_avaluo_pkg.calcula_avaluo(l_id_calculo);
    calculo_avaluo_exento_pkg.calcula_avaluo_exento(l_id_calculo);
    calculo_giro_pkg.calcula_giro(l_id_calculo);
end calcula;

procedure insert_calculo(
    p_id_proceso integer, 
    p_id_calculo out integer,
    p_id_parametros integer default null,
    p_descripcion varchar2 default null,
    p_fecha_creacion date default sysdate,
    p_es_simulacion integer default 0
) is
    l_simulacion integer;
    l_parametros avl_param.parametros%rowtype;
    l_id_reavaluo integer;
    l_id_parametros integer;
begin
    select p.id_reavaluo
      into l_id_reavaluo
      from avl_proceso.proceso p
     where p.id = p_id_proceso;

    if p_es_simulacion = 1 then
        select coalesce(max(c.simulacion), 0) + 1
          into l_simulacion
          from avl_proceso.proceso p
          join avl_proceso.proceso ph -- procesos 'hermanos', dependientes del mismo reavaluo
                on ph.id_reavaluo = p.id_reavaluo
          join avl_calculo.calculo c  -- considera calculos del reavaluo (diferentes procesos)
                on c.id_proceso = ph.id
         where p.id = p_id_proceso;
    end if;

    if p_id_parametros is null then
        avl_param.crea_param_pkg.get_parametros_activos(
            p_id_proceso    => p_id_proceso,
            p_descripcion   => p_descripcion,
            p_id_parametros => l_id_parametros);
    else
        l_id_parametros := p_id_parametros;
    end if;

    insert into avl_calculo.calculo(
           id_reavaluo,
           id_proceso,
           simulacion,
           fecha_creacion,
           id_parametros,
           descripcion)
    values(
           l_id_reavaluo,
           p_id_proceso,
           l_simulacion,
           p_fecha_creacion,
           l_id_parametros,
           p_descripcion)
    returning id into p_id_calculo;
end insert_calculo;

function usa_coeficiente(
    p_id_calculo integer, 
    p_tipo varchar2,
    p_nombre_coeficiente varchar2
) return integer is
    l_usa_coeficiente integer;
begin
    select case 
           when exists(
               select 1
                 from avl_calculo.calculo c
                 join avl_proceso.proceso p
                       on p.id = c.id_proceso
                 join avl_eac.reavaluo r
                       on r.id = p.id_reavaluo
                 join avl_eac.eac e
                       on e.eac = r.eac
                 join avl_eac.coeficiente c
                       on c.tipo = p_tipo
                      and c.coeficiente = p_nombre_coeficiente
                      and c.ano_inicio <= e.ano
                      and (c.ano_fin is null or c.ano_fin >= e.ano)
                 join avl_eac.uso_coeficiente u
                       on u.cod_serie = r.cod_serie
                      and u.tipo = c.tipo
                      and u.coeficiente = c.coeficiente
                where c.id = p_id_calculo)
           then 1
           else 0
           end
      into l_usa_coeficiente     
      from dual;

    return l_usa_coeficiente;
end usa_coeficiente;

end calculo_pkg;
/
