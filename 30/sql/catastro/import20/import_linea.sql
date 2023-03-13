insert into av30_catastro.linea(
    id_proceso,
    rol,
    tipo,
    num_linea,
    ano_construccion,
    cod_ah,
    cod_destino_predio,
    cod_destino,
    cod_clase,
    calidad,
    superficie,
    numero_piso,
    frente,
    fondo_ext,
    cod_excepcion,
    cod_condicion,
    factor_otros)
 
select 
    c.id,
    l.rol,
    l.tipo,
    l.num_linea,
    l.ano_construccion,
    l.cod_ah,
    l.cod_destino_predio,
    l.cod_destino,
    l.cod_clase_catastro,
    l.calidad_catastro,
    l.superficie,
    l.numero_piso,
    l.frente,
    l.fondo_ext,
    l.cod_excepcion_catastro,
    l.cod_condicion,
    l.factor_otros
  from avaluo20.v_ultima_simulacion s 
  join avaluo20.linea l on l.id_proceso = s.id_catastro
  cross join avaluo30.v_ultimo_catastro c;
