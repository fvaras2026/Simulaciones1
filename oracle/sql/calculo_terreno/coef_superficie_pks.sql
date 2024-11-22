create or replace package avl_calculo.coef_superficie_pkg as
    function usa_coeficiente_superficie(
        p_id_calculo integer 
    ) return integer;
    
    procedure calcula_coeficiente_superficie(
        p_id_calculo integer
    );
    
    procedure do_calcula_coeficiente_superficie(
        p_id_calculo integer
    );
end coef_superficie_pkg;
/

/*
** verificacion de coeficientes:

mysql:
select lf.cod_factor,
       lf.tipo,
       count(*),
       sum(lf.factor)
  from av30_proceso.proceso s
  join av30_simulacion.linea_factor lf on lf.id_proceso = s.id
  join av30_param_predio.sne sne on sne.id_param = s.id_param_sne and sne.rol = lf.rol
  left join avaluo30.predio_omitido po on po.rol = lf.rol
 where s.eac = '18'
   and s.simulacion = 12
   and po.rol is null
 group by 1, 2
 order by 1, 2;

oracle:
select l.tipo_linea, 
       l.cod_coeficiente,
       count(*),
       sum(coeficiente)
  from avl_calculo.calculo c
  join avl_calculo.coeficiente_linea l on l.id_calculo = c.id
 where c.id = 81
 group by 
       l.tipo_linea,
       l.cod_coeficiente,
 order by 1, 2;
*/