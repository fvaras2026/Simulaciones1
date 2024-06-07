-- reavinf_ins_contribuciones: insert contribuciones (reavaluo informatica)

insert into av30_simulacion.cuota_base (
       id_proceso,
       rol,
       es_futuro,
       avaluo_anterior_moneda_eac,
       avaluo_exento_anterior_moneda_eac,
       avaluo_moneda_eac,
       avaluo_exento_moneda_eac,
       avaluo_anterior,
       avaluo_exento_anterior,
       cuota_comparacion,
       cuota_base_calc,
       avaluo,
       avaluo_exento,
       piso_avaluo_tasa1,
       tasa1,
       piso_avaluo_tasa2,
       tasa2,
       parte1,
       parte2
)
select s.id,
       c.rol,
       case when p.ano_vigencia_desde < eac.ano then 0 else 1 end,
       c.pre_avl_total,
       c.pre_avl_exento,
       c.reav_avl_total,
       c.reav_avl_exento,
       c.pre_avl_total,
       c.pre_avl_exento_ajustado,
       c.cuota_comparacion,
       c.cuota_base,
       c.reav_avl_total,
       c.reav_avl_exento,
       0,
       0,
       0,
       0,
       0,
       0
  from av30_stage.brmaecontot c
  join av30_proceso.proceso s -- simulacion reavaluo
        on s.id = 360
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_catastro.predio P
        on p.id_catastro = s.id_catastro
       and p.rol = c.rol;

insert into av30_simulacion.cuota_semestral (
       id_proceso,
       rol,
       es_futuro,
       ano_eac,
       cuota,
       concepto_ext,
       sin_alza_gradual,
       neta_calc,
       adicional_calc,
       sobretasa_calc,
       neta_bam
)
select s.id,
       c.rol,
       case when p.ano_vigencia_desde < eac.ano then 0 else 1 end,
       eac.ano,
       1,
       c.reav1_concepto,
       c.reav1_sin_alza_gradual,
       case when c.reav1_concepto = '4' then c.reav2_neta else c.reav1_neta end,
       c.reav1_adicional,
       c.reav1_sobretasa,
       case when c.reav1_concepto = '4' then c.contribucion_con_bam else null end
  from av30_stage.brmaecontot c
  join av30_proceso.proceso s -- simulacion reavaluo
        on s.id = 360
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_catastro.predio P
        on p.id_catastro = s.id_catastro
       and p.rol = c.rol;

insert into av30_simulacion.cuota_semestral (
       id_proceso,
       rol,
       es_futuro,
       ano_eac,
       cuota,
       concepto_ext,
       sin_alza_gradual,
       neta_calc,
       adicional_calc,
       sobretasa_calc,
       neta_bam
)
select s.id,
       c.rol,
       case when p.ano_vigencia_desde < eac.ano then 0 else 1 end,
       eac.ano,
       2,
       c.reav2_concepto,
       c.reav2_sin_alza_gradual,
       c.reav2_neta,
       c.reav2_adicional,
       c.reav2_sobretasa,
       case when c.reav2_concepto = '4' then c.contribucion_con_bam else null end
  from av30_stage.brmaecontot c
  join av30_proceso.proceso s -- simulacion reavaluo
        on s.id = 360
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_catastro.predio P
        on p.id_catastro = s.id_catastro
       and p.rol = c.rol;

-- revision diferencias en concepto (que es calculado en cuota_semestral)
select b.rol,
       b.reav1_neta,
       b.reav2_neta,
       c.neta_calc,
       c.neta,
       b.reav1_total,
       c.total,
       b.reav1_concepto,
       c.concepto 
  from av30_stage.brmaecontot b
  join av30_simulacion.cuota_semestral c
        on c.id_proceso = 360
       and c.rol = b.rol 
       and c.cuota = 1
       and c.concepto != b.reav1_concepto;

-- revision diferencias en concepto (que es calculado en cuota_semestral), cuota 2
select b.rol,
       b.reav1_sin_alza_gradual,
       b.reav1_neta,
       b.reav2_neta,
       b.reav2_neta / b.reav1_neta as increm,
       c.neta_calc,
       c.neta,
       b.reav2_total,
       c.total,
       b.reav2_concepto,
       c.concepto 
  from av30_stage.brmaecontot b
  join av30_simulacion.cuota_semestral c
        on c.id_proceso = 360
       and c.rol = b.rol 
       and c.cuota = 2
       and c.concepto != b.reav2_concepto 
 limit 40;


