-- correccion en av30_stage.giro, rol pasa a ser CNP
-- (pendiente corregir de mejor forma, los nombres de las columnas dicen 'actual')
/* ya se corrigio en cat_ins_contribuciones, como corresponde
update av30_stage.giro g
  join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_actual = g.rol
   set g.comuna_actual = substr(rcc.rol_cnp, 1, 5),
       g.manzana_actual = substr(rcc.rol_cnp, 6, 5),
       g.predio_actual = substr(rcc.rol_cnp, 11, 5);
*/

delete from av30_catastro.giro where id_proceso = 212;
delete from av30_catastro.cuota where id_proceso = 212;

-- TODO: transformar rol en CNP!!!!!!!!!!!!!!!!!!!!!!!
-- TODO generalizar IPC en giro!
insert into av30_catastro.cuota (
       id_proceso,
       rol,
       num_cuota,
       neta,
       sobretasa,
       adicional,
       total)
select 212,
       rol,
       1,
       round(1.018 * neta_sem),
       round(1.018 * sobretasa_sem),
       round(1.018 * adicional_sem),
       round(1.018 * (coalesce(neta_sem, 0) + coalesce(sobretasa_sem, 0) + coalesce(adicional_sem, 0)))
  from av30_stage.giro;

-- se copian BC de catastro anterior, no venian...
insert into av30_catastro.predio(
    id_proceso,
    rol,
    cod_comuna,
    manzana,
    num_predio,
    rol_padre,
    direccion,
    propietario,
    direccion_postal,
    cod_comuna_postal,
    cod_postal,
    rut_propietario,
    distancia_camino,
    eac_base,
    tipo,
    tipo_sne,
    tipo_camino,
    distancia_a_camino,
    tiene_bien_comun,
    cod_destino,
    cod_ubicacion,
    superficie,
    superficie_terreno,
    superficie_construccion,
    superficie_partes,
    volumen_construccion,
    ano_vigencia_desde,
    ano_vigencia_hasta,
    piso_maximo,
    otro,
    avaluo_terreno,
    avaluo_construccion,
    avaluo_global,
    avaluo_agroindustrial,
    avaluo_casa_patronal,
    avaluo_obras_complementarias,
    avaluo_redondeo,
    avaluo,
    avaluo_exento_dw,
    moneda_avaluo_exento_dw,
    avaluo_exento,
    anulacion_sobretasa,
    tipo_abandono,
    inicio_sobretasa,
    fin_periodo
)
select 
    212, -- id_proceso
    rol,
    cod_comuna,
    manzana,
    num_predio,
    rol_padre,
    direccion,
    propietario,
    direccion_postal,
    cod_comuna_postal,
    cod_postal,
    rut_propietario,
    distancia_camino,
    eac_base,
    tipo,
    tipo_sne,
    tipo_camino,
    distancia_a_camino,
    tiene_bien_comun,
    cod_destino,
    cod_ubicacion,
    superficie,
    superficie_terreno,
    superficie_construccion,
    superficie_partes,
    volumen_construccion,
    ano_vigencia_desde,
    ano_vigencia_hasta,
    piso_maximo,
    otro,
    avaluo_terreno,
    avaluo_construccion,
    avaluo_global,
    avaluo_agroindustrial,
    avaluo_casa_patronal,
    avaluo_obras_complementarias,
    avaluo_redondeo,
    avaluo,
    avaluo_exento_dw,
    moneda_avaluo_exento_dw,
    avaluo_exento,
    anulacion_sobretasa,
    tipo_abandono,
    inicio_sobretasa,
    fin_periodo
  from av30_catastro.predio
 where id_proceso = 163
   and tipo = 'BC';

