create or replace package avl_calculo.calculo_avaluo_exento_pkg as

    procedure calcula_avaluo_exento(
        p_id_calculo integer 
    );

    procedure calcula_exencion_coeficiente(
        p_id_calculo integer 
    );

    procedure calcula_exencion_destino(
        p_id_calculo integer 
    );

    procedure calcula_exencion_hijos(
        p_id_calculo integer 
    );

    /* TODO: agregar calculo de exencion lineas (para agricola)
    procedure calcula_exencion_lineas(
        p_id_calculo integer 
    );
    */

    procedure calcula_monto_exencion(
        p_id_calculo integer 
    );

    function contempla_monto_exencion(
        p_id_calculo integer 
    ) return integer;

    procedure totaliza_avaluo_exento(
        p_id_calculo integer 
    );

end calculo_avaluo_exento_pkg;
/

/*
** verificacion de calculo:

mysql:
select count(*),
       sum(e.avaluo_exento_comuna),
       sum(e.avaluo_exento_destino),
       sum(e.avaluo_exento_factor),
       sum(e.avaluo_exento_partes),
       sum(e.avaluo_exento_plenos_derechos),
       sum(e.avaluo_exento)
  from av30_proceso.proceso s
  join av30_catastro.predio p on p.id_catastro = s.id_catastro
  join av30_param_predio.sne sne on sne.id_param = s.id_param_sne and sne.rol = p.rol
  -- join comunas c on c.cod_comuna = p.cod_comuna
  join av30_simulacion.predio_avaluo_exento e on e.id_proceso = s.id and e.rol = p.rol
  left join avaluo30.predio_omitido po on po.rol = p.rol and po.eliminado = 0
 where s.eac = '18'
   and s.simulacion = 12
   and po.rol is null;

oracle:
select count(*),
       sum(e.avaluo_total),
       sum(e.avaluo_exento)
  from avl_calculo.calculo c
  join avl_calculo.avaluo_exento e
        on e.id_calculo = c.id
  left join admin.predio_omitido po 
        on po.rol_cnp = e.rol_cnp
       and po.eliminado = 0
 where c.id = 116
   and po.rol_cnp is null;
*/