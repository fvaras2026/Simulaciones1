use avaluo20;

# lineas por tipo
select *
  from v_ultima_simulacion;

# lineas por tipo
select l.tipo,
       count(*)
  from v_ultima_simulacion s
  join linea l
        on l.id_proceso = s.id
 group by l.tipo
 order by 1;

# diferencias de avaluo por tipo
select l.tipo,
       count(*)
  from v_ultima_simulacion s
  join linea l
        on l.id_proceso = s.id
  join linea l0
        on l0.id_proceso = s.id_catastro
       and l0.rol = l.rol
       and l0.tipo = l.tipo
       and l0.num_linea = l.num_linea
       and l0.avaluo <> l.avaluo
 group by l.tipo
 order by 1;

# diferencias de avaluo en lineas de terreno
select count(*) diferencias,
       sum(case when l0.factor_altura <> l.factor_altura then 1 else 0 end) dif_altura,
       sum(case when l0.factor_excepcion <> l.factor_excepcion then 1 else 0 end) dif_excepcion,
       sum(case when l0.factor_frente_fondo <> l.factor_frente_fondo then 1 else 0 end) dif_frente_fondo,
       sum(case when l0.factor_superficie <> l.factor_superficie then 1 else 0 end) dif_superficie,
       sum(case when l0.factor_corrector_terreno <> l.factor_corrector_terreno 
                 and l0.factor_altura = l.factor_altura
                 and l0.factor_excepcion = l.factor_excepcion
                 and l0.factor_frente_fondo = l.factor_frente_fondo
                 and l0.factor_superficie = l.factor_superficie
           then 1 else 0 end) dif_corrector_terreno
  from v_ultima_simulacion s
  join linea l
        on l.id_proceso = s.id
  join linea l0
        on l0.id_proceso = s.id_catastro
       and l0.rol = l.rol
       and l0.tipo = l.tipo
       and l0.num_linea = l.num_linea
       and l0.avaluo <> l.avaluo
 where l.tipo_terreno = 1
 order by 1;

# diferencias de avaluo en lineas de construccion
select count(*) diferencias,
       sum(case when l0.factor_depreciacion <> l.factor_depreciacion then 1 else 0 end) dif_depreciacion
  from v_ultima_simulacion s
  join linea l
        on l.id_proceso = s.id
  join linea l0
        on l0.id_proceso = s.id_catastro
       and l0.rol = l.rol
       and l0.tipo = l.tipo
       and l0.num_linea = l.num_linea
       and l0.avaluo <> l.avaluo
 where l.tipo_construccion = 1
 order by 1;

-- correccion de linea (factor_excepcion 0 -> 1)
update linea
   set factor_excepcion_ext = 1
 where id_proceso = 356
   and cod_excepcion_catastro = '00' 
   and factor_excepcion_catastro = 0;