-- se copian lineas BC de catastro anterior, no venian...
insert into av30_catastro.linea(
    id_proceso,
    rol,
    tipo,
    num_linea,
    cod_destino_predio,
    cod_destino,
    superficie,
    cod_exencion,
    ano_construccion,
    cod_clase,
    calidad,
    numero_piso,
    cod_condicion,
    sector,
    cod_ah,
    frente,
    fondo_ext,
    cod_excepcion,
    factor_altura,
    factor_ah,
    factor_corrector_terreno,
    factor_excepcion,
    factor_frente_fondo,
    factor_guia_terreno,
    factor_superficie,
    factor_rebaja_camino,
    factor_comuna,
    factor_condicion,
    factor_corrector_comercial,
    factor_depreciacion,
    factor_guia_comercial,
    factor_otros,
    avaluo
    )
select 
    212,
    l.rol,
    l.tipo,
    l.num_linea,
    l.cod_destino_predio,
    l.cod_destino,
    l.superficie,
    l.cod_exencion,
    l.ano_construccion,
    l.cod_clase,
    l.calidad,
    l.numero_piso,
    l.cod_condicion,
    l.sector,
    l.cod_ah,
    l.frente,
    l.fondo_ext,
    l.cod_excepcion,
    l.factor_altura,
    l.factor_ah,
    l.factor_corrector_terreno,
    l.factor_excepcion,
    l.factor_frente_fondo,
    l.factor_guia_terreno,
    l.factor_superficie,
    l.factor_rebaja_camino,
    l.factor_comuna,
    l.factor_condicion,
    l.factor_corrector_comercial,
    l.factor_depreciacion,
    l.factor_guia_comercial,
    l.factor_otros,
    l.avaluo
  from av30_catastro.predio p
  join av30_catastro.linea l
        on l.id_proceso = p.id_proceso 
       and l.rol = p.rol
 where p.id_proceso = 163
   and p.tipo = 'BC';

-- actualiza tipo predio

select s.peac_ind_padre_hijo,
       p.tipo,
       count(*)
  from av30_stage.predio s
  join av30_catastro.predio p
        on p.id_proceso = 212
       and p.rol = s.rol
 group by 1, 2;

select s.peac_ind_copropiedad,
       p.tipo,
       p.tiene_bien_comun,
       count(*)
  from av30_stage.predio s
  join av30_catastro.predio p
        on p.id_proceso = 212
       and p.rol = s.rol
 group by 1, 2, 3;

update av30_catastro.predio 
   set tipo = 'RI'
 where id_proceso = 212;
 
update av30_catastro.predio p
  join av30_stage.predio s
        on s.rol = p.rol
       and s.peac_ind_copropiedad = 'B' 
   set p.tipo = 'BC'
 where p.id_proceso = 212;

-- correcciones catastro SNE
update av30_catastro.predio p 
   set p.tipo = 'BC'
 where p.id_proceso = 212
   and p.rol = '052010046390001';

update av30_catastro.predio p
  join av30_stage.predio s
        on s.rol = p.rol
       and s.peac_ind_copropiedad = 'C' 
   set p.tiene_bien_comun = 1
 where p.id_proceso = 212;

-- correccion de bien comun que quedo adamas como copropiedad
update av30_catastro.predio
   set tiene_bien_comun = null
 where id_proceso = 212
   and rol = '052010046390001'
   and tipo = 'BC'
   and tiene_bien_comun = 1;

update av30_catastro.predio p
  join av30_stage.predio s
        on s.rol = p.rol
       and s.peac_ind_padre_hijo = 'P' 
   set p.tipo = 'RP'
 where p.id_proceso = 212;

update av30_catastro.predio p
  join av30_stage.predio s
        on s.rol = p.rol
       and s.peac_ind_padre_hijo = 'H' 
   set p.tipo = 'PA'
 where p.id_proceso = 212;

-- correccion catastro
update av30_catastro.linea
   set factor_excepcion = null
 where id_proceso = 212
   and factor_excepcion = 0;

-- genera datos en av30_catastro_ext.predio
call cat_ins_predios_ext_pais(212);

-- modificaciones manuales a catastro (id 101) (TODO: automatizar!)

