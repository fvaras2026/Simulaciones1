use avaluo20;

select 'comuna',
       'manzana',
       'predio',
       'rol',
       'tipo',
       'tiene_bien_comun',
       'eac_base',
       'destino',
       'ubicacion',
       'sne_excluido',
       'inicio_sobretasa',
       'fin_sobretasa',
       'anulacion_sobretasa',
       'tipo_abandono',
       'avaluo_anterior',
       'avaluo_anterior_ajustado',
       'avaluo_exento_anterior',
       'avaluo_exento_anterior_ajustado',
       'tasa_anterior',
       'cuota_sin_alza_gradual_anterior',
       'cuota_sin_alza_gradual_anterior_ajustado',
       'avaluo',
       'avaluo_ajustado',
       'avaluo_exento',
       'avaluo_exento_ajustado',
       'tipo_avaluo_exento',
       'tasa',
       'cuota_base_minima',
       'factor_actualizacion',
       'cuota_comparacion',
       'cuota_base',
       'cuota_sin_alza_gradual',
       'cuota_adicional',
       'tiene_sobretasa',
       'sobretasa',
       'cuota_neta_1',
       'cuota_neta_2',
       'cuota_1',
       'cuota_2'
       
 union all

select c.nombre_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       case 
           when p.tipo = 'BC' then 'bien comun' 
           when p.tiene_bien_comun = 1 then 'copropiedad' 
           when p.tipo = 'PA' then 'hijo' 
           when p.tipo = 'RI' then 'individual' 
           when p.tipo = 'RP' then 'padre' 
           else p.tipo
       end tipo,
       coalesce(p.tiene_bien_comun, 0),
       p.eac_base,
       p.cod_destino,
       p.cod_ubicacion,
       case when exc.id_proceso is null then 0 else 1 end as excluido,
       coalesce(p.inicio_sobretasa, ''),
       coalesce(p.fin_periodo, ''),
       p.anulacion_sobretasa,
       p.tipo_abandono,

       p.avaluo_total_anterior,
       round(p.avaluo_total_anterior * coalesce(cam.factor_actualizacion, 1)) as avaluo_total_anterior_ajustado, -- revisar!
       p.avaluo_exento_anterior,
       round(p.avaluo_exento_anterior * coalesce(cam.factor_actualizacion, 1)) as avaluo_exento_anterior_ajustado, -- revisar!
       c0.tasa1 as tasa_anterior, -- por ahora, tasa 1 (no hay habitacional!)
       c0.cuota_sin_alza_gradual as cuota_sin_alza_gradual_anterior, -- revisar!
       round(c0.cuota_sin_alza_gradual * coalesce(cam.factor_actualizacion, 1)) as cuota_sin_alza_gradual_anterior_ajustado, -- revisar!
       p.avaluo_total,
	   c1.avaluo_total as avaluo_total_ajustado,
       p.avaluo_exento,
	   c1.avaluo_exento as avaluo_exento_ajustado,
	   p.tipo_avaluo_exento,
       c1.tasa1 as tasa, -- por ahora, tasa 1 (no hay habitacional!)
       s.cuota_base_minima,
       coalesce(cam.factor_actualizacion, 1) as factor_actualizacion,
       c1.cuota_comparacion,
       c1.cuota_base,
       c1.cuota_sin_alza_gradual,
       c1.cuota_adicional,
       c1.tiene_sobretasa,
       c1.cuota_sobretasa,
       c1.cuota_neta1 neta1,
       c1.cuota_neta2 neta2,
       c1.cuota1,
       c1.cuota2

  from avaluo20.v_ultima_simulacion s
  join avaluo20.eac
        on eac.eac = s.eac
  join avaluo20.contribucion c1
        on c1.id_proceso = s.id         
  join avaluo20.predio p
        on p.id_proceso = s.id
       and p.rol = c1.rol
  join avaluo20.comuna c
        on c.cod_comuna = p.cod_comuna
  join avaluo20.brtmpnosne inc
        on inc.id_proceso = s.id
       and inc.rol = p.rol_actual
  left join avaluo20.brsimsobretasa exc
        on exc.id_proceso = s.id
       and exc.rol = p.rol 
  left join avaluo20.cambio_moneda cam
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
  left join avaluo20.contribucion c0
        on c0.id_proceso = s.id_catastro
       and c0.rol = c1.rol          

 order by 1, 4

  into outfile 'export/contribuciones_detalle.csv' 
fields terminated by '|' 
 lines terminated by '\n'
;
