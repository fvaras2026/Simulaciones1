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
           cuota_base)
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

procedure calcula_cuota_sin_alza_gradual(
    p_id_calculo integer 
) is
begin
    -- TODO: ver si hay que omitir futuros

    -- calculo con tasa asociada a destino
    insert into avl_calculo.cuota_sin_alza_gradual (
           id_calculo,
           rol_cnp,
           avaluo_total,
           avaluo_exento,
           cuota_trimestral)
    select c.id,
           p.rol_cnp,
           coalesce(ipc.ipc, 1) * a.avaluo_total,
           coalesce(ipc.ipc, 1) * e.avaluo_exento,
           round( -- por ahora estamos redondeando en cuota semestral y trimestral,
                  -- por compatibilidad con version mysql
           sum((case when t.avaluo_hasta is null
                     then round(coalesce(ipc.ipc, 1) * a.avaluo_total)
                     else least(round(coalesce(ipc.ipc, 1) * a.avaluo_total), t.avaluo_hasta)
                end
                - greatest(t.avaluo_desde, coalesce(round(coalesce(ipc.ipc, 1) * e.avaluo_exento), 0)) 
               ) 
               * t.tasa 
               * 0.01) -- tasas son porcentajes
           -- * 0.25      -- cuota trimestral (por ahora redondeamos en la cuota semestral
                          --                   y luego nuevamente, en la trimestral,
                          --                   por compatibilidad con version mysql)
           * 0.5) -- cuota semestral 
           * 0.5  -- cuota trimestral
      from avl_calculo.calculo c
      join avl_proceso.proceso pr 
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r
            on r.id = pr.id_reavaluo
      join avl_eac.eac eac 
            on eac.eac = r.eac
      join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.predio p 
            on p.id_proceso = c.id_proceso
           and p.es_bien_comun = 0
           and p.es_predio_hijo = 0 
      join avl_calculo.avaluo_total a 
            on a.id_calculo = c.id
           and a.rol_cnp = p.rol_cnp
      left join avl_calculo.avaluo_exento e 
            on e.id_calculo = c.id
           and e.rol_cnp = p.rol_cnp
      left join avl_general.ipc ipc 
            on ipc.moneda1 = eac.moneda
           and ipc.moneda2 = parm.moneda_simulacion
      join avl_param.tasa t 
            on t.id_param = parm.id_param_tasa
           and t.cod_destino = p.cod_destino 
           and t.avaluo_desde < a.avaluo_total
           and (t.avaluo_hasta is null or t.avaluo_hasta < coalesce(e.avaluo_exento, 0))
           and t.tasa > 0
     where c.id = p_id_calculo
       and a.avaluo_total > coalesce(e.avaluo_exento, 0)
     group by c.id,
           p.rol_cnp,
           coalesce(ipc.ipc, 1) * a.avaluo_total,
           coalesce(ipc.ipc, 1) * e.avaluo_exento;

    -- calculo con tasa default, para predios con destinos sin tasas particularees
    insert into avl_calculo.cuota_sin_alza_gradual (
           id_calculo,
           rol_cnp,
           avaluo_total,
           avaluo_exento,
           cuota_trimestral)
    select c.id,
           p.rol_cnp,
           coalesce(ipc.ipc, 1) * a.avaluo_total,
           coalesce(ipc.ipc, 1) * e.avaluo_exento,
           round( -- por ahora estamos redondeando en cuota semestral y trimestral,
                  -- por compatibilidad con version mysql
           sum((case when t.avaluo_hasta is null
                     then round(coalesce(ipc.ipc, 1) * a.avaluo_total)
                     else least(round(coalesce(ipc.ipc, 1) * a.avaluo_total), t.avaluo_hasta)
                end
                - greatest(t.avaluo_desde, coalesce(round(coalesce(ipc.ipc, 1) * e.avaluo_exento), 0)) 
               ) 
               * t.tasa 
               * 0.01) -- tasas son porcentajes
           -- * 0.25      -- cuota trimestral (por ahora redondeamos en la cuota semestral
                          --                   y luego nuevamente, en la trimestral,
                          --                   por compatibilidad con version mysql)
           * 0.5) -- cuota semestral 
           * 0.5  -- cuota trimestral
      from avl_calculo.calculo c
      join avl_proceso.proceso pr 
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r
            on r.id = pr.id_reavaluo
      join avl_eac.eac eac 
            on eac.eac = r.eac
      join avl_param.parametros parm
            on parm.id = c.id_parametros
      join avl_proceso.predio p 
            on p.id_proceso = c.id_proceso
           and p.es_bien_comun = 0
           and p.es_predio_hijo = 0 
      join avl_calculo.avaluo_total a 
            on a.id_calculo = c.id
           and a.rol_cnp = p.rol_cnp
      left join avl_calculo.avaluo_exento e 
            on e.id_calculo = c.id
           and e.rol_cnp = p.rol_cnp
      left join avl_general.ipc ipc 
            on ipc.moneda1 = eac.moneda
           and ipc.moneda2 = parm.moneda_simulacion
      join avl_param.tasa t 
            on t.id_param = parm.id_param_tasa
           and t.cod_destino = '*'
           and t.avaluo_desde < a.avaluo_total
           and (t.avaluo_hasta is null or t.avaluo_hasta < coalesce(e.avaluo_exento, 0))
           and t.tasa > 0
      left join avl_calculo.cuota_sin_alza_gradual sag
            on sag.id_calculo = c.id
           and sag.rol_cnp = p.rol_cnp
     where c.id = p_id_calculo
       and a.avaluo_total > coalesce(e.avaluo_exento, 0)
       and sag.rol_cnp is null
     group by c.id,
           p.rol_cnp,
           coalesce(ipc.ipc, 1) * a.avaluo_total,
           coalesce(ipc.ipc, 1) * e.avaluo_exento;
