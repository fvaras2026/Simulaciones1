create or replace package body avl_param.crea_param_pkg as

procedure crea_cabecera_param_compuesto(
    p_nombre varchar2,
    p_id_reavaluo int default null,
    p_id_proceso int default null,
    p_id_ref int default null,
    p_tipo_moneda_montos varchar2 default null,
    p_moneda_montos int default null,
    p_descripcion varchar2 default null,
    p_set_activo int default 1,
    p_id_param out int
) is 
    l_id_reavaluo int;
begin
    if p_id_reavaluo is not null then
        l_id_reavaluo := p_id_reavaluo;
    else
        select id_reavaluo
          into l_id_reavaluo
          from avl_proceso.proceso 
         where id = p_id_proceso;
    end if;

    -- se inserta cabecera de parametros
    insert into avl_param.param_compuesto(
        nombre, 
        id_reavaluo, 
        id_ref,
        tipo_moneda_montos,
        moneda_montos,
        activo,
        descripcion)
    values(
        p_nombre,
        l_id_reavaluo, 
        p_id_ref,
        p_tipo_moneda_montos,
        p_moneda_montos,
        case when p_set_activo = 1 then 1 else 0 end,
        p_descripcion)
    returning id into p_id_param;

    -- se desactivan otros parametros si corresponde
    if p_set_activo = 1 then
        update avl_param.param_compuesto 
           set activo = 0
         where id_reavaluo = l_id_reavaluo 
           and nombre = p_nombre
           and activo = 1
           and id <> p_id_param;
    end if;
end crea_cabecera_param_compuesto;

procedure activa_param_compuesto(
    p_id_param int
) is
begin
    update avl_param.param_compuesto pc
       set pc.activo = 0
     where pc.activo = 1
       and exists(select 1
                    from avl_param.param_compuesto a 
                   where a.id = p_id_param
                     and a.id_reavaluo = pc.id_reavaluo
                     and a.nombre = pc.nombre
           );

    update avl_param.param_compuesto
       set activo = 1
     where id = p_id_param;
end activa_param_compuesto;

procedure get_parametros_activos(
    p_id_proceso int,
    p_id_parametros out int,
    p_descripcion varchar2 default null
) is 
    l_parametros avl_param.parametros%rowtype;
begin
    select parm.id
      into p_id_parametros
      from avl_proceso.proceso pr
      join avl_param.parametros parm
            on parm.id_reavaluo = pr.id_reavaluo
           and parm.activo = 1
      join avl_param.param_compuesto cs
            on cs.id = parm.id_param_coef_superficie
           and cs.activo = 1
      join avl_param.param_compuesto dtl
            on dtl.id = parm.id_param_datos_terreno_linea
           and dtl.activo = 1
      join avl_param.param_compuesto dtp
            on dtp.id = parm.id_param_datos_terreno_predio
           and dtp.activo = 1
      join avl_param.param_compuesto vt
            on vt.id = parm.id_param_valor_terreno
           and vt.activo = 1
      left join avl_param.param_compuesto pc
            on pc.id_reavaluo = pr.id_reavaluo
           and pc.nombre = 'predio_confirmado'
           and pc.activo = 1
      left join avl_param.param_compuesto ss
            on ss.id_reavaluo = pr.id_reavaluo
           and ss.nombre = 'predio_sin_sobretasa'
           and ss.activo = 1
      left join avl_param.param_compuesto ub
            on ub.id_reavaluo = pr.id_reavaluo
           and ub.nombre = 'ubicacion'
           and ub.activo = 1
     where pr.id = p_id_proceso
       and (pc.id is null or pc.id = parm.id_param_predio_confirmado)
       and (ss.id is null or ss.id = parm.id_param_predio_sin_sobretasa)
       and (ub.id is null or ub.id = parm.id_param_ubicacion);

exception when no_data_found then
    -- obtenemos parametros activos 
    select parm.*
      into l_parametros
      from avl_proceso.proceso pr
      join avl_param.parametros parm
            on parm.id_reavaluo = pr.id_reavaluo
           and parm.activo = 1
     where pr.id = p_id_proceso;

    -- desactivamos parametros actuales
    update avl_param.parametros
       set activo = 0
     where id = l_parametros.id;

    -- se copia el conjunto de parametros
    l_parametros.fecha_creacion := sysdate;
    if p_descripcion is not null then
        l_parametros.descripcion := p_descripcion;
    end if;

    select avl_param.seq_param_compuesto.nextval,
           cs.id,
           dtl.id,
           dtp.id,
           vt.id,
           pc.id,
           ss.id,
           ub.id
      into l_parametros.id,
           l_parametros.id_param_coef_superficie,
           l_parametros.id_param_datos_terreno_linea,
           l_parametros.id_param_datos_terreno_predio,
           l_parametros.id_param_valor_terreno,
           l_parametros.id_param_predio_confirmado,
           l_parametros.id_param_predio_sin_sobretasa,
           l_parametros.id_param_ubicacion
      from avl_proceso.proceso pr 
      join avl_param.param_compuesto cs
            on cs.id_reavaluo = pr.id_reavaluo
           and cs.nombre = 'coef_superficie'
           and cs.activo = 1
      join avl_param.param_compuesto dtl
            on dtl.id_reavaluo = pr.id_reavaluo
           and dtl.nombre = 'datos_terreno_linea'
           and dtl.activo = 1
      join avl_param.param_compuesto dtp
            on dtp.id_reavaluo = pr.id_reavaluo
           and dtp.nombre = 'datos_terreno_predio'
           and dtp.activo = 1
      join avl_param.param_compuesto vt
            on vt.id_reavaluo = pr.id_reavaluo
           and vt.nombre = 'valor_terreno'
           and vt.activo = 1
      left join avl_param.param_compuesto pc
            on pc.id_reavaluo = pr.id_reavaluo
           and pc.nombre = 'predio_confirmado'
           and pc.activo = 1
      left join avl_param.param_compuesto ss
            on ss.id_reavaluo = pr.id_reavaluo
           and ss.nombre = 'predio_sin_sobretasa'
           and ss.activo = 1
      left join avl_param.param_compuesto ub
            on ub.id_reavaluo = pr.id_reavaluo
           and ub.nombre = 'ubicacion'
           and ub.activo = 1
     where pr.id = p_id_proceso;

    insert into avl_param.parametros
    values l_parametros;
     
    p_id_parametros := l_parametros.id;
end get_parametros_activos;

end crea_param_pkg;
/
