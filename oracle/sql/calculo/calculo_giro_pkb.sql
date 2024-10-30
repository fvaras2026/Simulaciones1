create or replace package body avl_calculo.calculo_giro_pkg as

procedure calcula_cuota_base(
    p_id_calculo integer 
) is
begin
    insert into avl_calculo.cuota_base(
           id_calculo,
           rol_cnp,
           es_futuro,
           avaluo_total_vigente,
           avaluo_exento_vigente,
           cuota_comparacion,
           cuota_base_calc)
    select c.id,
           p.rol_cnp,
           -- en EAC 13, predios con vigencia 2020 no son futuros, por eso la condicion
           case when r.ano < p.ano_inicio_vigencia
               then 1 
               else 0 
           end as es_futuro,
           -- avaluo vigente y cuota comparacion, moneda simulacion (giro)
           coalesce(ipc.ipc, 1) * g.avaluo_total,
           coalesce(ipc.ipc, 1) * coalesce(g.avaluo_exento, 0),
           coalesce(ipc.ipc, 1) * coalesce(g.cuota_sin_alza_gradual, 0),
           greatest(coalesce(ipc.ipc, 1) * coalesce(g.cuota_sin_alza_gradual, 0),
                    coalesce(parm.cuota_base_minima, 0))
      from avl_calculo.calculo c
      join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.proceso pr
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r 
            on r.id = pr.id_reavaluo
      join avl_eac.eac eac
            on eac.eac = r.eac
      join avl_proceso.predio p
            on p.id_proceso = c.id_proceso
           and p.es_bien_comun = 0
           and p.es_predio_hijo = 0
      join avl_proceso.giro g
            on g.id_proceso = c.id_proceso
           and g.rol_cnp = p.rol_cnp
      left join avl_general.ipc ipc -- IPC desde moneda EAC a moneda giro
            on ipc.moneda1 = eac.moneda
           and ipc.moneda2 = parm.moneda_simulacion
     where c.id = p_id_calculo;
end calcula_cuota_base;

end calculo_giro_pkg;
/

/*
verificacion cuota base:

-- oracle:
select count(*),
       sum(es_futuro),
       sum(avaluo_total_vigente),
       sum(avaluo_exento_vigente),
       sum(cuota_comparacion),
       sum(cuota_base)
  from avl_calculo.cuota_base
 where id_calculo = 41;

-- mysql:
select count(*),
       sum(cb.es_futuro),
       sum(cb.avaluo_anterior),
       sum(cb.avaluo_exento_anterior),
       sum(cb.cuota_comparacion),
       sum(cb.cuota_base)
  from av30_proceso.proceso s
  join av30_catastro.predio p on p.id_catastro = s.id_catastro
  join comunas c on c.cod_comuna = p.cod_comuna
  join av30_simulacion.cuota_base cb on cb.id_proceso = s.id and cb.rol = p.rol
 where s.eac = '18' 
   and s.simulacion = 4;
*/ 