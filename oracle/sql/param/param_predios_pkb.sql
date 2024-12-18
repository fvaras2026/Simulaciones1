create or replace package body avl_param.param_predios_pkg as

procedure crea_param_predios(
    p_nombre varchar2,
    p_id_reavaluo int default null,
    p_id_proceso int default null,
    p_id_ref int default null,
    p_descripcion varchar2 default null,
    p_set_activo int default 1,
    p_desde_predio_o_rol varchar2 default 'P', -- P: predio, R: rol
    p_completa_bc_hijos int default 1
) is 
    l_id_param int; 
begin
    avl_param.crea_param_pkg.crea_cabecera_param_compuesto(
        p_nombre      => p_nombre,
        p_id_reavaluo => p_id_reavaluo,
        p_id_proceso  => p_id_proceso,
        p_id_ref      => p_id_ref,
        p_descripcion => p_descripcion,
        p_set_activo  => p_set_activo,
        p_id_param    => l_id_param);

    -- se copian datos desde stage
    if p_desde_predio_o_rol = 'P' then
        insert into avl_param.predio(
               id_param,
               rol_cnp
               )
        select distinct l_id_param,
               coalesce(rcc.rol_cnp, p.rol)
          from admin.predio p
          left join avl_general.rol_cambio_comuna rcc 
                on rcc.rol_actual = p.rol;
    else
        insert into avl_param.predio(
               id_param,
               rol_cnp
               )
        select distinct l_id_param,
               coalesce(rcc.rol_cnp, p.rol)
          from admin.rol p
          left join avl_general.rol_cambio_comuna rcc 
                on rcc.rol_actual = p.rol;
    end if;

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
    p_id_proceso int default null,
    p_id_ref int default null,
    p_descripcion varchar2 default null,
    p_set_activo int default 1
) is 
begin
    crea_param_predios(
        p_nombre      => 'predio_confirmado',
        p_id_proceso  => p_id_proceso,
        p_id_ref      => p_id_ref,
        p_descripcion => p_descripcion,
        p_set_activo  => p_set_activo);
end crea_param_predios_confirmados;

procedure crea_param_predios_descartados(
    p_id_proceso int default null,
    p_id_ref int default null,
    p_descripcion varchar2 default null,
    p_set_activo int default 1
) is 
    l_id_param int; 
begin
    crea_param_predios(
        p_nombre             => 'predio_descartado',
        p_id_proceso         => p_id_proceso,
        p_id_ref             => p_id_ref,
        p_descripcion        => p_descripcion,
        p_set_activo         => p_set_activo,
        p_desde_predio_o_rol => 'R');

    avl_param.crea_param_pkg.crea_cabecera_param_compuesto(
        p_nombre      => 'predio_confirmado',
        p_id_proceso  => p_id_proceso,
        p_id_ref      => p_id_ref,
        p_descripcion => p_descripcion,
        p_set_activo  => 0, -- se crea desactivado para que funcione el insert siguiente
        p_id_param    => l_id_param);

    insert into avl_param.predio(
           id_param,
           rol_cnp
           )
    select l_id_param,
           p.rol_cnp
      from avl_proceso.proceso pr
      join avl_proceso.predio p
            on p.id_proceso = pr.id
      left join avl_param.param_compuesto pc
            on pc.id_reavaluo = pr.id_reavaluo
           and pc.nombre = 'predio_confirmado'
           and pc.activo = 1
      left join avl_param.predio pcp
            on pcp.id_param = pc.id
           and pcp.rol_cnp = p.rol_cnp
      left join avl_param.param_compuesto pd
            on pd.id_reavaluo = pr.id_reavaluo
           and pd.nombre = 'predio_descartado'
           and pd.activo = 1
      left join avl_param.predio pdp
            on pdp.id_param = pd.id
           and pdp.rol_cnp = p.rol_cnp
     where pr.id = p_id_proceso
       and (pc.id is null or pcp.rol_cnp is not null)
       and (pd.id is null or pdp.rol_cnp is null);
    
    -- se activa conjunto de predios confirmados si corresponde
    if p_set_activo = 1 then
        crea_param_pkg.activa_param_compuesto(l_id_param);
    end if;
end crea_param_predios_descartados;

procedure crea_param_predios_sin_sobretasa(
    p_id_proceso int default null,
    p_id_ref int default null,
    p_descripcion varchar2 default null,
    p_set_activo int default 1
) is 
    l_id_param int; 
begin
    crea_param_predios(
        p_nombre             => 'predio_sin_sobretasa',
        p_id_proceso         => p_id_proceso,
        p_id_ref             => p_id_ref,
        p_descripcion        => p_descripcion,
        p_set_activo         => p_set_activo,
        p_desde_predio_o_rol => 'P');
end crea_param_predios_sin_sobretasa;

procedure crea_param_ubicacion(
    p_id_proceso int default null,
    p_id_ref int default null,
    p_descripcion varchar2 default null,
    p_set_activo int default 1
) is 
    l_id_param int; 
begin
    avl_param.crea_param_pkg.crea_cabecera_param_compuesto(
        p_nombre      => 'ubicacion', 
        p_id_proceso  => p_id_proceso,
        p_id_ref      => p_id_ref,
        p_descripcion => p_descripcion,
        p_set_activo  => p_set_activo,
        p_id_param    => l_id_param);

    -- se copian datos desde stage
    insert into avl_param.ubicacion(
           id_param,
           rol_cnp,
           cod_ubicacion
           )
    select l_id_param,
           rol,
           ubicacion
      from admin.ubicacion;

end crea_param_ubicacion;

end param_predios_pkg;
/
