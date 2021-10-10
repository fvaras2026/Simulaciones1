use avaluo;

/* drop tables */

drop table if exists sim_contribucion cascade;
drop table if exists sim_linea cascade;
drop table if exists sim_participacion_bien_comun cascade;
drop table if exists sim_predio_compuesto cascade;
drop table if exists sim_predio cascade;
drop table if exists sim_res_comuna_ah_destino cascade;
drop table if exists sim_res_comuna_ah_ubicacion cascade;
drop table if exists sim_res_comuna_ah cascade;

drop table if exists beneficio_adulto_mayor cascade;
drop table if exists calidad_linea cascade;
drop table if exists comuna_grupo_comunal cascade;
drop table if exists condicion_linea_construccion cascade;
drop table if exists exencion_predio cascade;
drop table if exists factor_altura cascade;
drop table if exists factor_avaluo_global cascade;
drop table if exists factor_comercial cascade;
drop table if exists factor_frente_fondo cascade;
drop table if exists factor_predio_ah cascade;
drop table if exists factor_superficie cascade;
drop table if exists mapeo_clase_calidad cascade;
drop table if exists piso_comuna cascade;
drop table if exists sobretasa_predio cascade;
drop table if exists tasa_comuna cascade;

drop table if exists area_homogenea cascade;
drop table if exists calidad cascade;
drop table if exists clase cascade;
drop table if exists grupo_comunal cascade;
drop table if exists simulacion cascade;

drop table if exists linea cascade;
drop table if exists participacion_bien_comun cascade;
drop table if exists predio_compuesto cascade;
drop table if exists predio_eac cascade;
drop table if exists propiedad cascade;
drop table if exists predio cascade;
drop table if exists eac_base cascade;
drop table if exists eac cascade;

drop table if exists comuna cascade;
drop table if exists destino cascade;
drop table if exists exencion cascade;

drop table if exists log cascade;

/* drop views */

drop view if exists v_contribucion cascade;
drop view if exists v_linea cascade;
drop view if exists v_predio cascade;
drop view if exists v_simulacion cascade;

/* drop procedures */

drop procedure if exists calcula_ah_y_factores_predio;
drop procedure if exists calcula_avaluo_exento_anterior;
drop procedure if exists calcula_avaluo_exento;
drop procedure if exists calcula_avaluo_lineas_construccion;
drop procedure if exists calcula_avaluo_lineas_terreno;
drop procedure if exists calcula_avaluo_predios;
drop procedure if exists calcula_avaluo_proyectado;
drop procedure if exists calcula_contribuciones;
drop procedure if exists calcula_factor_altura;
drop procedure if exists calcula_factor_comercial;
drop procedure if exists calcula_factor_comunal;
drop procedure if exists calcula_factor_condicion_especial;
drop procedure if exists calcula_factor_depreciacion;
drop procedure if exists calcula_factor_exencion;
drop procedure if exists calcula_factor_frente_fondo;
drop procedure if exists calcula_factor_superficie;
drop procedure if exists calcula_factor_terreno;
drop procedure if exists crea_simulacion;
drop procedure if exists elimina_simulacion;
drop procedure if exists procesa_simulacion;
drop procedure if exists modifica_clase_calidad;
