create or replace package body avl_param.crea_param_terreno_pkg as

procedure crea_param_datos_terreno_predio(
    p_id_proceso integer,
    p_id_ref integer default null,
    p_descripcion varchar2 default null,
    p_set_activo integer default 1
) is 
    l_id_reavaluo int;
    l_id_param int; 
begin
    select id_reavaluo
      into l_id_reavaluo
      from avl_proceso.proceso 
     where id = p_id_proceso;

    -- se inserta cabecera de parametros
    insert into avl_param.param_compuesto(
        nombre, 
        id_reavaluo, 
        id_ref,
        activo,
        descripcion)
    values(
        'datos_terreno_predio', 
        l_id_reavaluo, 
        p_id_ref,
        case when p_set_activo = 1 then 1 else 0 end,
        p_descripcion)
    returning id into l_id_param;

    -- se desactivan otros parametros si corresponde
    if p_set_activo = 1 then
        update avl_param.param_compuesto 
           set activo = 0
         where id_reavaluo = l_id_reavaluo 
           and nombre = 'datos_terreno_predio'
           and activo = 1
           and id <> l_id_param;
    end if;

    -- se copian datos desde stage
    insert into avl_param_terreno.datos_terreno_predio(
           id_param,
           rol_cnp,
           area_homogenea,
           cod_caso_excepcional,
           coef_caso_excepcional__,
           coef_guia_terreno
           )
    select l_id_param,
           coalesce(rcc.rol_cnp, d.rol),
           d.area_homogenea,
           d.cod_caso_excepcional,
           d.coef_caso_excepcional,
           d.coef_guia_terreno
      from admin.datos_terreno_predio d
      left join avl_general.rol_cambio_comuna rcc 
            on rcc.rol_actual = d.rol
      join avl_proceso.predio p 
            on p.id_proceso = p_id_proceso 
           and p.rol_cnp = coalesce(rcc.rol_cnp, d.rol);

    commit;

end crea_param_datos_terreno_predio;

end crea_param_terreno_pkg;
/
