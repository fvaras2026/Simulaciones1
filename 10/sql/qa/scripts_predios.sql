        insert into sim_predio_comp(
            id_simulacion_1,
            id_simulacion_2,
            rol,
            rol_actual,
            tipo,
            cod_comuna,
            cod_comuna_actual,
            cod_destino,

            tasa_menor_vigente,
            tasa_mayor_vigente,
            tasa_menor,
            tasa_mayor,
            avaluo_cambio_tasa_vigente,
            avaluo_cambio_tasa,
            factor_actualizacion,
            avaluo_vigente_1,
            avaluo_vigente_2,
            avaluo_1,
            avaluo_2,
            avaluo_exento_vigente_1,
            avaluo_exento_vigente_2,
            avaluo_exento_1,
            avaluo_exento_2,
           
            factores_iguales)

        select 
            p_id_simulacion_1,
            p_id_simulacion_2,
            p1.rol,
            p1.rol_actual,
            p1.tipo,
            p1.cod_comuna,
            p1.cod_comuna_actual,
            p1.cod_destino,

            p1.tasa_menor_anterior,
            p1.tasa_mayor_anterior,
            p1.tasa_menor,
            p1.tasa_mayor,
            s.avaluo_cambio_tasa_anterior,
            s.avaluo_cambio_tasa,
            e.factor_actualizacion,
            p1.avaluo_total_anterior,
            p2.avaluo_total_anterior,
            p1.avaluo_total,
            p2.avaluo_total,
            p1.avaluo_exento_anterior_ajustado,
            p2.avaluo_exento_anterior_ajustado,
            p1.avaluo_exento,
            p2.avaluo_exento,

            case when count(l.rol) > 0 then 0 else 1 end
            
          from sim_predio p1
          join simulacion s
                on s.id = p1.id_simulacion
          join eac_base e
                on e.eac = s.eac
               and e.eac_base = p1.eac_base
          join sim_predio p2
                on p2.id_simulacion = p_id_simulacion_2
               and p2.rol = p1.rol
          left join sim_linea_comp l
                on l.id_simulacion_1 = p_id_simulacion_1
               and l.id_simulacion_2 = p_id_simulacion_2
               and l.rol = p1.rol
               and l.factores_iguales = 0
         where p1.id_simulacion = p_id_simulacion_1
           and p1.cod_comuna = p_cod_comuna
           and p1.ano_vigencia_desde < 2022 -- eac.ano
           -- and p1.tipo not in ('BC', 'PA')
         group by 
            p_id_simulacion_1,
            p_id_simulacion_2,
            p1.rol,
            p1.rol_actual,
            p1.tipo,
            p1.cod_comuna,
            p1.cod_comuna_actual,
            p1.cod_destino,

            p1.tasa_menor_anterior,
            p1.tasa_mayor_anterior,
            p1.tasa_menor,
            p1.tasa_mayor,
            s.avaluo_cambio_tasa_anterior,
            s.avaluo_cambio_tasa,
            e.factor_actualizacion,
            p1.avaluo_total_anterior,
            p2.avaluo_total_anterior,
            p1.avaluo_total,
            p2.avaluo_total,
            p1.avaluo_exento_anterior_ajustado,
            p2.avaluo_exento_anterior_ajustado,
            p1.avaluo_exento,
            p2.avaluo_exento;

        update sim_predio_comp
           set situacion_avaluo = 'iguales'
         where id_simulacion_1 = p_id_simulacion_1
           and id_simulacion_2 = p_id_simulacion_2
           and cod_comuna = p_cod_comuna
           and avaluo_1 = avaluo_2;


select *
  from log
 order by id desc;

select *
  from sim_predio_comp;

select rol, rol_actual
  from sim_predio p
 where id_simulacion = 42
   and rol = '122050605000016';
  
select *
  from sim_predio_compuesto p
 where id_simulacion = 42
   and rol_predio = '122050605000016';

select *
  from simulacion
 order by id desc;
 
select situacion, count(*)
  from diferencia
 group by situacion
 order by 1;
 
select rol,
       avaluo_1,
       avaluo_2,
       avaluo_1 / avaluo_2
  from sim_predio_comp;
  
