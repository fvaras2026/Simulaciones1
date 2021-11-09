-- 08/nov/2021

alter table sim_linea add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end);
alter table sim_linea add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end);
alter table sim_predio add manzana_actual varchar(5);
alter table sim_predio add num_predio_actual varchar(5);

create table datos_linea_terreno
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5),
    manzana varchar(5),
    rol varchar(15),
    num_linea decimal(4,0),

    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _manzana varchar(5) as (coalesce(manzana, '_')),
    _rol varchar(15) as (coalesce(rol, '_')),
    _num_linea decimal(4,0) as (coalesce(num_linea, -1)),
    
    unique (id_simulacion, _cod_comuna, _manzana, _rol, _num_linea)
);

alter table datos_linea_terreno add index idx_dalite_rol(id_simulacion, rol);

alter table sim_linea modify 
    avaluo_calculado decimal(20,0) as (case when tipo = 'CO' then valor_unitario
                                                                * superficie
                                                                * coalesce(factor_depreciacion, 1)
                                                                * coalesce(factor_guia_comercial, 1)
                                                                * coalesce(factor_corrector_comercial, 1)
                                                                * coalesce(factor_comunal, 1)
                                                                * coalesce(factor_condicion, 1)
                                                                * coalesce(factor_otros, 1)
                                                             else valor_unitario 
                                                                * superficie 
                                                                * coalesce(factor_guia_terreno, 1)
                                                                * coalesce(factor_terreno, 1)
                                      end);
