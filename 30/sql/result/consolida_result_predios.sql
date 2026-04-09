delimiter ;

drop procedure if exists avaluo30.consolida_result_predios;
drop procedure if exists avaluo30.consolida_result_predios_comuna;
drop procedure if exists avaluo30.consolida_result_predios_pais;
drop procedure if exists avaluo30.consolida_result_predios_todo;

delimiter //

create 
-- definer = jnavarro 
procedure avaluo30.consolida_result_predios_pais(
    p_id_proceso int
)
modifies sql data
proc_label:
begin
    declare l_cod_comuna varchar(5);
    declare l_done int default false;
    declare l_cur_comuna cursor for
     select codigo
       from av30_general.comuna
      order by 1;
    declare continue handler for not found set l_done = true;

    open l_cur_comuna;
    read_loop: loop
        fetch l_cur_comuna into l_cod_comuna;
        if l_done then
            leave read_loop;
        end if;

        call avaluo30.consolida_result_predios_comuna(p_id_proceso, l_cod_comuna);
        commit;
    end loop;
    
    close l_cur_comuna;
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.consolida_result_predios_comuna(
    p_id_proceso int,
    p_cod_comuna varchar(5)
) modifies sql data
proc_label:
begin
    if avaluo30.tarea_cerrada(p_id_proceso, p_cod_comuna, 'consolida_result_predios') then
        leave proc_label;
    end if;

    call avaluo30.inicia_tarea(p_id_proceso, p_cod_comuna, 'consolida_result_predios');

    drop temporary table if exists tmp_predio_comuna;

    create temporary table tmp_predio_comuna (
        rol varchar(15) not null,
        cod_comuna varchar(5) not null,
        manzana varchar(5) not null,
        num_predio varchar(5) not null,
        rol_padre varchar(15),
        eac_base varchar(10) not null,
        tipo varchar(5) not null,
        tipo_camino varchar(5),
        distancia_a_camino decimal(10,2),
        tiene_bien_comun decimal(1),
        cod_destino varchar(5) not null,
        cod_ubicacion varchar(5),
        superficie decimal(12,2) not null,
        superficie_agregada decimal(12,2) not null,
        ano_vigencia_desde decimal(4,0),
        ano_vigencia_hasta decimal(4,0),
        es_sne decimal(1,0) not null,
        _rol_superficie_maxima varchar(15),
        _num_linea_superficie_maxima decimal(4,0),
        piso_maximo decimal(3,0),
        _piso_maximo_calculado decimal(3,0),
        avaluo_terreno decimal(20,0),
        avaluo_construccion decimal(20,0),
        avaluo decimal(20,0),
        avaluo_exento_dw decimal(20,0),
        moneda_avaluo_exento_dw varchar(10),
        primary key (rol)
    )
    select p.rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           p.rol_padre,
           p.eac_base,
           p.tipo,
           p.tipo_camino,
           p.distancia_a_camino,
           p.tiene_bien_comun,
           p.cod_destino,
           p.cod_ubicacion,
           p.superficie,
           p.superficie_agregada,
           p.ano_vigencia_desde,
           p.ano_vigencia_hasta,
           p.es_sne,
           p._rol_superficie_maxima,
           p._num_linea_superficie_maxima,
           p.piso_maximo,
           p._piso_maximo_calculado,
           p.avaluo_terreno,
           p.avaluo_construccion,
           p.avaluo,
           p.avaluo_exento_dw,
           p.moneda_avaluo_exento_dw
      from av30_proceso.proceso s
      join av30_catastro.predio p
            on p.id_catastro = s.id_catastro
           and p.cod_comuna = p_cod_comuna
     where s.id = p_id_proceso;

    insert into av30_result.predio (
           id_proceso,
           rol_cnp,
           cod_comuna_actual,
           nombre_comuna_actual,
           cod_direccion_regional,
           nombre_direccion_regional,
           manzana_actual,
           num_predio_actual,
           rol_cnp_padre,
           eac_base,
           tipo,
           tipo_camino,
           nombre_camino,
           distancia_a_camino,
           sector,
           cod_clase,
           tiene_bien_comun,
           cod_destino,
           nombre_destino,
           cod_ubicacion_vigente,
           cod_ubicacion_simulacion,
           superficie,
           superficie_agregada,
           ano_vigencia_desde,
           ano_vigencia_hasta,
           ah_vigente,
           ah_simulacion,
           rol_cnp_bc1,
           rol_cnp_bc2,
           es_futuro,
           es_sne,
           rol_superficie_maxima,
           num_linea_superficie_maxima,
           -- factores terreno (de linea de terreno con superficie maxima)
           factor_altura,
           cod_caso_excepcional,
           nombre_caso_excepcional,
           factor_caso_excepcional,
           factor_corrector_terreno,
           factor_frente_fondo,
           factor_guia_terreno,
           factor_superficie,
           -- factor suelo (avaluo agricola), a nivel de predio
           factor_distancia_camino,
           valor_unitario_terreno,
           piso_maximo_catastro,
           piso_maximo_calculado,
           tipo_carta,
           -- muestra
           avaluo_muestra_uf,
           avaluo_muestra_pesos,
           -- avaluo vigente
           avaluo_terreno_vigente,
           avaluo_construccion_vigente,
           avaluo_vigente,
           -- avaluo simulacion
           avaluo_terreno_hijos,
           avaluo_terreno,
           avaluo_construccion_patronal,
           avaluo_construccion_no_patronal,
           avaluo_construccion_hijos,
           avaluo_construccion,
           avaluo_bc1_total,
           factor_prorrateo_bc1,
           avaluo_bc2_total,
           factor_prorrateo_bc2,
           avaluo_bienes_comunes_terreno,
           avaluo_bienes_comunes_construccion,
           avaluo_bienes_comunes,
           avaluo_global,
           factor_avaluo_global,
           avaluo,
           -- avaluo exento vigente
           avaluo_exento_vigente,
           -- avaluo exento simulacion
           cod_exencion,
           ano_exencion,
           factor_exencion,
           fraccion_dfl2,
           factor_dfl2_500,
           avaluo_exento_lineas,
           avaluo_exento_comuna,
           avaluo_exento_destino,
           avaluo_exento_factor,
           avaluo_exento_hijos,
           avaluo_exento_plenos_derechos,
           avaluo_exento,
           tipo_avaluo_exento,
           -- tasas
           tasa_vig_tramo1,
           tasa_vig_tramo2,
           tasa_sim_tramo1,
           tasa_sim_tramo2,
           -- contribucion vigente (cuota semestral)
           cuota_neta_vigente_sin_beneficios,
           cuota_total_vigente,
           -- contribucion simulacion (cuota semestral, valores sin beneficios)
           cuota_neta,
           cuota_adicional,
           sobretasa,
           -- contribucion simulacion (cuota semestral, valores con beneficios de adulto mayor y alza gradual)
           cuota_base,
           cuota_neta_1,
           cuota_adicional_1,
           sobretasa_1,
           cuota_total_1,
           concepto_1,
           cuota_neta_2,
           cuota_adicional_2,
           sobretasa_2,
           cuota_total_2,
           concepto_2,
           cuota_neta_3,
           cuota_adicional_3,
           sobretasa_3,
           cuota_total_3,
           concepto_3,
           cuota_neta_4,
           cuota_adicional_4,
           sobretasa_4,
           cuota_total_4,
           concepto_4,
           cuota_neta_5,
           cuota_adicional_5,
           sobretasa_5,
           cuota_total_5,
           concepto_5,
           cuota_neta_6,
           cuota_adicional_6,
           sobretasa_6,
           cuota_total_6,
           concepto_6,
           cuota_neta_7,
           cuota_adicional_7,
           sobretasa_7,
           cuota_total_7,
           concepto_7,
           cuota_neta_8,
           cuota_adicional_8,
           sobretasa_8,
           cuota_total_8,
           concepto_8
    )
    select s.id,
           p.rol,
           p.cod_comuna,
           cmn.nombre,
           cmn.cod_direccion_regional,
           dr.nombre,
           p.manzana,
           p.num_predio,
           p.rol_padre,
           p.eac_base,
           p.tipo,
           p.tipo_camino,
           tca.nombre nombre_camino,
           p.distancia_a_camino,
           lt.sector,
           lt.cod_clase,
           coalesce(p.tiene_bien_comun, 0),
           p.cod_destino,
           d.nombre nombre_destino,
           p.cod_ubicacion cod_ubicacion_vigente,
           ps.cod_ubicacion,
           p.superficie,
           p.superficie_agregada,
           p.ano_vigencia_desde,
           p.ano_vigencia_hasta,
           lt.cod_ah cod_ah_vigente,
           ls.cod_ah,
           b1.rol rol_bc1,
           b2.rol rol_bc2,
           ps.es_futuro,
           p.es_sne,
           p._rol_superficie_maxima,
           p._num_linea_superficie_maxima,
           lts.factor_altura,
           ls.cod_excepcion as cod_caso_excepcional,
           cex.nombre as nombre_caso_excepcional,
           lts.factor_excepcion as factor_caso_excepcional,
           lts.factor_corrector_terreno,
           lts.factor_frente_fondo,
           lts.factor_guia_terreno,
           lts.factor_superficie,
           -- factor suelo (avaluo agricola), a nivel de predio
           fdc.factor as factor_distancia_camino,
           lts.valor_unitario,
           p.piso_maximo piso_maximo_catastro,
           p._piso_maximo_calculado,
           crt.tipo_carta,
           m.valor avaluo_muestra_uf,
           round(m.valor * uf.valor) avaluo_muestra_pesos,
           case when ps.es_futuro = 1 then 0 else round(p.avaluo_terreno * coalesce(ipc.factor_actualizacion, 1)) end avaluo_terreno_vigente,
           case when ps.es_futuro = 1 then 0 else round(p.avaluo_construccion * coalesce(ipc.factor_actualizacion, 1)) end avaluo_construccion_vigente,
           case when ps.es_futuro = 1 then 0 else round(p.avaluo * coalesce(ipc.factor_actualizacion, 1)) end avaluo_vigente,
           coalesce(a.avaluo_partes_terreno, 0) avaluo_terreno_hijos,
           a.avaluo_terreno,
           coalesce(al.avaluo_construccion_patronal, 0) avaluo_construccion_patronal,
           coalesce(al.avaluo_construccion_no_patronal, 0) avaluo_construccion_no_patronal,
           coalesce(a.avaluo_partes_construccion, 0) avaluo_construccion_hijos,
           a.avaluo_construccion,
           coalesce(b1a.avaluo, 0) avaluo_bc1,
           bc1.factor_prorrateo factor_prorrateo_bc1,
           coalesce(b2a.avaluo, 0) avaluo_bc2,
           bc2.factor_prorrateo factor_prorrateo_bc2,
           coalesce(a.avaluo_bienes_comunes_terreno, 0) avaluo_bc_terreno,
           coalesce(a.avaluo_bienes_comunes_construccion, 0) avaluo_bc_construccion,
           coalesce(a.avaluo_bienes_comunes, 0) avaluo_bc,
           coalesce(a.avaluo_global, 0) avaluo_global,
           a.factor_avaluo_global,
           a.avaluo,
           round(coalesce(p.avaluo_exento_dw, 0) * coalesce(ipce.factor_actualizacion, 1)) avaluo_exento_vigente,
           pef.cod_exencion,
           pef.ano_exencion,
           pef.factor_exencion,
           pef.fraccion_dfl2,
           pef.factor_dfl2_500,
           e.avaluo_exento_linea,
           e.avaluo_exento_comuna,
           e.avaluo_exento_destino,
           e.avaluo_exento_factor,
           e.avaluo_exento_partes,
           e.avaluo_exento_plenos_derechos,
           coalesce(e.avaluo_exento, 0) avaluo_exento,
           e.tipo_avaluo_exento,
           case when eac.serie = 'A'     then eac.tasa_agricola
                when p.cod_destino = 'H' then eac.tasa_habitacional_tramo1
                                         else eac.tasa_no_habitacional 
           end as tasa_vig_tramo1,
           case when eac.serie = 'A'     then eac.tasa_agricola
                when p.cod_destino = 'H' then eac.tasa_habitacional_tramo2
                                         else eac.tasa_no_habitacional 
           end as tasa_vig_tramo2,
           case when eac.serie = 'A'     then et.tasa_agricola
                when p.cod_destino = 'H' then et.tasa_habitacional_tramo1
                                         else et.tasa_no_habitacional 
           end as tasa_sim_tramo1,
           case when eac.serie = 'A'     then et.tasa_agricola
                when p.cod_destino = 'H' then et.tasa_habitacional_tramo2
                                         else et.tasa_no_habitacional 
           end as tasa_sim_tramo2,
           round(coalesce(csb.cuota_sin_alza_gradual, 0) * coalesce(ipccsb.factor_actualizacion, 1)) cuota_neta_vig_sb,
           round(coalesce(cu.total, 0) * coalesce(ipccu.factor_actualizacion, 1)) cuota_total_vig,
           coalesce(net.cuota_semestral, 0) cuota_neta,
           coalesce(cs1.adicional_calc, 0) cuota_adicional,
           coalesce(cs1.sobretasa_calc, 0) sobretasa,
           cb.cuota_base,
           cs1.neta cuota_neta_1,
           cs1.adicional cuota_adicional_1,
           cs1.sobretasa sobretasa_1,
           cs1.total cuota_total_1,
           cs1.concepto concepto_1,
           cs2.neta cuota_neta_2,
           cs2.adicional cuota_adicional_2,
           cs2.sobretasa sobretasa_2,
           cs2.total cuota_total_2,
           cs2.concepto concepto_2,
           cs3.neta cuota_neta_3,
           cs3.adicional cuota_adicional_3,
           cs3.sobretasa sobretasa_3,
           cs3.total cuota_total_3,
           cs3.concepto concepto_3,
           cs4.neta cuota_neta_4,
           cs4.adicional cuota_adicional_4,
           cs4.sobretasa sobretasa_4,
           cs4.total cuota_total_4,
           cs4.concepto concepto_4,
           cs5.neta cuota_neta_5,
           cs5.adicional cuota_adicional_5,
           cs5.sobretasa sobretasa_5,
           cs5.total cuota_total_5,
           cs5.concepto concepto_5,
           cs6.neta cuota_neta_6,
           cs6.adicional cuota_adicional_6,
           cs6.sobretasa sobretasa_6,
           cs6.total cuota_total_6,
           cs6.concepto concepto_6,
           cs7.neta cuota_neta_7,
           cs7.adicional cuota_adicional_7,
           cs7.sobretasa sobretasa_7,
           cs7.total cuota_total_7,
           cs7.concepto concepto_7,
           cs8.neta cuota_neta_8,
           cs8.adicional cuota_adicional_8,
           cs8.sobretasa sobretasa_8,
           cs8.total cuota_total_8,
           cs8.concepto concepto_8
      from av30_proceso.proceso s
      straight_join tmp_predio_comuna p
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso 
      join av30_proceso.eac eac 
            on eac.eac = s.eac
      join av30_general.comuna cmn
            on cmn.codigo = p.cod_comuna
      join av30_general.direccion_regional dr
            on dr.codigo = cmn.cod_direccion_regional
      left join av30_general.destino d
            on d.codigo = p.cod_destino
      left join av30_param_suelo.tipo_camino_map tcm
            on tcm.codigo1 = p.tipo_camino
      left join av30_param_suelo.tipo_camino tca
            on tca.codigo = tcm.codigo2
      join av30_simulacion.exenciones_y_tasas et
            on et.id_proceso = s.id
      join av30_simulacion.predio ps
            on ps.id_proceso = s.id_avaluo
           and ps.rol = p.rol
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo 
           and a.rol = p.rol
      left join av30_simulacion.predio_avaluo_lineas al
            on al.id_proceso = s.id_avaluo
           and al.rol = p.rol
      left join av30_catastro.linea lt -- linea catastro, con superficie maxima
            on lt.id_catastro = s.id_catastro
           and lt.rol = p._rol_superficie_maxima
           and lt.tipo_terreno = 1
           and lt.num_linea = p._num_linea_superficie_maxima
      left join av30_simulacion.linea ls -- linea simulacion, con superficie maxima
            on ls.id_proceso = s.id_avaluo
           and ls.rol = p._rol_superficie_maxima
           and ls.tipo_terreno = 1
           and ls.num_linea = p._num_linea_superficie_maxima
      left join av30_general.caso_excepcional cex
            on cex.codigo = ls.cod_excepcion
      left join av30_simulacion.linea_terreno lts -- linea terreno simulacion, con superficie maxima
            on lts.id_proceso = s.id_avaluo
           and lts.rol = p._rol_superficie_maxima
           and lts.num_linea = p._num_linea_superficie_maxima
      left join av30_simulacion.predio_factor fdc
            on fdc.id_proceso = s.id_avaluo
           and fdc.rol = p.rol
           and fdc.cod_factor = 'RECAM'
      left join av30_catastro.bien_comun bc1
            on bc1.id_catastro = s.id_catastro
           and bc1.rol_predio = p.rol
      left join av30_catastro.predio b1
            on b1.id_catastro = s.id_catastro
           and b1.rol = bc1.rol_bien_comun
           and b1.tipo = 'BC'
      left join av30_simulacion.predio_avaluo b1a
            on b1a.id_proceso = s.id_avaluo
           and b1a.rol = bc1.rol_bien_comun
      left join av30_catastro.bien_comun bc1p
            on bc1p.id_catastro = s.id_catastro
           and bc1p.rol_predio = p.rol
           and bc1p.rol_bien_comun < bc1.rol_bien_comun
      left join av30_catastro.bien_comun bc2
            on bc2.id_catastro = s.id_catastro
           and bc2.rol_predio = p.rol
           and bc2.rol_bien_comun > bc1.rol_bien_comun
      left join av30_catastro.predio b2
            on b2.id_catastro = s.id_catastro
           and b2.rol = bc2.rol_bien_comun
           and b2.tipo = 'BC'
      left join av30_simulacion.predio_avaluo b2a
            on b2a.id_proceso = s.id_avaluo
           and b2a.rol = bc2.rol_bien_comun
      left join av30_catastro.bien_comun bc2p
            on bc2p.id_catastro = s.id_catastro
           and bc2p.rol_predio = p.rol
           and bc2p.rol_bien_comun <> bc1.rol_bien_comun
           and bc2p.rol_bien_comun < bc2.rol_bien_comun
      left join av30_simulacion.predio_avaluo_exento e
            on e.id_proceso = s.id_avaluo 
           and e.rol = p.rol
      left join av30_simulacion.predio_exencion_factor pef 
            on pef.id_proceso = s.id_avaluo 
           and pef.rol = p.rol
      left join av30_catastro.catastro_cuota_sag ccsb
            on ccsb.id_catastro = s.id_catastro 
           and ccsb.activo = 1
      left join av30_catastro.cuota_sag csb
            on csb.id_catastro_cuota_sag = ccsb.id 
           and csb.rol = p.rol
      left join av30_catastro.catastro_cuota cc
            on cc.id_catastro = s.id_catastro 
           and cc.activo = 1
      left join av30_catastro.cuota cu
            on cu.id_catastro_cuota = cc.id  
           and cu.rol = p.rol
      left join av30_simulacion.cuota_base cb
            on cb.id_proceso = s.id
           and cb.rol = p.rol
      left join av30_simulacion.cuota_sag net
            on net.id_proceso = s.id
           and net.rol = p.rol
           and p.tipo not in ('BC', 'PA') -- sobra pero sirve mientras hay datos antiguos en av30_simulacion.cuota_sag
                                          -- para predios BC o PA 
      left join av30_simulacion.cuota_semestral cs1
            on cs1.id_proceso = s.id
           and cs1.rol = p.rol
           and cs1.cuota = 1
      left join av30_simulacion.cuota_semestral cs2
            on cs2.id_proceso = s.id
           and cs2.rol = p.rol
           and cs2.cuota = 2
      left join av30_simulacion.cuota_semestral cs3
            on cs3.id_proceso = s.id
           and cs3.rol = p.rol
           and cs3.cuota = 3
      left join av30_simulacion.cuota_semestral cs4
            on cs4.id_proceso = s.id
           and cs4.rol = p.rol
           and cs4.cuota = 4
      left join av30_simulacion.cuota_semestral cs5
            on cs5.id_proceso = s.id
           and cs5.rol = p.rol
           and cs5.cuota = 5
      left join av30_simulacion.cuota_semestral cs6
            on cs6.id_proceso = s.id
           and cs6.rol = p.rol
           and cs6.cuota = 6
      left join av30_simulacion.cuota_semestral cs7
            on cs7.id_proceso = s.id
           and cs7.rol = p.rol
           and cs7.cuota = 7
      left join av30_simulacion.cuota_semestral cs8
            on cs8.id_proceso = s.id
           and cs8.rol = p.rol
           and cs8.cuota = 8
      left join av30_simulacion.carta crt
            on crt.id_proceso = s.id 
           and crt.rol = p.rol
      left join av30_muestras.muestra m
            on m.rol = p.rol
      left join av30_general.uf uf 
            on uf.semestre = pp.moneda_simulacion 
      left join av30_proceso.eac eab 
            on eab.eac = p.eac_base 
      left join av30_general.cambio_moneda ipc
            on ipc.moneda1 = eab.moneda 
           and ipc.moneda2 = pp.moneda_simulacion
      left join av30_general.cambio_moneda ipce
            on ipce.moneda1 = coalesce(p.moneda_avaluo_exento_dw, eab.moneda) 
           and ipce.moneda2 = pp.moneda_simulacion
      left join av30_general.cambio_moneda ipccsb
            on ipccsb.moneda1 = ccsb.moneda  
           and ipccsb.moneda2 = pp.moneda_simulacion
      left join av30_general.cambio_moneda ipccu
            on ipccu.moneda1 = cc.moneda  
           and ipccu.moneda2 = pp.moneda_simulacion
     where s.id = p_id_proceso
       and bc1p.rol_bien_comun is null
       and bc2p.rol_bien_comun is null;

    drop temporary table if exists tmp_predio_comuna;

    call avaluo30.cierra_tarea(p_id_proceso, p_cod_comuna, 'consolida_result_predios');
