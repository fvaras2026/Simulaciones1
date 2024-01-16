use avaluo30;

delimiter ;
drop procedure if exists avaluo30.set_proceso_agricola;

delimiter //
create 
-- definer = jnavarro 
procedure set_proceso_agricola()
modifies sql data
begin
    update eac_operacion set eac = '16';

    update av30_proceso.proceso 
       set eac = '16',
           es_simulacion0 = 0,
           usa_datos_catastro = 0,
           ano_depreciacion = null,
           factor_terreno = 0.5,
           factor_construccion = 0.5,
           moneda_terreno = 20232,
           moneda_construccion = 20221,
           moneda_simulacion = 20232,
           calcula_contribuciones = 1
     where id = -1;

    update av30_param_giro.tasa
       set cod_comuna = 'SNE',
           cod_destino = 'SNE'
     where id_proceso = -1
       and cod_comuna is null
       and cod_destino is null;

    update av30_param_giro.tasa
       set cod_comuna = null,
           cod_destino = null
     where id_proceso = -1
       and cod_comuna = 'AGR'
       and cod_destino = 'AGR';

    update av30_param_construccion.grupo_comunas
       set factor = 1.0
     where id_proceso = -1;
end;
//

delimiter ;