update av30_catastro.predio 
   set avaluo_exento = avaluo_exento_dw 
 where id_proceso = 212
   and coalesce(avaluo_exento_dw, 0) <> coalesce(avaluo_exento, 0)
   and avaluo_exento is null;

insert into av30_catastro.predio_avaluo_ajust (
       id_proceso,
       rol,
       avaluo_terreno,
       avaluo_construccion,
       avaluo,
       avaluo_exento)
select s.id,
       p.rol,
       round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_terreno),
       round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo_construccion),
       round(coalesce(ipc.factor_actualizacion, 1) * p.avaluo),
       round(coalesce(case when p.moneda_avaluo_exento_dw = eac.moneda then 1.0 else ipc_av_ex_vigente.factor_actualizacion end, ipc.factor_actualizacion, 1) * p.avaluo_exento_dw)
  from av30_proceso.proceso s
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_proceso.eac_base
        on eac_base.id_proceso = s.id
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_av_ex_vigente
        on ipc_av_ex_vigente.moneda1 = p.moneda_avaluo_exento_dw
       and ipc_av_ex_vigente.moneda2 = eac.moneda
 where s.id = 212;

insert into av30_catastro.cuota_sag(
    id_proceso,
    rol,
    cuota_sin_alza_gradual
)
select a.id_proceso,
       a.rol,
       round((
           t.tasa1 *
           greatest(0,
                    least(a.avaluo, coalesce(t.avaluo2, a.avaluo))
                    - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo1, 0)))
           + 
           coalesce(t.tasa2, 0) *
           greatest(0,
                    a.avaluo
                    - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo2, a.avaluo)))
           )
           * 0.01 -- tasas son porcentajes (en calculo SAG en simulacion, 
                  -- hay un round luego de esto)
           * 0.5)
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_proceso = s.id
       and p.tipo in ('RI', 'RP')
  join av30_catastro.predio_avaluo_ajust a
        on a.id_proceso = s.id
       and a.rol = p.rol
  join av30_proceso.tasas t
        on t.eac = p.eac_base
       and t.cod_comuna = p.cod_comuna
       and t.cod_destino = p.cod_destino
 where s.id = 212
   and t.tasa1 *
       greatest(0,
                least(a.avaluo, coalesce(t.avaluo2, a.avaluo))
                - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo1, 0)))
       + 
       coalesce(t.tasa2, 0) *
       greatest(0,
                a.avaluo
                - greatest(coalesce(a.avaluo_exento, 0), coalesce(t.avaluo2, a.avaluo)))
       > 0;

-- correcciones catastro agricola
update av30_catastro.predio p
   set p.superficie_terreno = p.superficie_terreno / 10000.0,
       p.superficie = p.superficie / 10000.0
 where p.id_proceso = 184
   and p.rol in ('043030027000551', '063020031200013');
update av30_catastro.linea l
   set l.superficie = l.superficie / 10000.0
 where l.id_proceso = 184
   and l.rol in ('043030027000551', '063020031200013')
   and l.tipo_terreno = 1;

-- 30/01/2024:

-- correccion catastro agricola

update av30_catastro.linea
   set sector = '1'
 where id_proceso = 227
   and rol in (-- '071080063300079',
               '073100026200029',
               -- '084090264100037',
               '103030115300291'
               '103040125600219',
               '103040125600220',
               '104040017200338',
               '104060121500130')
   and tipo_terreno = 1
   and num_linea = 1;

update av30_catastro.linea
   set cod_clase = '6'
 where id_proceso = 227
   and rol in ('073100026200029',
               '103030115300291')
   and tipo_terreno = 1
   and num_linea = 1;

update av30_catastro.linea
   set cod_clase = '3'
 where id_proceso = 227
   and rol in ('103040125600219',
               '103040125600220')
   and tipo_terreno = 1
   and num_linea = 1;

update av30_catastro.linea
   set cod_clase = '4'
 where id_proceso = 227
   and rol in ('104040017200338',
               '104060121500130')
   and tipo_terreno = 1
   and num_linea = 1;
