create or replace procedure avl_calculo.elimina_calculo(
    p_id_calculo integer,
    p_mantiene_cabecera integer default 1
) is 
begin
    delete from avl_calculo.cuota_base where id_calculo = p_id_calculo;
    delete from avl_calculo.cuota_neta where id_calculo = p_id_calculo;
    delete from avl_calculo.cuota_semestral where id_calculo = p_id_calculo;
    delete from avl_calculo.cuota_sin_alza_gradual where id_calculo = p_id_calculo;
    delete from avl_calculo.cuota_sobretasa_025 where id_calculo = p_id_calculo;
    delete from avl_calculo.cuota_sobretasa_100 where id_calculo = p_id_calculo;
    delete from avl_calculo.exencion_coeficiente where id_calculo = p_id_calculo;
    delete from avl_calculo.exencion_destino where id_calculo = p_id_calculo;
    delete from avl_calculo.exencion_hijos where id_calculo = p_id_calculo;
    delete from avl_calculo.giro_vigente_actualizado where id_calculo = p_id_calculo;
    delete from avl_calculo.avaluo_exento where id_calculo = p_id_calculo;
    delete from avl_calculo.avaluo_total where id_calculo = p_id_calculo;
    delete from avl_calculo.avaluo_hijos where id_calculo = p_id_calculo;
    delete from avl_calculo.avaluo_bienes_comunes where id_calculo = p_id_calculo;
    delete from avl_calculo.avaluo_lineas where id_calculo = p_id_calculo;
    delete from avl_calculo.coeficiente_linea where id_calculo = p_id_calculo;
    delete from avl_calculo.coeficiente_predio where id_calculo = p_id_calculo;
    delete from avl_calculo.linea where id_calculo = p_id_calculo;
    delete from avl_calculo.linea_construccion where id_calculo = p_id_calculo;
    delete from avl_calculo.linea_terreno where id_calculo = p_id_calculo;

    if p_mantiene_cabecera = 0 then
        delete from avl_calculo.calculo where id = p_id_calculo;
    end if;
end elimina_calculo;
/
