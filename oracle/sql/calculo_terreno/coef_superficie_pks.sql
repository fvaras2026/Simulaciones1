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
select count(*),
       sum(l.factor_altura) altura,
       sum(l.factor_ah) ah,
       sum(l.factor_corrector_terreno) corrector_terreno,
       sum(l.factor_excepcion) caso_excepcional,
       sum(l.factor_frente_fondo) ff,
       sum(l.factor_guia_terreno) guia_terreno,
       sum(l.factor_superficie) coef_superficie
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_param_predio.sne sne 
        on sne.id_param = s.id_param_sne 
       and sne.rol = p.rol
  join av30_simulacion.linea_terreno l
        on l.id_proceso = s.id
       and l.rol = p.rol
  left join avaluo30.predio_omitido po 
        on po.rol = p.rol
 where s.eac = '18'
   and s.simulacion = 12
   and po.rol is null;

oracle:
select count(*),
       sum(l.coef_altura) altura,
       sum(l.coef_area_homogenea) ah,
       sum(l.coef_corrector_terreno) corrector_terreno,
       sum(l.coef_caso_excepcional) caso_excepcional,
       sum(l.coef_frente_fondo) ff,
       sum(l.coef_guia_terreno) guia_terreno,
       sum(l.coef_superficie) coef_superficie
  from avl_calculo.calculo c
  join avl_proceso.predio p
        on p.id_proceso = c.id_proceso
  join avl_calculo.linea_terreno l
        on l.id_calculo = c.id
       and l.rol_cnp = p.rol_cnp
 where c.id = 109
 order by 1;

** verificacion de coeficientes por comuna:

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
       l.cod_coeficiente
 order by 1, 2;
*/