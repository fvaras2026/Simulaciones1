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

procedure crea_param_predios(
    p_nombre varchar2,
    p_id_reavaluo int default null,
    p_id_proceso int default null,
    p_id_ref int default null,
    p_descripcion varchar2 default null,
    p_set_activo int default 1,
    p_completa_bc_hijos int default 1
) is 
    l_id_param int; 
begin
    crea_cabecera_param_compuesto(
        p_nombre      => p_nombre,
        p_id_reavaluo => p_id_reavaluo,
        p_id_proceso  => p_id_proceso,
        p_id_ref      => p_id_ref,
        p_descripcion => p_descripcion,
        p_set_activo  => p_set_activo,
        p_id_param    => l_id_param);

    -- se copian datos desde stage
    insert into avl_param.predio(
           id_param,
           rol_cnp
           )
    select distinct l_id_param,
           coalesce(rcc.rol_cnp, p.rol)
      from admin.predio p
      left join avl_general.rol_cambio_comuna rcc 
            on rcc.rol_actual = p.rol;

    if p_completa_bc_hijos = 1 then
        -- se completa con predios hijos
        insert into avl_param.predio(
               id_param,
               rol_cnp
               )
        select pap.id_param,
               coalesce(prph.rol_cnp, ph.rol_cnp)
          from avl_param.predio pap 
          left join avl_catastro.predio p 
                on p.rol_cnp = pap.rol_cnp
               and p.es_predio_padre = 1
          left join avl_proceso.predio prp 
                on prp.id_proceso = p_id_proceso
               and prp.rol_cnp = pap.rol_cnp
               and prp.es_predio_padre = 1
          left join avl_catastro.predio ph 
                on ph.rol_cnp_padre = pap.rol_cnp
               and ph.es_predio_hijo = 1
          left join avl_proceso.predio prph
                on prph.id_proceso = prp.id_proceso
               and prph.rol_cnp_padre = pap.rol_cnp
               and prph.es_predio_hijo = 1
               and (prph.rol_cnp = ph.rol_cnp or ph.rol_cnp is null)
          left join avl_param.predio pap0
                on pap0.id_param = pap.id_param 
               and pap0.rol_cnp = coalesce(prph.rol_cnp, ph.rol_cnp)
         where pap.id_param = l_id_param
           and coalesce(prp.rol_cnp, p.rol_cnp) is not null
           and coalesce(prph.rol_cnp, ph.rol_cnp) is not null
           and pap0.rol_cnp is null;

        -- se completa con bienes comunes
        insert into avl_param.predio(
               id_param,
               rol_cnp
               )
        select distinct -- distinct porque los bienes comunes son compartidos
               pap.id_param,
               coalesce(prbcp.rol_cnp, bcp.rol_cnp)
          from avl_param.predio pap 
          left join avl_catastro.predio p 
                on p.rol_cnp = pap.rol_cnp
               and p.tiene_bien_comun = 1
          left join avl_proceso.predio prp 
                on prp.id_proceso = p_id_proceso
               and prp.rol_cnp = pap.rol_cnp
               and prp.tiene_bien_comun = 1
          left join avl_proceso.bien_comun prbc 
                on prbc.id_proceso = prp.id_proceso 
               and prbc.rol_cnp_predio = pap.rol_cnp
          left join avl_catastro.bien_comun bc 
                on bc.rol_cnp_predio = pap.rol_cnp
               and (bc.rol_cnp_bien_comun = prbc.rol_cnp_bien_comun or prbc.rol_cnp_bien_comun is null)
          left join avl_catastro.predio bcp 
                on bcp.rol_cnp = bc.rol_cnp_bien_comun
               and bcp.es_bien_comun = 1
          left join avl_proceso.predio prbcp
                on prbcp.id_proceso = prp.id_proceso
               and prbcp.rol_cnp = prbc.rol_cnp_bien_comun
               and prbcp.es_bien_comun = 1
          left join avl_param.predio pap0
                on pap0.id_param = pap.id_param 
               and pap0.rol_cnp = coalesce(prbcp.rol_cnp, bcp.rol_cnp)
         where pap.id_param = l_id_param
           and coalesce(prp.rol_cnp, p.rol_cnp) is not null
           and coalesce(prbcp.rol_cnp, bcp.rol_cnp) is not null
           and pap0.rol_cnp is null;
    end if;

end crea_param_predios;

procedure crea_param_predios_proceso(
    p_id_reavaluo int default null,
    p_id_proceso int default null,
    p_id_ref int default null,
    p_descripcion varchar2 default null,
    p_set_activo int default 1
) is 
begin
    crea_param_predios(
        'predio_proceso',
        p_id_reavaluo,
        p_id_proceso,
        p_id_ref,
        p_descripcion,
        p_set_activo);
end crea_param_predios_proceso;

procedure crea_param_predios_confirmados(
    p_id_reavaluo int default null,
    p_id_proceso int default null,
    p_id_ref int default null,
    p_descripcion varchar2 default null,
    p_set_activo int default 1
) is 
begin
    crea_param_predios(
        'predio_confirmado',
        p_id_reavaluo,
        p_id_proceso,
        p_id_ref,
        p_descripcion,
        p_set_activo);
end crea_param_predios_confirmados;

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
     where pr.id = p_id_proceso;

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
    if p_descripcion is not null then
        l_parametros.descripcion := p_descripcion;
    end if;

    select avl_param.seq_param_compuesto.nextval,
           cs.id,
           dtl.id,
           dtp.id,
           vt.id
      into l_parametros.id,
           l_parametros.id_param_coef_superficie,
           l_parametros.id_param_datos_terreno_linea,
           l_parametros.id_param_datos_terreno_predio,
           l_parametros.id_param_valor_terreno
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
     where pr.id = p_id_proceso;

    insert into avl_param.parametros
    values l_parametros;
     
    p_id_parametros := l_parametros.id;
end get_parametros_activos;

end crea_param_pkg;
/
