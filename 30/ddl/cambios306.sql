insert into av30_catastro.linea (
    id_catastro,
    rol,
    tipo,
    num_linea,
    cod_destino_predio,
    cod_destino,
    superficie,
    cod_exencion,
    ano_construccion,
    cod_clase,
    cod_clase_bak,
    calidad,
    numero_piso,
    cod_condicion,
    sector,
    sector_bak,
    cod_ah,
    frente,
    fondo_ext,
    cod_excepcion,
    factor_altura,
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
    id_catastro,
    rol,
    tipo,
    num_linea,
    cod_destino_predio,
    cod_destino,
    superficie,
    cod_exencion,
    ano_construccion,
    cod_clase,
    cod_clase_bak,
    calidad,
    numero_piso,
    cod_condicion,
    sector,
    sector_bak,
    cod_ah,
    frente,
    fondo_ext,
    cod_excepcion,
    factor_altura,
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
  from av30_catastro.linea_bak
 where id_catastro = 26;

-- 07/04/2026

alter table av30_proceso.eac
    add exencion_habitacional decimal(20),
    add monto_cambio_tasa_habitacional decimal(20),
    add exencion_agricola decimal(20),
    add tasa_habitacional_tramo1 decimal(5,3),
    add tasa_habitacional_tramo2 decimal(5,3),
    add tasa_no_habitacional decimal(5,3),
    add tasa_agricola decimal(5,3);

alter table av30_result.predio 
    add tasa_vig_tramo1 decimal(5,3),
    add tasa_vig_tramo2 decimal(5,3),
    add tasa_sim_tramo1 decimal(5,3),
    add tasa_sim_tramo2 decimal(5,3);

-- 09/04/2026

select cmn.cod_direccion_regional,
       p.cod_comuna,
       p.manzana,
       p.num_predio,
       p.rol,
       l.num_linea,
       coalesce(l.factor_superficie, 1) as factor_superficie_vig,
       coalesce(lt.factor_superficie, 1) as factor_superficie_sim
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.cod_comuna = '04201'
  join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna 
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = p.rol
       and l.tipo = 'TN'
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo 
       and ls.rol = p.rol
       and ls.tipo = 'TN'
       and ls.num_linea = l.num_linea 
  left join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo 
       and lt.rol = p.rol
       and lt.num_linea = l.num_linea 
 where s.eac = '17'
   and s.simulacion = 109
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/sim109_coef_superficie.csv' 
fields terminated by ';' 
 lines terminated by '\n';
