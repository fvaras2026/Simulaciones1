-- actualiza tipo predio

select s.peac_ind_padre_hijo,
       p.tipo,
       count(*)
  from av30_stage.predio s
  join av30_catastro.predio p
        on p.id_proceso = 184
       and p.rol = s.rol
 group by 1, 2;

select s.peac_ind_copropiedad,
       p.tipo,
       p.tiene_bien_comun,
       count(*)
  from av30_stage.predio s
  join av30_catastro.predio p
        on p.id_proceso = 184
       and p.rol = s.rol
 group by 1, 2, 3;

update av30_catastro.predio 
   set tipo = 'RI'
 where id_proceso = 184;
 
update av30_catastro.predio p
  join av30_stage.predio s
        on s.rol = p.rol
       and s.peac_ind_copropiedad = 'B' 
   set p.tipo = 'BC'
 where p.id_proceso = 184;

update av30_catastro.predio p
  join av30_stage.predio s
        on s.rol = p.rol
       and s.peac_ind_copropiedad = 'C' 
   set p.tiene_bien_comun = 1
 where p.id_proceso = 184;

update av30_catastro.predio p
  join av30_stage.predio s
        on s.rol = p.rol
       and s.peac_ind_padre_hijo = 'P' 
   set p.tipo = 'RP'
 where p.id_proceso = 184;

update av30_catastro.predio p
  join av30_stage.predio s
        on s.rol = p.rol
       and s.peac_ind_padre_hijo = 'H' 
   set p.tipo = 'PA'
 where p.id_proceso = 184;

-- correccion catastro
update av30_catastro.linea
   set factor_excepcion = null
 where id_proceso = 163
   and factor_excepcion = 0;

-- genera datos en av30_catastro_ext.predio
call cat_ins_predios_ext_pais(184);

-- modificaciones manuales a catastro (id 101) (TODO: automatizar!)

update av30_catastro.predio 
   set avaluo_exento = avaluo_exento_dw 
 where id_proceso = 101 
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
 where s.id = 101;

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
        on t.eac = s.eac
       and t.cod_comuna = p.cod_comuna
       and t.cod_destino = p.cod_destino
 where s.id = 101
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

-- correcciones catastro
update av30_catastro.predio p 
   set p.tipo = 'BC'
 where p.id_proceso = 163
   and p.rol = '052010046390001';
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
