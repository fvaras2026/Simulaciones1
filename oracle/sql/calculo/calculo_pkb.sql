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
    
    dbms_output.put_line('id calculo: ' || l_id_calculo);

    coef_superficie_pkg.calcula_coef_superficie(l_id_calculo);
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
    l_id_parametros integer;
begin
    if p_es_simulacion = 1 then
        select coalesce(max(simulacion), 0) + 1
          into l_simulacion
          from avl_calculo.calculo
         where id_proceso = p_id_proceso;
    end if;

    l_id_parametros := p_id_parametros;
    if l_id_parametros is null then
        select pa.id
          into l_id_parametros
          from avl_proceso.proceso pr
          join avl_param.parametros pa
                on pa.id_reavaluo = pr.id_reavaluo
               and pa.activo = 1
         where pr.id = p_id_proceso;
    end if;

    insert into avl_calculo.calculo(
           id_proceso,
           simulacion,
           fecha_creacion,
           id_parametros,
           descripcion)
    values(
           p_id_proceso,
           l_simulacion,
           p_fecha_creacion,
           l_id_parametros,
           p_descripcion)
    returning id into p_id_calculo;
end insert_calculo;

end calculo_pkg;
/
