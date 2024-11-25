create or replace package avl_param.crea_param_terreno_pkg as

    procedure crea_param_coef_superficie(
        p_id_proceso int,
        p_id_ref int default null,
        p_descripcion varchar2 default null,
        p_set_activo int default 1
    );

    procedure crea_param_datos_terreno_linea(
        p_id_proceso int,
        p_id_ref int default null,
        p_descripcion varchar2 default null,
        p_set_activo int default 1
    );

    procedure crea_param_datos_terreno_predio(
        p_id_proceso int,
        p_id_ref int default null,
        p_descripcion varchar2 default null,
        p_set_activo int default 1
    );

    procedure crea_param_valor_terreno(
        p_id_proceso int,
        p_tipo_moneda_montos varchar2,
        p_moneda_montos int,
        p_id_ref int default null,
        p_descripcion varchar2 default null,
        p_set_activo int default 1
    );

end crea_param_terreno_pkg;
/

/*
** verificacion de coef_superficie:

mysql:
select count(*),
       sum(d.superficie_desde),
       sum(d.superficie_hasta),
       sum(d.factor)
  from av30_proceso.proceso s
  join av30_param_terreno.factor_superficie d on d.id_param = s.id_param_factor_superficie
 where s.eac = '18'
   and s.simulacion = 12;

oracle:
select count(*),
       sum(c.superficie_desde),
       sum(c.superficie_hasta),
       sum(c.coeficiente)
  from avl_eac.reavaluo r
  join avl_param.param_compuesto pc 
        on pc.id_reavaluo = r.id
       and pc.nombre = 'coef_superficie'
       and pc.activo = 1
  join avl_param_terreno.coef_superficie c
        on c.id_param = pc.id
 where r.cod_serie = 'SNE'
   and r.ano = 2025;

** verificacion de datos_terreno_linea:

mysql:
select count(*),
       sum(d.factor_excepcion),
       sum(d.factor_guia_terreno)
  from av30_proceso.proceso s
  join av30_param_terreno.datos_terreno_linea d on d.id_param = s.id_param_datos_terreno_linea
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

** verificacion de valor_terreno:

mysql:
select count(*),
       sum(d.valor)
  from av30_proceso.proceso s
  join av30_param_terreno.valor_terreno d on d.id_param = s.id_param_valor_terreno
 where s.eac = '18'
   and s.simulacion = 12;

oracle:
select count(*),
       sum(c.valor)
  from avl_eac.reavaluo r
  join avl_param.param_compuesto pc 
        on pc.id_reavaluo = r.id
       and pc.nombre = 'valor_terreno'
       and pc.activo = 1
  join avl_param_terreno.valor_terreno c
        on c.id_param = pc.id
 where r.cod_serie = 'SNE'
   and r.ano = 2025;
*/
