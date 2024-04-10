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

-- 2024/04/03:

-- correcciones catastro SNE
select p.rol, y.tipo, p.tipo
  from av30_catastro.y_predio y
  join av30_catastro.predio p
        on p.id_catastro = 2
       and p.rol = y.rol
 where y.id_proceso = 245
   and y.rol = '052010046390001';
update av30_catastro.predio p 
   set p.tipo = 'BC'
 where p.id_catastro = 2
   and p.rol = '052010046390001';

update av30_catastro.predio p
  join av30_stage.predio s
        on s.rol = p.rol
       and s.peac_ind_copropiedad = 'C' 
   set p.tiene_bien_comun = 1
 where p.id_catastro = 2
   and coalesce(p.tiene_bien_comun, 0) <> 1;

-- correccion de bien comun que quedo adamas como copropiedad
update av30_catastro.predio
   set tiene_bien_comun = null
 where id_catastro = 2
   and rol = '052010046390001'
   and tipo = 'BC'
   and tiene_bien_comun = 1;

update av30_catastro.predio p
  join av30_stage.predio s
        on s.rol = p.rol
       and s.peac_ind_padre_hijo = 'P' 
   set p.tipo = 'RP'
 where p.id_catastro = 2;

update av30_catastro.predio p
  join av30_stage.predio s
        on s.rol = p.rol
       and s.peac_ind_padre_hijo = 'H' 
   set p.tipo = 'PA'
 where p.id_catastro = 2;

-- correccion catastro (automatizado, revisar)
update av30_catastro.linea
   set factor_excepcion = null
 where id_catastro = 2
   and factor_excepcion = 0;

-- TODO: refactoring de determinacion tipo SNE
update av30_catastro.predio p 
  join av30_catastro.y_predio y
        on y.id_proceso = 245
       and y.rol = p.rol
   set p.tipo_sne = y.tipo_sne 
 where p.id_catastro = 2;

update av30_catastro.predio 
   set avaluo_exento = avaluo_exento_dw 
 where id_catastro = 2
   and coalesce(avaluo_exento_dw, 0) <> coalesce(avaluo_exento, 0)
   and avaluo_exento is null;

-- genera datos en av30_catastro_ext.predio
call cat_ins_predios_ext_pais(212);

-- para chequear que los predios se generaron igual que en catastros anteriores:
select /* p.rol,
       p.tipo,
       y.tipo_sne ,
       p.tipo_sne */
       count(*)
  from av30_catastro.y_predio y
  join av30_catastro.predio p
        on p.id_catastro = 2
       and p.rol = y.rol
       and p.cod_comuna = y.cod_comuna 
       and p.manzana = y.manzana 
       and p.num_predio = y.num_predio 
       and p.rol_padre <=> y.rol_padre 
       and p.direccion <=> y.direccion 
       and p.direccion_postal <=> y.direccion_postal 
       and p.cod_comuna_postal <=> y.cod_comuna_postal 
       and p.cod_postal <=> y.cod_postal 
       and p.rut_propietario <=> y.rut_propietario 
       and p.eac_base = y.eac_base 
       and p.tipo <=> y.tipo
       and p.tipo_sne <=> y.tipo_sne
       and p.tipo_camino <=> y.tipo_camino 
       and p.distancia_a_camino <=> y.distancia_a_camino 
       and p.tiene_bien_comun <=> y.tiene_bien_comun
       and p.cod_destino <=> y.cod_destino 
       and p.cod_ubicacion <=> y.cod_ubicacion 
       and p.superficie <=> y.superficie 
       and p.superficie_terreno  <=> y.superficie_terreno  
       and p.superficie_construccion  <=> y.superficie_construccion  
       and p.superficie_partes  <=> y.superficie_partes 
       and p.volumen_construccion <=> y.volumen_construccion 
       and p.ano_vigencia_desde <=> y.ano_vigencia_desde 
       and p.ano_vigencia_hasta  <=> y.ano_vigencia_hasta 
       and p.piso_maximo <=> y.piso_maximo 
       and p.otro <=> y.otro 
       and p.avaluo_terreno <=> y.avaluo_terreno 
       and p.avaluo_construccion <=> y.avaluo_construccion 
       and p.avaluo_agroindustrial <=> y.avaluo_agroindustrial 
       and p.avaluo_casa_patronal <=> y.avaluo_casa_patronal 
       and p.avaluo_obras_complementarias <=> y.avaluo_obras_complementarias 
       and p.avaluo_redondeo <=> y.avaluo_redondeo 
       and p.avaluo <=> y.avaluo
       and p.avaluo_exento_dw <=> y.avaluo_exento_dw 
       and p.moneda_avaluo_exento_dw <=> y.moneda_avaluo_exento_dw 
       and p.avaluo_exento <=> y.avaluo_exento 
       and p.anulacion_sobretasa <=> y.anulacion_sobretasa 
       and p.tipo_abandono <=> y.tipo_abandono 
       and p.inicio_sobretasa <=> y.inicio_sobretasa 
       and p.fin_periodo <=> y.fin_periodo 
       and p.eliminado <=> y.eliminado 
       and p.fecha_eliminacion <=> y.fecha_eliminacion 
       and p.cod_comuna_cnp <=> y.cod_comuna_cnp 
       and p.manzana_cnp <=> y.manzana_cnp 
       and p.num_predio_cnp <=> y.num_predio_cnp 
       and p.superficie_agregada <=> y.superficie_agregada 
       and p.rut_propietario_num <=> y.rut_propietario_num 
       and p.rut_propietario_dv <=> y.rut_propietario_dv
       and p.tipo_sne_carta <=> y.tipo_sne_carta 
 where y.id_proceso = 245
 limit 20;