end;
//

create 
-- definer = jnavarro 
procedure avaluo30.consolida_result_predios_todo(
    p_id_proceso int
) modifies sql data
proc_label:
begin
    insert into av30_result.predio (
        id_proceso,
        rol_cnp,
        cod_comuna_actual,
        manzana_actual,
        num_predio_actual,
        rol_cnp_padre,
        eac_base,
        tipo,
        tipo_camino,
        distancia_a_camino,
        sector,
        cod_clase,
        tiene_bien_comun,
        cod_destino,
        cod_ubicacion_vigente,
        cod_ubicacion_simulacion,
        superficie,
        superficie_agregada,
        ano_vigencia_desde,
        ano_vigencia_hasta,
        ah_vigente,
        ah_simulacion,
        rol_cnp_bc1,
        rol_cnp_bc2,
        es_futuro,
        es_sne,
        piso_maximo_catastro,
        piso_maximo_calculado,
        tipo_carta,
        -- muestra
        avaluo_muestra_uf,
        avaluo_muestra_pesos,
        -- avaluo vigente
        avaluo_terreno_vigente,
        avaluo_construccion_vigente,
        avaluo_vigente,
        -- avaluo simulacion
        avaluo_terreno_hijos,
        avaluo_terreno,
        avaluo_construccion_patronal,
        avaluo_construccion_no_patronal,
        avaluo_construccion_hijos,
        avaluo_construccion,
        avaluo_bc1_total,
        factor_prorrateo_bc1,
        avaluo_bc2_total,
        factor_prorrateo_bc2,
        avaluo_bienes_comunes_terreno,
        avaluo_bienes_comunes_construccion,
        avaluo_bienes_comunes,
        avaluo_global,
        factor_avaluo_global,
        avaluo,
        -- avaluo exento vigente
        avaluo_exento_vigente,
        -- avaluo exento simulacion
        cod_exencion,
        ano_exencion,
        factor_exencion,
        fraccion_dfl2,
        factor_dfl2_500,
        avaluo_exento_lineas,
        avaluo_exento_comuna,
        avaluo_exento_destino,
        avaluo_exento_factor,
        avaluo_exento_hijos,
        avaluo_exento_plenos_derechos,
        avaluo_exento,
        tipo_avaluo_exento,
        -- contribucion vigente (cuota semestral)
        cuota_neta_vigente_sin_beneficios,
        cuota_total_vigente,
        -- contribucion simulacion (cuota semestral, valores sin beneficios)
        cuota_neta,
        cuota_adicional,
        sobretasa,
        -- contribucion simulacion (cuota semestral, valores con beneficios de adulto mayor y alza gradual)
        cuota_base,
        cuota_neta_1,
        cuota_adicional_1,
        sobretasa_1,
        cuota_total_1,
        concepto_1,
        cuota_neta_2,
        cuota_adicional_2,
        sobretasa_2,
        cuota_total_2,
        concepto_2,
        cuota_neta_3,
        cuota_adicional_3,
        sobretasa_3,
        cuota_total_3,
        concepto_3,
        cuota_neta_4,
        cuota_adicional_4,
        sobretasa_4,
        cuota_total_4,
        concepto_4,
        cuota_neta_5,
        cuota_adicional_5,
        sobretasa_5,
        cuota_total_5,
        concepto_5,
        cuota_neta_6,
        cuota_adicional_6,
        sobretasa_6,
        cuota_total_6,
        concepto_6,
        cuota_neta_7,
        cuota_adicional_7,
        sobretasa_7,
        cuota_total_7,
        concepto_7,
        cuota_neta_8,
        cuota_adicional_8,
        sobretasa_8,
        cuota_total_8,
        concepto_8
    )
    select s.id,
           p.rol,
           p.cod_comuna,
           p.manzana,
           p.num_predio,
           p.rol_padre,
           p.eac_base,
           p.tipo,
           p.tipo_camino,
           p.distancia_a_camino,
           lt.sector,
           lt.cod_clase,
           coalesce(p.tiene_bien_comun, 0),
           p.cod_destino,
           p.cod_ubicacion cod_ubicacion_vigente,
           ps.cod_ubicacion,
           p.superficie,
           p.superficie_agregada,
           p.ano_vigencia_desde,
           p.ano_vigencia_hasta,
           lt.cod_ah cod_ah_vigente,
           lts.cod_ah,
           b1.rol rol_bc1,
           b2.rol rol_bc2,
           ps.es_futuro,
           p.es_sne,
           p.piso_maximo piso_maximo_catastro,
           p._piso_maximo_calculado piso_maximo_calculado,
           crt.tipo_carta,
           m.valor avaluo_muestra_uf,
           round(m.valor * uf.valor) avaluo_muestra_pesos,
           case when ps.es_futuro = 1 then 0 else round(p.avaluo_terreno * coalesce(ipc.factor_actualizacion, 1)) end avaluo_terreno_vigente,
           case when ps.es_futuro = 1 then 0 else round(p.avaluo_construccion * coalesce(ipc.factor_actualizacion, 1)) end avaluo_construccion_vigente,
           case when ps.es_futuro = 1 then 0 else round(p.avaluo * coalesce(ipc.factor_actualizacion, 1)) end avaluo_vigente,
           coalesce(a.avaluo_partes_terreno, 0) avaluo_terreno_hijos,
           a.avaluo_terreno,
           coalesce(al.avaluo_construccion_patronal, 0) avaluo_construccion_patronal,
           coalesce(al.avaluo_construccion_no_patronal, 0) avaluo_construccion_no_patronal,
           coalesce(a.avaluo_partes_construccion, 0) avaluo_construccion_hijos,
           a.avaluo_construccion,
           coalesce(b1a.avaluo, 0) avaluo_bc1,
           bc1.factor_prorrateo factor_prorrateo_bc1,
           coalesce(b2a.avaluo, 0) avaluo_bc2,
           bc2.factor_prorrateo factor_prorrateo_bc2,
           coalesce(a.avaluo_bienes_comunes_terreno, 0) avaluo_bc_terreno,
           coalesce(a.avaluo_bienes_comunes_construccion, 0) avaluo_bc_construccion,
           coalesce(a.avaluo_bienes_comunes, 0) avaluo_bc,
           coalesce(a.avaluo_global, 0) avaluo_global,
           a.factor_avaluo_global,
           a.avaluo,
           round(coalesce(p.avaluo_exento_dw, 0) * coalesce(ipce.factor_actualizacion, 1)) avaluo_exento_vigente,
           pef.cod_exencion,
           pef.ano_exencion,
           pef.factor_exencion,
           pef.fraccion_dfl2,
           pef.factor_dfl2_500,
           e.avaluo_exento_linea,
           e.avaluo_exento_comuna,
           e.avaluo_exento_destino,
           e.avaluo_exento_factor,
           e.avaluo_exento_partes,
           e.avaluo_exento_plenos_derechos,
           coalesce(e.avaluo_exento, 0) avaluo_exento,
           e.tipo_avaluo_exento,
           round(coalesce(csb.cuota_sin_alza_gradual, 0) * coalesce(ipccsb.factor_actualizacion, 1)) cuota_neta_vig_sb,
           round(coalesce(cu.total, 0) * coalesce(ipccu.factor_actualizacion, 1)) cuota_total_vig,
           coalesce(net.cuota_semestral, 0) cuota_neta,
           coalesce(cs1.adicional_calc, 0) cuota_adicional,
           coalesce(cs1.sobretasa_calc, 0) sobretasa,
           cb.cuota_base,
           cs1.neta cuota_neta_1,
           cs1.adicional cuota_adicional_1,
           cs1.sobretasa sobretasa_1,
           cs1.total cuota_total_1,
           cs1.concepto concepto_1,
           cs2.neta cuota_neta_2,
           cs2.adicional cuota_adicional_2,
           cs2.sobretasa sobretasa_2,
           cs2.total cuota_total_2,
           cs2.concepto concepto_2,
           cs3.neta cuota_neta_3,
           cs3.adicional cuota_adicional_3,
           cs3.sobretasa sobretasa_3,
           cs3.total cuota_total_3,
           cs3.concepto concepto_3,
           cs4.neta cuota_neta_4,
           cs4.adicional cuota_adicional_4,
           cs4.sobretasa sobretasa_4,
           cs4.total cuota_total_4,
           cs4.concepto concepto_4,
           cs5.neta cuota_neta_5,
           cs5.adicional cuota_adicional_5,
           cs5.sobretasa sobretasa_5,
           cs5.total cuota_total_5,
           cs5.concepto concepto_5,
           cs6.neta cuota_neta_6,
           cs6.adicional cuota_adicional_6,
           cs6.sobretasa sobretasa_6,
           cs6.total cuota_total_6,
           cs6.concepto concepto_6,
           cs7.neta cuota_neta_7,
           cs7.adicional cuota_adicional_7,
           cs7.sobretasa sobretasa_7,
           cs7.total cuota_total_7,
           cs7.concepto concepto_7,
           cs8.neta cuota_neta_8,
           cs8.adicional cuota_adicional_8,
           cs8.sobretasa sobretasa_8,
           cs8.total cuota_total_8,
           cs8.concepto concepto_8
      from av30_proceso.proceso s
      join av30_proceso.param_proceso pp
            on pp.id = s.id_param_proceso 
      join av30_proceso.eac eac 
            on eac.eac = s.eac
      join av30_catastro.predio p 
            on p.id_catastro = s.id_catastro 
      join av30_simulacion.predio ps
            on ps.id_proceso = s.id_avaluo
           and ps.rol = p.rol
      join av30_simulacion.predio_avaluo a
            on a.id_proceso = s.id_avaluo 
           and a.rol = p.rol
      left join av30_simulacion.predio_avaluo_lineas al
            on al.id_proceso = s.id_avaluo
           and al.rol = p.rol
      left join av30_catastro.linea lt -- linea catastro, con superficie maxima
            on lt.id_catastro = s.id_catastro
           and lt.rol = p._rol_superficie_maxima
           and lt.tipo_terreno = 1
           and lt.num_linea = p._num_linea_superficie_maxima
      left join av30_simulacion.linea lts -- linea simulacion, con superficie maxima
            on lts.id_proceso = s.id_avaluo
           and lts.rol = p._rol_superficie_maxima
           and lts.tipo_terreno = 1
           and lts.num_linea = p._num_linea_superficie_maxima
      left join av30_catastro.bien_comun bc1
            on bc1.id_catastro = s.id_catastro
           and bc1.rol_predio = p.rol
      left join av30_catastro.predio b1
            on b1.id_catastro = s.id_catastro
           and b1.rol = bc1.rol_bien_comun
           and b1.tipo = 'BC'
      left join av30_simulacion.predio_avaluo b1a
            on b1a.id_proceso = s.id_avaluo
           and b1a.rol = bc1.rol_bien_comun
      left join av30_catastro.bien_comun bc1p
            on bc1p.id_catastro = s.id_catastro
           and bc1p.rol_predio = p.rol
           and bc1p.rol_bien_comun < bc1.rol_bien_comun
      left join av30_catastro.bien_comun bc2
            on bc2.id_catastro = s.id_catastro
           and bc2.rol_predio = p.rol
           and bc2.rol_bien_comun > bc1.rol_bien_comun
      left join av30_catastro.predio b2
            on b2.id_catastro = s.id_catastro
           and b2.rol = bc2.rol_bien_comun
           and b2.tipo = 'BC'
      left join av30_simulacion.predio_avaluo b2a
            on b2a.id_proceso = s.id_avaluo
           and b2a.rol = bc2.rol_bien_comun
      left join av30_catastro.bien_comun bc2p
            on bc2p.id_catastro = s.id_catastro
           and bc2p.rol_predio = p.rol
           and bc2p.rol_bien_comun <> bc1.rol_bien_comun
           and bc2p.rol_bien_comun < bc2.rol_bien_comun
      left join av30_simulacion.predio_avaluo_exento e
            on e.id_proceso = s.id_avaluo 
           and e.rol = p.rol
      left join av30_simulacion.predio_exencion_factor pef 
            on pef.id_proceso = s.id_avaluo 
           and pef.rol = p.rol
      left join av30_catastro.catastro_cuota_sag ccsb
            on ccsb.id_catastro = s.id_catastro 
           and ccsb.activo = 1
      left join av30_catastro.cuota_sag csb
            on csb.id_catastro_cuota_sag = ccsb.id 
           and csb.rol = p.rol
      left join av30_catastro.catastro_cuota cc
            on cc.id_catastro = s.id_catastro 
           and cc.activo = 1
      left join av30_catastro.cuota cu
            on cu.id_catastro_cuota = cc.id  
           and cu.rol = p.rol
      left join av30_simulacion.cuota_base cb
            on cb.id_proceso = s.id
           and cb.rol = p.rol
      left join av30_simulacion.cuota_sag net
            on net.id_proceso = s.id
           and net.rol = p.rol
           and p.tipo not in ('BC', 'PA') -- sobra pero sirve mientras hay datos antiguos en av30_simulacion.cuota_sag
                                          -- para predios BC o PA 
      left join av30_simulacion.cuota_semestral cs1
            on cs1.id_proceso = s.id
           and cs1.rol = p.rol
           and cs1.cuota = 1
      left join av30_simulacion.cuota_semestral cs2
            on cs2.id_proceso = s.id
           and cs2.rol = p.rol
           and cs2.cuota = 2
      left join av30_simulacion.cuota_semestral cs3
            on cs3.id_proceso = s.id
           and cs3.rol = p.rol
           and cs3.cuota = 3
      left join av30_simulacion.cuota_semestral cs4
            on cs4.id_proceso = s.id
           and cs4.rol = p.rol
           and cs4.cuota = 4
      left join av30_simulacion.cuota_semestral cs5
            on cs5.id_proceso = s.id
           and cs5.rol = p.rol
           and cs5.cuota = 5
      left join av30_simulacion.cuota_semestral cs6
            on cs6.id_proceso = s.id
           and cs6.rol = p.rol
           and cs6.cuota = 6
      left join av30_simulacion.cuota_semestral cs7
            on cs7.id_proceso = s.id
           and cs7.rol = p.rol
           and cs7.cuota = 7
      left join av30_simulacion.cuota_semestral cs8
            on cs8.id_proceso = s.id
           and cs8.rol = p.rol
           and cs8.cuota = 8
      left join av30_simulacion.carta crt
            on crt.id_proceso = s.id 
           and crt.rol = p.rol
      left join av30_muestras.muestra m
            on m.rol = p.rol
      left join av30_general.uf uf 
            on uf.semestre = pp.moneda_simulacion 
      left join av30_proceso.eac eab 
            on eab.eac = p.eac_base 
      left join av30_general.cambio_moneda ipc
            on ipc.moneda1 = eab.moneda 
           and ipc.moneda2 = pp.moneda_simulacion
      left join av30_general.cambio_moneda ipce
            on ipce.moneda1 = coalesce(p.moneda_avaluo_exento_dw, eab.moneda) 
           and ipce.moneda2 = pp.moneda_simulacion
      left join av30_general.cambio_moneda ipccsb
            on ipccsb.moneda1 = ccsb.moneda  
           and ipccsb.moneda2 = pp.moneda_simulacion
      left join av30_general.cambio_moneda ipccu
            on ipccu.moneda1 = cc.moneda  
           and ipccu.moneda2 = pp.moneda_simulacion
     where s.id = p_id_proceso
       and bc1p.rol_bien_comun is null
       and bc2p.rol_bien_comun is null;
end;
//

delimiter ;