/*
use avaluo20;

delimiter ;
drop procedure if exists reavinf_ins_contribuciones;

delimiter //
create 
-- definer = jnavarro 
procedure reavinf_ins_contribuciones(
    p_id_proceso int,
    p_cod_comuna varchar(5)
)
modifies sql data
proc_label:
begin
    if tarea_cerrada(p_id_proceso, p_cod_comuna, 'reavinf_ins_contribuciones') then
        leave proc_label;
    end if;

    call inicia_tarea(p_id_proceso, p_cod_comuna, 'reavinf_ins_contribuciones');

    insert into avaluo20.contribucion(
           id_proceso,
           rol,
           cod_comuna,
           manzana,
           num_predio,
           ano_vigencia_desde,
           cod_destino,
           avaluo_total_anterior,
           avaluo_exento_anterior,
           avaluo_exento_anterior_ajustado,
           avaluo_afecto_anterior,
           avaluo_total,
           avaluo_exento,
           avaluo_afecto,
           cuota_neta_anterior,
           cuota_adicional_anterior,
           cuota_sobretasa_anterior,
           cuota_sobretasa_0275_anterior,
           cuota_comparacion,
           cuota_base_anterior,
           cuota_base_anterior_ind,
           cuota_anterior,
           concepto_giro_anterior,
           cuota_sin_benef_alza_gradual,
           cuota_adicional,
           cuota_sobretasa_ext,
           cuota_neta_bam,
           cuota_neta1_ext,
           cuota1_concepto,
           cuota1_ext,
           cuota_neta2_ext,
           cuota2_concepto,
           cuota2_ext)
    select p_id_proceso,
           coalesce(concat(c.cnt_comuna_cnp, c.cnt_manzana_cnp, c.cnt_predio_cnp),
                    rcc.rol_cnp, 
                    concat(c.cnt_comuna_actual, c.cnt_manzana_actual, c.cnt_predio_actual)),
           c.cnt_comuna_actual,
           c.cnt_manzana_actual,
           c.cnt_predio_actual,               
           p.ano_vigencia_desde,
           c.cnt_cod_dst,
           c.cnt_pre_avl_total,
           c.cnt_pre_avl_exento,
           c.cnt_pre_avl_exe_ajus,
           c.cnt_pre_avl_afecto,
           c.cnt_reav_avl_total,
           c.cnt_reav_avl_exento,
           c.cnt_reav_avl_afecto,
           c.cnt_pre_neta,
           c.cnt_pre_adic,
           c.cnt_pre_sobretasa,
           c.cnt_pre_st_0275,
           c.cnt_pre_cuota_compara,
           c.cnt_pre_cbase,
           c.cnt_ind_cbase,
           c.cnt_pre_tot_pago,
           c.cnt_pre_concepto,
           c.cnt_reav1_tot_sinb,
           c.cnt_reav1_adic,
           c.cnt_reav1_sobretasa,
           c.cnt_contrib_bam,
           c.cnt_reav1_neta,
           c.cnt_reav1_concepto,
           c.cnt_reav1_tot_pago,
           c.cnt_reav2_neta,
           c.cnt_reav2_concepto,
           c.cnt_reav2_tot_pago
      from avaluo20_stage.stg_contribucion c
      left join avaluo20.rol_cambio_comuna rcc
            on rcc.rol_actual = concat(c.cnt_comuna_actual, c.cnt_manzana_actual, c.cnt_predio_actual)
      left join avaluo20.predio p
            on p.id_proceso = p_id_proceso
           and p.rol = coalesce(concat(c.cnt_comuna_cnp, c.cnt_manzana_cnp, c.cnt_predio_cnp),
                                rcc.rol_cnp, 
                                concat(c.cnt_comuna_actual, c.cnt_manzana_actual, c.cnt_predio_actual))
     where c.cnt_comuna_actual = p_cod_comuna;
 
    insert into avaluo20.log(texto) values(concat('insert into avaluo20.contribucion realizado, comuna ', p_cod_comuna));

    call cierra_tarea(p_id_proceso, p_cod_comuna, 'reavinf_ins_contribuciones');
end;
//

delimiter ;
*/