-- contribucion.cuota_sin_benef_alza_gradual = contribucion.cuota_sobretasa_ext
update contribucion c0
  join predio p
        on p.id_proceso = 332
       and p.rol = c0.rol
   set c0.cuota_sin_benef_alza_gradual = c0.cuota_sobretasa_ext
 where c0.id_proceso = 316
   and c0.cuota_sin_benef_alza_gradual = 0
   and c0.cuota_sobretasa_ext > 0;

-- contribucion.cuota_sin_benef_alza_gradual = contribucion.cuota_sobretasa_ext
update contribucion c0
  join predio p
        on p.id_proceso = 332
       and p.rol = c0.rol
  join predio p0
        on p0.id_proceso = c0.id_proceso
       and p0.rol = c0.rol
       and p0.avaluo_total - p0.avaluo_exento > 0
   set c0.cuota_sin_benef_alza_gradual = (p0.avaluo_total - p0.avaluo_exento) 
                                       * 1.042 -- tasa
                                       * 0.01  -- tasa es porcentual
                                       * 0.5   -- paso de cuota anual a semestral
 where c0.id_proceso = 316
   and c0.cuota_sin_benef_alza_gradual = 0;

-- corregir al actualizar catastro:
update av30_catastro.linea
   set cod_excepcion = lpad(cod_excepcion, 2, '0')
 where length(cod_excepcion) < 2;

-- ojo, revisar que no se este registrando mal en simulacion, por ahora corrijo
update av30_simulacion.linea
   set cod_excepcion = lpad(cod_excepcion, 2, '0')
 where length(cod_excepcion) < 2;
