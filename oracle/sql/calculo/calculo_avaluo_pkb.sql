create or replace package body avl_calculo.calculo_avaluo_pkg as

procedure calcula_avaluo_lineas(
    p_id_calculo integer 
) is
begin
    -- se calcula avaluo de lineas (terreno y construccion)
    insert into avl_calculo.avaluo_lineas(
           id_calculo,
           rol_cnp,
           avaluo_terreno,
           avaluo_construccion_casa_patronal,
           avaluo_construccion_general)
    select t.id_calculo,
           t.rol_cnp,
           -- TODO: revisar, factor rebaja camino se aplica sobre el total de las lineas,
           --       y las exenciones a las lineas se aplican sobre cada linea (eso esta
           --       bien, las lineas podrian tener exenciones diferentes), lo que se traduce
           --       en posibles incompatibilidades por aproximacion: en predio 164040013400015,
           --       el avaluo exento resulto mayor (en $ 2) que el avaluo total.
           --       Por ahora corregire haciendo que el avaluo exento no pueda superar el total,
           --       pero esto no corrige el posible error al reves (que el exento resulte inferior
           --       al total en $ 2).
           --       El ideal seria que el factor de rebaja de camino se aplicara sobre cada linea
           --       y se redondeara sobre cada linea, de modo que el avaluo exento sobre la linea
           --       se aplicara correctamente.
           t.av_terreno * coalesce(rdc.coeficiente, 1),
           t.av_construccion_casa_patronal,
           t.av_construccion_general
      from (
    select c.id as id_calculo,
           p.rol_cnp,
           coalesce(sum(case when l.tipo_terreno = 1 then a.avaluo else 0 end), 0) av_terreno,
           coalesce(sum(case when l.tipo_construccion = 1 and coalesce(l.cod_destino, '-') = 'P' 
                             then a.avaluo 
                             else 0 
                        end), 0) as av_construccion_casa_patronal,
           coalesce(sum(case when l.tipo_construccion = 1 and coalesce(l.cod_destino, '-') <> 'P' 
                             then a.avaluo 
                             else 0 
                        end), 0) as av_construccion_general
      from avl_calculo.calculo c
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
      join avl_proceso.linea l
            on l.id_proceso = c.id_proceso
           and l.rol_cnp = p.rol_cnp
      join avl_calculo.linea a
            on a.id_calculo = c.id
           and a.rol_cnp = p.rol_cnp
           and a.tipo_linea = l.tipo_linea
           and a.linea = l.linea
     where c.id = p_id_calculo
     group by c.id,
           p.rol_cnp) t
      left join avl_calculo.coeficiente_predio rdc
            on rdc.id_calculo = t.id_calculo
           and rdc.rol_cnp = t.rol_cnp
           and rdc.cod_coeficiente = 
                   avl_calculo.calculo_construccion_pkg.COD_COEF_DISTANCIA_CAMINO;
end;

end calculo_avaluo_pkg;
/
