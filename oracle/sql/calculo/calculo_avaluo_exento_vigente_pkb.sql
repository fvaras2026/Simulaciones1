create or replace package body avl_calculo.calculo_avaluo_exento_vigente_pkg as

-- Este paquete no sigue el criterio de diseno general, de tipo funcional,
-- en que los calculos se realizan en sentencias insert.
-- En este paquete hay updates, para simplificar el codigo,
-- el criterio general se relaja por 2 motivos:
-- 1. En el futuro este codigo se simplificara, cuando se tenga almacenado
--    el desglose del avaluo exento, y por lo tanto solo sea necesario
--    recalcular el avaluo exento por causal especial.
-- 2. Esta logica opera solamente para los casos de exenciones especiales
--    que vencen en el ano, se espera que sean pocas, por lo tanto esta logica
--    aplica sobre un conjunto de datos reducido.

procedure calcula_avaluo_exento(
    p_id_calculo integer 
) is
begin
    -- inserta predios con exenciones que vencen
    insert into avl_calculo.giro_vigente_actualizado(
           id_calculo,
           rol_cnp,
           avaluo_total) 
    select c.id,
           g.rol_cnp,
           g.avaluo_total
      from avl_calculo.calculo c
      join avl_proceso.proceso p 
            on p.id = c.id_proceso
      join avl_eac.reavaluo r 
            on r.id = p.id_reavaluo
      join avl_proceso.giro g 
            on g.id_proceso = c.id_proceso
      join avl_proceso.exencion_predio ep
            on ep.id_proceso = c.id_proceso
           and ep.rol_cnp = g.rol_cnp
      left join avl_calculo.giro_vigente_actualizado ga 
            on ga.id_calculo = c.id 
           and ga.rol_cnp = g.rol_cnp
     where c.id = p_id_calculo
       and ep.ano_exencion = r.ano - 1 -- tiene alguna exencion que vence este ano
       and ga.rol_cnp is null;         -- no se ha insertado previamente

    -- inserta hijos de predios con exenciones que vencen
    insert into avl_calculo.giro_vigente_actualizado(
           id_calculo,
           rol_cnp,
           avaluo_total) 
    select c.id,
           p.rol_cnp,
           p.avaluo_total
      from avl_calculo.calculo c
      join avl_calculo.giro_vigente_actualizado g 
            on g.id_calculo = c.id
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
           and p.rol_cnp_padre = g.rol_cnp
      left join avl_calculo.giro_vigente_actualizado ga 
            on ga.id_calculo = c.id
           and ga.rol_cnp = p.rol_cnp
     where c.id = p_id_calculo
       and ga.rol_cnp is null;         -- no se ha insertado previamente

    /*
    calcula_exencion_coeficiente(p_id_calculo);
    calcula_exencion_destino(p_id_calculo);
    calcula_exencion_hijos(p_id_calculo);
    totaliza_avaluo_exento(p_id_calculo);
    */

    commit;
    -- TODO: agregar calculo de exencion lineas (para agricola)
end calcula_avaluo_exento;

/*
procedure calcula_exencion_coeficiente(
    p_id_calculo integer 
);

procedure calcula_exencion_destino(
    p_id_calculo integer 
);

procedure calcula_exencion_hijos(
    p_id_calculo integer 
);

procedure totaliza_avaluo_exento(
    p_id_calculo integer 
);
*/

end calculo_avaluo_exento_vigente_pkg;
/