-- para chequear que las exenciones se generaron igual que en catastros anteriores:
select /* p.rol,
       p.tipo,
       y.tipo_sne ,
       p.tipo_sne */
       count(*)
  from av30_catastro.y_predio_exencion y
  join av30_catastro.predio_exencion p
        on p.id_catastro = 2
       and p.rol = y.rol
       and p.numero = y.numero 
       and p.cod_exencion <=> y.cod_exencion 
       and p.ano_exencion <=> y.ano_exencion 
       and p.factor_exencion <=> y.factor_exencion 
 where y.id_proceso = 245;

-- para chequear que las lineas se generaron igual que en catastros anteriores:
select /* p.rol,
       p.tipo,
       y.tipo_sne ,
       p.tipo_sne */
       count(*)
  from av30_catastro.y_linea y
  join av30_catastro.linea l  
        on l.id_catastro = 2
       and l.rol = y.rol
       and l.tipo = y.tipo
       and l.num_linea = y.num_linea 
       and l.cod_destino_predio <=> y.cod_destino_predio 
       and l.cod_destino <=> y.cod_destino 
       and l.superficie <=> y.superficie 
       and l.cod_exencion <=> y.cod_exencion 
       and l.ano_construccion <=> y.ano_construccion 
       and l.cod_clase <=> y.cod_clase 
       and l.calidad <=> y.calidad 
       and l.numero_piso <=> y.numero_piso 
       and l.cod_condicion <=> y.cod_condicion 
       and l.sector <=> y.sector 
       and l.cod_ah <=> y.cod_ah 
       and l.frente <=> y.frente 
       and l.fondo_ext <=> y.fondo_ext 
       and l.cod_excepcion <=> y.cod_excepcion 
       and l.factor_altura <=> y.factor_altura 
       and l.factor_ah <=> y.factor_ah 
       and l.factor_corrector_terreno <=> y.factor_corrector_terreno 
       and l.factor_excepcion <=> y.factor_excepcion 
       and l.factor_frente_fondo <=> y.factor_frente_fondo 
       and l.factor_guia_terreno <=> y.factor_guia_terreno 
       and l.factor_superficie <=> y.factor_superficie 
       and l.factor_rebaja_camino <=> y.factor_rebaja_camino 
       and l.factor_comuna <=> y.factor_comuna 
       and l.factor_condicion <=> y.factor_condicion 
       and l.factor_corrector_comercial <=> y.factor_corrector_comercial 
       and l.factor_depreciacion <=> y.factor_depreciacion 
       and l.factor_guia_comercial <=> y.factor_guia_comercial 
       and l.factor_otros <=> y.factor_otros 
       and l.avaluo <=> y.avaluo
 where y.id_proceso = 245
 limit 20;

-- para chequear que los BC se generaron igual que en catastros anteriores:
select /* p.rol,
       p.tipo,
       y.tipo_sne ,
       p.tipo_sne */
       count(*)
  from av30_catastro.y_bien_comun y
  join av30_catastro.bien_comun b
        on b.id_catastro = 2
       and b.rol_predio = y.rol_predio 
       and b.rol_bien_comun = y.rol_bien_comun 
       and b.factor_prorrateo = y.factor_prorrateo 
 where y.id_proceso = 245
 limit 20;

