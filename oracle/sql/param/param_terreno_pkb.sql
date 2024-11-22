create or replace package body avl_param.crea_param_terreno_pkg as

procedure crea_param_coef_superficie(
    p_id_proceso integer,
    p_id_ref integer default null,
    p_descripcion varchar2 default null,
    p_set_activo integer default 1
) is 
    l_id_param int; 
begin
    avl_param.crea_param_pkg.crea_cabecera_param_compuesto(
        'coef_superficie', 
        null, -- p_id_reavaluo (se entrega p_id_proceso en lugar de p_id_reavaluo)
        p_id_proceso,
        p_id_ref,
        p_descripcion,
        p_set_activo,
        l_id_param);

    -- se copian datos desde stage
    insert into avl_param_terreno.coef_superficie(
           id_param,
           cod_comuna,
           area_homogenea,
           superficie_desde,
           superficie_hasta,
           coeficiente
           )
    select l_id_param,
           lpad(comuna, 5, '0'),
           area_homogenea,
           superficie_desde,
           superficie_hasta,
           coeficiente
      from admin.coef_superficie;

    commit;

end crea_param_coef_superficie;

procedure crea_param_datos_terreno_linea(
    p_id_proceso integer,
    p_id_ref integer default null,
    p_descripcion varchar2 default null,
    p_set_activo integer default 1
) is 
    l_id_param int; 
begin
    avl_param.crea_param_pkg.crea_cabecera_param_compuesto(
        'datos_terreno_linea', 
        null, -- p_id_reavaluo (se entrega p_id_proceso en lugar de p_id_reavaluo)
        p_id_proceso,
        p_id_ref,
        p_descripcion,
        p_set_activo,
        l_id_param);

    -- se copian datos desde stage
    insert into avl_param_terreno.datos_terreno_linea(
           id_param,
           rol_cnp,
           linea,
           area_homogenea,
           cod_caso_excepcional,
           coef_caso_excepcional__,
           coef_guia_terreno
           )
    select l_id_param,
           coalesce(rcc.rol_cnp, d.rol),
           d.linea,
           d.area_homogenea,
           d.cod_caso_excepcional,
           d.coef_caso_excepcional,
           d.coef_guia_terreno
      from admin.datos_terreno_linea d
      left join avl_general.rol_cambio_comuna rcc 
            on rcc.rol_actual = d.rol
      join avl_proceso.predio p 
            on p.id_proceso = p_id_proceso 
           and p.rol_cnp = coalesce(rcc.rol_cnp, d.rol);

    commit;

end crea_param_datos_terreno_linea;

procedure crea_param_datos_terreno_predio(
    p_id_proceso integer,
    p_id_ref integer default null,
    p_descripcion varchar2 default null,
    p_set_activo integer default 1
) is 
    l_id_param int; 
begin
    avl_param.crea_param_pkg.crea_cabecera_param_compuesto(
        'datos_terreno_predio', 
        null, -- p_id_reavaluo (se entrega p_id_proceso en lugar de p_id_reavaluo)
        p_id_proceso,
        p_id_ref,
        p_descripcion,
        p_set_activo,
        l_id_param);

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