select i.rol,
       a.avaluo_lineas_terreno terreno_ava,
       i.avaluo_lineas_terreno terreno_inf,
       a.avaluo_lineas_terreno / i.avaluo_lineas_terreno razon_terreno,
       a.avaluo_lineas_construccion construccion_ava,
       i.avaluo_lineas_construccion construccion_inf,
       a.avaluo_lineas_construccion / i.avaluo_lineas_construccion razon_construccion
  from sim_predio i
  join sim_predio a on a.id_simulacion = 42 and a.rol = i.rol
 where i.id_simulacion = 40
   and i.cod_comuna = '03201';
   
select *
  from log
 order by id desc;
 
select *
  from sim_predio p
 where p.id_simulacion = 42
   and p.tipo = 'RP';
   
select *
  from stg_predio
 where rol in ('011010006200018', '011010005370003', '011010005370004', '011010005370005');

select de_eac_padre, count(*)
  from stg_predio
 group by de_eac_padre
 order by 1;

select count(*)
  from stg_predio
 where de_eac_padre = '00';
  
-- de_ind_es_bcm:    'S', 'N'
-- de_ind_prd_padre: 'S', 'N'

select de_ind_es_bcm, count(*) from stg_predio group by de_ind_es_bcm;


select tipo from sim_predio where id_simulacion = 42 and rol = '023010093200009'; -- BC
select de_ind_es_bcm from stg_predio where rol = '023010093200009';               -- N

update sim_predio p
  join stg_predio s on s.rol = p.rol and de_ind_es_bcm = 'S'
   set p.tipo = 'BC' 
 where p.id_simulacion = 42;
 
select tipo from sim_predio where id_simulacion = 42 and rol = '053020302100250'; -- CO
select de_ind_tiene_bcm from stg_predio where rol = '053020302100250';            -- N

select tipo from sim_predio where id_simulacion = 42 and rol = '122050501100095'; -- RP
select de_ind_prd_padre from stg_predio where rol = '122050501100095';            -- N

update sim_predio p
  join stg_predio s on s.rol = p.rol and de_ind_prd_padre = 'S'
   set p.tipo = 'RP' 
 where p.id_simulacion = 42;
 
update sim_predio p
  join stg_predio s on s.rol = p.rol and s.de_eac_padre <> '00'
   set p.tipo = 'PA' 
 where p.id_simulacion = 42
   and p.tipo = 'RI';
 
select tipo from sim_predio where id_simulacion = 42 and rol = '021010009900043'; -- RI
select de_ind_tiene_bcm from stg_predio where rol = '021010009900043';            -- S

update sim_predio p
  join stg_predio s on s.rol = p.rol and s.de_ind_tiene_bcm = 'S'
   set p.tiene_bien_comun = 1 
 where p.id_simulacion = 42;

select tipo, count(*) from sim_predio where id_simulacion = 42 group by tipo order by tipo;
-- BC:    34.855
-- CO: 2.835.043
-- PA:     6.093
-- RI: 4.719.466
-- RP:     1.658

    update sim_linea lin
      join sim_predio pre
            on pre.id_simulacion = 42
           and pre.rol = lin.rol
      join simulacion sim
            on sim.id = 42
      left join area_homogenea aho
            on aho.id_simulacion = 42
           and aho.cod_comuna = pre.cod_comuna_actual
           and aho.cod_ah = lin.cod_ah
       set lin.factor_comuna_ah  = coalesce(aho.factor, 1),
           lin.valor_unitario    = round(round(aho.valor_uf * coalesce(aho.factor, 1) * sim.factor_linea_terreno * sim.uf) * sim.ipc_desde_creacion)
     where lin.id_simulacion = 42
       and lin.tipo_terreno = 1;

truncate table sim_linea_comp;

select num_linea, factor_frente_fondo
  from sim_linea
 where id_simulacion = 42
   and rol = '053030002400062'
   and tipo_terreno = 1;
   
select tipo,
       tiene_bien_comun
  from sim_predio
 where id_simulacion = 42
   and rol = '053030002400062';