-- 2024/04/04

-- para chequear que av30_catastro_ext.predio se genero igual que en catastros anteriores:
select count(*)
  from av30_catastro_ext.y_predio y
  join av30_catastro_ext.predio p 
        on p.id_catastro = 2
       and p.rol = y.rol
       and p.sector <=> y.sector
       and p.cod_clase <=> y.cod_clase 
       and p.num_lineas_terreno <=> y.num_lineas_terreno 
       and p.num_lineas_construccion <=> y.num_lineas_construccion 
       and p.num_bienes_comunes <=> y.num_bienes_comunes 
       and p.num_partes <=> y.num_partes 
       and p.cod_ah <=> y.cod_ah 
       and p.cod_excepcion <=> y.cod_excepcion 
       and p.factor_ah <=> y.factor_ah 
       and p.factor_altura <=> y.factor_altura 
       and p.factor_comuna <=> y.factor_comuna 
       and p.factor_corrector_terreno <=> y.factor_corrector_terreno 
       and p.factor_excepcion <=> y.factor_excepcion 
       and p.factor_frente_fondo <=> y.factor_frente_fondo 
       and p.factor_guia_terreno <=> y.factor_guia_terreno 
       and p.factor_rebaja_camino <=> y.factor_rebaja_camino 
       and p.factor_superficie <=> y.factor_superficie 
 where y.id_proceso = 245 
 limit 20;

-- para chequear que av30_catastro.cuota_sag se genero igual que predio_avaluo_ajust:
select /* y.rol,
       y.avaluo_terreno,
       cs.avaluo_terreno */
       count(*) 
  from av30_proceso.proceso s
  join av30_catastro.y_predio_avaluo_ajust y
        on y.id_proceso = s.id_catastro 
  join av30_catastro.catastro c
        on c.id = 2
  join av30_catastro.catastro_cuota_sag ccs 
        on ccs.id_catastro = c.id
  join av30_catastro.cuota_sag cs 
        on cs.id_catastro_cuota_sag = ccs.id
       and cs.rol = y.rol
       and cs.avaluo_terreno <=> y.avaluo_terreno 
       and cs.avaluo_construccion <=> y.avaluo_construccion 
       and cs.avaluo <=> y.avaluo
       and cs.avaluo_exento <=> y.avaluo_exento 
 where s.id = 353
 limit 20;

-- para chequear que av30_catastro.cuota_sag se genero igual que en catastros anteriores:
select /* y.rol,
       y.avaluo_terreno,
       cs.avaluo_terreno */
       count(*) 
  from av30_proceso.proceso s
  join av30_catastro.y_cuota_sag y
        on y.id_proceso = s.id_catastro 
  join av30_catastro.catastro c
        on c.id = 2
  join av30_catastro.catastro_cuota_sag ccs 
        on ccs.id_catastro = c.id
  join av30_catastro.cuota_sag cs 
        on cs.id_catastro_cuota_sag = ccs.id
       and cs.rol = y.rol
       and cs.cuota_sin_alza_gradual <=> y.cuota_sin_alza_gradual 
 where s.id = 353
 limit 20;

-- para chequear av30_catastro.cuota_sag:
select /* y.rol,
       y.avaluo_terreno,
       cs.avaluo_terreno */
       count(*) 
  from av30_proceso.proceso s
  join av30_catastro.y_predio_avaluo_ajust y
        on y.id_proceso = s.id_catastro 
  left join av30_catastro.y_cuota_sag yc
        on yc.id_proceso = s.id_catastro 
       and yc.rol = y.rol 
  join av30_catastro.catastro c
        on c.id = 9
  join av30_catastro.catastro_cuota_sag ccs 
        on ccs.id_catastro = c.id
  join av30_catastro.cuota_sag cs 
        on cs.id_catastro_cuota_sag = ccs.id
       and cs.rol = y.rol
       and cs.avaluo_terreno <=> y.avaluo_terreno 
       and cs.avaluo_construccion <=> y.avaluo_construccion 
       and cs.avaluo <=> y.avaluo
       and cs.avaluo_exento <=> y.avaluo_exento 
       and coalesce(yc.cuota_sin_alza_gradual, 0) = coalesce(cs.cuota_sin_alza_gradual, 0)
 where s.id = 354
 limit 20;

