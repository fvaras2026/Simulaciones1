insert into avl_param.parametros(
       id_reavaluo,
       fecha_desde,
       descripcion,
       moneda_simulacion,
       monto_exencion_plenos_derechos,
       tasa,
       cuota_base_minima,
       cuota_vigente_minima
)
values(
       13,
       date '2024-01-01',
       'parametros SNE 2025',
       20241,
       246304,
       1.23,
       17658,
       2735
);

insert into avl_param.param_compuesto(
       nombre,
       id_reavaluo,
       descripcion)
values('coef_superficie',
       13,
       'coef superficie proceso SNE 2025');
