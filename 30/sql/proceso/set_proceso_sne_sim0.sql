use avaluo30;

delimiter ;
drop procedure if exists avaluo30.set_proceso_sne_sim0;

delimiter //
create 
-- definer = jnavarro 
procedure set_proceso_sne_sim0()
modifies sql data
begin
    update eac_operacion set eac = '15';

    update av30_proceso.proceso 
       set eac = '15',
           es_simulacion0 = 1,
           usa_datos_catastro = 1,
           ano_depreciacion = 2023,
           factor_terreno = 1,
           factor_construccion = 1,
           moneda_terreno = 20221,
           moneda_construccion = 20221,
           moneda_simulacion = 20221,
           calcula_contribuciones = 1
     where id = -1;

    update av30_param_giro.tasa
       set cod_comuna = 'AGR',
           cod_destino = 'AGR'
     where id_proceso = -1
       and cod_comuna is null
       and cod_destino is null;

    update av30_param_giro.tasa
       set cod_comuna = null,
           cod_destino = null
     where id_proceso = -1
       and cod_comuna = 'SNE'
       and cod_destino = 'SNE';

    update av30_param_construccion.grupo_comunas
       set factor = 1.1 - cast(cod_grupo_comunas as decimal(1,0)) / 10.0
     where id_proceso = -1;
end;
//

delimiter ;