end calcula_cuota_sin_alza_gradual;

procedure calcula_cuota_neta(
    p_id_calculo integer 
) is
    l_num_cuotas integer;
    l_num_cuota integer;
begin
    insert into avl_calculo.cuota_neta(
           id_calculo,
           rol_cnp,
           num_cuota,
           cuota_neta)
    select c.id,
           cb.rol_cnp,
           1,
           case when cb.es_futuro = 1
                then cs.cuota_semestral
                else round(least(cs.cuota_semestral, 
                                 round(cb.cuota_base * (1 + eac.max_incremento_cuota_1))) 
                           / 2) 
                     * 2
           end
      from avl_calculo.calculo c
      join avl_proceso.proceso pr
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r 
            on r.id = pr.id_reavaluo
      join avl_eac.eac eac
            on eac.eac = r.eac
      join avl_calculo.cuota_base cb 
            on cb.id_calculo = c.id
      join avl_calculo.cuota_sin_alza_gradual cs
            on cs.id_calculo = c.id
           and cs.rol_cnp = cb.rol_cnp
     where c.id = p_id_calculo;

    select s.numero_cuotas
      into l_num_cuotas
      from avl_calculo.calculo c
      join avl_proceso.proceso pr 
            on pr.id = c.id_proceso
      join avl_eac.reavaluo r 
            on r.id = pr.id_reavaluo
      join avl_eac.serie s 
            on s.codigo = r.cod_serie
     where c.id = p_id_calculo;

    l_num_cuota := 2;
    while l_num_cuota <= l_num_cuotas loop
        insert into avl_calculo.cuota_neta(
               id_calculo,
               rol_cnp,
               num_cuota,
               cuota_neta)
        select c.id,
               cb.rol_cnp,
               cn.num_cuota + 1,
               round(least(round(cn.cuota_neta * (1 + eac.max_incremento_cuota_n)), 
                           cs.cuota_semestral) 
                     / 2) 
               * 2
          from avl_calculo.calculo c
          join avl_proceso.proceso pr
                on pr.id = c.id_proceso
          join avl_eac.reavaluo r 
                on r.id = pr.id_reavaluo
          join avl_eac.eac eac
                on eac.eac = r.eac
          join avl_calculo.cuota_base cb 
                on cb.id_calculo = c.id
          join avl_calculo.cuota_sin_alza_gradual cs
                on cs.id_calculo = c.id
               and cs.rol_cnp = cb.rol_cnp
          join avl_calculo.cuota_neta cn
                on cn.id_calculo = c.id
               and cn.rol_cnp = cb.rol_cnp
               and cn.num_cuota = l_num_cuota - 1
         where c.id = p_id_calculo;

        l_num_cuota := l_num_cuota + 1;
    end loop;
end calcula_cuota_neta;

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