-- para chequear que av30_catastro.cuota_sag de BC e hijos tienen cuota 0:
select count(*), sum(cs.cuota_sin_alza_gradual)
  from av30_catastro.catastro c
  join av30_catastro.catastro_cuota_sag ccs 
        on ccs.id_catastro = c.id
  join av30_catastro.cuota_sag cs 
        on cs.id_catastro_cuota_sag = ccs.id
  join av30_proceso.proceso s
        on s.id = 353
  left join av30_catastro.y_cuota_sag y
        on y.id_proceso = s.id_catastro 
       and y.rol = cs.rol
 where c.id = 2
   and y.rol is null;

-- para chequear que av30_catastro.cuota se genero igual que en catastros anteriores:
select count(*) 
  from av30_catastro.y_cuota y
  join av30_catastro.catastro_cuota cc
        on cc.id_catastro = 9
  join av30_catastro.cuota c
        on c.id_catastro_cuota = cc.id
       and c.rol = y.rol 
       and c.num_cuota = y.num_cuota 
       and c.neta <=> y.neta
       and c.sobretasa <=> y.sobretasa 
       and c.adicional <=> y.adicional 
       and c.total <=> y.total 
 where id_proceso = 245
 limit 20;

-- comparacion de lineas en catastro
select id_catastro,
       count(*),
       sum(num_linea),
       sum(superficie),
       sum(cast(cod_exencion as unsigned)) as cod_exencion,
       sum(ano_construccion),
       sum(calidad),
       sum(numero_piso),
       sum(cast(cod_condicion as unsigned)) as cod_condicion,
       sum(cast(sector as unsigned)) as sector,
       sum(frente),
       sum(fondo_ext),
       sum(cast(cod_excepcion as unsigned)) as cod_execpcion,
       sum(factor_altura),
       sum(factor_ah),
       sum(factor_corrector_terreno),
       sum(factor_excepcion),
       sum(factor_frente_fondo),
       sum(factor_guia_terreno),
       sum(factor_superficie),
       sum(factor_rebaja_camino),
       sum(factor_comuna),
       sum(factor_condicion),
       sum(factor_corrector_comercial),
       sum(factor_depreciacion),
       sum(factor_guia_comercial),
       sum(factor_otros),
       sum(avaluo),
       sum(tipo_construccion),
       sum(tipo_terreno),
       sum(fondo),
       sum(cuoc_frente_fondo)
  from av30_catastro.linea
 group by 1
 order by 1
 limit 20;

-- comparacion de predios en catastro
select id_catastro,
       count(*),
       sum(cast(rol as unsigned)) rol,
       sum(cast(rol_padre as unsigned)) rol_padre,
       sum(cast(eac_base as unsigned)) eac_base,
       sum(cast(distancia_a_camino as unsigned)) distancia_a_camino,
       sum(cast(tiene_bien_comun as unsigned)) tiene_bien_comun,
       sum(superficie),
       sum(superficie_terreno),
       sum(superficie_construccion),
       sum(superficie_partes),
       sum(volumen_construccion),
       sum(ano_vigencia_desde),
       sum(ano_vigencia_hasta),
       sum(piso_maximo),
       sum(avaluo_terreno),
       sum(avaluo_construccion),
       sum(avaluo_global),
       sum(avaluo_agroindustrial),
       sum(avaluo_casa_patronal),
       sum(avaluo_obras_complementarias),
       sum(avaluo_redondeo),
       sum(avaluo),
       sum(avaluo_exento_dw),
       sum(moneda_avaluo_exento_dw),
       sum(avaluo_exento),
       sum(inicio_sobretasa),
       sum(fin_periodo),
       sum(superficie_agregada),
       sum(es_sne)
  from av30_catastro.predio
 group by 1
 order by 1
 limit 20;

-- comparacion de av30_catastro_ext.predio
select id_catastro,
       count(*),
       sum(num_lineas_terreno),
       sum(num_lineas_construccion),
       sum(num_bienes_comunes),
       sum(num_partes),
       sum(cast(cod_excepcion as unsigned)),
       sum(factor_ah),
       sum(factor_altura),
       sum(factor_comuna),
       sum(factor_corrector_terreno),
       sum(factor_excepcion),
       sum(factor_frente_fondo),
       sum(factor_guia_terreno),
       sum(factor_rebaja_camino),
       sum(factor_superficie)
  from av30_catastro_ext.predio
 group by 1
 order by 1
 limit 20;
 