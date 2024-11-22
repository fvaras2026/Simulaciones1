create or replace package avl_param.crea_param_terreno_pkg as

    procedure crea_param_datos_terreno_linea(
        p_id_proceso integer,
        p_id_ref integer default null,
        p_descripcion varchar2 default null,
        p_set_activo integer default 1
    );

    procedure crea_param_datos_terreno_predio(
        p_id_proceso integer,
        p_id_ref integer default null,
        p_descripcion varchar2 default null,
        p_set_activo integer default 1
    );

end crea_param_terreno_pkg;
/

/*
** verificacion de datos_terreno_linea:

mysql:
select count(*),
       sum(d.factor_excepcion),
       sum(d.factor_guia_terreno)
  from av30_proceso.proceso s
  join av30_param_terreno.datos_terreno_linea d on d.id_param = s.id_param_datos_linea
  join av30_param_predio.sne sne on sne.id_param = s.id_param_sne and sne.rol = d.rol
  left join avaluo30.predio_omitido po on po.rol = d.rol
 where s.eac = '18'
   and s.simulacion = 12
   and po.rol is null;

oracle:
select count(*),
       sum(d.coef_caso_excepcional__),
       sum(d.coef_guia_terreno)
  from avl_eac.reavaluo r
  join avl_param.param_compuesto pc 
        on pc.id_reavaluo = r.id
       and pc.nombre = 'datos_terreno_linea'
       and pc.activo = 1
  join avl_param_terreno.datos_terreno_linea d
        on d.id_param = pc.id
 where r.cod_serie = 'SNE'
   and r.ano = 2025;
   
** verificacion de datos_terreno_predio:

mysql:
select count(*),
       sum(d.factor_excepcion),
       sum(d.factor_guia_terreno)
  from av30_proceso.proceso s
  join av30_param_terreno.datos_terreno_predio d on d.id_param = s.id_param_datos_terreno_predio
  join av30_param_predio.sne sne on sne.id_param = s.id_param_sne and sne.rol = d.rol
  left join avaluo30.predio_omitido po on po.rol = d.rol
 where s.eac = '18'
   and s.simulacion = 12
   and po.rol is null;

oracle:
select count(*),
       sum(d.coef_caso_excepcional__),
       sum(d.coef_guia_terreno)
  from avl_eac.reavaluo r
  join avl_param.param_compuesto pc 
        on pc.id_reavaluo = r.id
       and pc.nombre = 'datos_terreno_predio'
       and pc.activo = 1
  join avl_param_terreno.datos_terreno_predio d
        on d.id_param = pc.id
 where r.cod_serie = 'SNE'
   and r.ano = 2025;
*/
